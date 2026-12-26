// What the files of the app share.
#pragma once
#import "apple.h"
#import "system.h"

#define PORT 8866
#define HOME @"http://127.0.0.1:8866"

#ifdef CHECK // build.sh compiles everything once like this, so that every class method is looked up in its own class
#undef K
#define K(T) T
#define KIND(x, T) [(x) isKindOfClass:[T class]]
#else
#define KIND(x, T) [(x) isKindOfClass:K(T)]
#endif
#define MAKE(T) ((T *)[K(T) alloc])
#define LIST(...) ({ const id things_[] = { __VA_ARGS__ }; (NSArray *)[K(NSArray) arrayWithObjects:things_ count:sizeof things_ / sizeof *things_]; })
#define TEXT(...) ((NSString *)[K(NSString) stringWithFormat:__VA_ARGS__])
#define NUMBER(x) ((NSNumber *)[K(NSNumber) numberWithDouble:(x)])

// ---- small helpers (tools.m)

static inline CGRect box(CGFloat x, CGFloat y, CGFloat w, CGFloat h) { return (CGRect){ { x, y }, { w, h } }; }
static inline CGFloat within(CGFloat x, CGFloat low, CGFloat high) { return x < low ? low : x > high ? high : x; }
static inline CGFloat most(CGFloat a, CGFloat b) { return a > b ? a : b; }
static inline CGFloat least(CGFloat a, CGFloat b) { return a < b ? a : b; }
static inline CGFloat size_of(CGFloat x) { return x < 0 ? -x : x; }
static inline CGAffineTransform moved(CGFloat x, CGFloat y) { return (CGAffineTransform){ 1, 0, 0, 1, x, y }; }
static inline CGAffineTransform scaled(CGFloat by, CGFloat x, CGFloat y) { return (CGAffineTransform){ by, 0, 0, by, x, y }; }

UIColor *colour(int light, int dark);
UIColor *accent(void);
UIImage *symbol(NSString *name, CGFloat size);
UIButton *pictureButton(NSString *name, CGFloat size, NSString *label);
NSString *constant(const char *name, NSString *otherwise);
NSData *jpeg(UIImage *i);
#define SMOOTH constant("kCACornerCurveContinuous", @"continuous")
void later(double seconds, void (^then)(void));
// Moves like a spring, and at once when the person has switched moving pictures off.
void spring(double seconds, CGFloat push, void (^moves)(void), void (^done)(void));
void fade(double seconds, void (^moves)(void), void (^done)(void));
void tick(void);
NSString *trimmed(NSString *s);
NSString *encoded(NSString *s);
NSString *siteName(NSURL *u);
bool isWeb(NSURL *u);
bool isOwn(NSURL *u);
NSString *searchWords(NSURL *u);       // the words of one of our own searches, or nil
NSURL *addressFor(NSString *typed, bool *guessed);  // what to open for typed text
NSString *isoHost(NSURL *u);

// ---- the search server (server.m)

void serverCheck(void);                // starts it, or starts it again when iOS took its socket away
void serverClose(void (^done)(void));

// ---- what is remembered (store.m)

bool keepsAdsOut(void), keepsTrackersOut(void);
void setKeepsAdsOut(bool), setKeepsTrackersOut(bool);
double videoSpeed(void);
void setVideoSpeed(double);
NSString *speedName(double);
extern const double SPEEDS[];
extern const int SPEED_COUNT;
bool isAllowed(NSString *host);        // the person lets this site show ads
void setAllowed(NSString *host, bool);
NSArray *allowedHosts(void);

NSArray *bookmarks(void);              // each has "url" and "title"
bool isBookmarked(NSURL *u);
void addBookmark(NSURL *u, NSString *title);
void removeBookmark(NSString *url);
NSArray *visits(void);                 // each has "url", "title" and "time", the newest first
void addVisit(NSURL *u, NSString *title);
void removeVisit(NSString *url);
void forgetVisits(void);
NSDictionary *savedTabs(void);
void saveTabs(NSArray *tabs, NSInteger current);

