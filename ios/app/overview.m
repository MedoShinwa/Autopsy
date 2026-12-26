// All tabs at once: a grid of cards that can be touched, closed, swiped away and moved.
#import "app.h"

#define BAR_ 96.0              // the switch and the buttons, without the home indicator's strip
#define GAP 16.0

@interface Card : UIView
@property (nonatomic, strong) Tab *tab;
@end
@implementation Card {
@public
    UIView *frame, *shade;
    UIImageView *page, *icon;
    UILabel *title;
    UIButton *shut;
    NSString *asked;           // whose picture is on its way
}
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        shade = [MAKE(UIView) initWithFrame:self.bounds]; // a border around the present tab
        shade.layer.cornerCurve = SMOOTH;
        shade.layer.cornerRadius = 17;
        shade.backgroundColor = accent();
        [self addSubview:shade];
        frame = [MAKE(UIView) initWithFrame:self.bounds];
        frame.clipsToBounds = YES;
        frame.layer.cornerRadius = 14;
        frame.layer.cornerCurve = SMOOTH;
        frame.backgroundColor = [K(UIColor) secondarySystemBackgroundColor];
        [self addSubview:frame];
        page = [MAKE(UIImageView) initWithFrame:self.bounds];
        [frame addSubview:page];
        shut = pictureButton(@"xmark", 11, @"Close tab");
        shut.tintColor = [K(UIColor) labelColor];
        shut.backgroundColor = colour(0xe4e4e8, 0x4a4a4e);
        shut.layer.cornerRadius = 13;
        [self addSubview:shut];
        icon = [MAKE(UIImageView) initWithFrame:box(0, 0, 16, 16)];
        icon.contentMode = UIViewContentModeScaleAspectFit;
        icon.clipsToBounds = YES;
        icon.layer.cornerRadius = 3;
        [self addSubview:icon];
        title = [MAKE(UILabel) initWithFrame:box(0, 0, 10, 20)];
        title.font = [K(UIFont) systemFontOfSize:13 weight:0.23 /* medium */];
        title.textColor = [K(UIColor) labelColor];
        [self addSubview:title];
        self.isAccessibilityElement = NO;
        frame.isAccessibilityElement = YES;
        frame.accessibilityTraits = 1; // a button
    }
    return self;
}
- (CGFloat)pageHeight { return self.bounds.size.height - 30; }
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width, h = self.pageHeight;
    frame.frame = box(0, 0, w, h);
    shade.frame = box(-3, -3, w + 6, h + 6);
    UIImage *i = page.image;
    page.frame = box(0, 0, w, i && i.size.width > 0 ? w * i.size.height / i.size.width : h);
    shut.frame = box(w - 33, 7, 26, 26);
    CGFloat sign = icon.image ? 21 : 0;
    CGFloat need = most(0, least([title sizeThatFits:(CGSize){ 10000, 20 }].width + 1, w - 12 - sign));
    title.frame = box((w - need + sign) / 2, h + 7, need, 20);
    icon.frame = box((w - need - sign) / 2, h + 9, 16, 16);
}
- (void)show:(Tab *)t current:(bool)current {
    self.tab = t;
    shade.hidden = !current;
    title.text = t.name;
    frame.accessibilityLabel = t.name;
    NSString *host = t.host;
    UIImage *known = siteIcon(host);
    icon.image = known ? known : symbol(isOwn(t.address) || t.isHome ? @"magnifyingglass" : @"globe", 14);
    icon.tintColor = [K(UIColor) secondaryLabelColor];
    if (!known && host.length && !t.secret) loadSiteIcon(host, @"", true, ^(UIImage *i) { if (self.tab == t) { self->icon.image = i; [self layoutSubviews]; } });
    UIImage *p = picture(t.key);
    page.image = p;
    if (!p && ![asked isEqualToString:t.key]) {
        NSString *key = asked = t.key;
        loadPicture(key, ^(UIImage *i) {
            if ([self->asked isEqualToString:key]) self->asked = nil;
            if (self.tab != t || !i) return;
            self->page.image = i;
            [self layoutSubviews];
        });
    }
    [self layoutSubviews];
}
@end

