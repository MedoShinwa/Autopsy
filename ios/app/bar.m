// The bar at the bottom: the address of this tab between the edges of its neighbours, and five buttons below.
#import "app.h"

@implementation Pill {
    UIView *back, *progress;
    UIImageView *sign;
    UILabel *text;
    bool quiet;                // the text is only a hint
}
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        back = [MAKE(UIView) initWithFrame:self.bounds];
        back.backgroundColor = colour(0xffffff, 0x3a3a3d);
        back.layer.cornerRadius = 13;
        back.layer.cornerCurve = SMOOTH;
        back.clipsToBounds = YES;
        [self addSubview:back];
        progress = [MAKE(UIView) initWithFrame:box(0, BAR_PILL - 2.5, 0, 2.5)];
        progress.backgroundColor = accent();
        progress.alpha = 0;
        [back addSubview:progress];
        sign = [MAKE(UIImageView) initWithFrame:box(0, 0, 18, 18)];
        sign.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:sign];
        text = [MAKE(UILabel) initWithFrame:box(0, 0, 10, 24)];
        text.font = [K(UIFont) systemFontOfSize:17];
        text.textAlignment = NSTextAlignmentCenter;
        [self addSubview:text];
        self.layer.shadowOpacity = 0.12;
        self.layer.shadowRadius = 5;
        self.layer.shadowOffset = (CGSize){ 0, 1 };
        text.isAccessibilityElement = YES;
        text.accessibilityTraits = 1; // a button
    }
    return self;
}

- (void)showTab:(Tab *)t {
    NSString *words, *picture = nil;
    quiet = false;
    NSString *q = t ? searchWords(t.address) : nil;
    if (!t) { words = @"New Tab"; picture = @"plus"; quiet = true; }
    else if (q) { words = q; picture = @"magnifyingglass"; }
    else if (t.isHome) { words = @"Search or enter website"; picture = @"magnifyingglass"; quiet = true; }
    else if (isOwn(t.address)) words = [t.address.path hasPrefix:@"/settings"] ? @"Autopsy settings" : @"Autopsy";
    else if ([t.address.scheme isEqualToString:@"http"]) words = [@"Not Secure — " stringByAppendingString:siteName(t.address)];
    else words = siteName(t.address);
    text.text = words;
    text.textColor = quiet ? [K(UIColor) secondaryLabelColor] : [K(UIColor) labelColor];
    sign.image = picture ? symbol(picture, 15) : nil;
    sign.tintColor = [K(UIColor) secondaryLabelColor];
    text.accessibilityLabel = t ? TEXT(@"Address, %@", words) : words;
    bool loading = t.web && t.web.isLoading;
    CGFloat part = loading ? most(0.08, t.web.estimatedProgress) : 1;
    if (loading && progress.alpha == 0) progress.frame = box(0, BAR_PILL - 2.5, 0, 2.5);
    fade(0.25, ^{
        self->progress.alpha = loading ? 1 : 0;
        self->progress.frame = box(0, BAR_PILL - 2.5, self->back.bounds.size.width * part, 2.5);
    }, nil);
    [self layoutSubviews];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    back.frame = self.bounds;
    CGFloat icon = sign.image ? 22 : 0;
    CGFloat need = most(0, least([text sizeThatFits:(CGSize){ 10000, 30 }].width + 1, w - 96 - icon));
    text.frame = box((w - need + icon) / 2, 0, need, h);
    sign.frame = box((w - need - icon) / 2, (h - 17) / 2, 17, 17);
}
- (void)setBackAlpha:(CGFloat)a {
    back.alpha = a;
    self.layer.shadowOpacity = 0.12 * a;
}
@end

@interface Pill (Inside)
- (void)setBackAlpha:(CGFloat)a;
@end

// Lets touches through where it has no button.
@interface Shelf : UIView
@end
@implementation Shelf
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e {
    UIView *v = [super hitTest:p withEvent:e];
    return v == self ? nil : v;
}
@end

@implementation Bar {
    UIVisualEffectView *glass;
    UIView *edge, *strip, *tools, *entry;
    Pill *before, *now, *after;
    UIButton *menu, *again, *cancel;
    UIButton *buttons[5];
    UITextField *field;
    bool typing, busy;
}
@synthesize typing, field;

