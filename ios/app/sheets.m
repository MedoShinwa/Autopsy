// The sheets behind the book and the page menu, and what is offered while an address is typed.
#import "app.h"

static UIBarButtonItem *closer(UIViewController *c) {
    __weak UIViewController *me = c;
    return [MAKE(UIBarButtonItem) initWithBarButtonSystemItem:UIBarButtonSystemItemDone primaryAction:[K(UIAction) actionWithHandler:^(UIAction *a) { [me dismissViewControllerAnimated:YES completion:nil]; }]];
}
static UINavigationController *sheet(Rows *rows) {
    UINavigationController *n = [MAKE(UINavigationController) initWithRootViewController:rows];
    n.view.tintColor = accent();
    rows.navigationItem.rightBarButtonItem = closer(rows);
    UISheetPresentationController *s = n.sheetPresentationController;
    s.detents = LIST([K(UISheetPresentationControllerDetent) mediumDetent], [K(UISheetPresentationControllerDetent) largeDetent]);
    s.prefersGrabberVisible = YES;
    return n;
}

static Row *pageRow(NSDictionary *d, NSString *picture, void (^open)(NSURL *), void (^deleted)(void)) {
    NSURL *u = [K(NSURL) URLWithString:d[@"url"]];
    NSString *q = searchWords(u);
    Row *r = row(q ? @"magnifyingglass" : picture, d[@"title"], q ? @"Search" : siteName(u), ^{ open(u); });
    if (!q) r.host = isoHost(u);
    r.deleted = deleted;
    return r;
}

// ---------------------------------------------------------------- bookmarks and history

@interface Book : NSObject
@end
@implementation Book {
@public
    UISegmentedControl *which;
    __weak Rows *rows;
}
- (void)turned { [rows refresh]; [rows.table setContentOffset:(CGPoint){ 0, -rows.table.adjustedContentInset.top } animated:NO]; }
@end

static NSString *dayName(double time) {
    NSDate *d = [K(NSDate) dateWithTimeIntervalSince1970:time];
    static NSDateFormatter *f;
    if (!f) {
        f = [MAKE(NSDateFormatter) init];
        f.dateStyle = NSDateFormatterFullStyle;
        f.timeStyle = NSDateFormatterNoStyle;
        f.doesRelativeDateFormatting = YES;
    }
    return [f stringFromDate:d];
}

UIViewController *bookSheet(id<SheetOwner> owner) {
    __weak id<SheetOwner> to = owner;
    Rows *rows = [[Rows alloc] init];
    __weak Rows *me = rows;
    static Book *book; // the choice stays until the app ends
    if (!book) {
        book = [[Book alloc] init];
        book->which = [MAKE(UISegmentedControl) initWithItems:LIST(@"Bookmarks", @"History")];
        book->which.selectedSegmentIndex = 0;
        [book->which addTarget:book action:@selector(turned) forControlEvents:UIControlEventValueChanged];
    }
    book->rows = rows;
    Book *b = book;
    rows.navigationItem.titleView = b->which;
    rows.nothing = @"Nothing here yet";
    void (^open)(NSURL *) = ^(NSURL *u) { [me dismissViewControllerAnimated:YES completion:nil]; [to sheetOpens:u]; };
    rows.make = ^NSArray *{
        bool history = b->which.selectedSegmentIndex == 1;
        me.navigationItem.leftBarButtonItem = history && visits().count ? [MAKE(UIBarButtonItem) initWithPrimaryAction:[K(UIAction) actionWithTitle:@"Clear" image:nil identifier:nil handler:^(UIAction *a) { forgetVisits(); [me refresh]; }]] : nil;
        if (!history) {
            NSMutableArray *a = [K(NSMutableArray) array];
            for (NSDictionary *d in bookmarks()) [a addObject:pageRow(d, @"bookmark", open, ^{ removeBookmark(d[@"url"]); })];
            return LIST(group(nil, a.count ? @"Swipe a bookmark to the left to delete it." : nil, a));
        }
        NSMutableArray *all = [K(NSMutableArray) array], *day = nil;
        NSString *last = nil;
        int left = 600;
        for (NSDictionary *d in visits()) {
            if (!left--) break;
            NSString *name = dayName([(NSNumber *)d[@"time"] doubleValue]);
            if (![name isEqualToString:last]) { day = [K(NSMutableArray) array]; [all addObject:group(name, nil, day)]; last = name; }
            [day addObject:pageRow(d, @"clock", open, ^{ removeVisit(d[@"url"]); })];
        }
        return all;
    };
    return sheet(rows);
}