@implementation Overview {
    UIVisualEffectView *behind, *glass, *roof;
    UIView *panel;
    UIScrollView *scroll;
    UISegmentedControl *which;
    UIButton *add, *more, *done;
    UILabel *nothing;
    NSMutableDictionary *cards;    // the tab's key: its Card, only those that can be seen
    NSArray *tabs;
    Tab *current, *held;
    NSString *flying;              // the tab whose picture is being carried by the browser
    CGPoint grip;
    bool secret;
    CGFloat amount;
}
@synthesize panel;

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        cards = [K(NSMutableDictionary) dictionary];
        amount = 1;
        behind = [MAKE(UIVisualEffectView) initWithEffect:[K(UIBlurEffect) effectWithStyle:UIBlurEffectStyleSystemThickMaterial]];
        [self addSubview:behind];
        scroll = [MAKE(UIScrollView) initWithFrame:self.bounds];
        scroll.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        scroll.alwaysBounceVertical = YES;
        scroll.delegate = self;
        [self addSubview:scroll];
        UITapGestureRecognizer *touch = [MAKE(UITapGestureRecognizer) initWithTarget:self action:@selector(touched:)];
        touch.delegate = self;
        [scroll addGestureRecognizer:touch];
        UIPanGestureRecognizer *away = [MAKE(UIPanGestureRecognizer) initWithTarget:self action:@selector(swiped:)];
        away.delegate = self;
        [scroll addGestureRecognizer:away];
        [scroll.panGestureRecognizer requireGestureRecognizerToFail:away]; // which gives up at once when the finger moves up or down
        [scroll addGestureRecognizer:[MAKE(UILongPressGestureRecognizer) initWithTarget:self action:@selector(carried:)]];
        roof = [MAKE(UIVisualEffectView) initWithEffect:[K(UIBlurEffect) effectWithStyle:UIBlurEffectStyleSystemChromeMaterial]]; // the clock stays readable
        [self addSubview:roof];
        nothing = [MAKE(UILabel) initWithFrame:box(0, 0, 10, 10)];
        nothing.text = @"Private Browsing\n\nAutopsy does not remember the pages you visit, your searches or what you type in a private tab. It is all gone once you close it.";
        nothing.numberOfLines = 0;
        nothing.textAlignment = NSTextAlignmentCenter;
        nothing.textColor = [K(UIColor) secondaryLabelColor];
        nothing.font = [K(UIFont) systemFontOfSize:15];
        [self addSubview:nothing];

        panel = [MAKE(UIView) initWithFrame:box(0, 0, 10, BAR_)];
        [self addSubview:panel];
        glass = [MAKE(UIVisualEffectView) initWithEffect:[K(UIBlurEffect) effectWithStyle:UIBlurEffectStyleSystemChromeMaterial]];
        [panel addSubview:glass];
        which = [MAKE(UISegmentedControl) initWithItems:LIST(@"Private", @"Tabs")];
        [which addTarget:self action:@selector(turned) forControlEvents:UIControlEventValueChanged];
        [panel addSubview:which];
        add = pictureButton(@"plus", 21, @"New tab");
        [add addTarget:self action:@selector(added) forControlEvents:UIControlEventTouchUpInside];
        [panel addSubview:add];
        more = pictureButton(@"list.bullet", 19, @"More");
        more.showsMenuAsPrimaryAction = YES;
        __weak Overview *me = self;
        more.menu = [K(UIMenu) menuWithTitle:@"" children:LIST([K(UIDeferredMenuElement) elementWithUncachedProvider:^(void (^give)(NSArray *)) { give(me.owner.overviewMenu.children); }])];
        [panel addSubview:more];
        done = [K(UIButton) buttonWithType:UIButtonTypeSystem];
        [done setTitle:@"Done" forState:UIControlStateNormal];
        done.titleLabel.font = [K(UIFont) systemFontOfSize:17 weight:0.3 /* semibold */];
        [done addTarget:self action:@selector(finished) forControlEvents:UIControlEventTouchUpInside];
        [panel addSubview:done];
        self.tintColor = accent();
    }
    return self;
}

