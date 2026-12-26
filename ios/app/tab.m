// One tab: its web view, what it asks the person, and what is done to its pages.
#import "app.h"

// Without this, what is fixed to the bottom of a page would lie under the bar. WebKit has it since iOS 11.
@interface WKWebView (Covered)
- (void)_setObscuredInsetEdgesAffectedBySafeArea:(NSUInteger)edges;
@end

static WKWebsiteDataStore *secretStore; // cookies and caches of the private tabs, in memory only
void forgetSecretStore(void) { secretStore = nil; }

static NSArray *watched(void) {
    static NSArray *a;
    if (!a) a = LIST(@"title", @"URL", @"estimatedProgress", @"loading", @"canGoBack", @"canGoForward", @"themeColor", @"underPageBackgroundColor");
    return a;
}

// ---------------------------------------------------------------- files

// Saves what a page cannot show. The files are in the Files app, under "On My iPhone".
@interface Saver : NSObject <WKDownloadDelegate>
@property (nonatomic, weak) id<TabOwner> owner;
@end
@implementation Saver {
    NSMutableDictionary *running; // the file's name for each download
}
+ (Saver *)only {
    static Saver *s;
    if (!s) s = [[Saver alloc] init];
    return s;
}
- (void)take:(WKDownload *)d for:(id<TabOwner>)owner {
    if (!running) running = [K(NSMutableDictionary) dictionary];
    self.owner = owner;
    d.delegate = self;
    running[TEXT(@"%p", d)] = @"File";
}
- (void)download:(WKDownload *)d decideDestinationUsingResponse:(NSURLResponse *)r suggestedFilename:(NSString *)name completionHandler:(void (^)(NSURL *))go {
    NSFileManager *files = [K(NSFileManager) defaultManager];
    NSURL *home = [files URLForDirectory:NSDocumentDirectory inDomain:NSUserDomainMask appropriateForURL:nil create:YES error:0];
    name = [name stringByReplacingOccurrencesOfString:@"/" withString:@"-"];
    if (!name.length || [name hasPrefix:@"."]) name = [@"File" stringByAppendingString:name ? name : @""];
    NSString *end = name.pathExtension, *start = name.stringByDeletingPathExtension, *use = name;
    for (int i = 2; [files fileExistsAtPath:[home URLByAppendingPathComponent:use].path]; i++) use = end.length ? TEXT(@"%@ %d.%@", start, i, end) : TEXT(@"%@ %d", start, i);
    running[TEXT(@"%p", d)] = use;
    [self.owner say:TEXT(@"Downloading %@", use)];
    go([home URLByAppendingPathComponent:use]);
}
- (void)downloadDidFinish:(WKDownload *)d {
    NSString *id_ = TEXT(@"%p", d);
    [self.owner say:TEXT(@"%@ is in the Files app", running[id_])];
    [running removeObjectForKey:id_];
}
- (void)download:(WKDownload *)d didFailWithError:(NSError *)e resumeData:(NSData *)left {
    [self.owner say:TEXT(@"Not downloaded: %@", e.localizedDescription)];
    [running removeObjectForKey:TEXT(@"%p", d)];
}
@end

// ---------------------------------------------------------------- the tab

@implementation Tab {
    WKUserContentController *content;
    NSMutableSet *dressed;         // hosts whose scripts are in place
    NSMutableDictionary *frames;   // the frames of the page, for changing the speed of their videos
    NSString *mainHost;
    bool shielded, watching;
    double speed;
    id memory;                     // the tab's history while it sleeps
    NSURL *wanted;
    bool guessed;
    int tries;
}

- (instancetype)init {
    if ((self = [super init])) {
        self.key = [[K(NSUUID) UUID] UUIDString];
        self.seen = [[K(NSDate) date] timeIntervalSince1970];
        dressed = [K(NSMutableSet) set];
        frames = [K(NSMutableDictionary) dictionary];
    }
    return self;
}
+ (Tab *)tabSecret:(bool)secret {
    Tab *t = [[Tab alloc] init];
    t.secret = secret;
    return t;
}

// ---- saving and restoring

