// The window: which tab is shown, how the bar, the tabs and the lists move, and what the buttons do.
#import "app.h"

#define AWAKE 10               // so many tabs keep their page in memory
#define GAP 14.0               // between two pages while they are pulled sideways

// Holds the page. Its safe area ends where the bar begins, which tells WebKit what the bar covers.
@interface Stage : UIViewController
@end
@implementation Stage
@end

// A picture of a page that flies between its card and its place.
@interface Flyer : UIView
@end
@implementation Flyer {
@public
    UIView *inside;
}
+ (Flyer *)with:(UIView *)v from:(CGRect)r {
    Flyer *f = [[Flyer alloc] initWithFrame:r];
    f.clipsToBounds = YES;
    f.backgroundColor = [K(UIColor) systemBackgroundColor];
    f.layer.cornerCurve = SMOOTH;
    f->inside = v;
    if (v) {
        v.layer.anchorPoint = (CGPoint){ 0, 0 };
        v.center = (CGPoint){ 0, 0 };
        [f addSubview:v];
    }
    return f;
}
- (void)fit:(CGRect)r corner:(CGFloat)c {
    self.frame = r;
    self.layer.cornerRadius = c;
    if (inside && inside.bounds.size.width > 0) inside.transform = scaled(r.size.width / inside.bounds.size.width, 0, 0);
}
@end

@implementation Browser {
    NSMutableArray *lists[2];  // the tabs: normal, private
    Tab *current[2];
    int kind;                  // which of the two is shown
    Tab *shown;
    Stage *stage;
    UIView *roof;              // behind the clock
    Bar *bar;
    Overview *overview;
    Rows *finder;
    UIView *deck, *ghost;
    UIView *pages[3];
    void (^ending)(void);      // finishes a movement that is still running
    int sliding;               // 1: sideways, 2: up
    bool typing, open, covers;
    CGFloat keyboard, lastDrag;
    NSArray *found;
    int question;
    bool writing;
    UILabel *note;
    bool darkClock;
}

- (Tab *)now { return current[kind]; }
- (NSMutableArray *)list { return lists[kind]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    UIView *v = self.view;
    v.backgroundColor = [K(UIColor) systemBackgroundColor];
    v.tintColor = accent();
    covers = [K(WKWebView) instancesRespondToSelector:sel_registerName("_setObscuredInsetEdgesAffectedBySafeArea:")];
    stage = [[Stage alloc] init];
    [self addChildViewController:stage];
    [v addSubview:stage.view];
    [stage didMoveToParentViewController:self];
    stage.view.clipsToBounds = YES;
    roof = [MAKE(UIView) initWithFrame:box(0, 0, 10, 10)];
    [v addSubview:roof];
    bar = [[Bar alloc] initWithFrame:box(0, 0, 390, 200)];
    bar.owner = self;
    [v addSubview:bar];
    [[K(NSNotificationCenter) defaultCenter] addObserver:self selector:@selector(keyboardMoves:) name:constant("UIKeyboardWillChangeFrameNotification", @"UIKeyboardWillChangeFrameNotification") object:nil];
    [self restore];
    shieldStart(self);
    [self select:self.now];
}

// ---------------------------------------------------------------- the tabs

- (void)restore {
    lists[0] = [K(NSMutableArray) array];
    lists[1] = [K(NSMutableArray) array];
    NSDictionary *d = savedTabs();
    NSMutableSet *keys = [K(NSMutableSet) set];
    if (KIND(d[@"tabs"], NSArray)) for (NSDictionary *r in d[@"tabs"]) {
        Tab *t = [Tab tabFromRecord:r];
        if (!t || [keys containsObject:t.key]) continue;
        t.owner = self;
        [keys addObject:t.key];
        [lists[0] addObject:t];
    }
    dropPicturesExcept(keys);
    if (!lists[0].count) [lists[0] addObject:[self freshTab:false]];
    NSInteger i = KIND(d[@"current"], NSNumber) ? [(NSNumber *)d[@"current"] integerValue] : 0;
    current[0] = lists[0][i >= 0 && i < (NSInteger)lists[0].count ? i : 0];
}

- (Tab *)freshTab:(bool)secret {
    Tab *t = [Tab tabSecret:secret];
    t.owner = self;
    t.address = [K(NSURL) URLWithString:HOME @"/"];
    return t;
}

- (void)writeTabs {
    NSMutableArray *a = [K(NSMutableArray) array];
    NSInteger i = 0;
    for (Tab *t in lists[0]) {
        NSDictionary *r = t.record;
        if (t == current[0]) i = a.count;
        if (r) [a addObject:r];
    }
    saveTabs(a, i);
}
- (void)remember {
    if (writing) return;
    writing = true;
    later(2, ^{ self->writing = false; [self writeTabs]; });
}
- (void)leaving {
    [shown takePicture:nil];
    [self writeTabs];
}

- (Tab *)neighbour:(int)way {
    NSUInteger i = self.now ? [self.list indexOfObjectIdenticalTo:self.now] : NSNotFound;
    if (i == NSNotFound || (way < 0 && i == 0) || (way > 0 && i + 1 >= self.list.count)) return nil;
    return self.list[i + way];
}

