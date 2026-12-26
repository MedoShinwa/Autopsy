// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at http://mozilla.org/MPL/2.0/

import Common
import Foundation

/// The Autopsy search server, running inside the app.
///
/// The server is written in Blood and linked in as `AutopsyServer/iphoneos/libautopsy.a`. It listens on this phone
/// only. `autopsy_open` takes the port, `autopsy_serve` keeps its thread until `autopsy_stop`, so the server has a
/// thread of its own, and one serial queue does all the starting and stopping.
final class AutopsyServer: @unchecked Sendable {
    static let shared = AutopsyServer()

    /// Fixed, so that open tabs and bookmarks keep working after a restart.
    static let port: UInt32 = 8866
    static let address = "http://127.0.0.1:\(port)"

    private enum Limit {
        static let stackSize = 8 * 1024 * 1024
        static let attempts = 20
        static let pause: TimeInterval = 0.25
        static let closing: TimeInterval = 3
        static let signOfLife: TimeInterval = 2
    }

    /// One life of the server, from taking the port to giving it back.
    private final class Run: @unchecked Sendable {
        private let lock = NSLock()
        private let opened = DispatchSemaphore(value: 0)
        private let ended = DispatchSemaphore(value: 0)
        private var key: UInt64 = 0
        private var isOver = false

        var isServing: Bool {
            lock.lock()
            defer { lock.unlock() }
            return key != 0 && !isOver
        }

        /// Starts the thread and waits until the port is taken. `false`: somebody else has it.
        func begin(folder: String, logger: Logger) -> Bool {
            let thread = Thread { [self] in
                let path = Array(folder.utf8)
                let newKey = path.withUnsafeBufferPointer { autopsy_open($0.baseAddress, $0.count, AutopsyServer.port) }
                lock.lock()
                key = newKey
                lock.unlock()
                opened.signal()
                if newKey != 0 {
                    let result = autopsy_serve(newKey)
                    logger.log("Autopsy stopped (\(result))", level: .info, category: .lifecycle)
                }
                lock.lock()
                isOver = true
                lock.unlock()
                blood_thread_leave()
                ended.signal()
            }
            thread.name = "Autopsy"
            thread.stackSize = Limit.stackSize
            thread.qualityOfService = .userInitiated
            thread.start()
            opened.wait()
            return isServing
        }

        func end() {
            lock.lock()
            let oldKey = key
            lock.unlock()
            autopsy_stop(oldKey)
            _ = ended.wait(timeout: .now() + Limit.closing)
        }
    }

    private let logger: Logger
    private let queue = DispatchQueue(label: "org.autopsy.server", qos: .userInitiated)
    /// Only used on `queue`.
    private var run: Run?

    init(logger: Logger = DefaultLogger.shared) {
        self.logger = logger
    }

    /// Starts the server if it isn't running.
    func start() {
        queue.async { self.startNow() }
    }

    /// For the return to the foreground. iOS can take the socket away from an app that was suspended, and the server
    /// doesn't notice, so this asks it for a sign of life and starts it afresh when none comes.
    func wake() {
        queue.async {
            if let run = self.run, run.isServing, !self.givesSignOfLife() { self.stopNow() }
            self.startNow()
        }
    }

    /// Stops the server. `completion` runs on the main queue afterwards.
    func stop(completion: (@Sendable () -> Void)? = nil) {
        queue.async {
            self.stopNow()
            if let completion { DispatchQueue.main.async(execute: completion) }
        }
    }

    // MARK: - On the queue

    private func startNow() {
        if let run, run.isServing { return }
        run = nil
        guard let folder = Self.folder() else {
            logger.log("Autopsy has no folder for its settings", level: .fatal, category: .lifecycle)
            return
        }
        for _ in 0..<Limit.attempts {
            let next = Run()
            if next.begin(folder: folder, logger: logger) {
                run = next
                return
            }
            // The port can still be busy for a moment, for example with another copy of this app.
            Thread.sleep(forTimeInterval: Limit.pause)
        }
        logger.log("Autopsy could not take port \(Self.port)", level: .fatal, category: .lifecycle)
    }

    private func stopNow() {
        run?.end()
        run = nil
    }

    private func givesSignOfLife() -> Bool {
        guard let url = URL(string: Self.address + "/healthz") else { return false }
        final class Reply: @unchecked Sendable {
            var isGood = false
        }
        let reply = Reply()
        let done = DispatchSemaphore(value: 0)
        let settings = URLSessionConfiguration.ephemeral
        settings.timeoutIntervalForRequest = Limit.signOfLife
        let session = URLSession(configuration: settings)
        session.dataTask(with: url) { _, response, _ in
            reply.isGood = (response as? HTTPURLResponse)?.statusCode == 200
            done.signal()
        }.resume()
        let inTime = done.wait(timeout: .now() + Limit.signOfLife + 0.5) == .success
        session.invalidateAndCancel()
        return inTime && reply.isGood
    }

    /// Where `autopsy.conf` lives: the app's own Application Support folder, which other apps can't read.
    private static func folder() -> String? {
        let files = FileManager.default
        guard let home = try? files.url(for: .applicationSupportDirectory,
                                        in: .userDomainMask,
                                        appropriateFor: nil,
                                        create: true) else { return nil }
        let folder = home.appendingPathComponent("Autopsy", isDirectory: true)
        try? files.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.path
    }
}