+ (Tab *)tabFromRecord:(NSDictionary *)r {
    if (!KIND(r, NSDictionary)) return nil;
    NSString *url = r[@"url"], *key = r[@"key"], *title = r[@"title"];
    Tab *t = [[Tab alloc] init];
    if (KIND(url, NSString)) t.address = [K(NSURL) URLWithString:url];
    if (!t.address) return nil;
    if (KIND(key, NSString) && key.length && ![key containsString:@"/"]) t.key = key;
    if (KIND(title, NSString)) t.title = title;
    if (KIND(r[@"history"], NSData)) t->memory = r[@"history"];
    if (KIND(r[@"seen"], NSNumber)) t.seen = [(NSNumber *)r[@"seen"] doubleValue];
    return t;
}
- (NSDictionary *)record {
    NSURL *u = self.address;
    if (self.secret || !u) return nil;
    NSMutableDictionary *d = [K(NSMutableDictionary) dictionary];
    d[@"url"] = u.absoluteString;
    d[@"key"] = self.key;
    if (self.title.length) d[@"title"] = self.title;
    d[@"seen"] = NUMBER(self.seen);
    id h = self.web && !_failed ? self.web.interactionState : memory;
    if (KIND(h, NSData)) d[@"history"] = h;
    return d;
}

// ---- the web view

- (WKWebViewConfiguration *)configuration {
    WKWebViewConfiguration *c = [MAKE(WKWebViewConfiguration) init];
    if (self.secret) {
        if (!secretStore) secretStore = [K(WKWebsiteDataStore) nonPersistentDataStore];
        c.websiteDataStore = secretStore;
    }
    c.allowsInlineMediaPlayback = YES;
    c.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeAudio;
    c.preferences.elementFullscreenEnabled = YES;
    // Sites look for these words before they send their full pages.
    UIDevice *phone = [K(UIDevice) currentDevice];
    bool pad = phone.userInterfaceIdiom == UIUserInterfaceIdiomPad;
    NSArray *v = [phone.systemVersion componentsSeparatedByString:@"."];
    c.applicationNameForUserAgent = TEXT(@"Version/%@.%@ %@Safari/604.1", v[0], v.count > 1 ? v[1] : @"0", pad ? @"" : @"Mobile/15E148 ");
    return c;
}

- (void)build:(WKWebViewConfiguration *)c {
    // A window that a page opens comes with the configuration of its opener, and must not share the scripts.
    content = [MAKE(WKUserContentController) init];
    c.userContentController = content;
    [dressed removeAllObjects];
    mainHost = nil;
    shielded = false;
    speed = 1;
    WKWebView *w = [MAKE(WKWebView) initWithFrame:box(0, 0, 390, 700) configuration:c];
    w.navigationDelegate = self;
    w.UIDelegate = self;
    w.allowsBackForwardNavigationGestures = YES;
    w.allowsLinkPreview = YES;
    w.findInteractionEnabled = YES;
    if ([w respondsToSelector:@selector(_setObscuredInsetEdgesAffectedBySafeArea:)]) [w _setObscuredInsetEdgesAffectedBySafeArea:UIRectEdgeAll];
    UIRefreshControl *pull = [MAKE(UIRefreshControl) init];
    [pull addTarget:self action:@selector(pulled:) forControlEvents:UIControlEventValueChanged];
    w.scrollView.refreshControl = pull;
    [w.scrollView.panGestureRecognizer addTarget:self action:@selector(dragged:)];
    w.scrollView.delegate = self;
    // Until the first page is there, the empty view must not shine white in the dark.
    w.opaque = NO;
    w.backgroundColor = [K(UIColor) systemBackgroundColor];
    for (NSString *k in watched()) [w addObserver:self forKeyPath:k options:0 context:0];
    watching = true;
    self.web = w;
}

- (void)wake {
    if (self.web) return;
    [self build:self.configuration];
    id old = memory;
    memory = nil;
    if (old) {
        // iOS throws when the bytes are not its own, for example after a restore from another phone.
        @try { self.web.interactionState = old; } @catch (id e) { old = nil; }
    }
    if (!old || !self.web.URL) { if (self.address) [self open:self.address guessed:false]; }
}