// Puts a tab's page into the window.
- (void)select:(Tab *)t {
    if (!t) return;
    kind = t.secret ? 1 : 0;
    current[kind] = t;
    Tab *old = shown;
    shown = t;
    t.seen = [[K(NSDate) date] timeIntervalSince1970];
    if (old != t) [self dropGhost:ghost];
    if (!t.web) [self showGhost:t];
    [t wake];
    if (old != t || t.web.superview != stage.view) {
        [stage.view addSubview:t.web];
        t.web.frame = stage.view.bounds;
        UIView *before = old.web;
        if (old && before != t.web) [old takePicture:^(UIImage *i) { if (before != self->shown.web) [before removeFromSuperview]; }];
    }
    if (t.stale) [t reload];
    bar.overrideUserInterfaceStyle = t.secret ? UIUserInterfaceStyleDark : UIUserInterfaceStyleUnspecified;
    bar.shrink = 0;
    [self place];
    [self refresh];
    [self trim:AWAKE];
    [self remember];
}

// A tab that slept has to load its page again. Until it is there, its last picture is shown.
- (void)showGhost:(Tab *)t {
    if (t.isHome || !picture(t.key)) return;
    UIView *g = ghost = [self stillOf:t];
    g.frame = self.stageFrame;
    g.userInteractionEnabled = NO;
    [self.view insertSubview:g aboveSubview:stage.view];
    later(4, ^{ [self dropGhost:g]; });
}
- (void)dropGhost:(UIView *)g {
    if (!g || g != ghost) return;
    ghost = nil;
    fade(0.25, ^{ g.alpha = 0; }, ^{ [g removeFromSuperview]; });
}

- (void)trim:(NSUInteger)most_ {
    NSMutableArray *awake = [K(NSMutableArray) array];
    for (int k = 0; k < 2; k++) for (Tab *t in lists[k]) if (t.web && t != shown) [awake addObject:t];
    while (awake.count + 1 > most_ && awake.count) {
        Tab *oldest = nil;
        for (Tab *t in awake) if (!oldest || t.seen < oldest.seen) oldest = t;
        [oldest sleep];
        [awake removeObjectIdenticalTo:oldest];
    }
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    [self trim:1];
}

- (void)insert:(Tab *)t after:(Tab *)other {
    NSMutableArray *a = lists[t.secret ? 1 : 0];
    NSUInteger i = other ? [a indexOfObjectIdenticalTo:other] : NSNotFound;
    if (i == NSNotFound) [a addObject:t]; else [a insertObject:t atIndex:i + 1];
}

// Takes a tab out of its list. The one beside it becomes the current one.
- (void)remove:(Tab *)t {
    int k = t.secret ? 1 : 0;
    NSUInteger i = [lists[k] indexOfObjectIdenticalTo:t];
    if (i == NSNotFound) return;
    [lists[k] removeObjectAtIndex:i];
    if (current[k] == t) current[k] = lists[k].count ? lists[k][i < lists[k].count ? i : i - 1] : nil;
    if (shown == t) shown = nil;
    [t end];
    if (k == 1 && !lists[1].count) forgetSecretStore();
    [self remember];
}

- (void)newTab:(bool)secret {
    Tab *t = [self freshTab:secret];
    [self insert:t after:nil];
    [self slideIn:t];
}
- (void)close:(Tab *)t {
    bool mine = t == shown;
    if (mine) [self coverWith:nil];
    [self remove:t];
    if (!mine) { [self refresh]; return; }
    if (!self.now) [self insertHome];
    [self select:self.now];
    [self uncover];
}
- (void)insertHome {
    if (kind == 1 && lists[0].count) kind = 0;
    if (!self.list.count) [self.list addObject:[self freshTab:kind == 1]];
    if (!self.now) current[kind] = self.list[self.list.count - 1];
}

// ---------------------------------------------------------------- where things are

- (CGFloat)barTop {
    CGFloat h = self.view.bounds.size.height, below = self.view.safeAreaInsets.bottom, full = bar.fullHeight + below;
    if (typing) return h - most(keyboard, below) - BAR_TYPING;
    return h - full + (full - bar.smallHeight) * bar.shrink;
}
- (void)placeBar {
    CGFloat w = self.view.bounds.size.width, h = bar.fullHeight + self.view.safeAreaInsets.bottom + 340;
    bar.bounds = box(0, 0, w, h);
    bar.center = (CGPoint){ w / 2, self.barTop + h / 2 };
    [bar layoutParts];
}
- (CGRect)stageFrame {
    CGFloat w = self.view.bounds.size.width, h = self.view.bounds.size.height, top = self.view.safeAreaInsets.top;
    return box(0, top, w, h - top - (covers ? 0 : bar.fullHeight + self.view.safeAreaInsets.bottom));
}
- (void)place {
    CGRect all = self.view.bounds;
    UIEdgeInsets safe = self.view.safeAreaInsets;
    if (all.size.width < 10) return;
    bar.below = safe.bottom;
    bar.sides = most(safe.left, safe.right);
    roof.frame = box(0, 0, all.size.width, safe.top);
    stage.view.frame = self.stageFrame;
    shown.web.frame = stage.view.bounds;
    overview.frame = all;
    [self placeBar];
    [self insets];
    if (finder) finder.view.frame = box(0, safe.top, all.size.width, most(100, self.barTop - safe.top));
}
// Tells the page how much of it the bar covers.
- (void)insets {
    if (!covers) return;
    CGFloat below = self.view.safeAreaInsets.bottom, small = bar.smallHeight, full = bar.fullHeight + below;
    CGFloat part = (bar.shrink > 0.5 ? small : full) - below;
    if (stage.additionalSafeAreaInsets.bottom != part) stage.additionalSafeAreaInsets = (UIEdgeInsets){ 0, 0, part, 0 };
    WKWebView *w = shown.web;
    // The sizes behind "100svh" and "100lvh". WebKit throws when they don't fit.
    if (w && w.bounds.size.height > full + 60 && w.maximumViewportInset.bottom != full)
        [w setMinimumViewportInset:(UIEdgeInsets){ 0, 0, small, 0 } maximumViewportInset:(UIEdgeInsets){ 0, 0, full, 0 }];
}
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self place];
}
- (void)viewSafeAreaInsetsDidChange {
    [super viewSafeAreaInsetsDidChange];
    [self place];
}
- (void)viewWillTransitionToSize:(CGSize)s withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)c {
    [super viewWillTransitionToSize:s withTransitionCoordinator:c];
    [self finishMovement];
    [self uncover];
}
- (UIStatusBarStyle)preferredStatusBarStyle {
    if (open) return UIStatusBarStyleDefault;
    return darkClock ? UIStatusBarStyleDarkContent : UIStatusBarStyleLightContent;
}