static UIMenu *asked(NSArray *(^give)(void)) {
    // The entries are made when the menu opens, so that they are never old.
    UIDeferredMenuElement *d = [K(UIDeferredMenuElement) elementWithUncachedProvider:^(void (^done)(NSArray *)) {
        NSArray *a = give();
        done(a ? a : LIST());
    }];
    return [K(UIMenu) menuWithTitle:@"" children:LIST(d)];
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        glass = [MAKE(UIVisualEffectView) initWithEffect:[K(UIBlurEffect) effectWithStyle:UIBlurEffectStyleSystemChromeMaterial]];
        [self addSubview:glass];
        edge = [MAKE(UIView) initWithFrame:box(0, 0, 10, 0.5)];
        edge.backgroundColor = [K(UIColor) separatorColor];
        [self addSubview:edge];
        strip = [MAKE(UIView) initWithFrame:box(0, 0, 10, BAR_TYPING)];
        [self addSubview:strip];
        before = [[Pill alloc] initWithFrame:box(0, 8, 100, BAR_PILL)];
        now = [[Pill alloc] initWithFrame:box(0, 8, 100, BAR_PILL)];
        after = [[Pill alloc] initWithFrame:box(0, 8, 100, BAR_PILL)];
        [strip addSubview:before];
        [strip addSubview:after];
        [strip addSubview:now];
        __weak Bar *me = self;
        menu = pictureButton(@"list.bullet.below.rectangle|textformat.size|ellipsis.circle", 17, @"Page menu");
        menu.menu = asked(^{ return me.owner.pageMenu.children; });
        menu.showsMenuAsPrimaryAction = YES;
        menu.preferredMenuElementOrder = UIContextMenuConfigurationElementOrderFixed; // the most used is nearest to the thumb
        [now addSubview:menu];
        again = pictureButton(@"arrow.clockwise", 16, @"Reload");
        [again addTarget:self action:@selector(reload) forControlEvents:UIControlEventTouchUpInside];
        [now addSubview:again];
        UITapGestureRecognizer *touch = [MAKE(UITapGestureRecognizer) initWithTarget:self action:@selector(tapped)];
        touch.delegate = self;
        [now addGestureRecognizer:touch];
        UIPanGestureRecognizer *pan = [MAKE(UIPanGestureRecognizer) initWithTarget:self action:@selector(panned:)];
        pan.delegate = self;
        [strip addGestureRecognizer:pan];

        tools = [[Shelf alloc] initWithFrame:box(0, 56, 10, 50)];
        [self addSubview:tools];
        NSString *pictures[] = { @"chevron.backward", @"chevron.forward", @"square.and.arrow.up", @"book", @"square.on.square" };
        NSString *names[] = { @"Back", @"Forward", @"Share", @"Bookmarks and history", @"Tabs" };
        SEL actions[] = { @selector(back), @selector(forward), @selector(share), @selector(book), @selector(tabs) };
        for (int i = 0; i < 5; i++) {
            buttons[i] = pictureButton(pictures[i], 20, names[i]);
            [buttons[i] addTarget:self action:actions[i] forControlEvents:UIControlEventTouchUpInside];
            [tools addSubview:buttons[i]];
        }
        // A long touch opens these.
        buttons[0].menu = asked(^{ return [me.owner listMenu:NO].children; });
        buttons[1].menu = asked(^{ return [me.owner listMenu:YES].children; });
        buttons[4].menu = asked(^{ return me.owner.tabsMenu.children; });
        buttons[4].preferredMenuElementOrder = UIContextMenuConfigurationElementOrderFixed;

        entry = [MAKE(UIView) initWithFrame:box(0, 8, 100, BAR_PILL)];
        entry.backgroundColor = colour(0xffffff, 0x3a3a3d);
        entry.layer.cornerRadius = 13;
        entry.layer.cornerCurve = SMOOTH;
        entry.alpha = 0;
        [self addSubview:entry];
        field = [MAKE(UITextField) initWithFrame:box(14, 0, 80, BAR_PILL)];
        field.font = [K(UIFont) systemFontOfSize:17];
        field.placeholder = @"Search or enter website";
        field.clearButtonMode = UITextFieldViewModeWhileEditing;
        field.autocapitalizationType = UITextAutocapitalizationTypeNone;
        field.autocorrectionType = UITextAutocorrectionTypeNo;
        field.spellCheckingType = UITextSpellCheckingTypeNo;
        field.keyboardType = UIKeyboardTypeWebSearch;
        field.returnKeyType = UIReturnKeyGo;
        field.textAlignment = NSTextAlignmentNatural;
        field.enablesReturnKeyAutomatically = YES;
        field.tintColor = accent();
        field.delegate = self;
        [field addTarget:self action:@selector(edited) forControlEvents:UIControlEventEditingChanged];
        [entry addSubview:field];
        cancel = [K(UIButton) buttonWithType:UIButtonTypeSystem];
        [cancel setTitle:@"Cancel" forState:UIControlStateNormal];
        cancel.titleLabel.font = [K(UIFont) systemFontOfSize:17];
        [cancel addTarget:self action:@selector(stop) forControlEvents:UIControlEventTouchUpInside];
        cancel.alpha = 0;
        [self addSubview:cancel];
        self.tintColor = accent();
        menu.tintColor = again.tintColor = [K(UIColor) labelColor];
    }
    return self;
}

- (UIView *)tabsButton { return buttons[4]; }
- (void)back { [self.owner barBack]; }
- (void)forward { [self.owner barForward]; }
- (void)share { [self.owner barShare:buttons[2]]; }
- (void)book { [self.owner barBook]; }
- (void)tabs { [self.owner barTabs]; }
- (void)reload { [self.owner barReload]; }
- (void)tapped { [self.owner barTapped]; }
- (void)stop { [self.owner barCancelled]; }
- (void)edited { [self.owner barTyped:field.text ? field.text : @""]; }
- (void)panned:(UIPanGestureRecognizer *)g { [self.owner barSlides:g]; }
- (BOOL)textFieldShouldReturn:(UITextField *)f {
    if (trimmed(f.text).length) [self.owner barEntered:f.text];
    return NO;
}
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)g { return !typing; }
// The two buttons in the pill are not the address.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)t { return !KIND(g, UITapGestureRecognizer) || !KIND(t.view, UIControl); }