- (void)letGo {
    if (!self.web) return;
    if (watching) for (NSString *k in watched()) [self.web removeObserver:self forKeyPath:k];
    watching = false;
    self.web.navigationDelegate = nil;
    self.web.UIDelegate = nil;
    [self.web.scrollView.panGestureRecognizer removeTarget:self action:@selector(dragged:)];
    [self.web removeFromSuperview];
    self.web = nil;
    content = nil;
    [frames removeAllObjects];
}
- (void)sleep {
    if (!self.web) return;
    if (!_failed) memory = self.web.interactionState;
    [self letGo];
}
- (void)end {
    [self.web stopLoading];
    [self letGo];
    memory = nil;
    dropPicture(self.key);
}
- (void)dealloc { [self letGo]; }

- (void)observeValueForKeyPath:(NSString *)key ofObject:(id)o change:(NSDictionary *)c context:(void *)x {
    if (o != self.web) return;
    if ([key isEqualToString:@"URL"] && isWeb(self.web.URL)) self.address = self.web.URL;
    if ([key isEqualToString:@"title"] && self.web.title.length && !_failed) {
        self.title = self.web.title;
        // The title often comes after the page.
        if (!self.secret && !self.isHome && !self.web.isLoading) addVisit(self.address, self.name);
    }
    if ([key isEqualToString:@"loading"] && !self.web.isLoading) [self.web.scrollView.refreshControl endRefreshing];
    [self.owner tabChanged:self];
}

- (void)pulled:(UIRefreshControl *)r { [self reload]; }
- (void)scrollViewDidScrollToTop:(UIScrollView *)s { [self.owner tabIsAtTop:self]; }
- (void)dragged:(UIPanGestureRecognizer *)g { [self.owner tab:self drags:g]; }

// ---- where it is

- (void)open:(NSURL *)u guessed:(bool)g {
    if (!u) return;
    if (!self.web) {
        self.address = u;
        memory = nil;
        [self build:self.configuration];
    }
    wanted = u;
    guessed = g;
    tries = 0;
    self.address = u;
    if (!isOwn(u)) self.title = nil;
    [self.web loadRequest:[K(NSURLRequest) requestWithURL:u]];
    [self.owner tabChanged:self];
}
- (void)reload {
    self.stale = false;
    if (_failed && wanted) [self open:wanted guessed:guessed];
    else if (isWeb(self.web.URL)) [self.web reload];
    else if (self.address) [self open:self.address guessed:false];
}
- (bool)isHome {
    NSURL *u = self.address;
    return !u || (isOwn(u) && u.path.length <= 1);
}
- (NSString *)host { return isOwn(self.address) ? @"" : isoHost(self.address); }
- (NSString *)name {
    NSURL *u = self.address;
    if (self.isHome) return self.secret ? @"Private Tab" : @"New Tab";
    NSString *q = searchWords(u);
    if (q) return q;
    return self.title.length ? self.title : siteName(u);
}

- (void)setDesktopSite:(bool)on {
    self.desktop = on;
    [self reload];
}

- (void)takePicture:(void (^)(UIImage *))then {
    WKWebView *w = self.web;
    if (!w || w.bounds.size.width < 50 || !w.window) { if (then) then(nil); return; }
    WKSnapshotConfiguration *c = [MAKE(WKSnapshotConfiguration) init];
    c.afterScreenUpdates = NO;
    c.snapshotWidth = NUMBER(least(w.bounds.size.width, 460) * 0.7);
    NSString *key = self.key;
    bool toDisk = !self.secret;
    [w takeSnapshotWithConfiguration:c completionHandler:^(UIImage *i, NSError *e) {
        savePicture(key, i, toDisk);
        if (then) then(i);
    }];
}

// ---------------------------------------------------------------- what is done to pages

