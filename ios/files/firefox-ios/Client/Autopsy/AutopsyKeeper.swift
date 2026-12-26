// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at http://mozilla.org/MPL/2.0/

import UIKit

/// Runs the Autopsy server while the app is in use. iOS suspends an app soon after it leaves the screen, so the
/// server gets a short while to finish a summary and is then stopped properly.
@MainActor
final class AutopsyKeeper {
    private enum Limit {
        static let graceInSeconds: UInt64 = 20
    }

    private let server: AutopsyServer
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private var closing: Task<Void, Never>?

    init(server: AutopsyServer = .shared) {
        self.server = server
    }

    func appIsLaunching() {
        server.start()
    }

    func appDidBecomeActive() {
        closing?.cancel()
        closing = nil
        end(backgroundTask)
        server.wake()
    }

    func appDidEnterBackground(_ application: UIApplication) {
        end(backgroundTask)
        backgroundTask = application.beginBackgroundTask(withName: "AutopsyServer") { [weak self] in
            self?.close()
        }
        closing?.cancel()
        closing = Task { [weak self] in
            try? await Task.sleep(nanoseconds: Limit.graceInSeconds * 1_000_000_000)
            guard !Task.isCancelled else { return }
            self?.close()
        }
    }

    private func close() {
        closing?.cancel()
        closing = nil
        let task = backgroundTask
        server.stop { [weak self] in
            Task { @MainActor in self?.end(task) }
        }
    }

    /// Tells iOS that the app needs no more time. Does nothing for a task that has already ended.
    private func end(_ task: UIBackgroundTaskIdentifier) {
        guard task != .invalid, task == backgroundTask else { return }
        backgroundTask = .invalid
        UIApplication.shared.endBackgroundTask(task)
    }
}