- (void)showTab:(Tab *)t before:(Tab *)a after:(Tab *)b count:(NSUInteger)n {
    [now showTab:t];
    [before showTab:a];
    [after showTab:b];
    before.hidden = !a;
    after.hidden = !b && t.isHome;
    bool loading = t.web && t.web.isLoading;
    if (loading != busy) {
        busy = loading;
        [again setImage:symbol(loading ? @"xmark" : @"arrow.clockwise", 16) forState:UIControlStateNormal];
        again.accessibilityLabel = loading ? @"Stop" : @"Reload";
    }
    again.hidden = t.isHome && !loading;
    buttons[0].enabled = t.web.canGoBack;
    buttons[1].enabled = t.web.canGoForward;
    buttons[2].enabled = !t.isHome;
    buttons[4].accessibilityLabel = n == 1 ? @"Tabs, 1 open" : TEXT(@"Tabs, %lu open", n);
}

- (void)startTyping:(NSString *)s {
    typing = true;
    field.text = s;
    entry.alpha = 1; // it lies exactly over the pill and grows from there
    [field becomeFirstResponder];
    if (s.length) later(0.02, ^{ if (self->typing) [self->field selectAll:nil]; });
}
- (void)stopTyping {
    typing = false;
    [field resignFirstResponder];
}

// A phone on its side and an iPad have one row, with two buttons before the address and three behind it.
- (bool)wide { return self.bounds.size.width >= 600; }
- (CGFloat)fullHeight { return self.wide ? 62 : 106; }
- (CGFloat)pillWidth { return self.wide ? least(self.bounds.size.width - 2 * (self.sides + 190), 640) : self.bounds.size.width - 2 * (24 + self.sides); }
- (CGFloat)step { return self.pillWidth + 10; }
- (CGFloat)smallHeight { return 26 + most(self.below - 12, 4); }

- (void)layoutSubviews {
    [super layoutSubviews];
    [self layoutParts];
}
- (void)layoutParts {
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height, s = within(self.shrink, 0, 1);
    if (w < 10) return;
    glass.frame = box(0, 0, w, h);
    edge.frame = box(0, 0, w, 0.5);
    strip.frame = box(0, 0, w, BAR_TYPING);
    CGFloat pw = self.pillWidth, size = 1 - 0.22 * s, y = 31 - 17 * s;
    Pill *all[] = { before, now, after };
    for (int i = 0; i < 3; i++) {
        all[i].bounds = box(0, 0, pw, BAR_PILL);
        all[i].center = (CGPoint){ w / 2 + (i - 1) * (pw + 10) + self.slide, y };
        all[i].transform = scaled(size, 0, 0);
        all[i].alpha = i == 1 ? 1 : self.wide ? within(size_of(self.slide) / 60, 0, 1) : within(1 - 2 * s, 0, 1);
        [all[i] setBackAlpha:within(1 - 1.4 * s, 0, 1)];
        [all[i] layoutSubviews];
    }
    menu.frame = box(0, 0, 46, BAR_PILL);
    again.frame = box(pw - 46, 0, 46, BAR_PILL);
    menu.alpha = again.alpha = within(1 - 2 * s, 0, 1);

    if (self.wide) {
        // Only as large as the buttons, so that the address between them can be touched.
        CGFloat inner = (w - pw) / 2, span = least(inner - self.sides, 230), a = inner - span, b = inner + pw;
        tools.frame = box(0, 6, w, 50);
        for (int i = 0; i < 2; i++) buttons[i].frame = box(a + i * span / 3, 0, span / 3, 50);
        for (int i = 2; i < 5; i++) buttons[i].frame = box(b + (i - 2) * span / 3, 0, span / 3, 50);
    } else {
        CGFloat room = (w - 2 * self.sides - 16) / 5;
        tools.frame = box(0, 56, w, 50);
        for (int i = 0; i < 5; i++) buttons[i].frame = box(self.sides + 8 + i * room, 0, room, 50);
    }

    CGFloat cw = [cancel sizeThatFits:(CGSize){ 200, BAR_PILL }].width + 8;
    if (typing) {
        CGFloat l = 16 + self.sides;
        entry.frame = box(l, 8, w - 2 * l - cw - 6, BAR_PILL);
        cancel.frame = box(w - l - cw + 4, 8, cw, BAR_PILL);
    } else {
        entry.frame = box((w - pw) / 2, 8, pw, BAR_PILL);
        cancel.frame = box(w + 10, 8, cw, BAR_PILL);
    }
    field.frame = box(14, 0, entry.bounds.size.width - 20, BAR_PILL);
    entry.alpha = cancel.alpha = typing ? 1 : 0;
    strip.alpha = typing ? 0 : 1;
    tools.alpha = typing ? 0 : within(1 - 2 * s, 0, 1);
}
@end
