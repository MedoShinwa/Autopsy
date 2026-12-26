// Settings, bookmarks, history, open tabs and small pictures. Nothing of a private tab is written anywhere.
#import "app.h"

static NSUserDefaults *defaults(void) { return [K(NSUserDefaults) standardUserDefaults]; }

static dispatch_queue_t disk(void) {
    static dispatch_queue_t q;
    if (!q) q = dispatch_queue_create("org.autopsy.disk", nil);
    return q;
}

static NSURL *folder(NSSearchPathDirectory place, NSString *name) {
    NSFileManager *files = [K(NSFileManager) defaultManager];
    NSURL *u = [[files URLForDirectory:place inDomain:NSUserDomainMask appropriateForURL:nil create:YES error:0] URLByAppendingPathComponent:name];
    [files createDirectoryAtURL:u withIntermediateDirectories:YES attributes:nil error:0];
    return u;
}
static NSURL *kept(NSString *name) {
    static NSURL *home;
    if (!home) home = folder(NSApplicationSupportDirectory, @"Autopsy");
    return [home URLByAppendingPathComponent:name];
}

// ---------------------------------------------------------------- settings

static bool choice(NSString *key, bool normal) {
    id v = [defaults() objectForKey:key];
    return KIND(v, NSNumber) ? [(NSNumber *)v boolValue] : normal;
}
bool keepsAdsOut(void) { return choice(@"blockAds", true); }
bool keepsTrackersOut(void) { return choice(@"blockTrackers", true); }
void setKeepsAdsOut(bool on) { [defaults() setBool:on forKey:@"blockAds"]; }
void setKeepsTrackersOut(bool on) { [defaults() setBool:on forKey:@"blockTrackers"]; }

const double SPEEDS[] = { 0.25, 0.5, 0.75, 1, 1.1, 1.25, 1.5, 1.75, 2, 2.25, 2.5, 3, 4 };
const int SPEED_COUNT = sizeof SPEEDS / sizeof *SPEEDS;
double videoSpeed(void) {
    double v = [defaults() doubleForKey:@"videoSpeed"];
    return v >= 0.1 && v <= 16 ? v : 1;
}
void setVideoSpeed(double v) { [defaults() setDouble:v forKey:@"videoSpeed"]; }
NSString *speedName(double v) { return v == 1 ? @"Normal" : TEXT(@"%g×", v); }

NSArray *allowedHosts(void) {
    NSArray *a = [defaults() arrayForKey:@"allowedSites"];
    return a ? a : LIST();
}
static NSString *bare(NSString *host) { return [host hasPrefix:@"www."] ? [host substringFromIndex:4] : host; }
// Switching a site off counts for what lies below it as well: example.com and shop.example.com.
bool isAllowed(NSString *host) {
    for (NSString *a in allowedHosts()) if ([host isEqualToString:a] || [host hasSuffix:[@"." stringByAppendingString:a]]) return true;
    return false;
}
void setAllowed(NSString *host, bool on) {
    NSMutableArray *a = [K(NSMutableArray) array];
    host = bare(host);
    for (NSString *old in allowedHosts()) if (![old isEqualToString:host] && !(!on && [host hasSuffix:[@"." stringByAppendingString:old]])) [a addObject:old];
    if (on && host.length) [a insertObject:host atIndex:0];
    [defaults() setObject:a forKey:@"allowedSites"];
}

// ---------------------------------------------------------------- lists on disk