- (void)addScript:(NSString *)s at:(WKUserScriptInjectionTime)when {
    if (s.length) [content addUserScript:[MAKE(WKUserScript) initWithSource:s injectionTime:when forMainFrameOnly:NO]];
}
- (void)addSpeed {
    speed = videoSpeed();
    if (speed != 1) [self addScript:speedScript() at:WKUserScriptInjectionTimeAtDocumentEnd];
}

// Puts the filters and scripts in place before the page of `host` is fetched.
- (void)dressFor:(NSString *)host whole:(bool)whole {
    if (whole) {
        bool guard_ = (keepsAdsOut() || keepsTrackersOut()) && host.length && !isAllowed(host);
        if ([host isEqualToString:mainHost] && guard_ == shielded && speed == videoSpeed()) return;
        mainHost = host;
        shielded = guard_;
        [dressed removeAllObjects];
        [content removeAllUserScripts];
        [content removeAllContentRuleLists];
        if (guard_) for (WKContentRuleList *l in shieldLists()) [content addContentRuleList:l];
        [self addSpeed];
    }
    if (!shielded || !keepsAdsOut() || !host.length || [dressed containsObject:host]) return;
    [dressed addObject:host];
    [self addScript:siteScript(host) at:WKUserScriptInjectionTimeAtDocumentStart];
}

- (void)relist {
    mainHost = nil;
    if (!content) return;
    [self dressFor:self.host whole:true];
}

- (void)applySpeed {
    if (!self.web) return;
    [self relist];
    NSString *s = [speedScript() stringByAppendingString:@"\n0"];
    [self.web evaluateJavaScript:s completionHandler:^(id r, NSError *e) {}];
    for (NSString *k in frames.allKeys) [self.web evaluateJavaScript:s inFrame:frames[k] inContentWorld:[K(WKContentWorld) pageWorld] completionHandler:^(id r, NSError *e) {}];
}

// ---------------------------------------------------------------- going somewhere

- (void)ask:(NSString *)title about:(NSString *)words yes:(NSString *)yes then:(void (^)(bool))then {
    UIAlertController *a = [K(UIAlertController) alertControllerWithTitle:title message:words preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[K(UIAlertAction) actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *x) { then(false); }]];
    [a addAction:[K(UIAlertAction) actionWithTitle:yes style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { then(true); }]];
    if (![self.owner isShowing:self] || ![self.owner present:a from:nil]) then(false);
}

- (void)openElsewhere:(NSURL *)u {
    [[K(UIApplication) sharedApplication] openURL:u options:[K(NSDictionary) dictionary] completionHandler:^(BOOL good) {
        if (!good) [self.owner say:@"No app opens this link"];
    }];
}

- (void)webView:(WKWebView *)v decidePolicyForNavigationAction:(WKNavigationAction *)a preferences:(WKWebpagePreferences *)p decisionHandler:(void (^)(WKNavigationActionPolicy, WKWebpagePreferences *))decide {
    NSURL *u = a.request.URL;
    NSString *s = u.scheme.lowercaseString;
    bool whole = a.targetFrame && a.targetFrame.isMainFrame, fresh = !a.targetFrame;
    if (isWeb(u)) {
        if (a.shouldPerformDownload) { decide(WKNavigationActionPolicyDownload, p); return; }
        if (whole) {
            if (![u.absoluteString isEqualToString:wanted.absoluteString]) { tries = 0; if (!guessed || ![isoHost(u) isEqualToString:isoHost(wanted)]) guessed = false; }
            wanted = u;
            _failed = false;
            [self dressFor:isOwn(u) ? @"" : isoHost(u) whole:true];
        } else if (!fresh) {
            [self dressFor:isoHost(u) whole:false];
            if (a.targetFrame && frames.count < 60) frames[u.absoluteString] = a.targetFrame;
        }
        if (self.desktop) p.preferredContentMode = WKContentModeDesktop;
        decide(WKNavigationActionPolicyAllow, p);
        return;
    }
    if (!s || [s isEqualToString:@"about"] || [s isEqualToString:@"data"] || [s isEqualToString:@"blob"]) {
        decide(WKNavigationActionPolicyAllow, p);
        return;
    }
    decide(WKNavigationActionPolicyCancel, p);
    if ([s isEqualToString:@"file"] || [s isEqualToString:@"javascript"] || (!whole && !fresh)) return;
    // A link that was touched is the person's wish. Pages that send people to other apps by themselves have to ask.
    if (a.navigationType == WKNavigationTypeLinkActivated) [self openElsewhere:u];
    else [self ask:@"Open another app?" about:TEXT(@"%@ wants to open a “%@” link.", siteName(v.URL ? v.URL : u), s) yes:@"Open" then:^(bool yes) { if (yes) [self openElsewhere:u]; }];
}