// ---------------------------------------------------------------- what they show

- (void)refresh {
    Tab *t = self.now;
    if (!t) return;
    [bar showTab:t before:[self neighbour:-1] after:[self neighbour:1] count:self.list.count];
    UIColor *c = typing ? nil : t.web.themeColor;
    if (!c && !typing) c = t.web.underPageBackgroundColor;
    if (!c) c = [K(UIColor) systemBackgroundColor];
    roof.backgroundColor = c;
    CGFloat r = 1, g = 1, b = 1, a = 1;
    [[c resolvedColorWithTraitCollection:self.traitCollection] getRed:&r green:&g blue:&b alpha:&a];
    bool dark = 0.299 * r + 0.587 * g + 0.114 * b > 0.55;
    if (dark != darkClock) {
        darkClock = dark;
        [self setNeedsStatusBarAppearanceUpdate];
    }
}
- (void)traitCollectionDidChange:(UITraitCollection *)old {
    [super traitCollectionDidChange:old];
    [self refresh];
}

- (void)tabChanged:(Tab *)t {
    if (ghost && t == shown && !t.web.isLoading && t.web.estimatedProgress > 0.9) [self dropGhost:ghost];
    if (t == self.now || t == [self neighbour:-1] || t == [self neighbour:1]) [self refresh];
    if (open) [overview pictureArrived:t];
    if (!t.secret) [self remember];
}
- (BOOL)isShowing:(Tab *)t { return t == shown && !open; }
- (void)tabStarts:(Tab *)t { if (t == shown) [self shrink:0]; }
- (void)tabIsAtTop:(Tab *)t { if (t == shown) [self shrink:0]; }
- (void)tabCloses:(Tab *)t {
    if (!open || t != shown) { [self close:t]; if (open) [self showCards]; return; }
    [self overviewCloses:t];
}
- (void)tab:(Tab *)t opens:(Tab *)fresh behind:(BOOL)behind {
    [self insert:fresh after:t.secret == fresh.secret ? t : nil];
    if (!behind) { [self slideIn:fresh]; return; }
    [self refresh];
    [self remember];
    tick();
    UIView *b = bar.tabsButton;
    spring(0.18, 0, ^{ b.transform = scaled(1.3, 0, 0); }, ^{ spring(0.4, 0, ^{ b.transform = scaled(1, 0, 0); }, nil); });
    [self say:@"Opened in a new tab"];
}

- (BOOL)present:(UIViewController *)c from:(UIView *)view {
    if (self.presentedViewController) return NO;
    UIPopoverPresentationController *p = c.popoverPresentationController;
    p.sourceView = view ? view : self.view;
    p.sourceRect = view ? view.bounds : box(self.view.bounds.size.width / 2, self.view.bounds.size.height / 2, 1, 1);
    [self presentViewController:c animated:YES completion:nil];
    return YES;
}

// For what the person asked for. The menu it was chosen from may still be closing.
- (void)show:(UIViewController *)c from:(UIView *)view { [self show:c from:view tries:6]; }
- (void)show:(UIViewController *)c from:(UIView *)view tries:(int)n {
    if (![self present:c from:view] && n) later(0.15, ^{ [self show:c from:view tries:n - 1]; });
}

- (void)say:(NSString *)words {
    [note removeFromSuperview];
    UILabel *l = [MAKE(UILabel) initWithFrame:box(0, 0, 10, 10)];
    l.text = words;
    l.font = [K(UIFont) systemFontOfSize:14 weight:0.23];
    l.textColor = [K(UIColor) systemBackgroundColor];
    l.backgroundColor = [K(UIColor) labelColor];
    l.textAlignment = NSTextAlignmentCenter;
    l.clipsToBounds = YES;
    l.layer.cornerRadius = 18;
    l.lineBreakMode = NSLineBreakByTruncatingMiddle;
    CGFloat w = self.view.bounds.size.width, need = least([l sizeThatFits:(CGSize){ 10000, 36 }].width + 32, w - 32);
    l.frame = box((w - need) / 2, self.barTop - 48, need, 36);
    l.alpha = 0;
    l.transform = moved(0, 14);
    [self.view addSubview:l];
    note = l;
    spring(0.35, 0, ^{ l.alpha = 0.94; l.transform = moved(0, 0); }, nil);
    later(2.4, ^{ fade(0.25, ^{ l.alpha = 0; }, ^{ [l removeFromSuperview]; }); });
}