UIImage *picture(NSString *key);       // a tab's page, from memory only
void loadPicture(NSString *key, void (^then)(UIImage *));
void savePicture(NSString *key, UIImage *image, bool toDisk);
void dropPicture(NSString *key);
void dropPicturesExcept(NSSet *keys);
UIImage *siteIcon(NSString *host);
void loadSiteIcon(NSString *host, NSString *address, bool toDisk, void (^then)(UIImage *));

// ---- ads (shield.m)

@protocol ShieldUser
- (void)listsArrived;
@end
void shieldStart(id<ShieldUser> user); // `user` hears when the lists are ready
NSArray *shieldLists(void);            // the WKContentRuleLists that are switched on and ready
NSString *siteScript(NSString *host);
NSString *shieldState(void);           // what to say while they are not ready, otherwise nil
NSString *speedScript(void);           // starts the speed control in a page, or changes its speed

// ---- one tab (tab.m)

@class Tab;
@protocol TabOwner <NSObject>
- (void)tabChanged:(Tab *)t;
- (void)tab:(Tab *)t opens:(Tab *)fresh behind:(BOOL)behind;
- (void)tabCloses:(Tab *)t;
- (void)tabStarts:(Tab *)t;            // a new page begins
- (void)tab:(Tab *)t drags:(UIPanGestureRecognizer *)g;
- (void)tabIsAtTop:(Tab *)t;
- (BOOL)isShowing:(Tab *)t;
- (BOOL)present:(UIViewController *)c from:(UIView *)view;  // NO when something else is in the way
- (void)say:(NSString *)words;
@end

@interface Tab : NSObject <WKNavigationDelegate, WKUIDelegate, UIScrollViewDelegate>
@property (nonatomic, weak) id<TabOwner> owner;
@property (nonatomic, copy) NSString *key;
@property (nonatomic) bool secret;     // a private tab
@property (nonatomic, strong) WKWebView *web;  // nil while the tab sleeps
@property (nonatomic, strong) NSURL *address;
@property (nonatomic, copy) NSString *title;
@property (nonatomic) double seen;     // when it was last on the screen
@property (nonatomic) bool stale;      // settings changed since it was loaded
@property (nonatomic) bool desktop;
@property (nonatomic, readonly) bool failed;
+ (Tab *)tabSecret:(bool)secret;
+ (Tab *)tabFromRecord:(NSDictionary *)r;
- (NSDictionary *)record;
- (void)wake;
- (void)sleep;
- (void)end;
- (void)open:(NSURL *)u guessed:(bool)guessed;
- (void)reload;
- (void)relist;                        // the ad blocker or the video speed changed
- (void)applySpeed;
- (void)setDesktopSite:(bool)on;
- (void)takePicture:(void (^)(UIImage *))then;
- (NSString *)name;                    // for lists and cards
- (bool)isHome;
- (NSString *)host;
@end
void forgetSecretStore(void);

// ---- the bottom bar (bar.m)

@class Bar;
@protocol BarOwner <NSObject>
- (void)barBack;
- (void)barForward;
- (void)barShare:(UIView *)from;
- (void)barBook;
- (void)barTabs;
- (void)barReload;
- (void)barTapped;                     // the address
- (void)barCancelled;
- (void)barTyped:(NSString *)s;
- (void)barEntered:(NSString *)s;
- (void)barSlides:(UIPanGestureRecognizer *)g;
- (UIMenu *)pageMenu;
- (UIMenu *)tabsMenu;
- (UIMenu *)listMenu:(BOOL)forward;
@end

#define BAR_PILL 46.0
#define BAR_TYPING 62.0

@interface Pill : UIView
- (void)showTab:(Tab *)t;              // nil: the place where a new tab will be
@end