- (void)added { [self.owner overviewAdds]; }
- (void)finished { [self.owner overviewDone]; }
- (void)turned { [self.owner overviewSwitches:which.selectedSegmentIndex == 0]; }

// ---- where the cards are

- (CGFloat)clear { return self.safeAreaInsets.top + 14; }
- (int)columns { return self.bounds.size.width < 600 ? 2 : (int)(self.bounds.size.width / 230); }
- (CGSize)cardSize {
    int n = self.columns;
    CGFloat w = (self.bounds.size.width - self.safeAreaInsets.left - self.safeAreaInsets.right - GAP * (n + 1)) / n;
    CGFloat h = most(w * 0.62, least(w * 1.3, self.bounds.size.height * 0.55));
    return (CGSize){ w, h + 30 };
}
- (CGRect)place:(NSInteger)i {
    CGSize s = self.cardSize;
    int n = self.columns;
    return box(self.safeAreaInsets.left + GAP + (i % n) * (s.width + GAP), self.clear + (i / n) * (s.height + GAP), s.width, s.height);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self layoutParts];
}
- (void)layoutParts {
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height, below = self.safeAreaInsets.bottom;
    if (w < 10) return;
    behind.frame = self.bounds;
    scroll.frame = self.bounds;
    roof.frame = box(0, 0, w, self.safeAreaInsets.top);
    scroll.verticalScrollIndicatorInsets = (UIEdgeInsets){ self.safeAreaInsets.top, 0, BAR_ + below, 0 };
    NSInteger rows = ((NSInteger)tabs.count + self.columns - 1) / self.columns;
    scroll.contentSize = (CGSize){ w, self.clear + rows * (self.cardSize.height + GAP) + BAR_ + below };
    nothing.frame = box(40, h * 0.3, w - 80, 190);
    nothing.hidden = !secret || tabs.count;
    panel.bounds = box(0, 0, w, BAR_ + below + 40);
    panel.center = (CGPoint){ w / 2, h - BAR_ - below + (BAR_ + below + 40) / 2 };
    glass.frame = panel.bounds;
    CGFloat span = least(w - 32, 420);
    which.frame = box((w - span) / 2, 10, span, 34);
    CGFloat side = self.safeAreaInsets.left + 8;
    add.frame = box(side, 48, 60, 46);
    more.frame = box(w / 2 - 30, 48, 60, 46);
    done.frame = box(w - side - 76, 48, 76, 46);
    [self fill];
}

- (Card *)cardOf:(Tab *)t { return t ? cards[t.key] : nil; }

// Makes cards for what can be seen, and lets go of the others.
- (void)fill {
    CGFloat top = scroll.contentOffset.y - 200, end = scroll.contentOffset.y + self.bounds.size.height + 200;
    NSMutableSet *seen = [K(NSMutableSet) set];
    NSInteger i = 0;
    for (Tab *t in tabs) {
        CGRect r = [self place:i++];
        if (r.origin.y + r.size.height < top || r.origin.y > end) continue;
        [seen addObject:t.key];
        Card *c = cards[t.key];
        if (!c) {
            c = [[Card alloc] initWithFrame:r];
            [c->shut addTarget:self action:@selector(closed:) forControlEvents:UIControlEventTouchUpInside];
            cards[t.key] = c;
            [scroll addSubview:c];
            [c show:t current:t == current];
        }
        if (t == held) continue;
        c.bounds = box(0, 0, r.size.width, r.size.height);
        c.center = (CGPoint){ r.origin.x + r.size.width / 2, r.origin.y + r.size.height / 2 };
        c->frame.alpha = [t.key isEqualToString:flying] ? 0 : 1;
        c->shade.alpha = [t.key isEqualToString:flying] ? 0 : 1;
    }
    for (NSString *k in cards.allKeys) if (![seen containsObject:k]) { [(Card *)cards[k] removeFromSuperview]; [cards removeObjectForKey:k]; }
    roof.alpha = within(scroll.contentOffset.y / 30, 0, 1);
    [self appear:amount];
}