// ---------------------------------------------------------------- the bar gets out of the way

- (void)shrink:(CGFloat)to {
    if (bar.shrink == to || typing) return;
    bar.shrink = to;
    spring(0.38, 0, ^{ [self placeBar]; [self insets]; }, nil);
}
- (void)tab:(Tab *)t drags:(UIPanGestureRecognizer *)g {
    if (t != shown || typing || open) return;
    UIScrollView *s = t.web.scrollView;
    CGFloat y = [g translationInView:self.view].y;
    if (g.state == UIGestureRecognizerStateBegan) { lastDrag = y; return; }
    CGFloat room = s.contentSize.height - s.bounds.size.height;
    if (g.state == UIGestureRecognizerStateChanged) {
        CGFloat step = lastDrag - y; // positive when the page moves up
        lastDrag = y;
        if (room < 60 || s.isZooming || s.contentOffset.y < 0 || (step > 0 && s.contentOffset.y > room + 100)) return;
        CGFloat now = within(bar.shrink + step / 80, 0, 1);
        if (now == bar.shrink) return;
        bar.shrink = now;
        [self placeBar];
        return;
    }
    CGFloat push = [g velocityInView:self.view].y;
    CGFloat to = room < 60 || s.contentOffset.y < 30 ? 0 : push < -250 ? 1 : push > 250 ? 0 : bar.shrink > 0.5 ? 1 : 0;
    bar.shrink = to;
    spring(0.35, 0, ^{ [self placeBar]; [self insets]; }, nil);
}

// ---------------------------------------------------------------- from tab to tab

- (void)finishMovement {
    void (^e)(void) = ending;
    ending = nil;
    if (e) e();
}

// Lays still pictures over the page, so that it can change below without being seen.
- (void)coverWith:(UIView *)page {
    [deck removeFromSuperview];
    CGRect r = self.stageFrame;
    deck = [MAKE(UIView) initWithFrame:r];
    deck.clipsToBounds = YES;
    deck.backgroundColor = colour(0xd4d4d8, 0x000000);
    if (!page) page = [stage.view snapshotViewAfterScreenUpdates:NO];
    pages[1] = [MAKE(UIView) initWithFrame:box(0, 0, r.size.width, r.size.height)];
    pages[1].backgroundColor = [K(UIColor) systemBackgroundColor];
    if (page) [pages[1] addSubview:page];
    [deck addSubview:pages[1]];
    [self.view insertSubview:deck belowSubview:roof];
}
- (void)uncover {
    UIView *d = deck;
    deck = nil;
    pages[0] = pages[1] = pages[2] = nil;
    if (d) later(0.08, ^{ fade(0.16, ^{ d.alpha = 0; }, ^{ [d removeFromSuperview]; }); });
}

// What a tab looked like when it was last seen, or an empty page.
- (UIView *)stillOf:(Tab *)t {
    CGRect r = self.stageFrame;
    CGFloat w = r.size.width, h = r.size.height;
    UIView *v = [MAKE(UIView) initWithFrame:box(0, 0, w, h)];
    v.backgroundColor = [K(UIColor) systemBackgroundColor];
    UIImage *i = t ? picture(t.key) : nil;
    if (i && i.size.width > 0) {
        UIImageView *p = [MAKE(UIImageView) initWithFrame:box(0, 0, w, w * i.size.height / i.size.width)];
        p.image = i;
        v.clipsToBounds = YES;
        [v addSubview:p];
        return v;
    }
    UIImageView *sign = [MAKE(UIImageView) initWithFrame:box(w / 2 - 24, h / 2 - 60, 48, 48)];
    UIImage *own = t ? siteIcon(t.host) : nil;
    sign.image = own ? own : symbol(!t ? @"plus" : t.isHome ? @"magnifyingglass" : @"globe", 34);
    sign.tintColor = [K(UIColor) tertiaryLabelColor];
    sign.contentMode = UIViewContentModeCenter;
    if (own) sign.contentMode = UIViewContentModeScaleAspectFit;
    [v addSubview:sign];
    if (t && !t.isHome) loadPicture(t.key, ^(UIImage *late) {
        if (!late || !v.superview) return;
        UIImageView *p = [MAKE(UIImageView) initWithFrame:box(0, 0, w, w * late.size.height / late.size.width)];
        p.image = late;
        v.clipsToBounds = YES;
        [v addSubview:p];
    });
    return v;
}
- (void)addPage:(int)i of:(Tab *)t {
    pages[i] = [self stillOf:t];
    [deck addSubview:pages[i]];
}
- (void)pull:(CGFloat)x {
    bar.slide = x;
    [bar layoutParts];
    CGFloat w = deck.bounds.size.width, share = (w + GAP) / bar.step;
    for (int i = 0; i < 3; i++) if (pages[i]) pages[i].center = (CGPoint){ w / 2 + (i - 1) * (w + GAP) + x * share, deck.bounds.size.height / 2 };
}