@interface Bar : UIView <UITextFieldDelegate, UIGestureRecognizerDelegate>
@property (nonatomic, weak) id<BarOwner> owner;
@property (nonatomic) CGFloat shrink;  // 0: whole, 1: only the site's name
@property (nonatomic) CGFloat slide;   // how far the pills are pulled sideways
@property (nonatomic) CGFloat below;   // the home indicator's strip
@property (nonatomic) CGFloat sides;   // what a notch takes away in landscape
@property (nonatomic, readonly) bool typing;
@property (nonatomic, readonly) UITextField *field;
@property (nonatomic, readonly) UIView *tabsButton;
- (void)showTab:(Tab *)t before:(Tab *)a after:(Tab *)b count:(NSUInteger)n;
- (void)startTyping:(NSString *)s;
- (void)stopTyping;
- (void)layoutParts;
- (CGFloat)step;                       // from one pill to the next
- (CGFloat)fullHeight;                 // without the home indicator's strip
- (CGFloat)smallHeight;                // what can be seen of it when shrunk
@end

// ---- all tabs at once (overview.m)

@class Overview;
@protocol OverviewOwner <NSObject>
- (void)overviewPicks:(Tab *)t;
- (void)overviewCloses:(Tab *)t;
- (void)overviewAdds;
- (void)overviewDone;
- (void)overviewSwitches:(BOOL)secret;
- (void)overviewMoves:(Tab *)t to:(NSInteger)place;
- (UIMenu *)overviewMenu;
@end

@interface Overview : UIView <UIScrollViewDelegate, UIGestureRecognizerDelegate>
@property (nonatomic, weak) id<OverviewOwner> owner;
@property (nonatomic, readonly) UIView *panel;
- (void)showTabs:(NSArray *)tabs current:(Tab *)t secret:(BOOL)secret count:(NSUInteger)normal;
- (void)slideTo:(NSArray *)tabs current:(Tab *)t secret:(BOOL)secret count:(NSUInteger)normal;
- (void)reveal:(Tab *)t;               // scrolls so that its card can be seen
- (CGRect)pictureFrame:(Tab *)t;       // where its page is, in this view
- (void)hidePictureOf:(Tab *)t;        // while a copy of it flies; nil shows all again
- (void)pictureArrived:(Tab *)t;
- (void)appear:(CGFloat)amount;        // 0: the other cards are small and clear
- (void)animateChanges;                // the cards move to their new places
- (void)layoutParts;
@end

// ---- lists (list.m)

@interface Row : NSObject
@property (nonatomic, copy) NSString *title, *detail, *picture, *side, *host;
@property (nonatomic, strong) UIImage *image;
@property (nonatomic) bool isSwitch, on, more, checked, strong;
@property (nonatomic, strong) UIMenu *menu;
@property (nonatomic, copy) void (^picked)(void);
@property (nonatomic, copy) void (^turned)(bool on);
@property (nonatomic, copy) void (^deleted)(void);
@end
Row *row(NSString *picture, NSString *title, NSString *detail, void (^picked)(void));

@interface Group : NSObject
@property (nonatomic, copy) NSString *title, *note;
@property (nonatomic, strong) NSArray *rows;
@end
Group *group(NSString *title, NSString *note, NSArray *rows);

// A table made of groups. `make` is asked again after every change.
@interface Rows : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, copy) NSArray *(^make)(void);
@property (nonatomic, copy) NSString *nothing;  // said when there are no rows
@property (nonatomic) bool plain;
@property (nonatomic, copy) void (^dragged)(void);
@property (nonatomic, readonly) UITableView *table;
- (void)refresh;
@end

// ---- sheets (sheets.m)

@protocol SheetOwner <NSObject>
- (void)sheetOpens:(NSURL *)u;
- (void)adBlockerChanged;
- (void)speedChanged;
- (void)dataCleared;
@end
UIViewController *bookSheet(id<SheetOwner> owner);
UIViewController *settingsSheet(id<SheetOwner> owner);
NSArray *suggestions(NSString *typed, NSArray *words, NSArray *tabs, bool secret, void (^openURL)(NSURL *), void (^search)(NSString *), void (^showTab)(Tab *));

// ---- the window (browser.m)

@interface Browser : UIViewController <TabOwner, BarOwner, OverviewOwner, SheetOwner, ShieldUser>
- (void)leaving;                       // the app goes to the background
@end