- (void)webView:(WKWebView *)v decidePolicyForNavigationResponse:(WKNavigationResponse *)r decisionHandler:(void (^)(WKNavigationResponsePolicy))decide {
    NSURLResponse *answer = r.response;
    NSString *way = KIND(answer, NSHTTPURLResponse) ? [(NSHTTPURLResponse *)answer valueForHTTPHeaderField:@"Content-Disposition"] : nil;
    bool save = !r.canShowMIMEType || [way.lowercaseString hasPrefix:@"attachment"];
    decide(save ? WKNavigationResponsePolicyDownload : WKNavigationResponsePolicyAllow);
}
- (void)webView:(WKWebView *)v navigationAction:(WKNavigationAction *)a didBecomeDownload:(WKDownload *)d { [[Saver only] take:d for:self.owner]; }
- (void)webView:(WKWebView *)v navigationResponse:(WKNavigationResponse *)r didBecomeDownload:(WKDownload *)d { [[Saver only] take:d for:self.owner]; }

- (void)webView:(WKWebView *)v didStartProvisionalNavigation:(WKNavigation *)n {
    [self.owner tabStarts:self];
}
- (void)webView:(WKWebView *)v didCommitNavigation:(WKNavigation *)n {
    if (isWeb(v.URL)) { self.address = v.URL; _failed = false; }
    [frames removeAllObjects];
    v.opaque = YES;
    if (!_failed) self.title = v.title;
    [self.owner tabChanged:self];
}
- (void)webView:(WKWebView *)v didFinishNavigation:(WKNavigation *)n {
    [v.scrollView.refreshControl endRefreshing];
    guessed = false;
    if (_failed || !isWeb(v.URL)) { [self.owner tabChanged:self]; return; }
    if (v.title.length) self.title = v.title;
    if (!self.secret && !self.isHome) addVisit(self.address, self.name);
    [self.owner tabChanged:self];
    if (isOwn(v.URL)) return;
    NSString *host = isoHost(v.URL);
    if (siteIcon(host)) return;
    [v evaluateJavaScript:@"(()=>{const l=[...document.querySelectorAll('link[rel~=\"icon\"],link[rel=\"apple-touch-icon\"]')].filter(x=>!/svg/.test(x.type+x.href));const p=l.find(x=>x.rel=='apple-touch-icon')||l[l.length-1];return p?p.href:''})()"
        completionHandler:^(id found, NSError *e) {
        loadSiteIcon(host, KIND(found, NSString) && [(NSString *)found length] ? found : nil, !self.secret, ^(UIImage *i) { [self.owner tabChanged:self]; });
    }];
}
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)v {
    // iOS ends pages when memory is short. One that nobody looks at waits until it is needed again.
    if ([self.owner isShowing:self]) [self reload]; else [self sleep];
}