- (void)barSlides:(UIPanGestureRecognizer *)g {
    if (typing || open) return;
    CGPoint d = [g translationInView:self.view], v = [g velocityInView:self.view];
    if (g.state == UIGestureRecognizerStateBegan) {
        [self finishMovement];
        sliding = 0;
        if (bar.shrink > 0.5) { if (v.y < 0) [self shrink:0]; return; }
        if (size_of(v.x) > size_of(v.y)) {
            sliding = 1;
            [self coverWith:nil];
            [shown takePicture:nil];
            Tab *a = [self neighbour:-1], *b = [self neighbour:1];
            if (a) [self addPage:0 of:a];
            if (b || !self.now.isHome) [self addPage:2 of:b];
        } else if (v.y < 0) sliding = 2;
        return;
    }
    if (sliding == 2) {
        if (-d.y > 26 || g.state == UIGestureRecognizerStateEnded) {
            sliding = 0;
            if (-d.y > 14) [self openOverview];
        }
        return;
    }
    if (sliding != 1) return;
    CGFloat x = d.x;
    if ((x > 0 && !pages[0]) || (x < 0 && !pages[2])) x *= 0.28;
    if (g.state == UIGestureRecognizerStateChanged) { [self pull:x]; return; }
    sliding = 0;
    CGFloat reach = x + v.x * 0.16;
    int way = g.state != UIGestureRecognizerStateEnded ? 0 : reach < -bar.step * 0.42 && pages[2] ? 1 : reach > bar.step * 0.42 && pages[0] ? -1 : 0;
    [self settle:way push:size_of(v.x) / bar.step];
}

// Lets the pages glide to their places. `way`: 1 the next tab, -1 the one before, 0 back again.
- (void)settle:(int)way push:(CGFloat)push {
    if (way) tick();
    ending = ^{
        self->bar.slide = 0;
        if (way) {
            Tab *t = [self neighbour:way];
            if (!t) { t = [self freshTab:self->kind == 1]; [self insert:t after:self.now]; }
            [self select:t];
        } else [self->bar layoutParts];
        [self uncover];
    };
    void (^mine)(void) = ending;
    spring(0.42, within(push, 0, 6), ^{ [self pull:-way * self->bar.step]; }, ^{ if (self->ending == mine) [self finishMovement]; });
}

// A new tab comes in from the right.
- (void)slideIn:(Tab *)t {
    [self finishMovement];
    if (open) { [self showCards]; [self leaveOverviewTo:t]; return; }
    bool change = t.secret != (kind == 1);
    [self coverWith:nil];
    pages[2] = [self stillOf:t];
    [deck addSubview:pages[2]];
    CGFloat w = deck.bounds.size.width;
    pages[2].center = (CGPoint){ w * 1.5 + GAP, deck.bounds.size.height / 2 };
    [self select:t];
    if (!change) { bar.slide = bar.step; [bar layoutParts]; }
    tick();
    ending = ^{ self->bar.slide = 0; [self->bar layoutParts]; [self uncover]; };
    void (^mine)(void) = ending;
    spring(0.45, 0, ^{
        self->pages[1].center = (CGPoint){ -w / 2 - GAP, self->deck.bounds.size.height / 2 };
        self->pages[2].center = (CGPoint){ w / 2, self->deck.bounds.size.height / 2 };
        self->bar.slide = 0;
        [self->bar layoutParts];
    }, ^{ if (self->ending == mine) [self finishMovement]; });
}

// ---------------------------------------------------------------- all tabs

- (void)showCards { [overview showTabs:self.list.copy current:self.now secret:kind == 1 count:lists[0].count]; }

- (void)openOverview {
    if (open) return;
    [self finishMovement];
    if (typing) [self barCancelled];
    Tab *t = self.now;
    open = true;
    if (!overview) {
        overview = [[Overview alloc] initWithFrame:self.view.bounds];
        overview.owner = self;
        [self.view addSubview:overview];
    }
    [self.view bringSubviewToFront:overview];
    overview.hidden = NO;
    overview.frame = self.view.bounds;
    CGRect whole = self.stageFrame;
    UIView *still = [stage.view snapshotViewAfterScreenUpdates:NO];
    Flyer *f = [Flyer with:still from:whole];
    __block bool landed = false, arrived = false, gone = false;
    __weak Flyer *flyer = f;
    void (^finish)(void) = ^{
        if (gone || !landed || !arrived) return;
        gone = true;
        [self->overview hidePictureOf:nil];
        [self->overview pictureArrived:t];
        Flyer *last = flyer;
        fade(0.12, ^{ last.alpha = 0; }, ^{ [last removeFromSuperview]; });
    };
    [t takePicture:^(UIImage *i) { arrived = true; finish(); }];
    later(0.9, ^{ arrived = true; finish(); });

    overview.alpha = 0;
    [self showCards];
    [overview reveal:t];
    [overview hidePictureOf:t];
    [overview appear:0];
    overview.panel.transform = moved(0, 60);
    [self.view addSubview:f];
    [f fit:whole corner:0];
    CGRect to = [overview pictureFrame:t];
    tick();
    fade(0.18, ^{ self->overview.alpha = 1; self->bar.alpha = 0; }, nil);
    ending = ^{ landed = true; finish(); };
    void (^mine)(void) = ending;
    spring(0.46, 0, ^{
        [f fit:to corner:14];
        [self->overview appear:1];
        self->overview.panel.transform = moved(0, 0);
    }, ^{ if (self->ending == mine) [self finishMovement]; });
    [self setNeedsStatusBarAppearanceUpdate];
}