- (void)appear:(CGFloat)a {
    amount = a;
    CGFloat size = 0.88 + 0.12 * a;
    for (Card *c in cards.allValues) {
        if (c.tab == held) continue;
        bool flies = [c.tab.key isEqualToString:flying];
        c.transform = flies ? scaled(1, 0, 0) : scaled(size, 0, 0);
        c.alpha = flies ? 1 : a;
        c->title.alpha = c->icon.alpha = c->shut.alpha = a;
    }
}

- (void)showTabs:(NSArray *)list current:(Tab *)t secret:(BOOL)s count:(NSUInteger)normal {
    tabs = list;
    current = t;
    secret = s;
    self.overrideUserInterfaceStyle = s ? UIUserInterfaceStyleDark : UIUserInterfaceStyleUnspecified;
    [which setTitle:normal == 1 ? @"1 Tab" : TEXT(@"%lu Tabs", normal) forSegmentAtIndex:1];
    which.selectedSegmentIndex = s ? 0 : 1;
    for (Card *c in cards.allValues) if ([tabs containsObject:c.tab]) [c show:c.tab current:c.tab == current];
    [self layoutParts];
}

// The other kind of tabs comes in from the side that was touched.
- (void)slideTo:(NSArray *)list current:(Tab *)t secret:(BOOL)s count:(NSUInteger)normal {
    CGFloat way = s ? -1 : 1, w = self.bounds.size.width;
    fade(0.14, ^{ self->scroll.alpha = 0; self->nothing.alpha = 0; self->scroll.transform = moved(-way * w * 0.25, 0); }, ^{
        [self showTabs:list current:t secret:s count:normal];
        [self reveal:t];
        self->scroll.transform = moved(way * w * 0.25, 0);
        spring(0.4, 0, ^{ self->scroll.alpha = 1; self->nothing.alpha = 1; self->scroll.transform = moved(0, 0); }, nil);
    });
}

- (void)reveal:(Tab *)t {
    NSUInteger i = t ? [tabs indexOfObjectIdenticalTo:t] : NSNotFound;
    [self layoutParts];
    CGFloat view = self.bounds.size.height - BAR_ - self.safeAreaInsets.bottom, last = most(0, scroll.contentSize.height - self.bounds.size.height), y = scroll.contentOffset.y;
    if (i != NSNotFound) {
        CGRect r = [self place:i];
        if (r.origin.y - self.clear < y || r.origin.y + r.size.height > y + view) y = r.origin.y + r.size.height / 2 - (view + self.safeAreaInsets.top) / 2;
    }
    scroll.contentOffset = (CGPoint){ 0, within(y, 0, last) };
    [self fill];
}

- (CGRect)pictureFrame:(Tab *)t {
    NSUInteger i = t ? [tabs indexOfObjectIdenticalTo:t] : NSNotFound;
    CGRect r = i == NSNotFound ? box(self.bounds.size.width / 2 - 60, self.bounds.size.height / 2 - 80, 120, 190) : [self place:i];
    CGFloat y = i == NSNotFound ? 0 : scroll.contentOffset.y;
    return box(r.origin.x, r.origin.y - y, r.size.width, r.size.height - 30);
}
- (void)hidePictureOf:(Tab *)t {
    flying = t.key;
    [self fill];
}
- (void)pictureArrived:(Tab *)t {
    Card *c = [self cardOf:t];
    if (c) [c show:t current:t == current];
}

- (void)scrollViewDidScroll:(UIScrollView *)s { [self fill]; }

// ---- fingers

- (Card *)cardAt:(CGPoint)p {
    for (Card *c in cards.allValues) {
        CGPoint m = c.center;
        if (size_of(p.x - m.x) < c.bounds.size.width / 2 && size_of(p.y - m.y) < c.bounds.size.height / 2) return c;
    }
    return nil;
}
- (void)touched:(UITapGestureRecognizer *)g {
    Card *c = [self cardAt:[g locationInView:scroll]];
    if (c) [self.owner overviewPicks:c.tab];
}
- (void)closed:(UIButton *)b {
    for (Card *c in cards.allValues) if (c->shut == b) { [self close:c way:0]; return; }
}