static NSString *safe(NSString *s) {
    return [[s stringByReplacingOccurrencesOfString:@"&" withString:@"&amp;"] stringByReplacingOccurrencesOfString:@"<" withString:@"&lt;"];
}
- (void)webView:(WKWebView *)v didFailProvisionalNavigation:(WKNavigation *)n withError:(NSError *)e {
    [v.scrollView.refreshControl endRefreshing];
    // 102: the page turned out to be a download or a link to another app. 204: a video that plays by itself.
    if (e.code == NSURLErrorCancelled || e.code == 102 || e.code == 204) {
        if (isWeb(v.URL)) self.address = v.URL;
        [self.owner tabChanged:self];
        return;
    }
    NSURL *u = wanted;
    // The server needs a moment after the app starts or comes back.
    if (isOwn(u) && tries++ < 14) {
        later(0.3, ^{ if (u == self->wanted) [self.web loadRequest:[K(NSURLRequest) requestWithURL:u]]; });
        return;
    }
    // Typed without https://, and the site has no such thing.
    if (guessed && [u.scheme isEqualToString:@"https"]) {
        guessed = false;
        if (e.code == NSURLErrorCannotConnectToHost || e.code == NSURLErrorSecureConnectionFailed || e.code == NSURLErrorNetworkConnectionLost || e.code == NSURLErrorServerCertificateHasUnknownRoot || e.code == NSURLErrorServerCertificateUntrusted) {
            [self open:[K(NSURL) URLWithString:[@"http" stringByAppendingString:[u.absoluteString substringFromIndex:5]]] guessed:false];
            return;
        }
    }
    _failed = true;
    self.address = u;
    self.title = nil;
    NSString *why = safe(e.localizedDescription);
    if (isOwn(u)) why = [@"The Autopsy server inside this app does not answer. " stringByAppendingString:why];
    [v loadHTMLString:TEXT(@"<!doctype html><meta name=viewport content='width=device-width,initial-scale=1'><style>:root{color-scheme:light dark}body{font:17px/1.45 -apple-system;margin:28vh 28px 0;text-align:center}h1{font-size:22px;margin:0 0 10px}p{margin:0 0 6px;opacity:.75;overflow-wrap:anywhere}</style><h1>This page did not open</h1><p dir=auto>%@</p><p>%@</p>", why, isOwn(u) ? @"" : safe(u.host)) baseURL:nil];
    [self.owner tabChanged:self];
}
- (void)webView:(WKWebView *)v didFailNavigation:(WKNavigation *)n withError:(NSError *)e {
    [v.scrollView.refreshControl endRefreshing];
    [self.owner tabChanged:self];
}

// ---------------------------------------------------------------- questions of a page

- (NSString *)asker:(WKFrameInfo *)f { return TEXT(@"%@ says", f.securityOrigin.host.length ? f.securityOrigin.host : @"This page"); }

- (void)webView:(WKWebView *)v runJavaScriptAlertPanelWithMessage:(NSString *)m initiatedByFrame:(WKFrameInfo *)f completionHandler:(void (^)(void))done {
    UIAlertController *a = [K(UIAlertController) alertControllerWithTitle:[self asker:f] message:m preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[K(UIAlertAction) actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { done(); }]];
    if (![self.owner isShowing:self] || ![self.owner present:a from:nil]) done();
}
- (void)webView:(WKWebView *)v runJavaScriptConfirmPanelWithMessage:(NSString *)m initiatedByFrame:(WKFrameInfo *)f completionHandler:(void (^)(BOOL))done {
    [self ask:[self asker:f] about:m yes:@"OK" then:^(bool yes) { done(yes); }];
}
- (void)webView:(WKWebView *)v runJavaScriptTextInputPanelWithPrompt:(NSString *)m defaultText:(NSString *)old initiatedByFrame:(WKFrameInfo *)f completionHandler:(void (^)(NSString *))done {
    UIAlertController *a = [K(UIAlertController) alertControllerWithTitle:[self asker:f] message:m preferredStyle:UIAlertControllerStyleAlert];
    [a addTextFieldWithConfigurationHandler:^(UITextField *t) { t.text = old; }];
    __weak UIAlertController *me = a;
    [a addAction:[K(UIAlertAction) actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *x) { done(nil); }]];
    [a addAction:[K(UIAlertAction) actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { UITextField *t = me.textFields[0]; done(t.text ? t.text : @""); }]];
    if (![self.owner isShowing:self] || ![self.owner present:a from:nil]) done(nil);
}

