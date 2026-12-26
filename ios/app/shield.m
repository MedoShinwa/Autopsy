// The ad blocker. AdGuard's filter lists come in two parts, both made by ../shield/build_shield.py:
// rules that WebKit follows by itself, and a file for what it cannot do, which ../../src/shield.blood reads.
#import "app.h"
#import "../files/firefox-ios/AutopsyServer/autopsy_phone.h"

static NSMutableDictionary *ready; // name: WKContentRuleList
static id<ShieldUser> user;        // the browser, which lives as long as the app
static uint64_t book;
static NSString *state;

NSString *shieldState(void) { return state; }

static NSURL *part(NSString *name, NSString *ending) { return [[K(NSBundle) mainBundle] URLForResource:name withExtension:ending]; }

// The name changes with the app's version and the length of the list, so that a new list is not mistaken for an old one.
static NSString *nameOf(NSString *list) {
    NSDictionary *about = [[K(NSFileManager) defaultManager] attributesOfItemAtPath:part(list, @"json").path error:0];
    return TEXT(@"%@-%@-%llu", list, [[K(NSBundle) mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"], about.fileSize);
}

static void finish(void) {
    [user listsArrived];
    NSArray *mine = LIST(nameOf(@"ads"), nameOf(@"trackers"));
    WKContentRuleListStore *store = [K(WKContentRuleListStore) defaultStore];
    [store getAvailableContentRuleListIdentifiers:^(NSArray *names) {
        for (NSString *n in names) if (![mine containsObject:n]) [store removeContentRuleListForIdentifier:n completionHandler:^(NSError *e) {}];
    }];
}

// One after the other, because translating a list takes a few seconds and a lot of memory. Only once per version.
static void prepare(NSArray *names, NSUInteger i) {
    if (i == names.count) {
        state = ready.count == names.count ? nil : @"The filter lists could not be read. Reinstalling the app helps.";
        finish();
        return;
    }
    NSString *list = names[i], *name = nameOf(list);
    WKContentRuleListStore *store = [K(WKContentRuleListStore) defaultStore];
    [store lookUpContentRuleListForIdentifier:name completionHandler:^(WKContentRuleList *found, NSError *e) {
        if (found) {
            ready[list] = found;
            prepare(names, i + 1);
            return;
        }
        state = @"Getting the filter lists ready. This happens once and takes a few seconds.";
        static dispatch_queue_t reading;
        if (!reading) reading = dispatch_queue_create("org.autopsy.shield", nil);
        dispatch_async(reading, ^{
            NSString *text = [K(NSString) stringWithContentsOfURL:part(list, @"json") encoding:NSUTF8StringEncoding error:0];
            dispatch_async(MAIN_QUEUE, ^{
                if (!text) { prepare(names, i + 1); return; }
                [store compileContentRuleListForIdentifier:name encodedContentRuleList:text completionHandler:^(WKContentRuleList *made, NSError *bad) {
                    if (made) { ready[list] = made; [user listsArrived]; }
                    prepare(names, i + 1);
                }];
            });
        });
    }];
}

void shieldStart(id<ShieldUser> who) {
    user = who;
    ready = [K(NSMutableDictionary) dictionary];
    NSString *path = part(@"sites", @"txt").path;
    if (path) book = autopsy_shield_open((const uint8_t *)path.UTF8String, strlen(path.UTF8String));
    prepare(LIST(@"ads", @"trackers"), 0);
}

NSArray *shieldLists(void) {
    NSMutableArray *a = [K(NSMutableArray) array];
    if (keepsAdsOut() && ready[@"ads"]) [a addObject:ready[@"ads"]];
    if (keepsTrackersOut() && ready[@"trackers"]) [a addObject:ready[@"trackers"]];
    return a;
}

NSString *siteScript(NSString *host) {
    const char *h = host.UTF8String;
    if (!h || !*h || !book) return nil;
    size_t room = 256 << 10;
    for (int turn = 0; turn < 2; turn++) {
        uint8_t *out = malloc(room);
        if (!out) return nil;
        size_t n = autopsy_shield_script(book, (const uint8_t *)h, strlen(h), out, room);
        NSString *s = n && n <= room ? [MAKE(NSString) initWithBytes:out length:n encoding:NSUTF8StringEncoding] : nil;
        free(out);
        if (n <= room) return s;
        room = n;
    }
    return nil;
}

// ---- the speed of videos

NSString *speedScript(void) {
    static NSString *text;
    if (!text) text = [K(NSString) stringWithContentsOfURL:part(@"speed", @"js") encoding:NSUTF8StringEncoding error:0];
    return [text stringByReplacingOccurrencesOfString:@"AUTOPSY_SPEED" withString:TEXT(@"%g", videoSpeed())];
}