// ---------------------------------------------------------------- settings

static Row *switchRow(NSString *picture, NSString *title, bool on, void (^turned)(bool)) {
    Row *r = row(picture, title, nil, nil);
    r.isSwitch = true;
    r.on = on;
    r.turned = turned;
    return r;
}

static Rows *allowedSites(id<SheetOwner> owner) {
    __weak id<SheetOwner> to = owner;
    Rows *rows = [[Rows alloc] init];
    rows.navigationItem.title = @"Sites with ads allowed";
    rows.nothing = @"Ads are blocked on every site. The page menu can allow them for one.";
    rows.make = ^NSArray *{
        NSMutableArray *a = [K(NSMutableArray) array];
        for (NSString *h in allowedHosts()) {
            Row *r = row(@"globe", h, nil, nil);
            r.deleted = ^{ setAllowed(h, false); [to adBlockerChanged]; };
            [a addObject:r];
        }
        return LIST(group(nil, a.count ? @"Swipe a site to the left to block its ads again." : nil, a));
    };
    return rows;
}

static UIViewController *licences(void) {
    UIViewController *c = [MAKE(UIViewController) init];
    UITextView *t = [MAKE(UITextView) initWithFrame:c.view.bounds];
    t.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    t.editable = NO;
    t.font = [K(UIFont) systemFontOfSize:13];
    t.textContainerInset = (UIEdgeInsets){ 16, 12, 16, 12 };
    t.text = [K(NSString) stringWithContentsOfURL:[[K(NSBundle) mainBundle] URLForResource:@"NOTICES" withExtension:@"txt"] encoding:NSUTF8StringEncoding error:0];
    [c.view addSubview:t];
    c.navigationItem.title = @"Licences";
    return c;
}

