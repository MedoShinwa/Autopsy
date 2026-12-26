// The search server, which is written in Blood and runs on its own thread inside the app.
#import "app.h"
#import "../files/firefox-ios/AutopsyServer/autopsy_phone.h"

// One life of the server, from taking the port to giving it back.
@interface Run : NSObject {
@public
    uint64_t key;
    volatile bool over;
    dispatch_semaphore_t opened, ended;
}
@end
@implementation Run
- (instancetype)init {
    if ((self = [super init])) { opened = dispatch_semaphore_create(0); ended = dispatch_semaphore_create(0); }
    return self;
}
@end

static Run *run; // only used on `line`
static dispatch_queue_t line(void) {
    static dispatch_queue_t q;
    if (!q) q = dispatch_queue_create("org.autopsy.server", nil);
    return q;
}

static NSString *settingsFolder(void) {
    NSFileManager *files = [K(NSFileManager) defaultManager];
    NSURL *home = [files URLForDirectory:NSApplicationSupportDirectory inDomain:NSUserDomainMask appropriateForURL:nil create:YES error:0];
    NSURL *folder = [home URLByAppendingPathComponent:@"Autopsy"];
    [files createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:nil error:0];
    return folder.path;
}

static bool startOnce(NSString *folder) {
    Run *next = [[Run alloc] init];
    NSThread *thread = [MAKE(NSThread) initWithBlock:^{
        const char *path = folder.UTF8String;
        next->key = autopsy_open((const uint8_t *)path, strlen(path), PORT);
        uint64_t key = next->key;
        dispatch_semaphore_signal(next->opened);
        if (key) autopsy_serve(key);
        next->over = true;
        blood_thread_leave();
        dispatch_semaphore_signal(next->ended);
    }];
    thread.name = @"Autopsy";
    thread.stackSize = 8 << 20;
    thread.qualityOfService = NSQualityOfServiceUserInitiated;
    [thread start];
    dispatch_semaphore_wait(next->opened, FOREVER);
    if (!next->key) return false;
    run = next;
    return true;
}

static void startNow(void) {
    if (run && !run->over) return;
    run = nil;
    NSString *folder = settingsFolder();
    if (!folder) return;
    for (int i = 0; i < 20 && !startOnce(folder); i++) [K(NSThread) sleepForTimeInterval:0.25];
}

static void stopNow(void) {
    if (!run) return;
    autopsy_stop(run->key);
    dispatch_semaphore_wait(run->ended, dispatch_time(0, 3000000000ll));
    run = nil;
}

// iOS can take the socket of a suspended app away, and the server doesn't notice.
static bool givesSignOfLife(void) {
    int s = socket(2, 1, 0);
    if (s < 0) return false;
    struct span two = { 2, 0 };
    setsockopt(s, 0xffff, 0x1006, &two, sizeof two); // SO_RCVTIMEO
    setsockopt(s, 0xffff, 0x1005, &two, sizeof two); // SO_SNDTIMEO
    int one = 1;
    setsockopt(s, 0xffff, 0x1022, &one, sizeof one); // SO_NOSIGPIPE
    struct in4 to = { sizeof to, 2, __builtin_bswap16(PORT), __builtin_bswap32(0x7f000001), { 0 } };
    bool good = false;
    if (connect(s, &to, sizeof to) == 0) {
        const char *ask = "GET /healthz HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n";
        char answer[64] = { 0 };
        if (send(s, ask, strlen(ask), 0) > 0 && recv(s, answer, sizeof answer - 1, 0) > 0) good = strstr(answer, " 200 ") != 0;
    }
    close(s);
    return good;
}

void serverCheck(void) {
    dispatch_async(line(), ^{
        if (run && !run->over && !givesSignOfLife()) stopNow();
        startNow();
    });
}

void serverClose(void (^done)(void)) {
    dispatch_async(line(), ^{
        stopNow();
        if (done) dispatch_async(MAIN_QUEUE, done);
    });
}