- (void)leaveOverviewTo:(Tab *)t {
    if (!open) { [self select:t]; return; }
    [self finishMovement];
    [overview reveal:t];
    CGRect from = [overview pictureFrame:t], whole;
    [self select:t];
    whole = self.stageFrame;
    UIView *still = [self stillOf:t];
    still.bounds = box(0, 0, whole.size.width, whole.size.height);
    Flyer *f = [Flyer with:still from:from];
    [f fit:from corner:14];
    [self.view addSubview:f];
    [overview hidePictureOf:t];
    open = false;
    bar.alpha = 0;
    [self.view bringSubviewToFront:bar];
    ending = ^{
        self->overview.hidden = YES;
        [self->overview hidePictureOf:nil];
        later(0.1, ^{ fade(0.2, ^{ f.alpha = 0; }, ^{ [f removeFromSuperview]; }); });
    };
    void (^mine)(void) = ending;
    fade(0.22, ^{ self->overview.alpha = 0; self->bar.alpha = 1; }, nil);
    spring(0.46, 0, ^{
        [f fit:whole corner:0];
        [self->overview appear:0];
        self->overview.panel.transform = moved(0, 60);
    }, ^{ if (self->ending == mine) [self finishMovement]; });
    [self setNeedsStatusBarAppearanceUpdate];
}

- (void)overviewPicks:(Tab *)t { tick(); [self leaveOverviewTo:t]; }
- (void)overviewAdds {
    Tab *t = [self freshTab:kind == 1];
    [self insert:t after:nil];
    current[kind] = t;
    [self showCards];
    [self leaveOverviewTo:t];
}
- (void)overviewDone {
    if (!self.now) [self overviewAdds]; else [self leaveOverviewTo:self.now];
}
- (void)overviewCloses:(Tab *)t {
    [self remove:t];
    spring(0.42, 0, ^{ [self showCards]; }, nil);
}
- (void)overviewSwitches:(BOOL)secret {
    kind = secret ? 1 : 0;
    [overview slideTo:self.list.copy current:self.now secret:secret count:lists[0].count];
}
- (void)overviewMoves:(Tab *)t to:(NSInteger)place_ {
    NSMutableArray *a = self.list;
    NSUInteger i = [a indexOfObjectIdenticalTo:t];
    if (i == NSNotFound || place_ < 0 || place_ >= (NSInteger)a.count) return;
    [a removeObjectAtIndex:i];
    [a insertObject:t atIndex:place_];
    spring(0.38, 0, ^{ [self showCards]; }, nil);
    [self remember];
}

- (void)closeAll {
    NSUInteger n = self.list.count;
    UIAlertController *a = [K(UIAlertController) alertControllerWithTitle:n == 1 ? @"Close this tab?" : TEXT(@"Close all %lu tabs?", n) message:nil preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[K(UIAlertAction) actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[K(UIAlertAction) actionWithTitle:n == 1 ? @"Close Tab" : @"Close All" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) {
        NSArray *all = self.list.copy;
        if (!self->open) [self coverWith:nil];
        for (Tab *t in all) [self remove:t];
        if (self->open) { spring(0.4, 0, ^{ [self showCards]; }, nil); return; }
        [self insertHome];
        [self select:self.now];
        [self uncover];
    }]];
    [self show:a from:nil];
}

static UIAction *action(NSString *title, NSString *picture, void (^then)(void)) {
    return [K(UIAction) actionWithTitle:title image:picture ? symbol(picture, 17) : nil identifier:nil handler:^(UIAction *x) { then(); }];
}
static UIAction *grave(UIAction *a) { a.attributes = UIMenuElementAttributesDestructive; return a; }
static UIMenu *part(NSArray *children) { return [K(UIMenu) menuWithTitle:@"" image:nil identifier:nil options:UIMenuOptionsDisplayInline children:children]; }

- (UIMenu *)overviewMenu {
    NSUInteger n = self.list.count;
    NSMutableArray *a = [K(NSMutableArray) array];
    [a addObject:action(@"Bookmarks and History", @"book", ^{ [self barBook]; })];
    [a addObject:action(@"Settings", @"gearshape", ^{ [self openSettings]; })];
    if (n) [a addObject:part(LIST(grave(action(n == 1 ? @"Close Tab" : TEXT(@"Close All %lu Tabs", n), @"xmark", ^{ [self closeAll]; }))))];
    return [K(UIMenu) menuWithTitle:@"" children:a];
}
- (UIMenu *)tabsMenu {
    NSUInteger n = self.list.count;
    NSMutableArray *shut = [K(NSMutableArray) array];
    if (n > 1) [shut addObject:grave(action(TEXT(@"Close All %lu Tabs", n), @"xmark", ^{ [self closeAll]; }))];
    [shut addObject:grave(action(@"Close This Tab", @"xmark", ^{ [self close:self.now]; }))];
    return [K(UIMenu) menuWithTitle:@"" children:LIST(part(shut),
        action(@"New Private Tab", @"hand.raised", ^{ [self newTab:true]; }),
        action(@"New Tab", @"plus.square.on.square", ^{ [self newTab:false]; }))];
}