UIViewController *settingsSheet(id<SheetOwner> owner) {
    __weak id<SheetOwner> to = owner;
    Rows *rows = [[Rows alloc] init];
    __weak Rows *me = rows;
    rows.navigationItem.title = @"Settings";
    rows.make = ^NSArray *{
        Row *ads = switchRow(@"hand.raised|shield", @"Block ads", keepsAdsOut(), ^(bool on) { setKeepsAdsOut(on); [to adBlockerChanged]; });
        Row *trackers = switchRow(@"eye.slash", @"Block trackers", keepsTrackersOut(), ^(bool on) { setKeepsTrackersOut(on); [to adBlockerChanged]; });
        NSUInteger n = allowedHosts().count;
        Row *sites = row(@"checkmark.circle", @"Sites with ads allowed", nil, ^{ [me.navigationController pushViewController:allowedSites(to) animated:YES]; });
        sites.side = TEXT(@"%lu", n);
        sites.more = true;

        NSMutableArray *speeds = [K(NSMutableArray) array];
        for (int i = 0; i < SPEED_COUNT; i++) {
            double v = SPEEDS[i];
            UIAction *a = [K(UIAction) actionWithTitle:speedName(v) image:nil identifier:nil handler:^(UIAction *x) { setVideoSpeed(v); [to speedChanged]; [me refresh]; }];
            a.state = size_of(v - videoSpeed()) < 0.001 ? UIMenuElementStateOn : UIMenuElementStateOff;
            [speeds addObject:a];
        }
        Row *speed = row(@"gauge.with.dots.needle.67percent|speedometer", @"Default video speed", nil, nil);
        speed.side = speedName(videoSpeed());
        speed.menu = [K(UIMenu) menuWithTitle:@"" children:speeds];

        Row *web = row(@"magnifyingglass", @"Search and AI summary", @"Search engines, language, llama.cpp and Gemini", ^{
            [me dismissViewControllerAnimated:YES completion:nil];
            [to sheetOpens:[K(NSURL) URLWithString:HOME @"/settings"]];
        });
        web.more = true;

        Row *clear = row(@"trash", @"Clear history and website data", nil, ^{
            UIAlertController *a = [K(UIAlertController) alertControllerWithTitle:@"Clear history and website data?" message:@"This also logs you out of websites and resets the choices on the search settings page. Bookmarks and tabs stay." preferredStyle:UIAlertControllerStyleAlert];
            [a addAction:[K(UIAlertAction) actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
            [a addAction:[K(UIAlertAction) actionWithTitle:@"Clear" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) {
                forgetVisits();
                [[K(WKWebsiteDataStore) defaultDataStore] removeDataOfTypes:[K(WKWebsiteDataStore) allWebsiteDataTypes] modifiedSince:[K(NSDate) dateWithTimeIntervalSince1970:0] completionHandler:^{ [to dataCleared]; }];
            }]];
            [me presentViewController:a animated:YES completion:nil];
        });
        clear.strong = true;

        Row *about = row(@"doc.text", @"Licences", nil, ^{ [me.navigationController pushViewController:licences() animated:YES]; });
        about.more = true;
        NSString *version = [[K(NSBundle) mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
        NSString *busy = shieldState();
        return LIST(
            group(@"Ad blocker", busy ? busy : @"Uses AdGuard's filter lists. The page menu, to the left of the address, can switch it off for one site.", LIST(ads, trackers, sites)),
            group(@"Videos", @"Every video starts at this speed, on every site. The page menu can change it too.", LIST(speed)),
            group(@"Search", nil, LIST(web)),
            group(@"Privacy", nil, LIST(clear)),
            group(@"About", TEXT(@"Autopsy %@. The search server is written in Blood and runs on this phone.", version), LIST(about)));
    };
    return sheet(rows);
}

// ---------------------------------------------------------------- while an address is typed

static bool fits(NSString *text, NSArray *words) {
    NSString *low = text.lowercaseString;
    for (NSString *w in words) if (w.length && ![low containsString:w]) return false;
    return true;
}

NSArray *suggestions(NSString *typed, NSArray *found, NSArray *tabs, bool secret, void (^openURL)(NSURL *), void (^search)(NSString *), void (^showTab)(Tab *)) {
    NSString *s = trimmed(typed);
    NSMutableArray *all = [K(NSMutableArray) array];
    if (!s.length) {
        NSMutableArray *a = [K(NSMutableArray) array], *b = [K(NSMutableArray) array];
        for (NSDictionary *d in bookmarks()) if (a.count < 12) [a addObject:pageRow(d, @"bookmark", openURL, nil)];
        if (!secret) for (NSDictionary *d in visits()) if (b.count < 12) [b addObject:pageRow(d, @"clock", openURL, nil)];
        if (a.count) [all addObject:group(@"Bookmarks", nil, a)];
        if (b.count) [all addObject:group(@"Recently visited", nil, b)];
        return all;
    }
    NSArray *words = [s.lowercaseString componentsSeparatedByCharactersInSet:[K(NSCharacterSet) whitespaceAndNewlineCharacterSet]];
    NSMutableArray *first = [K(NSMutableArray) array], *open = [K(NSMutableArray) array], *known = [K(NSMutableArray) array];
    bool guessed;
    NSURL *direct = addressFor(s, &guessed);
    if (direct && !isOwn(direct)) [first addObject:row(@"globe", siteName(direct), direct.absoluteString, ^{ openURL(direct); })];
    [first addObject:row(@"magnifyingglass", s, nil, ^{ search(s); })];
    for (NSString *w in found) if (first.count < 7 && KIND(w, NSString) && ![w.lowercaseString isEqualToString:s.lowercaseString]) [first addObject:row(@"magnifyingglass", w, nil, ^{ search(w); })];
    for (Tab *t in tabs) if (open.count < 3 && !t.isHome && fits(TEXT(@"%@ %@", t.name, t.address.absoluteString), words)) {
        Row *r = row(@"square.on.square", t.name, @"Switch to tab", ^{ showTab(t); });
        [open addObject:r];
    }
    NSMutableSet *seen = [K(NSMutableSet) set];
    for (NSDictionary *d in bookmarks()) if (known.count < 4 && fits(TEXT(@"%@ %@", d[@"title"], d[@"url"]), words)) { [known addObject:pageRow(d, @"bookmark", openURL, nil)]; [seen addObject:d[@"url"]]; }
    for (NSDictionary *d in visits()) if (known.count < 8 && ![seen containsObject:d[@"url"]] && fits(TEXT(@"%@ %@", d[@"title"], d[@"url"]), words)) [known addObject:pageRow(d, @"clock", openURL, nil)];
    [all addObject:group(nil, nil, first)];
    if (open.count) [all addObject:group(@"Open tabs", nil, open)];
    if (known.count) [all addObject:group(@"Bookmarks and history", nil, known)];
    return all;
}