- (void)webView:(WKWebView *)v didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)c completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))done {
    NSURLProtectionSpace *p = c.protectionSpace;
    NSString *way = p.authenticationMethod;
    bool password = [way hasSuffix:@"HTTPBasic"] || [way hasSuffix:@"HTTPDigest"] || [way hasSuffix:@"NTLM"];
    if (!password || c.previousFailureCount > 3) { done(NSURLSessionAuthChallengePerformDefaultHandling, nil); return; }
    UIAlertController *a = [K(UIAlertController) alertControllerWithTitle:TEXT(@"Log in to %@", p.host) message:p.receivesCredentialSecurely ? p.realm : @"Your password will be sent without encryption." preferredStyle:UIAlertControllerStyleAlert];
    [a addTextFieldWithConfigurationHandler:^(UITextField *t) {
        t.placeholder = @"User name";
        t.autocapitalizationType = UITextAutocapitalizationTypeNone;
        t.autocorrectionType = UITextAutocorrectionTypeNo;
    }];
    [a addTextFieldWithConfigurationHandler:^(UITextField *t) { t.placeholder = @"Password"; t.secureTextEntry = YES; }];
    __weak UIAlertController *me = a;
    [a addAction:[K(UIAlertAction) actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *x) { done(NSURLSessionAuthChallengeCancelAuthenticationChallenge, nil); }]];
    [a addAction:[K(UIAlertAction) actionWithTitle:@"Log In" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
        UITextField *n = me.textFields[0], *w = me.textFields[1];
        done(NSURLSessionAuthChallengeUseCredential, [K(NSURLCredential) credentialWithUser:n.text ? n.text : @"" password:w.text ? w.text : @"" persistence:NSURLCredentialPersistenceForSession]);
    }]];
    if (![self.owner isShowing:self] || ![self.owner present:a from:nil]) done(NSURLSessionAuthChallengeCancelAuthenticationChallenge, nil);
}

// ---------------------------------------------------------------- new windows

- (WKWebView *)webView:(WKWebView *)v createWebViewWithConfiguration:(WKWebViewConfiguration *)c forNavigationAction:(WKNavigationAction *)a windowFeatures:(WKWindowFeatures *)f {
    if (a.targetFrame) return nil;
    NSURL *u = a.request.URL;
    if (u && !isWeb(u) && ![u.scheme isEqualToString:@"about"] && ![u.scheme isEqualToString:@"blob"]) return nil;
    Tab *t = [Tab tabSecret:self.secret];
    t.address = u;
    t.owner = self.owner;
    [t build:c];
    if (isWeb(u)) [t dressFor:isOwn(u) ? @"" : isoHost(u) whole:true];
    t->wanted = u;
    [self.owner tab:self opens:t behind:NO];
    return t.web;
}
- (void)webViewDidClose:(WKWebView *)v { [self.owner tabCloses:self]; }

- (void)open:(NSURL *)u secret:(bool)secret behind:(BOOL)behind {
    Tab *t = [Tab tabSecret:secret];
    t.owner = self.owner;
    [t open:u guessed:false];
    [self.owner tab:self opens:t behind:behind];
}

// A long touch on a link: what WebKit offers, and the new tabs above it.
- (void)webView:(WKWebView *)v contextMenuConfigurationForElement:(WKContextMenuElementInfo *)e completionHandler:(void (^)(UIContextMenuConfiguration *))show {
    NSURL *u = e.linkURL;
    __weak Tab *me = self;
    show([K(UIContextMenuConfiguration) configurationWithIdentifier:nil previewProvider:nil actionProvider:^UIMenu *(NSArray *usual) {
        NSMutableArray *all = [K(NSMutableArray) array];
        if (isWeb(u)) {
            if (!me.secret) [all addObject:[K(UIAction) actionWithTitle:@"Open in New Tab" image:symbol(@"plus.square.on.square", 17) identifier:nil handler:^(UIAction *x) { [me open:u secret:false behind:YES]; }]];
            [all addObject:[K(UIAction) actionWithTitle:@"Open in Private Tab" image:symbol(@"hand.raised", 17) identifier:nil handler:^(UIAction *x) { [me open:u secret:true behind:me.secret]; }]];
        }
        [all addObjectsFromArray:usual];
        return all.count ? [K(UIMenu) menuWithTitle:@"" children:all] : nil;
    }]);
}
@end