// The card shrinks away, or leaves to the side it was thrown to, and the others move up.
- (void)close:(Card *)c way:(CGFloat)way {
    Tab *t = c.tab;
    [cards removeObjectForKey:t.key];
    [scroll sendSubviewToBack:c];
    fade(0.22, ^{
        if (way) c.center = (CGPoint){ c.center.x + way * self.bounds.size.width, c.center.y };
        else c.transform = scaled(0.6, 0, 0);
        c.alpha = 0;
    }, ^{ [c removeFromSuperview]; });
    tick();
    [self.owner overviewCloses:t];
}

// After a tab was closed or moved.
- (void)animateChanges {
    spring(0.42, 0, ^{ [self layoutParts]; }, nil);
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)g {
    if (!KIND(g, UIPanGestureRecognizer)) return YES;
    CGPoint v = [(UIPanGestureRecognizer *)g velocityInView:self];
    return size_of(v.x) > size_of(v.y) * 1.4 && [self cardAt:[g locationInView:scroll]] != nil;
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)t { return !KIND(g, UITapGestureRecognizer) || !KIND(t.view, UIControl); }
- (void)swiped:(UIPanGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateBegan) {
        Card *c = [self cardAt:[g locationInView:scroll]];
        held = c.tab;
        [scroll bringSubviewToFront:c];
    }
    Card *c = [self cardOf:held];
    if (!c) { held = nil; return; }
    CGFloat x = [g translationInView:self].x, w = c.bounds.size.width;
    CGRect home = [self place:[tabs indexOfObjectIdenticalTo:held]];
    CGFloat middle = home.origin.x + w / 2;
    if (g.state == UIGestureRecognizerStateBegan || g.state == UIGestureRecognizerStateChanged) {
        c.center = (CGPoint){ middle + x, c.center.y };
        c.alpha = within(1 - (size_of(x) - w * 0.5) / (w * 1.5), 0.3, 1);
        return;
    }
    CGFloat push = [g velocityInView:self].x;
    held = nil;
    if (g.state == UIGestureRecognizerStateEnded && (size_of(x + push * 0.18) > w * 0.75) && x * (x + push * 0.18) > 0) [self close:c way:x > 0 ? 1 : -1];
    else spring(0.4, 0, ^{ c.center = (CGPoint){ middle, c.center.y }; c.alpha = 1; }, nil);
}

- (void)carried:(UILongPressGestureRecognizer *)g {
    CGPoint p = [g locationInView:scroll];
    if (g.state == UIGestureRecognizerStateBegan) {
        Card *c = [self cardAt:p];
        if (!c) return;
        held = c.tab;
        grip = (CGPoint){ p.x - c.center.x, p.y - c.center.y };
        [scroll bringSubviewToFront:c];
        tick();
        spring(0.3, 0, ^{ c.transform = scaled(1.06, 0, 0); }, nil);
        return;
    }
    Card *c = [self cardOf:held];
    if (!c) { held = nil; return; }
    if (g.state == UIGestureRecognizerStateChanged) {
        c.center = (CGPoint){ p.x - grip.x, p.y - grip.y };
        CGSize s = self.cardSize;
        NSInteger from = [tabs indexOfObjectIdenticalTo:held], n = self.columns;
        NSInteger col = (NSInteger)within((c.center.x - self.safeAreaInsets.left - GAP / 2) / (s.width + GAP), 0, n - 1), line = (NSInteger)within((c.center.y - self.clear + GAP / 2) / (s.height + GAP), 0, 100000);
        NSInteger to = line * n + col;
        if (to > (NSInteger)tabs.count - 1) to = tabs.count - 1;
        if (to != from) { tick(); [self.owner overviewMoves:held to:to]; }
        return;
    }
    held = nil;
    spring(0.35, 0, ^{ [self layoutParts]; }, nil);
}
@end
