// Tables made of simple rows, for settings, bookmarks, history and suggestions.
#import "app.h"

@implementation Row
@end
@implementation Group
@end

Row *row(NSString *picture, NSString *title, NSString *detail, void (^picked)(void)) {
    Row *r = [[Row alloc] init];
    r.picture = picture;
    r.title = title;
    r.detail = detail;
    r.picked = picked;
    return r;
}
Group *group(NSString *title, NSString *note, NSArray *rows) {
    Group *g = [[Group alloc] init];
    g.title = title;
    g.note = note;
    g.rows = rows;
    return g;
}

@implementation Rows {
    UITableView *table;
    UILabel *empty;
    NSArray *groups;
}
@synthesize table;

- (void)viewDidLoad {
    [super viewDidLoad];
    table = [MAKE(UITableView) initWithFrame:self.view.bounds style:self.plain ? UITableViewStylePlain : UITableViewStyleInsetGrouped];
    table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    table.dataSource = self;
    table.delegate = self;
    table.keyboardDismissMode = UIScrollViewKeyboardDismissModeNone;
    if (self.plain) table.backgroundColor = [K(UIColor) systemBackgroundColor];
    [self.view addSubview:table];
    empty = [MAKE(UILabel) initWithFrame:box(0, 0, 10, 10)];
    empty.textAlignment = NSTextAlignmentCenter;
    empty.numberOfLines = 0;
    empty.textColor = [K(UIColor) secondaryLabelColor];
    empty.text = self.nothing;
    [self.view addSubview:empty];
    self.view.tintColor = accent();
    [self refresh];
}
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat w = self.view.bounds.size.width, h = self.view.bounds.size.height;
    empty.frame = box(40, h * 0.3, w - 80, 80);
}
- (void)viewWillAppear:(BOOL)a {
    [super viewWillAppear:a];
    [self refresh];
}
- (void)refresh {
    if (!table) return;
    groups = self.make ? self.make() : LIST();
    NSUInteger n = 0;
    for (Group *g in groups) n += g.rows.count;
    empty.hidden = n > 0 || !self.nothing;
    [table reloadData];
}

- (Row *)at:(NSIndexPath *)p {
    if (p.section >= (NSInteger)groups.count) return nil;
    NSArray *rows = [(Group *)groups[p.section] rows];
    return p.row < (NSInteger)rows.count ? rows[p.row] : nil;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)t { return groups.count; }
- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return [(Group *)groups[s] rows].count; }
- (NSString *)tableView:(UITableView *)t titleForHeaderInSection:(NSInteger)s { return [(Group *)groups[s] title]; }
- (NSString *)tableView:(UITableView *)t titleForFooterInSection:(NSInteger)s { return [(Group *)groups[s] note]; }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)p {
    Row *r = [self at:p];
    NSString *kind = r.isSwitch ? @"switch" : r.menu ? @"menu" : r.side ? @"side" : r.detail ? @"detail" : @"row";
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:kind];
    if (!c) c = [MAKE(UITableViewCell) initWithStyle:r.side ? UITableViewCellStyleValue1 : r.detail ? UITableViewCellStyleSubtitle : UITableViewCellStyleDefault reuseIdentifier:kind];
    c.textLabel.text = r.title;
    c.textLabel.textColor = r.strong ? accent() : [K(UIColor) labelColor];
    c.detailTextLabel.text = r.side ? r.side : r.detail;
    c.detailTextLabel.textColor = [K(UIColor) secondaryLabelColor];
    c.imageView.image = r.image ? r.image : r.picture ? symbol(r.picture, 17) : nil;
    c.imageView.tintColor = accent();
    static NSInteger turn;
    NSInteger mine = c.tag = ++turn;
    if (r.host.length && !r.image) loadSiteIcon(r.host, @"", true, ^(UIImage *i) {
        r.image = [i imageByPreparingThumbnailOfSize:(CGSize){ 22, 22 }];
        if (c.tag == mine) c.imageView.image = r.image;
    });
    c.accessoryType = r.more ? UITableViewCellAccessoryDisclosureIndicator : r.checked ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    c.accessoryView = nil;
    c.selectionStyle = r.picked ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;
    if (r.isSwitch) {
        UISwitch *s = [MAKE(UISwitch) initWithFrame:box(0, 0, 51, 31)];
        s.on = r.on;
        s.onTintColor = accent();
        s.accessibilityLabel = r.title;
        [s addTarget:self action:@selector(turned:) forControlEvents:UIControlEventValueChanged];
        s.tag = p.section * 1000 + p.row;
        c.accessoryView = s;
    } else if (r.menu) {
        UIButton *b = [K(UIButton) buttonWithType:UIButtonTypeSystem];
        [b setTitle:TEXT(@"%@ ", r.side) forState:UIControlStateNormal];
        [b setImage:symbol(@"chevron.up.chevron.down", 12) forState:UIControlStateNormal];
        b.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft; // the arrows come after the words
        b.menu = r.menu;
        b.showsMenuAsPrimaryAction = YES;
        b.titleLabel.font = [K(UIFont) systemFontOfSize:17];
        CGSize s = [b sizeThatFits:(CGSize){ 200, 44 }];
        b.frame = box(0, 0, s.width + 8, 44);
        b.accessibilityLabel = TEXT(@"%@, %@", r.title, r.side);
        c.accessoryView = b;
        c.detailTextLabel.text = nil;
    }
    return c;
}
- (void)turned:(UISwitch *)s {
    NSInteger g = s.tag / 1000, i = s.tag % 1000;
    NSArray *rows = g < (NSInteger)groups.count ? [(Group *)groups[g] rows] : nil;
    Row *r = i < (NSInteger)rows.count ? rows[i] : nil;
    r.on = s.isOn;
    if (r.turned) r.turned(s.isOn);
}
- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)p {
    [t deselectRowAtIndexPath:p animated:YES];
    Row *r = [self at:p];
    if (r.picked) r.picked();
}
- (BOOL)tableView:(UITableView *)t canEditRowAtIndexPath:(NSIndexPath *)p { return [self at:p].deleted != nil; }
- (void)tableView:(UITableView *)t commitEditingStyle:(UITableViewCellEditingStyle)e forRowAtIndexPath:(NSIndexPath *)p {
    Row *r = [self at:p];
    if (e != UITableViewCellEditingStyleDelete || !r.deleted) return;
    r.deleted();
    [self refresh];
}
- (void)scrollViewWillBeginDragging:(UIScrollView *)s { if (self.dragged) self.dragged(); }
@end