static void writeSoon(NSString *name, NSArray *list) {
    NSArray *copy = list.copy;
    dispatch_async(disk(), ^{ [copy writeToURL:kept(name) error:0]; });
}
static NSMutableArray *readList(NSString *name) {
    NSArray *a = [K(NSArray) arrayWithContentsOfURL:kept(name) error:0];
    NSMutableArray *good = [K(NSMutableArray) array];
    for (NSDictionary *d in a) if (KIND(d, NSDictionary) && KIND(d[@"url"], NSString)) [good addObject:d];
    return good;
}
static NSDictionary *entry(NSURL *u, NSString *title) {
    NSMutableDictionary *d = [K(NSMutableDictionary) dictionary];
    d[@"url"] = u.absoluteString;
    d[@"title"] = title.length ? title : siteName(u);
    d[@"time"] = NUMBER([[K(NSDate) date] timeIntervalSince1970]);
    return d;
}
static NSInteger place(NSArray *list, NSString *url) {
    NSInteger i = 0;
    for (NSDictionary *d in list) {
        if ([d[@"url"] isEqualToString:url]) return i;
        i++;
    }
    return -1;
}

static NSMutableArray *marks(void) {
    static NSMutableArray *a;
    if (!a) a = readList(@"bookmarks.plist");
    return a;
}
NSArray *bookmarks(void) { return marks().copy; }
bool isBookmarked(NSURL *u) { return u && place(marks(), u.absoluteString) >= 0; }
void addBookmark(NSURL *u, NSString *title) {
    if (!u || isBookmarked(u)) return;
    [marks() insertObject:entry(u, title) atIndex:0];
    writeSoon(@"bookmarks.plist", marks());
}
void removeBookmark(NSString *url) {
    NSInteger i = place(marks(), url);
    if (i < 0) return;
    [marks() removeObjectAtIndex:i];
    writeSoon(@"bookmarks.plist", marks());
}

static NSMutableArray *past(void) {
    static NSMutableArray *a;
    if (!a) a = readList(@"history.plist");
    return a;
}
NSArray *visits(void) { return past().copy; }
// Many pages in a row are written once.
static void writeVisits(void) {
    static int turn;
    int mine = ++turn;
    later(1.5, ^{ if (mine == turn) writeSoon(@"history.plist", past()); });
}
void addVisit(NSURL *u, NSString *title) {
    if (!isWeb(u)) return;
    NSInteger i = place(past(), u.absoluteString);
    if (i >= 0) [past() removeObjectAtIndex:i];
    [past() insertObject:entry(u, title) atIndex:0];
    while (past().count > 3000) [past() removeLastObject];
    writeVisits();
}
void removeVisit(NSString *url) {
    NSInteger i = place(past(), url);
    if (i < 0) return;
    [past() removeObjectAtIndex:i];
    writeVisits();
}
void forgetVisits(void) {
    [past() removeAllObjects];
    writeSoon(@"history.plist", past());
}

NSDictionary *savedTabs(void) {
    NSData *d = [K(NSData) dataWithContentsOfURL:kept(@"tabs.plist")];
    if (!d) return nil;
    id p = [K(NSPropertyListSerialization) propertyListWithData:d options:NSPropertyListImmutable format:0 error:0];
    return KIND(p, NSDictionary) ? p : nil;
}
void saveTabs(NSArray *tabs, NSInteger current) {
    NSMutableDictionary *d = [K(NSMutableDictionary) dictionary];
    d[@"tabs"] = tabs;
    d[@"current"] = NUMBER(current);
    NSData *data = [K(NSPropertyListSerialization) dataWithPropertyList:d format:NSPropertyListBinaryFormat_v1_0 options:0 error:0];
    if (data) dispatch_async(disk(), ^{ [data writeToURL:kept(@"tabs.plist") atomically:YES]; });
}

// ---------------------------------------------------------------- pictures