// ---------------------------------------------------------------- the buttons

- (void)barBack { [shown.web goBack]; }
- (void)barForward { [shown.web goForward]; }
- (void)barReload { if (shown.web.isLoading) [shown.web stopLoading]; else [shown reload]; }
- (void)barTabs { [self openOverview]; }
- (void)barBook { [self show:bookSheet(self) from:nil]; }
- (void)openSettings { [self show:settingsSheet(self) from:nil]; }
- (void)barShare:(UIView *)from {
    NSURL *u = shown.address;
    if (u) [self show:[MAKE(UIActivityViewController) initWithActivityItems:LIST(u) applicationActivities:nil] from:from];
}
- (UIMenu *)listMenu:(BOOL)forward {
    WKWebView *w = shown.web;
    NSArray *all = forward ? w.backForwardList.forwardList : w.backForwardList.backList;
    NSMutableArray *a = [K(NSMutableArray) array];
    for (NSUInteger i = 0; i < all.count && i < 12; i++) {
        WKBackForwardListItem *it = all[forward ? i : all.count - 1 - i];
        NSString *q = searchWords(it.URL);
        [a addObject:action(q ? q : it.title.length ? it.title : siteName(it.URL), nil, ^{ [w goToBackForwardListItem:it]; })];
    }
    return a.count ? [K(UIMenu) menuWithTitle:@"" children:a] : nil;
}

- (UIMenu *)pageMenu {
    Tab *t = self.now;
    NSURL *u = t.address;
    NSString *host = t.host;
    NSMutableArray *a = [K(NSMutableArray) array];
    [a addObject:part(LIST(action(@"Settings", @"gearshape", ^{ [self openSettings]; })))];

    if (!t.isHome) {
        bool marked = isBookmarked(u);
        [a addObject:part(LIST(
            action(marked ? @"Remove Bookmark" : @"Add Bookmark", marked ? @"bookmark.slash" : @"bookmark", ^{
                if (marked) removeBookmark(u.absoluteString); else addBookmark(u, t.name);
                [self say:marked ? @"Bookmark removed" : @"Bookmark added"];
            }),
            action(@"Copy Link", @"link", ^{ [K(UIPasteboard) generalPasteboard].URL = u; [self say:@"Link copied"]; })))];
        [a addObject:part(LIST(
            action(@"Find on Page", @"doc.text.magnifyingglass", ^{ later(0.3, ^{ [t.web.findInteraction presentFindNavigatorShowingReplace:NO]; }); }),
            action(t.desktop ? @"Request Mobile Website" : @"Request Desktop Website", t.desktop ? @"iphone" : @"desktopcomputer", ^{ [t setDesktopSite:!t.desktop]; })))];
    }

    NSMutableArray *sizes = [K(NSMutableArray) array], *speeds = [K(NSMutableArray) array];
    int percents[] = { 75, 85, 100, 115, 125, 150, 175, 200 };
    for (int i = 0; i < 8; i++) {
        int p = percents[i];
        UIAction *x = action(TEXT(@"%d%%", p), nil, ^{ t.web.pageZoom = p / 100.0; });
        x.state = size_of(t.web.pageZoom * 100 - p) < 1 ? UIMenuElementStateOn : UIMenuElementStateOff;
        [sizes addObject:x];
    }
    for (int i = 0; i < SPEED_COUNT; i++) {
        double v = SPEEDS[i];
        UIAction *x = action(speedName(v), nil, ^{ setVideoSpeed(v); [self speedChanged]; [self say:TEXT(@"Videos play at %@ speed", v == 1 ? @"normal" : speedName(v))]; });
        x.state = size_of(v - videoSpeed()) < 0.001 ? UIMenuElementStateOn : UIMenuElementStateOff;
        [speeds addObject:x];
    }
    [a addObject:part(LIST(
        [K(UIMenu) menuWithTitle:TEXT(@"Video Speed: %@", speedName(videoSpeed())) image:symbol(@"gauge.with.dots.needle.67percent|speedometer", 17) identifier:nil options:0 children:speeds],
        [K(UIMenu) menuWithTitle:@"Text Size" image:symbol(@"textformat.size", 17) identifier:nil options:0 children:sizes]))];

    if (host.length) {
        bool on = keepsAdsOut() || keepsTrackersOut(), here = on && !isAllowed(host);
        UIAction *x = action(on ? @"Block Ads on This Site" : @"Turn On the Ad Blocker", @"hand.raised|shield", ^{
            if (!on) setKeepsAdsOut(true); else setAllowed(host, here);
            [self adBlockerChanged];
            [self say:here ? @"Ads are allowed on this site" : @"Ads are blocked on this site"];
        });
        x.state = here ? UIMenuElementStateOn : UIMenuElementStateOff;
        [a addObject:part(LIST(x))];
    }
    return [K(UIMenu) menuWithTitle:@"" children:a];
}

// ---------------------------------------------------------------- typing an address

