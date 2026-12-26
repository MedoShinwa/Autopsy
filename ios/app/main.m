// Autopsy for the iPhone: a browser in the manner of Safari around the Autopsy search server, which runs inside the app.
#import "app.h"

@interface AppDelegate : UIResponder <UIApplicationDelegate> {
    UIBackgroundTaskIdentifier task;
    int visits_;
}
@property (nonatomic, strong) UIWindow *window;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    serverCheck();
    self.window = [MAKE(UIWindow) initWithFrame:[K(UIScreen) mainScreen].bounds];
    self.window.rootViewController = [[Browser alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)end:(UIBackgroundTaskIdentifier)t {
    if (!t || t != task) return;
    task = 0;
    [[K(UIApplication) sharedApplication] endBackgroundTask:t];
}
- (void)closeServer {
    UIBackgroundTaskIdentifier t = task;
    serverClose(^{ [self end:t]; });
}

// iOS suspends the app soon after it leaves the screen. A summary gets 20 seconds to finish.
- (void)applicationDidEnterBackground:(UIApplication *)app {
    [(Browser *)self.window.rootViewController leaving];
    [self end:task];
    int visit = ++visits_;
    task = [app beginBackgroundTaskWithName:@"AutopsyServer" expirationHandler:^{ [self closeServer]; }];
    later(20, ^{ if (visit == self->visits_) [self closeServer]; });
}
- (void)applicationDidBecomeActive:(UIApplication *)app {
    visits_++;
    [self end:task];
    serverCheck();
}
- (void)applicationWillTerminate:(UIApplication *)app { [(Browser *)self.window.rootViewController leaving]; }
@end

extern int UIApplicationMain(int argc, char *argv[], NSString *app, NSString *delegate);
int main(int argc, char *argv[]) {
    @autoreleasepool { return UIApplicationMain(argc, argv, nil, @"AppDelegate"); }
}