static NSCache *pages(void) {
    static NSCache *c;
    if (!c) { c = [MAKE(NSCache) init]; c.countLimit = 40; }
    return c;
}
static NSURL *pageFile(NSString *key) {
    static NSURL *home;
    if (!home) home = folder(NSCachesDirectory, @"Tabs");
    return [home URLByAppendingPathComponent:[key stringByAppendingString:@".jpg"]];
}
UIImage *picture(NSString *key) { return [pages() objectForKey:key]; }
// `then` often holds views, and views must be let go on the main thread. So it is let go there, right after its call.
void loadPicture(NSString *key, void (^give)(UIImage *)) {
    UIImage *i = picture(key);
    if (i) { give(i); return; }
    __block void (^then)(UIImage *) = give;
    give = nil;
    NSURL *file = pageFile(key);
    dispatch_async(disk(), ^{
        NSData *d = [K(NSData) dataWithContentsOfURL:file];
        UIImage *found = d ? [K(UIImage) imageWithData:d] : nil;
        dispatch_async(MAIN_QUEUE, ^{
            if (found && !picture(key)) [pages() setObject:found forKey:key];
            then(found);
            then = nil;
        });
    });
}
void savePicture(NSString *key, UIImage *image, bool toDisk) {
    if (!image) return;
    [pages() setObject:image forKey:key];
    if (!toDisk) return;
    NSURL *file = pageFile(key);
    dispatch_async(disk(), ^{ [jpeg(image) writeToURL:file atomically:YES]; });
}
void dropPicture(NSString *key) {
    [pages() removeObjectForKey:key];
    NSURL *file = pageFile(key);
    dispatch_async(disk(), ^{ [[K(NSFileManager) defaultManager] removeItemAtURL:file error:0]; });
}
void dropPicturesExcept(NSSet *keys) {
    NSString *home = [pageFile(@"x") URLByDeletingLastPathComponent].path;
    dispatch_async(disk(), ^{
        NSFileManager *files = [K(NSFileManager) defaultManager];
        for (NSString *name in [files contentsOfDirectoryAtPath:home error:0]) {
            if ([name hasSuffix:@".jpg"] && ![keys containsObject:[name substringToIndex:name.length - 4]])
                [files removeItemAtPath:TEXT(@"%@/%@", home, name) error:0];
        }
    });
}

static NSCache *icons(void) {
    static NSCache *c;
    if (!c) { c = [MAKE(NSCache) init]; c.countLimit = 300; }
    return c;
}
UIImage *siteIcon(NSString *host) {
    id i = host ? [icons() objectForKey:host] : nil;
    return KIND(i, UIImage) ? i : nil;
}
// `address` is where the site says its icon is, nil for the usual place, and "" for looking on this phone only.
void loadSiteIcon(NSString *host, NSString *address, bool toDisk, void (^give)(UIImage *)) {
    if (!host.length || [host containsString:@"/"]) return;
    id known = [icons() objectForKey:host];
    if (KIND(known, UIImage)) { give(known); return; }
    if (known && !address.length) return; // it has none
    static NSURL *home;
    if (!home) home = folder(NSCachesDirectory, @"Icons");
    NSURL *file = [home URLByAppendingPathComponent:host];
    static NSURLSession *net;
    if (!net) net = [K(NSURLSession) sessionWithConfiguration:[K(NSURLSessionConfiguration) ephemeralSessionConfiguration]];
    __block void (^then)(UIImage *) = give;
    give = nil;
    dispatch_async(disk(), ^{
        NSData *d = [K(NSData) dataWithContentsOfURL:file];
        UIImage *found = d ? [K(UIImage) imageWithData:d] : nil;
        if (found) {
            dispatch_async(MAIN_QUEUE, ^{ [icons() setObject:found forKey:host]; then(found); then = nil; });
            return;
        }
        NSURL *from = [K(NSURL) URLWithString:address ? address : TEXT(@"https://%@/favicon.ico", host)];
        if (!isWeb(from)) { dispatch_async(MAIN_QUEUE, ^{ then = nil; }); return; }
        [[net dataTaskWithURL:from completionHandler:^(NSData *data, NSURLResponse *r, NSError *e) {
            UIImage *i = data.length && data.length < 1 << 20 ? [K(UIImage) imageWithData:data] : nil;
            if (i && toDisk) dispatch_async(disk(), ^{ [data writeToURL:file atomically:YES]; });
            dispatch_async(MAIN_QUEUE, ^{
                [icons() setObject:i ? (id)i : @"none" forKey:host];
                if (i) then(i);
                then = nil;
            });
        }] resume];
    });
}