- (void)barTapped {
    if (bar.shrink > 0.5) { [self shrink:0]; return; }
    if (typing || open) return;
    [self finishMovement];
    Tab *t = self.now;
    typing = true;
    found = nil;
    NSString *q = searchWords(t.address);
    finder = [[Rows alloc] init];
    finder.plain = true;
    finder.nothing = @"Your bookmarks and the pages you visited last will be here.";
    __weak Browser *me = self;
    finder.make = ^NSArray *{
        Browser *b = me;
        if (!b) return LIST();
        return suggestions(b->bar.field.text, b->found, b.list, b->kind == 1, ^(NSURL *u) { [b go:u guessed:false]; }, ^(NSString *s) {
            [b go:[K(NSURL) URLWithString:[HOME @"/search?q=" stringByAppendingString:encoded(s)]] guessed:false];
        }, ^(Tab *other) { [b barCancelled]; [b jump:other]; });
    };
    finder.overrideUserInterfaceStyle = t.secret ? UIUserInterfaceStyleDark : UIUserInterfaceStyleUnspecified;
    [self addChildViewController:finder];
    finder.view.alpha = 0;
    finder.view.frame = box(0, self.view.safeAreaInsets.top, self.view.bounds.size.width, self.barTop);
    [self.view insertSubview:finder.view belowSubview:bar];
    [finder didMoveToParentViewController:self];
    [bar startTyping:q ? q : t.isHome ? @"" : t.address.absoluteString];
    [finder refresh];
    spring(0.35, 0, ^{ [self place]; self->finder.view.alpha = 1; }, nil);
    [self refresh];
}
- (void)barCancelled {
    if (!typing) return;
    typing = false;
    question++;
    [bar stopTyping];
    Rows *old = finder;
    finder = nil;
    spring(0.35, 0, ^{ [self place]; old.view.alpha = 0; }, ^{
        [old willMoveToParentViewController:nil];
        [old.view removeFromSuperview];
        [old removeFromParentViewController];
    });
    [self refresh];
}
- (void)go:(NSURL *)u guessed:(bool)guessed {
    Tab *t = self.now;
    [self barCancelled];
    [t open:u guessed:guessed];
}
- (void)jump:(Tab *)t {
    if (t == shown) return;
    [self coverWith:nil];
    [self select:t];
    [self uncover];
}
- (void)barEntered:(NSString *)s {
    bool guessed;
    NSURL *u = addressFor(s, &guessed);
    if (u) [self go:u guessed:guessed];
}
- (void)barTyped:(NSString *)s {
    int mine = ++question;
    if (!trimmed(s).length) found = nil;
    [finder refresh];
    if (!trimmed(s).length) return;
    later(0.12, ^{
        if (mine != self->question) return;
        NSURL *u = [K(NSURL) URLWithString:[HOME @"/suggest?q=" stringByAppendingString:encoded(trimmed(s))]];
        [[[K(NSURLSession) sharedSession] dataTaskWithURL:u completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {
            NSArray *a = d ? [K(NSJSONSerialization) JSONObjectWithData:d options:0 error:0] : nil;
            NSArray *words = KIND(a, NSArray) && a.count > 1 && KIND(a[1], NSArray) ? a[1] : nil;
            later(0, ^{
                if (mine != self->question) return;
                self->found = words;
                [self->finder refresh];
            });
        }] resume];
    });
}

- (void)keyboardMoves:(NSNotification *)n {
    CGRect end = [self.view convertRect:[(NSValue *)n.userInfo[constant("UIKeyboardFrameEndUserInfoKey", @"UIKeyboardFrameEndUserInfoKey")] CGRectValue] fromView:nil];
    CGFloat h = self.view.bounds.size.height;
    keyboard = end.size.height > 0 ? within(h - end.origin.y, 0, h * 0.8) : 0;
    if (!typing) return;
    double time = [(NSNumber *)n.userInfo[constant("UIKeyboardAnimationDurationUserInfoKey", @"UIKeyboardAnimationDurationUserInfoKey")] doubleValue];
    NSUInteger curve = [(NSNumber *)n.userInfo[constant("UIKeyboardAnimationCurveUserInfoKey", @"UIKeyboardAnimationCurveUserInfoKey")] unsignedIntegerValue];
    [K(UIView) animateWithDuration:most(time, 0.01) delay:0 options:curve << 16 | UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction animations:^{ [self place]; } completion:nil];
}

// ---------------------------------------------------------------- after a change in the settings

- (void)sheetOpens:(NSURL *)u {
    if (!u) return;
    if (open) {
        if (!self.now) { [self.list addObject:[self freshTab:kind == 1]]; current[kind] = self.list[0]; }
        [self showCards];
        [self leaveOverviewTo:self.now];
    }
    [self.now open:u guessed:false];
}
- (void)eachAwake:(void (^)(Tab *))act {
    for (int k = 0; k < 2; k++) for (Tab *t in lists[k]) if (t.web) act(t);
}
- (void)listsArrived { [self eachAwake:^(Tab *t) { [t relist]; }]; }
- (void)adBlockerChanged {
    [self eachAwake:^(Tab *t) { [t relist]; t.stale = !isOwn(t.address); }];
    if (shown.stale) [shown reload];
}
- (void)speedChanged { [self eachAwake:^(Tab *t) { [t applySpeed]; }]; }
- (void)dataCleared {
    [shown reload];
    [self say:@"History and website data cleared"];
}
@end
