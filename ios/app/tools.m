// Small helpers for pictures, movement and addresses.
#import "app.h"

UIColor *colour(int light, int dark) {
    return [K(UIColor) colorWithDynamicProvider:^UIColor *(UITraitCollection *t) {
        int c = t.userInterfaceStyle == UIUserInterfaceStyleDark ? dark : light;
        return [K(UIColor) colorWithRed:(c >> 16 & 255) / 255.0 green:(c >> 8 & 255) / 255.0 blue:(c & 255) / 255.0 alpha:1];
    }];
}
UIColor *accent(void) {
    static UIColor *red;
    if (!red) red = colour(0xb3131f, 0xff6a6d);
    return red;
}

// `name` may list several symbols with "|" between them: the first that this version of iOS knows is taken.
UIImage *symbol(NSString *name, CGFloat size) {
    UIImageConfiguration *how = [K(UIImageSymbolConfiguration) configurationWithPointSize:size weight:UIImageSymbolWeightMedium];
    for (NSString *one in [name componentsSeparatedByString:@"|"]) {
        UIImage *i = [K(UIImage) systemImageNamed:one withConfiguration:how];
        if (i) return i;
    }
    return nil;
}

UIButton *pictureButton(NSString *name, CGFloat size, NSString *label) {
    UIButton *b = [K(UIButton) buttonWithType:UIButtonTypeSystem];
    [b setImage:symbol(name, size) forState:UIControlStateNormal];
    b.accessibilityLabel = label;
    return b;
}

// Apple's constants and functions are looked up by name as well, so that no guess about where they live can stop the app.
extern void *dlsym(void *, const char *);
NSString *constant(const char *name, NSString *otherwise) {
    void *p = dlsym((void *)-2, name);
    return p ? (__bridge NSString *)*(void **)p : otherwise;
}
NSData *jpeg(UIImage *i) {
    NSData *(*f)(UIImage *, CGFloat) = dlsym((void *)-2, "UIImageJPEGRepresentation");
    return f && i ? f(i, 0.6) : nil;
}
static bool still(void) {
    BOOL (*f)(void) = dlsym((void *)-2, "UIAccessibilityIsReduceMotionEnabled");
    return f && f();
}

void later(double seconds, void (^then)(void)) {
    if (seconds <= 0) dispatch_async(MAIN_QUEUE, then);
    else dispatch_after(dispatch_time(0, (int64_t)(seconds * 1e9)), MAIN_QUEUE, then);
}

void spring(double seconds, CGFloat push, void (^moves)(void), void (^done)(void)) {
    if (still()) {
        moves();
        if (done) later(0, done);
        return;
    }
    [K(UIView) animateWithDuration:seconds delay:0 usingSpringWithDamping:0.88 initialSpringVelocity:push
        options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
        animations:moves completion:^(BOOL finished) { if (done) done(); }];
}

void fade(double seconds, void (^moves)(void), void (^done)(void)) {
    [K(UIView) animateWithDuration:seconds delay:0 options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
        animations:moves completion:^(BOOL finished) { if (done) done(); }];
}

void tick(void) {
    static UIImpactFeedbackGenerator *light;
    if (!light) light = [MAKE(UIImpactFeedbackGenerator) initWithStyle:UIImpactFeedbackStyleLight];
    [light impactOccurred];
}

// ---- words and addresses

NSString *trimmed(NSString *s) { return [s stringByTrimmingCharactersInSet:[K(NSCharacterSet) whitespaceAndNewlineCharacterSet]]; }
NSString *encoded(NSString *s) { return [s stringByAddingPercentEncodingWithAllowedCharacters:[K(NSCharacterSet) alphanumericCharacterSet]]; }
bool isWeb(NSURL *u) { return [u.scheme.lowercaseString isEqualToString:@"http"] || [u.scheme.lowercaseString isEqualToString:@"https"]; }
bool isOwn(NSURL *u) { return [u.absoluteString isEqualToString:HOME] || [u.absoluteString hasPrefix:HOME @"/"]; }

NSString *isoHost(NSURL *u) {
    NSString *h = u.host.lowercaseString;
    return h ? h : @"";
}

NSString *siteName(NSURL *u) {
    NSString *h = isoHost(u);
    if ([h hasPrefix:@"www."] && h.length > 4) h = [h substringFromIndex:4];
    return h.length ? h : u.absoluteString;
}

NSString *searchWords(NSURL *u) {
    if (!isOwn(u) || !u.query) return nil;
    NSString *q = [@"&" stringByAppendingString:u.query];
    NSRange at = [q rangeOfString:@"&q="];
    if (at.location == NSNotFound) return nil;
    q = [q substringFromIndex:at.location + 3];
    at = [q rangeOfString:@"&"];
    if (at.location != NSNotFound) q = [q substringToIndex:at.location];
    q = [q stringByReplacingOccurrencesOfString:@"+" withString:@" "].stringByRemovingPercentEncoding;
    return q.length ? q : nil;
}

static bool onlyDigits(NSString *s) {
    for (NSUInteger i = 0; i < s.length; i++) {
        unsigned short c = [s characterAtIndex:i];
        if (c < '0' || c > '9') return false;
    }
    return s.length > 0;
}

// Text that ends like a file is a search, not a site.
static bool isFileEnding(NSString *s) {
    return [@" js ts json txt pdf exe html htm php css cpp dll png jpg jpeg gif mp3 mp4 xml yml yaml docx xlsx csv toml " containsString:TEXT(@" %@ ", s)];
}

NSURL *addressFor(NSString *typed, bool *guessed) {
    NSString *s = trimmed(typed), *low = s.lowercaseString;
    *guessed = false;
    if (!s.length) return nil;
    bool oneWord = [s rangeOfCharacterFromSet:[K(NSCharacterSet) whitespaceAndNewlineCharacterSet]].location == NSNotFound;
    if (oneWord) {
        if ([low hasPrefix:@"http://"] || [low hasPrefix:@"https://"]) {
            NSURL *u = [K(NSURL) URLWithString:s];
            if (u.host.length) return u;
        } else {
            NSUInteger end = [s rangeOfCharacterFromSet:[K(NSCharacterSet) characterSetWithCharactersInString:@"/?#"]].location;
            NSString *place = end == NSNotFound ? low : [low substringToIndex:end];
            NSArray *port = [place componentsSeparatedByString:@":"];
            NSString *host = port[0];
            NSArray *parts = [host componentsSeparatedByString:@"."];
            NSString *last = parts[parts.count - 1];
            bool portGood = port.count == 1 || (port.count == 2 && onlyDigits(port[1]));
            bool numbers = parts.count == 4;
            for (NSString *p in parts) if (!onlyDigits(p) || p.length > 3) numbers = false;
            bool local = [host isEqualToString:@"localhost"] || numbers || [last isEqualToString:@"local"];
            bool name = parts.count > 1 && last.length > 1 && !onlyDigits(last) && (end != NSNotFound || !isFileEnding(last)) && ![host containsString:@"@"];
            for (NSString *p in parts) if (!p.length) name = false;
            if (portGood && (local || name)) {
                NSURL *u = [K(NSURL) URLWithString:[(local ? @"http://" : @"https://") stringByAppendingString:s]];
                if (u.host.length) {
                    *guessed = !local;
                    return u;
                }
            }
        }
    }
    return [K(NSURL) URLWithString:[HOME @"/search?q=" stringByAppendingString:encoded(s)]];
}
