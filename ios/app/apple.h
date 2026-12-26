// The parts of Apple's frameworks that the app uses. Written by make_header.py, do not edit.
// With this and the .tbd files next to it, the app can be built without a Mac.
#pragma once
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-synthesis"

typedef bool BOOL;
#define YES __objc_yes
#define NO __objc_no
#define nil ((id)0)
typedef long NSInteger;
typedef unsigned long NSUInteger;
typedef double CGFloat;
typedef double NSTimeInterval;
typedef struct { CGFloat x, y; } CGPoint;
typedef struct { CGFloat width, height; } CGSize;
typedef struct { CGPoint origin; CGSize size; } CGRect;
typedef struct { NSUInteger location, length; } NSRange;
typedef struct { CGFloat a, b, c, d, tx, ty; } CGAffineTransform;
typedef struct { CGFloat top, left, bottom, right; } UIEdgeInsets;
typedef struct { CGFloat top, leading, bottom, trailing; } NSDirectionalEdgeInsets;
typedef struct { CGFloat horizontal, vertical; } UIOffset;
typedef struct __SecTrust *SecTrustRef;
typedef NSUInteger WKDataDetectorTypes;
struct CGColor; struct CGImage; struct CGPath; struct CGContext;
#define NSUIntegerMax (~0UL)
#define NSNotFound 0x7fffffffffffffffL
typedef struct { unsigned long state; id __unsafe_unretained *itemsPtr; unsigned long *mutationsPtr; unsigned long extra[5]; } NSFastEnumerationState;

typedef unsigned CAAutoresizingMask;
typedef NSUInteger NSDataReadingOptions;
typedef NSUInteger NSDataWritingOptions;
typedef NSUInteger NSDateFormatterStyle; enum : NSDateFormatterStyle { NSDateFormatterNoStyle = 0, NSDateFormatterFullStyle = 4 };
typedef NSUInteger NSJSONReadingOptions;
typedef NSUInteger NSKeyValueObservingOptions;
typedef NSInteger NSLineBreakMode; enum : NSLineBreakMode { NSLineBreakByTruncatingMiddle = 5 };
typedef NSUInteger NSPropertyListFormat; enum : NSPropertyListFormat { NSPropertyListBinaryFormat_v1_0 = 200 };
typedef NSUInteger NSPropertyListMutabilityOptions; enum : NSPropertyListMutabilityOptions { NSPropertyListImmutable = 0 };
typedef NSInteger NSQualityOfService; enum : NSQualityOfService { NSQualityOfServiceUserInitiated = 0x19 };
typedef NSUInteger NSSearchPathDirectory; enum : NSSearchPathDirectory { NSDocumentDirectory = 9, NSCachesDirectory = 13, NSApplicationSupportDirectory = 14 };
typedef NSUInteger NSSearchPathDomainMask; enum : NSSearchPathDomainMask { NSUserDomainMask = 1 };
typedef NSUInteger NSStringCompareOptions;
typedef NSInteger NSTextAlignment; enum : NSTextAlignment { NSTextAlignmentNatural = 4, NSTextAlignmentCenter = 1 };
typedef NSUInteger NSURLCredentialPersistence; enum : NSURLCredentialPersistence { NSURLCredentialPersistenceForSession = 1 };
typedef NSInteger NSURLSessionAuthChallengeDisposition; enum : NSURLSessionAuthChallengeDisposition { NSURLSessionAuthChallengeUseCredential = 0, NSURLSessionAuthChallengePerformDefaultHandling = 1, NSURLSessionAuthChallengeCancelAuthenticationChallenge = 2 };
typedef NSInteger NSURLSessionTaskState;
typedef NSInteger UIAlertActionStyle; enum : UIAlertActionStyle { UIAlertActionStyleDefault = 0, UIAlertActionStyleCancel = 1, UIAlertActionStyleDestructive = 2 };
typedef NSInteger UIAlertControllerStyle; enum : UIAlertControllerStyle { UIAlertControllerStyleAlert = 1 };
typedef NSInteger UIBarButtonItemStyle;
typedef NSInteger UIBarButtonSystemItem; enum : UIBarButtonSystemItem { UIBarButtonSystemItemDone = 0 };
typedef NSInteger UIBlurEffectStyle; enum : UIBlurEffectStyle { UIBlurEffectStyleSystemThickMaterial = 9, UIBlurEffectStyleSystemChromeMaterial = 10 };
typedef NSInteger UIButtonConfigurationIndicator;
typedef NSInteger UIButtonType; enum : UIButtonType { UIButtonTypeSystem = 1 };
typedef NSInteger UIContextMenuConfigurationElementOrder; enum : UIContextMenuConfigurationElementOrder { UIContextMenuConfigurationElementOrderFixed = 2 };
typedef NSUInteger UIControlEvents; enum : UIControlEvents { UIControlEventTouchUpInside = 1<<6, UIControlEventValueChanged = 1<<12, UIControlEventEditingChanged = 1<<17 };
typedef NSUInteger UIControlState; enum : UIControlState { UIControlStateNormal = 0 };
typedef NSInteger UIGestureRecognizerState; enum : UIGestureRecognizerState { UIGestureRecognizerStateBegan = 1, UIGestureRecognizerStateChanged = 2, UIGestureRecognizerStateEnded = 3 };
typedef NSInteger UIImageSymbolScale;
typedef NSInteger UIImageSymbolWeight; enum : UIImageSymbolWeight { UIImageSymbolWeightMedium = 5 };
typedef NSInteger UIImpactFeedbackStyle; enum : UIImpactFeedbackStyle { UIImpactFeedbackStyleLight = 0 };
typedef NSInteger UIKeyboardType; enum : UIKeyboardType { UIKeyboardTypeWebSearch = 10 };
typedef NSUInteger UIMenuElementAttributes; enum : UIMenuElementAttributes { UIMenuElementAttributesDestructive = 1<<1 };
typedef NSInteger UIMenuElementState; enum : UIMenuElementState { UIMenuElementStateOff = 0, UIMenuElementStateOn = 1 };
typedef NSUInteger UIMenuOptions; enum : UIMenuOptions { UIMenuOptionsDisplayInline = 1<<0 };
typedef NSInteger UINavigationItemStyle;
typedef NSUInteger UIRectEdge; enum : UIRectEdge { UIRectEdgeTop = 1<<0, UIRectEdgeLeft = 1<<1, UIRectEdgeBottom = 1<<2, UIRectEdgeRight = 1<<3, UIRectEdgeAll = UIRectEdgeTop|UIRectEdgeLeft|UIRectEdgeBottom|UIRectEdgeRight };
typedef NSInteger UIReturnKeyType; enum : UIReturnKeyType { UIReturnKeyGo = 1 };
typedef NSInteger UIScrollViewContentInsetAdjustmentBehavior; enum : UIScrollViewContentInsetAdjustmentBehavior { UIScrollViewContentInsetAdjustmentNever = 2 };
typedef NSInteger UIScrollViewKeyboardDismissMode; enum : UIScrollViewKeyboardDismissMode { UIScrollViewKeyboardDismissModeNone = 0 };
typedef NSInteger UISemanticContentAttribute; enum : UISemanticContentAttribute { UISemanticContentAttributeForceRightToLeft = 4 };
typedef NSInteger UIStatusBarStyle; enum : UIStatusBarStyle { UIStatusBarStyleDefault = 0, UIStatusBarStyleLightContent = 1, UIStatusBarStyleDarkContent = 3 };
typedef NSInteger UISwitchStyle;
typedef NSInteger UITableViewCellAccessoryType; enum : UITableViewCellAccessoryType { UITableViewCellAccessoryNone = 0, UITableViewCellAccessoryDisclosureIndicator = 1, UITableViewCellAccessoryCheckmark = 3 };
typedef NSInteger UITableViewCellEditingStyle; enum : UITableViewCellEditingStyle { UITableViewCellEditingStyleDelete = 1 };
typedef NSInteger UITableViewCellSelectionStyle; enum : UITableViewCellSelectionStyle { UITableViewCellSelectionStyleNone = 0, UITableViewCellSelectionStyleDefault = 3 };
typedef NSInteger UITableViewCellStyle; enum : UITableViewCellStyle { UITableViewCellStyleDefault = 0, UITableViewCellStyleValue1 = 1, UITableViewCellStyleSubtitle = 3 };
typedef NSInteger UITableViewStyle; enum : UITableViewStyle { UITableViewStylePlain = 0, UITableViewStyleInsetGrouped = 2 };
typedef NSInteger UITextAutocapitalizationType; enum : UITextAutocapitalizationType { UITextAutocapitalizationTypeNone = 0 };
typedef NSInteger UITextAutocorrectionType; enum : UITextAutocorrectionType { UITextAutocorrectionTypeNo = 1 };
typedef NSInteger UITextFieldViewMode; enum : UITextFieldViewMode { UITextFieldViewModeWhileEditing = 1 };
typedef NSInteger UITextSpellCheckingType; enum : UITextSpellCheckingType { UITextSpellCheckingTypeNo = 1 };
typedef NSInteger UIUserInterfaceIdiom; enum : UIUserInterfaceIdiom { UIUserInterfaceIdiomPad = 1 };
typedef NSInteger UIUserInterfaceStyle; enum : UIUserInterfaceStyle { UIUserInterfaceStyleUnspecified = 0, UIUserInterfaceStyleDark = 2 };
typedef NSUInteger UIViewAnimationOptions; enum : UIViewAnimationOptions { UIViewAnimationOptionAllowUserInteraction = 1<<1, UIViewAnimationOptionBeginFromCurrentState = 1<<2 };
typedef NSUInteger UIViewAutoresizing; enum : UIViewAutoresizing { UIViewAutoresizingFlexibleWidth = 1<<1, UIViewAutoresizingFlexibleHeight = 1<<4 };
typedef NSInteger UIViewContentMode; enum : UIViewContentMode { UIViewContentModeScaleAspectFit = 1, UIViewContentModeCenter = 4 };
typedef NSUInteger WKAudiovisualMediaTypes; enum : WKAudiovisualMediaTypes { WKAudiovisualMediaTypeAudio = 1 << 0,
    WKAudiovisualMediaTypeVideo = 1 << 1,
    WKAudiovisualMediaTypeAll = NSUIntegerMax };
typedef NSInteger WKContentMode; enum : WKContentMode { WKContentModeRecommended = 0, WKContentModeMobile = WKContentModeRecommended + 1, WKContentModeDesktop = WKContentModeMobile + 1 };
typedef NSInteger WKNavigationActionPolicy; enum : WKNavigationActionPolicy { WKNavigationActionPolicyCancel = 0, WKNavigationActionPolicyAllow = WKNavigationActionPolicyCancel + 1, WKNavigationActionPolicyDownload = WKNavigationActionPolicyAllow + 1 };
typedef NSInteger WKNavigationResponsePolicy; enum : WKNavigationResponsePolicy { WKNavigationResponsePolicyCancel = 0, WKNavigationResponsePolicyAllow = WKNavigationResponsePolicyCancel + 1, WKNavigationResponsePolicyDownload = WKNavigationResponsePolicyAllow + 1 };
typedef NSInteger WKNavigationType; enum : WKNavigationType { WKNavigationTypeLinkActivated = 0 };
typedef NSInteger WKUserScriptInjectionTime; enum : WKUserScriptInjectionTime { WKUserScriptInjectionTimeAtDocumentStart = 0, WKUserScriptInjectionTimeAtDocumentEnd = WKUserScriptInjectionTimeAtDocumentStart + 1 };

@class CALayer, NSArray, NSBundle, NSCache, NSCharacterSet, NSData, NSDate, NSDateFormatter, NSDictionary, NSError, NSFileManager, NSFormatter, NSHTTPURLResponse, NSIndexPath, NSJSONSerialization, NSMutableArray, NSMutableDictionary, NSMutableSet, NSNotification, NSNotificationCenter, NSNumber, NSObject, NSProgress, NSPropertyListSerialization, NSSet, NSString, NSThread, NSURL, NSURLAuthenticationChallenge, NSURLCredential, NSURLProtectionSpace, NSURLRequest, NSURLResponse, NSURLSession, NSURLSessionConfiguration, NSURLSessionDataTask, NSURLSessionTask, NSUUID, NSUserDefaults, NSValue, UIAction, UIActivityViewController, UIAlertAction, UIAlertController, UIApplication, UIBackgroundConfiguration, UIBarButtonItem, UIBarItem, UIBlurEffect, UIButton, UIButtonConfiguration, UIColor, UIContextMenuConfiguration, UIControl, UIDeferredMenuElement, UIDevice, UIEvent, UIFeedbackGenerator, UIFindInteraction, UIFont, UIGestureRecognizer, UIImage, UIImageConfiguration, UIImageSymbolConfiguration, UIImageView, UIImpactFeedbackGenerator, UILabel, UILongPressGestureRecognizer, UIMenu, UIMenuElement, UINavigationController, UINavigationItem, UIPanGestureRecognizer, UIPasteboard, UIPopoverPresentationController, UIPresentationController, UIRefreshControl, UIResponder, UIScreen, UIScrollView, UISegmentedControl, UISheetPresentationController, UISheetPresentationControllerDetent, UISwitch, UITab, UITableView, UITableViewCell, UITapGestureRecognizer, UITextField, UITextView, UITouch, UITraitCollection, UIView, UIViewController, UIVisualEffect, UIVisualEffectView, UIWindow, WKBackForwardList, WKBackForwardListItem, WKContentRuleList, WKContentRuleListStore, WKContentWorld, WKContextMenuElementInfo, WKDownload, WKFrameInfo, WKNavigation, WKNavigationAction, WKNavigationResponse, WKPreferences, WKSecurityOrigin, WKSnapshotConfiguration, WKUserContentController, WKUserScript, WKWebView, WKWebViewConfiguration, WKWebpagePreferences, WKWebsiteDataStore, WKWindowFeatures;
@protocol BarOwner, CALayerDelegate, CAMediaTiming, NSCacheDelegate, NSCopying, NSFastEnumeration, NSFileManagerDelegate, NSURLSessionDelegate, NSURLSessionTaskDelegate, OverviewOwner, SheetOwner, ShieldUser, TabOwner, UIAdaptivePresentationControllerDelegate, UIApplicationDelegate, UIContentContainer, UIFindInteractionDelegate, UIGestureRecognizerDelegate, UINavigationControllerDelegate, UIPopoverPresentationControllerDelegate, UIResponderStandardEditActions, UIScrollViewDelegate, UISheetPresentationControllerDelegate, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate, UITextInputTraits, UITextViewDelegate, UITraitEnvironment, UIViewControllerTransitionCoordinator, WKDownloadDelegate, WKNavigationDelegate, WKUIDelegate;

// Classes are looked up by name when the app runs, so it does not matter which framework holds them.
extern Class objc_getClass(const char *name);
#define K(T) ((Class)objc_getClass(#T))

@protocol NSObject
- (BOOL)respondsToSelector:(SEL)a;
- (BOOL)isEqual:(id)a;
- (BOOL)isKindOfClass:(Class)a;
- (NSUInteger)hash;
- (Class)class;
- (NSString *)description;
- (instancetype)self;
@end
@protocol CAMediaTiming <NSObject>
- (float)speed;
- (void)setSpeed:(float)a;
@end
@protocol NSCopying <NSObject>

@end
@protocol NSFastEnumeration <NSObject>

@end
@protocol UIApplicationDelegate <NSObject>

@optional
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)b;
- (void)applicationDidBecomeActive:(UIApplication *)a;
- (void)applicationDidEnterBackground:(UIApplication *)a;
- (BOOL)application:(UIApplication *)a openURL:(NSURL *)b options:(NSDictionary *)c;
- (void)applicationWillTerminate:(UIApplication *)a;
- (UIWindow *)window;
- (void)setWindow:(UIWindow *)a;
@end
@protocol UIContentContainer <NSObject>
- (void)viewWillTransitionToSize:(CGSize)a withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)b;
@end
@protocol UIGestureRecognizerDelegate <NSObject>

@optional
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)a;
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldReceiveTouch:(UITouch *)b;
@end
@protocol UIResponderStandardEditActions <NSObject>

@optional
- (void)copy:(id)a;
- (void)select:(id)a;
- (void)selectAll:(id)a;
- (void)delete:(id)a;
- (void)find:(id)a;
- (void)move:(id)a;
@end
@protocol UIScrollViewDelegate <NSObject>

@optional
- (void)scrollViewDidScroll:(UIScrollView *)a;
- (void)scrollViewWillBeginDragging:(UIScrollView *)a;
- (void)scrollViewDidScrollToTop:(UIScrollView *)a;
@end
@protocol UITableViewDataSource <NSObject>
- (NSInteger)tableView:(UITableView *)a numberOfRowsInSection:(NSInteger)b;
- (UITableViewCell *)tableView:(UITableView *)a cellForRowAtIndexPath:(NSIndexPath *)b;
@optional
- (NSInteger)numberOfSectionsInTableView:(UITableView *)a;
- (NSString *)tableView:(UITableView *)a titleForHeaderInSection:(NSInteger)b;
- (NSString *)tableView:(UITableView *)a titleForFooterInSection:(NSInteger)b;
- (BOOL)tableView:(UITableView *)a canEditRowAtIndexPath:(NSIndexPath *)b;
- (void)tableView:(UITableView *)a commitEditingStyle:(UITableViewCellEditingStyle)b forRowAtIndexPath:(NSIndexPath *)c;
@end
@protocol UITextFieldDelegate <NSObject>

@optional
- (BOOL)textFieldShouldReturn:(UITextField *)a;
@end
@protocol UITextInputTraits <NSObject>

@optional
- (UITextAutocapitalizationType)autocapitalizationType;
- (void)setAutocapitalizationType:(UITextAutocapitalizationType)a;
- (UITextAutocorrectionType)autocorrectionType;
- (void)setAutocorrectionType:(UITextAutocorrectionType)a;
- (UITextSpellCheckingType)spellCheckingType;
- (void)setSpellCheckingType:(UITextSpellCheckingType)a;
- (UIKeyboardType)keyboardType;
- (void)setKeyboardType:(UIKeyboardType)a;
- (UIReturnKeyType)returnKeyType;
- (void)setReturnKeyType:(UIReturnKeyType)a;
- (BOOL)enablesReturnKeyAutomatically;
- (void)setEnablesReturnKeyAutomatically:(BOOL)a;
- (BOOL)isSecureTextEntry;
- (void)setSecureTextEntry:(BOOL)a;
@end
@protocol UITraitEnvironment <NSObject>
- (UITraitCollection *)traitCollection;
- (void)traitCollectionDidChange:(UITraitCollection *)a;
@end
@protocol WKDownloadDelegate <NSObject>
- (void)download:(WKDownload *)a decideDestinationUsingResponse:(NSURLResponse *)b suggestedFilename:(NSString *)c completionHandler:(void (^)(NSURL * destination))d;
@optional
- (void)download:(WKDownload *)a didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)b completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * ))c;
- (void)downloadDidFinish:(WKDownload *)a;
- (void)download:(WKDownload *)a didFailWithError:(NSError *)b resumeData:(NSData *)c;
@end
@protocol WKNavigationDelegate <NSObject>

@optional
- (void)webView:(WKWebView *)a decidePolicyForNavigationAction:(WKNavigationAction *)b decisionHandler:(void (^)(WKNavigationActionPolicy))c;
- (void)webView:(WKWebView *)a decidePolicyForNavigationAction:(WKNavigationAction *)b preferences:(WKWebpagePreferences *)c decisionHandler:(void (^)(WKNavigationActionPolicy, WKWebpagePreferences *))d;
- (void)webView:(WKWebView *)a decidePolicyForNavigationResponse:(WKNavigationResponse *)b decisionHandler:(void (^)(WKNavigationResponsePolicy))c;
- (void)webView:(WKWebView *)a didStartProvisionalNavigation:(WKNavigation *)b;
- (void)webView:(WKWebView *)a didFailProvisionalNavigation:(WKNavigation *)b withError:(NSError *)c;
- (void)webView:(WKWebView *)a didCommitNavigation:(WKNavigation *)b;
- (void)webView:(WKWebView *)a didFinishNavigation:(WKNavigation *)b;
- (void)webView:(WKWebView *)a didFailNavigation:(WKNavigation *)b withError:(NSError *)c;
- (void)webView:(WKWebView *)a didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)b completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential * credential))c;
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)a;
- (void)webView:(WKWebView *)a navigationAction:(WKNavigationAction *)b didBecomeDownload:(WKDownload *)c;
- (void)webView:(WKWebView *)a navigationResponse:(WKNavigationResponse *)b didBecomeDownload:(WKDownload *)c;
@end
@protocol WKUIDelegate <NSObject>

@optional
- (WKWebView *)webView:(WKWebView *)a createWebViewWithConfiguration:(WKWebViewConfiguration *)b forNavigationAction:(WKNavigationAction *)c windowFeatures:(WKWindowFeatures *)d;
- (void)webViewDidClose:(WKWebView *)a;
- (void)webView:(WKWebView *)a runJavaScriptAlertPanelWithMessage:(NSString *)b initiatedByFrame:(WKFrameInfo *)c completionHandler:(void (^)(void))d;
- (void)webView:(WKWebView *)a runJavaScriptConfirmPanelWithMessage:(NSString *)b initiatedByFrame:(WKFrameInfo *)c completionHandler:(void (^)(BOOL result))d;
- (void)webView:(WKWebView *)a runJavaScriptTextInputPanelWithPrompt:(NSString *)b defaultText:(NSString *)c initiatedByFrame:(WKFrameInfo *)d completionHandler:(void (^)(NSString * result))e;
- (void)webView:(WKWebView *)a contextMenuConfigurationForElement:(WKContextMenuElementInfo *)b completionHandler:(void (^)(UIContextMenuConfiguration * configuration))c;
@end
@protocol UITableViewDelegate <NSObject, UIScrollViewDelegate>

@optional
- (void)tableView:(UITableView *)a didSelectRowAtIndexPath:(NSIndexPath *)b;
@end
// The compiler counts on NSObject being one pointer long.
__attribute__((objc_root_class)) @interface NSObject <NSObject> {
    Class isa;
}
+ (instancetype)alloc;
- (instancetype)init;
- (id)copy;
+ (BOOL)instancesRespondToSelector:(SEL)a;
- (void)setValue:(id)a forKey:(NSString *)b;
- (void)setValue:(id)a forKeyPath:(NSString *)b;
- (void)observeValueForKeyPath:(NSString *)a ofObject:(id)b change:(NSDictionary *)c context:(void *)d;
- (void)addObserver:(NSObject *)a forKeyPath:(NSString *)b options:(NSKeyValueObservingOptions)c context:(void *)d;
- (void)removeObserver:(NSObject *)a forKeyPath:(NSString *)b context:(void *)c;
- (void)removeObserver:(NSObject *)a forKeyPath:(NSString *)b;
+ (NSInteger)version;
+ (void)setVersion:(NSInteger)a;
- (BOOL)isLike:(NSString *)a;
- (BOOL)isAccessibilityElement;
- (void)setIsAccessibilityElement:(BOOL)a;
- (NSString *)accessibilityLabel;
- (void)setAccessibilityLabel:(NSString *)a;
- (uint64_t)accessibilityTraits;
- (void)setAccessibilityTraits:(uint64_t)a;
@end
@interface NSString : NSObject <NSCopying>
+ (instancetype)stringWithFormat:(NSString *)a, ...;
- (const char *)UTF8String;
- (NSString *)pathExtension;
- (NSString *)stringByDeletingPathExtension;
- (NSUInteger)length;
- (unsigned short)characterAtIndex:(NSUInteger)a;
- (NSString *)substringFromIndex:(NSUInteger)a;
- (NSString *)substringToIndex:(NSUInteger)a;
- (BOOL)isEqualToString:(NSString *)a;
- (BOOL)hasPrefix:(NSString *)a;
- (BOOL)hasSuffix:(NSString *)a;
- (BOOL)containsString:(NSString *)a;
- (NSRange)rangeOfString:(NSString *)a;
- (NSRange)rangeOfString:(NSString *)a options:(NSStringCompareOptions)b;
- (NSRange)rangeOfCharacterFromSet:(NSCharacterSet *)a;
- (NSRange)rangeOfCharacterFromSet:(NSCharacterSet *)a options:(NSStringCompareOptions)b;
- (NSString *)stringByAppendingString:(NSString *)a;
- (double)doubleValue;
- (NSInteger)integerValue;
- (BOOL)boolValue;
- (NSString *)lowercaseString;
- (NSArray *)componentsSeparatedByString:(NSString *)a;
- (NSArray *)componentsSeparatedByCharactersInSet:(NSCharacterSet *)a;
- (NSString *)stringByTrimmingCharactersInSet:(NSCharacterSet *)a;
- (NSString *)stringByReplacingOccurrencesOfString:(NSString *)a withString:(NSString *)b;
- (BOOL)writeToURL:(NSURL *)a atomically:(BOOL)b encoding:(NSUInteger)c error:(NSError **)d;
- (instancetype)initWithBytes:(void *)a length:(NSUInteger)b encoding:(NSUInteger)c;
+ (instancetype)stringWithContentsOfURL:(NSURL *)a encoding:(NSUInteger)b error:(NSError **)c;
- (BOOL)writeToURL:(NSURL *)a atomically:(BOOL)b;
+ (id)stringWithContentsOfURL:(NSURL *)a;
- (NSString *)stringByAddingPercentEncodingWithAllowedCharacters:(NSCharacterSet *)a;
- (NSString *)stringByRemovingPercentEncoding;
@end
@interface NSConstantString : NSString
@end
@interface NSArray : NSObject <NSFastEnumeration>
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)a objects:(id __unsafe_unretained [])b count:(NSUInteger)c;
- (NSUInteger)count;
- (BOOL)containsObject:(id)a;
- (NSUInteger)indexOfObjectIdenticalTo:(id)a;
- (BOOL)writeToURL:(NSURL *)a error:(NSError **)b;
- (id)objectAtIndexedSubscript:(NSUInteger)a;
+ (instancetype)array;
+ (instancetype)arrayWithObjects:(const id *)a count:(NSUInteger)b;
+ (NSArray *)arrayWithContentsOfURL:(NSURL *)a error:(NSError **)b;
+ (NSArray *)arrayWithContentsOfURL:(NSURL *)a;
- (BOOL)writeToURL:(NSURL *)a atomically:(BOOL)b;
- (void)setValue:(id)a forKey:(NSString *)b;
- (void)addObserver:(NSObject *)a forKeyPath:(NSString *)b options:(NSKeyValueObservingOptions)c context:(void *)d;
- (void)removeObserver:(NSObject *)a forKeyPath:(NSString *)b context:(void *)c;
- (void)removeObserver:(NSObject *)a forKeyPath:(NSString *)b;
@end
@interface NSMutableArray : NSArray
- (void)setObject:(id)a atIndexedSubscript:(NSUInteger)b;
+ (instancetype)array;
+ (instancetype)arrayWithObjects:(const id *)a count:(NSUInteger)b;
- (void)addObject:(id)a;
- (void)insertObject:(id)a atIndex:(NSUInteger)b;
- (void)removeLastObject;
- (void)removeObjectAtIndex:(NSUInteger)a;
- (void)addObjectsFromArray:(NSArray *)a;
- (void)removeAllObjects;
- (void)removeObjectIdenticalTo:(id)a;
- (void)setArray:(NSArray *)a;
+ (NSMutableArray *)arrayWithContentsOfURL:(NSURL *)a;
@end
@interface NSDictionary : NSObject <NSFastEnumeration>
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)a objects:(id __unsafe_unretained [])b count:(NSUInteger)c;
- (id)objectForKeyedSubscript:(id)a;
- (NSUInteger)count;
- (id)objectForKey:(id)a;
- (NSArray *)allKeys;
- (NSArray *)allValues;
- (BOOL)writeToURL:(NSURL *)a error:(NSError **)b;
- (BOOL)writeToURL:(NSURL *)a atomically:(BOOL)b;
+ (instancetype)dictionary;
- (unsigned long long)fileSize;
@end
@interface NSMutableDictionary : NSDictionary
- (void)setObject:(id)a forKeyedSubscript:(id<NSCopying>)b;
+ (instancetype)dictionary;
- (void)removeObjectForKey:(id)a;
- (void)setObject:(id)a forKey:(id<NSCopying>)b;
- (void)removeAllObjects;
- (void)setDictionary:(NSDictionary *)a;
- (void)setValue:(id)a forKey:(NSString *)b;
@end
@interface NSSet : NSObject <NSFastEnumeration>
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)a objects:(id __unsafe_unretained [])b count:(NSUInteger)c;
- (void)setValue:(id)a forKey:(NSString *)b;
- (void)addObserver:(NSObject *)a forKeyPath:(NSString *)b options:(NSKeyValueObservingOptions)c context:(void *)d;
- (void)removeObserver:(NSObject *)a forKeyPath:(NSString *)b context:(void *)c;
- (void)removeObserver:(NSObject *)a forKeyPath:(NSString *)b;
- (NSUInteger)count;
- (BOOL)containsObject:(id)a;
+ (instancetype)set;
@end
@interface NSMutableSet : NSSet
+ (instancetype)set;
- (void)addObject:(id)a;
- (void)addObjectsFromArray:(NSArray *)a;
- (void)removeAllObjects;
- (void)setSet:(NSSet *)a;
@end
@interface NSURL : NSObject <NSCopying>
+ (instancetype)URLWithString:(NSString *)a;
- (NSString *)absoluteString;
- (NSURL *)baseURL;
- (NSString *)scheme;
- (NSString *)host;
- (NSNumber *)port;
- (NSString *)user;
- (NSString *)password;
- (NSString *)path;
- (NSString *)query;
- (NSString *)pathExtension;
- (NSURL *)URLByAppendingPathComponent:(NSString *)a;
- (NSURL *)URLByDeletingLastPathComponent;
- (BOOL)setProperty:(id)a forKey:(NSString *)b;
@end
@interface NSData : NSObject
- (const void *)bytes;
- (NSUInteger)length;
- (BOOL)writeToURL:(NSURL *)a atomically:(BOOL)b;
- (BOOL)writeToURL:(NSURL *)a options:(NSDataWritingOptions)b error:(NSError **)c;
+ (instancetype)data;
+ (instancetype)dataWithContentsOfURL:(NSURL *)a options:(NSDataReadingOptions)b error:(NSError **)c;
+ (instancetype)dataWithContentsOfURL:(NSURL *)a;
- (instancetype)initWithBytes:(const void *)a length:(NSUInteger)b;
@end
@interface NSError : NSObject
- (NSInteger)code;
- (NSDictionary *)userInfo;
- (NSString *)localizedDescription;
@end
@interface NSValue : NSObject
- (CGRect)CGRectValue;
@end
@interface NSNumber : NSValue <NSCopying>
- (double)doubleValue;
- (BOOL)boolValue;
- (NSInteger)integerValue;
- (NSUInteger)unsignedIntegerValue;
+ (NSNumber *)numberWithDouble:(double)a;
@end
@interface NSDate : NSObject
- (NSTimeInterval)timeIntervalSince1970;
+ (instancetype)date;
+ (instancetype)dateWithTimeIntervalSince1970:(NSTimeInterval)a;
+ (NSDate *)now;
@end
@interface NSUserDefaults : NSObject
+ (NSUserDefaults *)standardUserDefaults;
- (id)objectForKey:(NSString *)a;
- (void)setObject:(id)a forKey:(NSString *)b;
- (void)removeObjectForKey:(NSString *)a;
- (NSArray *)arrayForKey:(NSString *)a;
- (double)doubleForKey:(NSString *)a;
- (void)setDouble:(double)a forKey:(NSString *)b;
- (void)setBool:(BOOL)a forKey:(NSString *)b;
- (void)setURL:(NSURL *)a forKey:(NSString *)b;
@end
@interface NSFileManager : NSObject
+ (NSFileManager *)defaultManager;
- (NSURL *)URLForDirectory:(NSSearchPathDirectory)a inDomain:(NSSearchPathDomainMask)b appropriateForURL:(NSURL *)c create:(BOOL)d error:(NSError **)e;
- (BOOL)createDirectoryAtURL:(NSURL *)a withIntermediateDirectories:(BOOL)b attributes:(NSDictionary *)c error:(NSError **)d;
- (id<NSFileManagerDelegate>)delegate;
- (void)setDelegate:(id<NSFileManagerDelegate>)a;
- (NSArray *)contentsOfDirectoryAtPath:(NSString *)a error:(NSError **)b;
- (NSDictionary *)attributesOfItemAtPath:(NSString *)a error:(NSError **)b;
- (BOOL)removeItemAtPath:(NSString *)a error:(NSError **)b;
- (BOOL)removeItemAtURL:(NSURL *)a error:(NSError **)b;
- (BOOL)fileExistsAtPath:(NSString *)a;
@end
@interface NSCache : NSObject
- (NSString *)name;
- (void)setName:(NSString *)a;
- (id<NSCacheDelegate>)delegate;
- (void)setDelegate:(id<NSCacheDelegate>)a;
- (id)objectForKey:(id)a;
- (void)setObject:(id)a forKey:(id)b;
- (void)removeObjectForKey:(id)a;
- (void)removeAllObjects;
- (NSUInteger)countLimit;
- (void)setCountLimit:(NSUInteger)a;
@end
@interface NSNotification : NSObject
- (NSString *)name;
- (id)object;
- (NSDictionary *)userInfo;
@end
@interface NSNotificationCenter : NSObject
+ (NSNotificationCenter *)defaultCenter;
- (void)addObserver:(id)a selector:(SEL)b name:(NSString *)c object:(id)d;
- (void)removeObserver:(id)a;
- (void)removeObserver:(id)a name:(NSString *)b object:(id)c;
@end
@interface NSThread : NSObject
+ (void)sleepForTimeInterval:(NSTimeInterval)a;
- (NSQualityOfService)qualityOfService;
- (void)setQualityOfService:(NSQualityOfService)a;
- (NSString *)name;
- (void)setName:(NSString *)a;
- (NSUInteger)stackSize;
- (void)setStackSize:(NSUInteger)a;
- (instancetype)initWithTarget:(id)a selector:(SEL)b object:(id)c;
- (instancetype)initWithBlock:(void (^)(void))a;
- (BOOL)isFinished;
- (void)cancel;
- (void)start;
- (void)main;
@end
@interface NSURLRequest : NSObject
+ (instancetype)requestWithURL:(NSURL *)a;
- (NSURL *)URL;
- (NSString *)valueForHTTPHeaderField:(NSString *)a;
@end
@interface NSURLResponse : NSObject
- (NSURL *)URL;
- (NSString *)suggestedFilename;
@end
@interface NSHTTPURLResponse : NSURLResponse
- (NSString *)valueForHTTPHeaderField:(NSString *)a;
@end
@interface NSURLSession : NSObject
+ (NSURLSession *)sharedSession;
+ (NSURLSession *)sessionWithConfiguration:(NSURLSessionConfiguration *)a;
- (id<NSURLSessionDelegate>)delegate;
- (NSURLSessionConfiguration *)configuration;
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)a;
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)a completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))b;
@end
@interface NSURLSessionConfiguration : NSObject
+ (NSURLSessionConfiguration *)ephemeralSessionConfiguration;
- (NSString *)identifier;
@end
@interface NSJSONSerialization : NSObject
+ (id)JSONObjectWithData:(NSData *)a options:(NSJSONReadingOptions)b error:(NSError **)c;
@end
@interface NSIndexPath : NSObject <NSCopying>
- (NSUInteger)length;
- (NSInteger)section;
- (NSInteger)row;
@end
@interface NSBundle : NSObject
+ (NSBundle *)mainBundle;
- (BOOL)isLoaded;
- (NSURL *)URLForResource:(NSString *)a withExtension:(NSString *)b;
- (id)objectForInfoDictionaryKey:(NSString *)a;
@end
@interface NSUUID : NSObject <NSCopying>
+ (instancetype)UUID;
- (NSString *)UUIDString;
@end
@interface NSCharacterSet : NSObject
+ (NSCharacterSet *)whitespaceAndNewlineCharacterSet;
+ (NSCharacterSet *)alphanumericCharacterSet;
+ (NSCharacterSet *)characterSetWithCharactersInString:(NSString *)a;
@end
@interface NSFormatter : NSObject

@end
@interface NSDateFormatter : NSFormatter
- (NSString *)stringFromDate:(NSDate *)a;
- (NSDateFormatterStyle)dateStyle;
- (void)setDateStyle:(NSDateFormatterStyle)a;
- (NSDateFormatterStyle)timeStyle;
- (void)setTimeStyle:(NSDateFormatterStyle)a;
- (BOOL)doesRelativeDateFormatting;
- (void)setDoesRelativeDateFormatting:(BOOL)a;
@end
@interface NSURLCredential : NSObject
- (NSURLCredentialPersistence)persistence;
+ (NSURLCredential *)credentialWithUser:(NSString *)a password:(NSString *)b persistence:(NSURLCredentialPersistence)c;
- (NSString *)user;
- (NSString *)password;
@end
@interface NSURLAuthenticationChallenge : NSObject
- (NSURLProtectionSpace *)protectionSpace;
- (NSInteger)previousFailureCount;
- (NSError *)error;
@end
@interface NSURLProtectionSpace : NSObject
- (NSString *)realm;
- (BOOL)receivesCredentialSecurely;
- (NSString *)host;
- (NSInteger)port;
- (NSString *)protocol;
- (NSString *)authenticationMethod;
@end
@interface NSPropertyListSerialization : NSObject
+ (NSData *)dataWithPropertyList:(id)a format:(NSPropertyListFormat)b options:(NSUInteger)c error:(NSError **)d;
+ (id)propertyListWithData:(NSData *)a options:(NSPropertyListMutabilityOptions)b format:(NSPropertyListFormat *)c error:(NSError **)d;
@end
@interface UIResponder : NSObject <UIResponderStandardEditActions>
- (BOOL)becomeFirstResponder;
- (BOOL)resignFirstResponder;
@end
@interface UIView : UIResponder <UITraitEnvironment>
- (instancetype)initWithFrame:(CGRect)a;
- (BOOL)isUserInteractionEnabled;
- (void)setUserInteractionEnabled:(BOOL)a;
- (NSInteger)tag;
- (void)setTag:(NSInteger)a;
- (CALayer *)layer;
- (UISemanticContentAttribute)semanticContentAttribute;
- (void)setSemanticContentAttribute:(UISemanticContentAttribute)a;
- (CGRect)frame;
- (void)setFrame:(CGRect)a;
- (CGRect)bounds;
- (void)setBounds:(CGRect)a;
- (CGPoint)center;
- (void)setCenter:(CGPoint)a;
- (CGAffineTransform)transform;
- (void)setTransform:(CGAffineTransform)a;
- (CGPoint)anchorPoint;
- (void)setAnchorPoint:(CGPoint)a;
- (UIView *)hitTest:(CGPoint)a withEvent:(UIEvent *)b;
- (CGRect)convertRect:(CGRect)a fromView:(UIView *)b;
- (UIViewAutoresizing)autoresizingMask;
- (void)setAutoresizingMask:(UIViewAutoresizing)a;
- (CGSize)sizeThatFits:(CGSize)a;
- (UIView *)superview;
- (UIWindow *)window;
- (void)removeFromSuperview;
- (void)insertSubview:(UIView *)a atIndex:(NSInteger)b;
- (void)addSubview:(UIView *)a;
- (void)insertSubview:(UIView *)a belowSubview:(UIView *)b;
- (void)insertSubview:(UIView *)a aboveSubview:(UIView *)b;
- (void)bringSubviewToFront:(UIView *)a;
- (void)sendSubviewToBack:(UIView *)a;
- (void)layoutSubviews;
- (UIEdgeInsets)safeAreaInsets;
- (BOOL)clipsToBounds;
- (void)setClipsToBounds:(BOOL)a;
- (UIColor *)backgroundColor;
- (void)setBackgroundColor:(UIColor *)a;
- (CGFloat)alpha;
- (void)setAlpha:(CGFloat)a;
- (BOOL)isOpaque;
- (void)setOpaque:(BOOL)a;
- (BOOL)isHidden;
- (void)setHidden:(BOOL)a;
- (UIViewContentMode)contentMode;
- (void)setContentMode:(UIViewContentMode)a;
- (UIColor *)tintColor;
- (void)setTintColor:(UIColor *)a;
+ (void)animateWithDuration:(NSTimeInterval)a delay:(NSTimeInterval)b options:(UIViewAnimationOptions)c animations:(void (^)(void))d completion:(void (^)(BOOL))e;
+ (void)animateWithDuration:(NSTimeInterval)a animations:(void (^)(void))b completion:(void (^)(BOOL))c;
+ (void)animateWithDuration:(NSTimeInterval)a animations:(void (^)(void))b;
+ (void)animateWithDuration:(NSTimeInterval)a delay:(NSTimeInterval)b usingSpringWithDamping:(CGFloat)c initialSpringVelocity:(CGFloat)d options:(UIViewAnimationOptions)e animations:(void (^)(void))f completion:(void (^)(BOOL))g;
- (void)addGestureRecognizer:(UIGestureRecognizer *)a;
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)a;
- (UIView *)snapshotViewAfterScreenUpdates:(BOOL)a;
- (UIUserInterfaceStyle)overrideUserInterfaceStyle;
- (void)setOverrideUserInterfaceStyle:(UIUserInterfaceStyle)a;
@end
@interface UIWindow : UIView
- (instancetype)initWithFrame:(CGRect)a;
- (UIScreen *)screen;
- (void)setScreen:(UIScreen *)a;
- (void)makeKeyAndVisible;
- (UIViewController *)rootViewController;
- (void)setRootViewController:(UIViewController *)a;
@end
@interface UIViewController : UIResponder <UITraitEnvironment, UIContentContainer>
- (UINavigationItem *)navigationItem;
- (UINavigationController *)navigationController;
- (UITab *)tab;
- (UIView *)view;
- (void)setView:(UIView *)a;
- (void)viewDidLoad;
- (void)viewWillAppear:(BOOL)a;
- (void)viewDidLayoutSubviews;
- (NSString *)title;
- (void)setTitle:(NSString *)a;
- (void)didReceiveMemoryWarning;
- (UIViewController *)presentedViewController;
- (void)presentViewController:(UIViewController *)a animated:(BOOL)b completion:(void (^)(void))c;
- (void)dismissViewControllerAnimated:(BOOL)a completion:(void (^)(void))b;
- (UIStatusBarStyle)preferredStatusBarStyle;
- (void)setNeedsStatusBarAppearanceUpdate;
- (UIUserInterfaceStyle)overrideUserInterfaceStyle;
- (void)setOverrideUserInterfaceStyle:(UIUserInterfaceStyle)a;
- (void)addChildViewController:(UIViewController *)a;
- (void)removeFromParentViewController;
- (void)willMoveToParentViewController:(UIViewController *)a;
- (void)didMoveToParentViewController:(UIViewController *)a;
- (UIEdgeInsets)additionalSafeAreaInsets;
- (void)setAdditionalSafeAreaInsets:(UIEdgeInsets)a;
- (void)viewSafeAreaInsetsDidChange;
- (UISheetPresentationController *)sheetPresentationController;
- (UIPopoverPresentationController *)popoverPresentationController;
@end
@interface UIControl : UIView
- (instancetype)initWithFrame:(CGRect)a;
- (instancetype)initWithFrame:(CGRect)a primaryAction:(UIAction *)b;
- (BOOL)isEnabled;
- (void)setEnabled:(BOOL)a;
- (UIControlState)state;
- (void)addTarget:(id)a action:(SEL)b forControlEvents:(UIControlEvents)c;
- (void)removeTarget:(id)a action:(SEL)b forControlEvents:(UIControlEvents)c;
- (void)addAction:(UIAction *)a forControlEvents:(UIControlEvents)b;
- (BOOL)showsMenuAsPrimaryAction;
- (void)setShowsMenuAsPrimaryAction:(BOOL)a;
@end
@interface UIButton : UIControl
- (instancetype)initWithFrame:(CGRect)a;
- (instancetype)initWithFrame:(CGRect)a primaryAction:(UIAction *)b;
+ (instancetype)buttonWithType:(UIButtonType)a;
+ (instancetype)buttonWithType:(UIButtonType)a primaryAction:(UIAction *)b;
- (UIButtonConfiguration *)configuration;
- (void)setConfiguration:(UIButtonConfiguration *)a;
- (UIColor *)tintColor;
- (void)setTintColor:(UIColor *)a;
- (BOOL)isHeld;
- (UIMenu *)menu;
- (void)setMenu:(UIMenu *)a;
- (UIContextMenuConfigurationElementOrder)preferredMenuElementOrder;
- (void)setPreferredMenuElementOrder:(UIContextMenuConfigurationElementOrder)a;
- (void)setTitle:(NSString *)a forState:(UIControlState)b;
- (void)setImage:(UIImage *)a forState:(UIControlState)b;
- (UILabel *)titleLabel;
- (UIImageView *)imageView;
- (UIFont *)font;
- (void)setFont:(UIFont *)a;
- (NSLineBreakMode)lineBreakMode;
- (void)setLineBreakMode:(NSLineBreakMode)a;
@end
@interface UILabel : UIView
- (NSString *)text;
- (void)setText:(NSString *)a;
- (UIFont *)font;
- (void)setFont:(UIFont *)a;
- (UIColor *)textColor;
- (void)setTextColor:(UIColor *)a;
- (CGSize)shadowOffset;
- (void)setShadowOffset:(CGSize)a;
- (NSTextAlignment)textAlignment;
- (void)setTextAlignment:(NSTextAlignment)a;
- (NSLineBreakMode)lineBreakMode;
- (void)setLineBreakMode:(NSLineBreakMode)a;
- (BOOL)isUserInteractionEnabled;
- (void)setUserInteractionEnabled:(BOOL)a;
- (BOOL)isEnabled;
- (void)setEnabled:(BOOL)a;
- (NSInteger)numberOfLines;
- (void)setNumberOfLines:(NSInteger)a;
- (instancetype)initWithFrame:(CGRect)a;
@end
@interface UIImageView : UIView
- (UIImage *)image;
- (void)setImage:(UIImage *)a;
- (BOOL)isUserInteractionEnabled;
- (void)setUserInteractionEnabled:(BOOL)a;
- (UIColor *)tintColor;
- (void)setTintColor:(UIColor *)a;
- (instancetype)initWithFrame:(CGRect)a;
@end
@interface UIImage : NSObject
+ (UIImage *)systemImageNamed:(NSString *)a;
+ (UIImage *)systemImageNamed:(NSString *)a withConfiguration:(UIImageConfiguration *)b;
+ (UIImage *)imageWithData:(NSData *)a;
+ (UIImage *)imageWithData:(NSData *)a scale:(CGFloat)b;
- (CGSize)size;
- (CGFloat)scale;
- (UITraitCollection *)traitCollection;
- (UIImageConfiguration *)configuration;
- (UIImage *)imageByPreparingThumbnailOfSize:(CGSize)a;
@end
@interface UIImageConfiguration : NSObject
- (UITraitCollection *)traitCollection;
@end
@interface UIImageSymbolConfiguration : UIImageConfiguration
+ (instancetype)configurationWithPointSize:(CGFloat)a;
+ (instancetype)configurationWithPointSize:(CGFloat)a weight:(UIImageSymbolWeight)b;
+ (instancetype)configurationWithPointSize:(CGFloat)a weight:(UIImageSymbolWeight)b scale:(UIImageSymbolScale)c;
@end
@interface UIColor : NSObject
+ (UIColor *)colorWithRed:(CGFloat)a green:(CGFloat)b blue:(CGFloat)c alpha:(CGFloat)d;
- (void)set;
- (void)setFill;
- (BOOL)getRed:(CGFloat *)a green:(CGFloat *)b blue:(CGFloat *)c alpha:(CGFloat *)d;
+ (UIColor *)colorWithDynamicProvider:(UIColor * (^)(UITraitCollection *))a;
- (UIColor *)resolvedColorWithTraitCollection:(UITraitCollection *)a;
+ (UIColor *)tintColor;
+ (UIColor *)labelColor;
+ (UIColor *)secondaryLabelColor;
+ (UIColor *)tertiaryLabelColor;
+ (UIColor *)separatorColor;
+ (UIColor *)systemBackgroundColor;
+ (UIColor *)secondarySystemBackgroundColor;
+ (UIColor *)underPageBackgroundColor;
@end
@interface UIFont : NSObject
+ (UIFont *)systemFontOfSize:(CGFloat)a;
+ (UIFont *)systemFontOfSize:(CGFloat)a weight:(CGFloat)b;
+ (UIFont *)systemFontOfSize:(CGFloat)a weight:(CGFloat)b width:(CGFloat)c;
@end
@interface UITextField : UIControl <UITextInputTraits>
- (NSString *)text;
- (void)setText:(NSString *)a;
- (UIColor *)textColor;
- (void)setTextColor:(UIColor *)a;
- (UIFont *)font;
- (void)setFont:(UIFont *)a;
- (NSTextAlignment)textAlignment;
- (void)setTextAlignment:(NSTextAlignment)a;
- (NSString *)placeholder;
- (void)setPlaceholder:(NSString *)a;
- (id<UITextFieldDelegate>)delegate;
- (void)setDelegate:(id<UITextFieldDelegate>)a;
- (UIImage *)background;
- (void)setBackground:(UIImage *)a;
- (UITextFieldViewMode)clearButtonMode;
- (void)setClearButtonMode:(UITextFieldViewMode)a;
- (instancetype)initWithFrame:(CGRect)a;
- (instancetype)initWithFrame:(CGRect)a primaryAction:(UIAction *)b;
- (id)interactionState;
- (void)setInteractionState:(id)a;
@end
@interface UIScrollView : UIView
- (CGPoint)contentOffset;
- (void)setContentOffset:(CGPoint)a;
- (CGSize)contentSize;
- (void)setContentSize:(CGSize)a;
- (UIEdgeInsets)adjustedContentInset;
- (UIScrollViewContentInsetAdjustmentBehavior)contentInsetAdjustmentBehavior;
- (void)setContentInsetAdjustmentBehavior:(UIScrollViewContentInsetAdjustmentBehavior)a;
- (id<UIScrollViewDelegate>)delegate;
- (void)setDelegate:(id<UIScrollViewDelegate>)a;
- (BOOL)alwaysBounceVertical;
- (void)setAlwaysBounceVertical:(BOOL)a;
- (UIEdgeInsets)verticalScrollIndicatorInsets;
- (void)setVerticalScrollIndicatorInsets:(UIEdgeInsets)a;
- (void)setContentOffset:(CGPoint)a animated:(BOOL)b;
- (BOOL)isZooming;
- (UIPanGestureRecognizer *)panGestureRecognizer;
- (UIScrollViewKeyboardDismissMode)keyboardDismissMode;
- (void)setKeyboardDismissMode:(UIScrollViewKeyboardDismissMode)a;
- (UIRefreshControl *)refreshControl;
- (void)setRefreshControl:(UIRefreshControl *)a;
- (instancetype)initWithFrame:(CGRect)a;
@end
@interface UIVisualEffect : NSObject

@end
@interface UIBlurEffect : UIVisualEffect
+ (UIBlurEffect *)effectWithStyle:(UIBlurEffectStyle)a;
@end
@interface UIVisualEffectView : UIView
- (instancetype)initWithEffect:(UIVisualEffect *)a;
- (instancetype)initWithFrame:(CGRect)a;
@end
@interface UITouch : NSObject
- (CGFloat)type;
- (UIWindow *)window;
- (UIView *)view;
- (CGPoint)locationInView:(UIView *)a;
@end
@interface UIGestureRecognizer : NSObject
- (instancetype)initWithTarget:(id)a action:(SEL)b;
- (void)addTarget:(id)a action:(SEL)b;
- (void)removeTarget:(id)a action:(SEL)b;
- (id<UIGestureRecognizerDelegate>)delegate;
- (void)setDelegate:(id<UIGestureRecognizerDelegate>)a;
- (BOOL)isEnabled;
- (void)setEnabled:(BOOL)a;
- (UIView *)view;
- (void)requireGestureRecognizerToFail:(UIGestureRecognizer *)a;
- (CGPoint)locationInView:(UIView *)a;
- (NSString *)name;
- (void)setName:(NSString *)a;
- (void)setState:(UIGestureRecognizerState)a;
- (UIGestureRecognizerState)state;
@end
@interface UIPanGestureRecognizer : UIGestureRecognizer
- (CGPoint)translationInView:(UIView *)a;
- (CGPoint)velocityInView:(UIView *)a;
- (instancetype)initWithTarget:(id)a action:(SEL)b;
@end
@interface UITapGestureRecognizer : UIGestureRecognizer
- (instancetype)initWithTarget:(id)a action:(SEL)b;
@end
@interface UILongPressGestureRecognizer : UIGestureRecognizer
- (instancetype)initWithTarget:(id)a action:(SEL)b;
@end
@interface UISwitch : UIControl
- (UIColor *)onTintColor;
- (void)setOnTintColor:(UIColor *)a;
- (NSString *)title;
- (void)setTitle:(NSString *)a;
- (UISwitchStyle)style;
- (UISwitchStyle)preferredStyle;
- (void)setPreferredStyle:(UISwitchStyle)a;
- (BOOL)isOn;
- (void)setOn:(BOOL)a;
- (instancetype)initWithFrame:(CGRect)a;
- (void)setOn:(BOOL)a animated:(BOOL)b;
- (instancetype)initWithFrame:(CGRect)a primaryAction:(UIAction *)b;
@end
@interface UISegmentedControl : UIControl
- (instancetype)initWithFrame:(CGRect)a;
- (instancetype)initWithItems:(NSArray *)a;
- (instancetype)initWithFrame:(CGRect)a actions:(NSArray *)b;
- (void)setAction:(UIAction *)a forSegmentAtIndex:(NSUInteger)b;
- (void)setTitle:(NSString *)a forSegmentAtIndex:(NSUInteger)b;
- (void)setImage:(UIImage *)a forSegmentAtIndex:(NSUInteger)b;
- (void)setWidth:(CGFloat)a forSegmentAtIndex:(NSUInteger)b;
- (void)setContentOffset:(CGSize)a forSegmentAtIndex:(NSUInteger)b;
- (void)setEnabled:(BOOL)a forSegmentAtIndex:(NSUInteger)b;
- (NSInteger)selectedSegmentIndex;
- (void)setSelectedSegmentIndex:(NSInteger)a;
- (instancetype)initWithFrame:(CGRect)a primaryAction:(UIAction *)b;
@end
@interface UITableView : UIScrollView
- (instancetype)initWithFrame:(CGRect)a style:(UITableViewStyle)b;
- (UITableViewStyle)style;
- (id<UITableViewDataSource>)dataSource;
- (void)setDataSource:(id<UITableViewDataSource>)a;
- (id<UITableViewDelegate>)delegate;
- (void)setDelegate:(id<UITableViewDelegate>)a;
- (NSInteger)numberOfRowsInSection:(NSInteger)a;
- (UITableViewCell *)cellForRowAtIndexPath:(NSIndexPath *)a;
- (void)reloadData;
- (void)deselectRowAtIndexPath:(NSIndexPath *)a animated:(BOOL)b;
- (UIColor *)separatorColor;
- (void)setSeparatorColor:(UIColor *)a;
- (UITableViewCell *)dequeueReusableCellWithIdentifier:(NSString *)a;
- (instancetype)initWithFrame:(CGRect)a;
@end
@interface UITableViewCell : UIView
- (instancetype)initWithStyle:(UITableViewCellStyle)a reuseIdentifier:(NSString *)b;
- (UIImageView *)imageView;
- (UILabel *)textLabel;
- (UILabel *)detailTextLabel;
- (NSString *)reuseIdentifier;
- (UITableViewCellSelectionStyle)selectionStyle;
- (void)setSelectionStyle:(UITableViewCellSelectionStyle)a;
- (UITableViewCellAccessoryType)accessoryType;
- (void)setAccessoryType:(UITableViewCellAccessoryType)a;
- (UIView *)accessoryView;
- (void)setAccessoryView:(UIView *)a;
- (instancetype)initWithFrame:(CGRect)a;
- (instancetype)initWithFrame:(CGRect)a reuseIdentifier:(NSString *)b;
- (NSString *)text;
- (void)setText:(NSString *)a;
- (UIFont *)font;
- (void)setFont:(UIFont *)a;
- (NSTextAlignment)textAlignment;
- (void)setTextAlignment:(NSTextAlignment)a;
- (NSLineBreakMode)lineBreakMode;
- (void)setLineBreakMode:(NSLineBreakMode)a;
- (UIColor *)textColor;
- (void)setTextColor:(UIColor *)a;
- (UIImage *)image;
- (void)setImage:(UIImage *)a;
@end
@interface UINavigationController : UIViewController
- (instancetype)initWithRootViewController:(UIViewController *)a;
- (void)pushViewController:(UIViewController *)a animated:(BOOL)b;
- (id<UINavigationControllerDelegate>)delegate;
- (void)setDelegate:(id<UINavigationControllerDelegate>)a;
@end
@interface UIBarItem : NSObject
- (BOOL)isEnabled;
- (void)setEnabled:(BOOL)a;
- (NSString *)title;
- (void)setTitle:(NSString *)a;
- (UIImage *)image;
- (void)setImage:(UIImage *)a;
- (NSInteger)tag;
- (void)setTag:(NSInteger)a;
@end
@interface UIBarButtonItem : UIBarItem
- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)a primaryAction:(UIAction *)b;
- (instancetype)initWithPrimaryAction:(UIAction *)a;
- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)a menu:(UIMenu *)b;
- (instancetype)initWithPrimaryAction:(UIAction *)a menu:(UIMenu *)b;
- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)a primaryAction:(UIAction *)b menu:(UIMenu *)c;
- (UIBarButtonItemStyle)style;
- (void)setStyle:(UIBarButtonItemStyle)a;
- (CGFloat)width;
- (void)setWidth:(CGFloat)a;
- (SEL)action;
- (void)setAction:(SEL)a;
- (UIAction *)primaryAction;
- (void)setPrimaryAction:(UIAction *)a;
- (UIMenu *)menu;
- (void)setMenu:(UIMenu *)a;
- (UIContextMenuConfigurationElementOrder)preferredMenuElementOrder;
- (void)setPreferredMenuElementOrder:(UIContextMenuConfigurationElementOrder)a;
- (BOOL)isHidden;
- (void)setHidden:(BOOL)a;
- (NSString *)identifier;
- (void)setIdentifier:(NSString *)a;
- (UIColor *)tintColor;
- (void)setTintColor:(UIColor *)a;
@end
@interface UIAlertController : UIViewController
+ (instancetype)alertControllerWithTitle:(NSString *)a message:(NSString *)b preferredStyle:(UIAlertControllerStyle)c;
- (void)addAction:(UIAlertAction *)a;
- (NSArray *)actions;
- (void)addTextFieldWithConfigurationHandler:(void (^)(UITextField *))a;
- (NSArray *)textFields;
- (NSString *)title;
- (void)setTitle:(NSString *)a;
- (NSString *)message;
- (void)setMessage:(NSString *)a;
- (UIAlertControllerStyle)preferredStyle;
@end
@interface UIAlertAction : NSObject
+ (instancetype)actionWithTitle:(NSString *)a style:(UIAlertActionStyle)b handler:(void (^)(UIAlertAction *))c;
- (NSString *)title;
- (UIAlertActionStyle)style;
- (BOOL)isEnabled;
- (void)setEnabled:(BOOL)a;
@end
@interface UIPresentationController : NSObject
- (UIViewController *)presentedViewController;
- (id<UIAdaptivePresentationControllerDelegate>)delegate;
- (void)setDelegate:(id<UIAdaptivePresentationControllerDelegate>)a;
@end
@interface UIPopoverPresentationController : UIPresentationController
- (id<UIPopoverPresentationControllerDelegate>)delegate;
- (void)setDelegate:(id<UIPopoverPresentationControllerDelegate>)a;
- (UIView *)sourceView;
- (void)setSourceView:(UIView *)a;
- (CGRect)sourceRect;
- (void)setSourceRect:(CGRect)a;
- (UIColor *)backgroundColor;
- (void)setBackgroundColor:(UIColor *)a;
@end
@interface UISheetPresentationController : UIPresentationController
- (id<UISheetPresentationControllerDelegate>)delegate;
- (void)setDelegate:(id<UISheetPresentationControllerDelegate>)a;
- (UIView *)sourceView;
- (void)setSourceView:(UIView *)a;
- (BOOL)prefersGrabberVisible;
- (void)setPrefersGrabberVisible:(BOOL)a;
- (NSArray *)detents;
- (void)setDetents:(NSArray *)a;
- (void)animateChanges:(void (^)(void))a;
@end
@interface UISheetPresentationControllerDetent : NSObject
+ (instancetype)mediumDetent;
+ (instancetype)largeDetent;
- (NSString *)identifier;
@end
@interface UIMenuElement : NSObject
- (NSString *)title;
- (UIImage *)image;
@end
@interface UIMenu : UIMenuElement
- (NSString *)identifier;
- (UIMenuOptions)options;
- (NSArray *)children;
+ (UIMenu *)menuWithTitle:(NSString *)a children:(NSArray *)b;
+ (UIMenu *)menuWithTitle:(NSString *)a image:(UIImage *)b identifier:(NSString *)c options:(UIMenuOptions)d children:(NSArray *)e;
@end
@interface UIAction : UIMenuElement
- (NSString *)title;
- (void)setTitle:(NSString *)a;
- (UIImage *)image;
- (void)setImage:(UIImage *)a;
- (NSString *)identifier;
- (UIMenuElementAttributes)attributes;
- (void)setAttributes:(UIMenuElementAttributes)a;
- (UIMenuElementState)state;
- (void)setState:(UIMenuElementState)a;
+ (instancetype)actionWithHandler:(void (^)(UIAction *))a;
+ (instancetype)actionWithTitle:(NSString *)a image:(UIImage *)b identifier:(NSString *)c handler:(void (^)(UIAction *))d;
@end
@interface UIDeferredMenuElement : UIMenuElement
- (NSString *)identifier;
+ (instancetype)elementWithUncachedProvider:(void (^)(void (^)(NSArray *)))a;
@end
@interface UIContextMenuConfiguration : NSObject
- (id<NSCopying>)identifier;
- (UIContextMenuConfigurationElementOrder)preferredMenuElementOrder;
- (void)setPreferredMenuElementOrder:(UIContextMenuConfigurationElementOrder)a;
+ (instancetype)configurationWithIdentifier:(id<NSCopying>)a previewProvider:(UIViewController * (^)(void))b actionProvider:(UIMenu * (^)(NSArray *))c;
@end
@interface UIActivityViewController : UIViewController
- (instancetype)initWithActivityItems:(NSArray *)a applicationActivities:(NSArray *)b;
- (void (^)(NSString *, BOOL))completionHandler;
- (void)setCompletionHandler:(void (^)(NSString *, BOOL))a;
@end
@interface UIApplication : UIResponder
+ (UIApplication *)sharedApplication;
- (id<UIApplicationDelegate>)delegate;
- (void)setDelegate:(id<UIApplicationDelegate>)a;
- (BOOL)openURL:(NSURL *)a;
- (void)openURL:(NSURL *)a options:(NSDictionary *)b completionHandler:(void (^)(BOOL))c;
- (NSArray *)windows;
- (NSUInteger)beginBackgroundTaskWithName:(NSString *)a expirationHandler:(void (^)(void))b;
- (void)endBackgroundTask:(NSUInteger)a;
@end
@interface UIScreen : NSObject
+ (UIScreen *)mainScreen;
- (CGRect)bounds;
- (CGFloat)scale;
- (UIView *)snapshotViewAfterScreenUpdates:(BOOL)a;
@end
@interface UIDevice : NSObject
+ (UIDevice *)currentDevice;
- (NSString *)name;
- (NSString *)systemVersion;
- (UIUserInterfaceIdiom)userInterfaceIdiom;
@end
@interface UIPasteboard : NSObject
+ (UIPasteboard *)generalPasteboard;
- (NSString *)name;
- (NSURL *)URL;
- (void)setURL:(NSURL *)a;
- (UIImage *)image;
- (void)setImage:(UIImage *)a;
- (UIColor *)color;
- (void)setColor:(UIColor *)a;
@end
@interface UIRefreshControl : UIControl
- (UIColor *)tintColor;
- (void)setTintColor:(UIColor *)a;
- (void)endRefreshing;
- (instancetype)initWithFrame:(CGRect)a;
- (instancetype)initWithFrame:(CGRect)a primaryAction:(UIAction *)b;
@end
@interface UIFeedbackGenerator : NSObject
- (void)prepare;
@end
@interface UIImpactFeedbackGenerator : UIFeedbackGenerator
- (void)impactOccurred;
- (instancetype)initWithStyle:(UIImpactFeedbackStyle)a;
@end
@interface UITraitCollection : NSObject
- (UIUserInterfaceIdiom)userInterfaceIdiom;
- (UIUserInterfaceStyle)userInterfaceStyle;
@end
@interface UITextView : UIScrollView <UITextInputTraits>
- (id<UITextViewDelegate>)delegate;
- (void)setDelegate:(id<UITextViewDelegate>)a;
- (NSString *)text;
- (void)setText:(NSString *)a;
- (UIFont *)font;
- (void)setFont:(UIFont *)a;
- (UIColor *)textColor;
- (void)setTextColor:(UIColor *)a;
- (NSTextAlignment)textAlignment;
- (void)setTextAlignment:(NSTextAlignment)a;
- (BOOL)isEditable;
- (void)setEditable:(BOOL)a;
- (UIEdgeInsets)textContainerInset;
- (void)setTextContainerInset:(UIEdgeInsets)a;
- (UIFindInteraction *)findInteraction;
- (BOOL)isFindInteractionEnabled;
- (void)setFindInteractionEnabled:(BOOL)a;
- (instancetype)initWithFrame:(CGRect)a;
- (id)interactionState;
- (void)setInteractionState:(id)a;
@end
@interface WKWebView : UIView
- (WKWebViewConfiguration *)configuration;
- (id<WKNavigationDelegate>)navigationDelegate;
- (void)setNavigationDelegate:(id<WKNavigationDelegate>)a;
- (id<WKUIDelegate>)UIDelegate;
- (void)setUIDelegate:(id<WKUIDelegate>)a;
- (WKBackForwardList *)backForwardList;
- (instancetype)initWithFrame:(CGRect)a configuration:(WKWebViewConfiguration *)b;
- (WKNavigation *)loadRequest:(NSURLRequest *)a;
- (WKNavigation *)loadHTMLString:(NSString *)a baseURL:(NSURL *)b;
- (WKNavigation *)goToBackForwardListItem:(WKBackForwardListItem *)a;
- (NSString *)title;
- (NSURL *)URL;
- (BOOL)isLoading;
- (double)estimatedProgress;
- (BOOL)canGoBack;
- (BOOL)canGoForward;
- (WKNavigation *)goBack;
- (WKNavigation *)goForward;
- (WKNavigation *)reload;
- (void)stopLoading;
- (void)evaluateJavaScript:(NSString *)a completionHandler:(void (^ )(id , NSError * error))b;
- (void)evaluateJavaScript:(NSString *)a inFrame:(WKFrameInfo *)b inContentWorld:(WKContentWorld *)c completionHandler:(void (^ )(id , NSError * error))d;
- (void)takeSnapshotWithConfiguration:(WKSnapshotConfiguration *)a completionHandler:(void (^)(UIImage * snapshotImage, NSError * error))b;
- (BOOL)allowsBackForwardNavigationGestures;
- (void)setAllowsBackForwardNavigationGestures:(BOOL)a;
- (BOOL)allowsLinkPreview;
- (void)setAllowsLinkPreview:(BOOL)a;
- (UIScrollView *)scrollView;
- (CGFloat)pageZoom;
- (void)setPageZoom:(CGFloat)a;
- (id)interactionState;
- (void)setInteractionState:(id)a;
- (UIColor *)themeColor;
- (UIColor *)underPageBackgroundColor;
- (void)setUnderPageBackgroundColor:(UIColor *)a;
- (UIEdgeInsets)maximumViewportInset;
- (void)setMinimumViewportInset:(UIEdgeInsets)a maximumViewportInset:(UIEdgeInsets)b;
- (BOOL)isFindInteractionEnabled;
- (void)setFindInteractionEnabled:(BOOL)a;
- (UIFindInteraction *)findInteraction;
@end
@interface WKWebViewConfiguration : NSObject
- (WKPreferences *)preferences;
- (void)setPreferences:(WKPreferences *)a;
- (WKUserContentController *)userContentController;
- (void)setUserContentController:(WKUserContentController *)a;
- (WKWebsiteDataStore *)websiteDataStore;
- (void)setWebsiteDataStore:(WKWebsiteDataStore *)a;
- (NSString *)applicationNameForUserAgent;
- (void)setApplicationNameForUserAgent:(NSString *)a;
- (WKAudiovisualMediaTypes)mediaTypesRequiringUserActionForPlayback;
- (void)setMediaTypesRequiringUserActionForPlayback:(WKAudiovisualMediaTypes)a;
- (BOOL)allowsInlineMediaPlayback;
- (void)setAllowsInlineMediaPlayback:(BOOL)a;
@end
@interface WKWebpagePreferences : NSObject
- (WKContentMode)preferredContentMode;
- (void)setPreferredContentMode:(WKContentMode)a;
@end
@interface WKUserContentController : NSObject
- (void)addUserScript:(WKUserScript *)a;
- (void)removeAllUserScripts;
- (void)addContentRuleList:(WKContentRuleList *)a;
- (void)removeAllContentRuleLists;
@end
@interface WKUserScript : NSObject
- (WKUserScriptInjectionTime)injectionTime;
- (BOOL)isForMainFrameOnly;
- (instancetype)initWithSource:(NSString *)a injectionTime:(WKUserScriptInjectionTime)b forMainFrameOnly:(BOOL)c;
- (instancetype)initWithSource:(NSString *)a injectionTime:(WKUserScriptInjectionTime)b forMainFrameOnly:(BOOL)c inContentWorld:(WKContentWorld *)d;
@end
@interface WKContentWorld : NSObject
+ (WKContentWorld *)pageWorld;
- (NSString *)name;
@end
@interface WKContentRuleList : NSObject
- (NSString *)identifier;
@end
@interface WKContentRuleListStore : NSObject
+ (instancetype)defaultStore;
- (void)compileContentRuleListForIdentifier:(NSString *)a encodedContentRuleList:(NSString *)b completionHandler:(void (^)(WKContentRuleList *, NSError *))c;
- (void)lookUpContentRuleListForIdentifier:(NSString *)a completionHandler:(void (^)(WKContentRuleList *, NSError *))b;
- (void)removeContentRuleListForIdentifier:(NSString *)a completionHandler:(void (^)(NSError *))b;
- (void)getAvailableContentRuleListIdentifiers:(void (^)(NSArray *))a;
@end
@interface WKWebsiteDataStore : NSObject
+ (WKWebsiteDataStore *)defaultDataStore;
+ (WKWebsiteDataStore *)nonPersistentDataStore;
+ (NSSet *)allWebsiteDataTypes;
- (void)removeDataOfTypes:(NSSet *)a modifiedSince:(NSDate *)b completionHandler:(void (^)(void))c;
- (NSUUID *)identifier;
@end
@interface WKNavigation : NSObject

@end
@interface WKNavigationAction : NSObject
- (WKFrameInfo *)targetFrame;
- (WKNavigationType)navigationType;
- (NSURLRequest *)request;
- (BOOL)shouldPerformDownload;
@end
@interface WKNavigationResponse : NSObject
- (NSURLResponse *)response;
- (BOOL)canShowMIMEType;
@end
@interface WKFrameInfo : NSObject
- (BOOL)isMainFrame;
- (NSURLRequest *)request;
- (WKSecurityOrigin *)securityOrigin;
- (WKWebView *)webView;
@end
@interface WKBackForwardListItem : NSObject
- (NSURL *)URL;
- (NSString *)title;
@end
@interface WKSnapshotConfiguration : NSObject
- (NSNumber *)snapshotWidth;
- (void)setSnapshotWidth:(NSNumber *)a;
- (BOOL)afterScreenUpdates;
- (void)setAfterScreenUpdates:(BOOL)a;
@end
@interface WKWindowFeatures : NSObject
- (NSNumber *)x;
- (NSNumber *)y;
- (NSNumber *)width;
- (NSNumber *)height;
@end
@interface WKContextMenuElementInfo : NSObject
- (NSURL *)linkURL;
@end
@interface WKDownload : NSObject
- (WKWebView *)webView;
- (id<WKDownloadDelegate>)delegate;
- (void)setDelegate:(id<WKDownloadDelegate>)a;
- (void)cancel:(void(^ )(NSData * resumeData))a;
@end
@interface NSURLSessionTask : NSObject
- (NSURLResponse *)response;
- (id<NSURLSessionTaskDelegate>)delegate;
- (void)setDelegate:(id<NSURLSessionTaskDelegate>)a;
- (NSProgress *)progress;
- (void)cancel;
- (NSURLSessionTaskState)state;
- (NSError *)error;
- (void)resume;
@end
@interface NSURLSessionDataTask : NSURLSessionTask

@end
@interface CALayer : NSObject <CAMediaTiming>
+ (instancetype)layer;
- (CGRect)bounds;
- (void)setBounds:(CGRect)a;
- (CGPoint)anchorPoint;
- (void)setAnchorPoint:(CGPoint)a;
- (CGRect)frame;
- (void)setFrame:(CGRect)a;
- (BOOL)isHidden;
- (void)setHidden:(BOOL)a;
- (CALayer *)hitTest:(CGPoint)a;
- (BOOL)isOpaque;
- (void)setOpaque:(BOOL)a;
- (void)setBackgroundColor:(const struct CGColor *)a;
- (CGFloat)cornerRadius;
- (void)setCornerRadius:(CGFloat)a;
- (NSString *)cornerCurve;
- (void)setCornerCurve:(NSString *)a;
- (float)opacity;
- (void)setOpacity:(float)a;
- (NSArray *)filters;
- (void)setFilters:(NSArray *)a;
- (float)shadowOpacity;
- (void)setShadowOpacity:(float)a;
- (CGSize)shadowOffset;
- (void)setShadowOffset:(CGSize)a;
- (CGFloat)shadowRadius;
- (void)setShadowRadius:(CGFloat)a;
- (CAAutoresizingMask)autoresizingMask;
- (void)setAutoresizingMask:(CAAutoresizingMask)a;
- (NSDictionary *)actions;
- (void)setActions:(NSDictionary *)a;
- (NSString *)name;
- (void)setName:(NSString *)a;
- (id<CALayerDelegate>)delegate;
- (void)setDelegate:(id<CALayerDelegate>)a;
- (NSDictionary *)style;
- (void)setStyle:(NSDictionary *)a;
@end
@interface UIButtonConfiguration : NSObject
- (UIBackgroundConfiguration *)background;
- (void)setBackground:(UIBackgroundConfiguration *)a;
- (UIImage *)image;
- (void)setImage:(UIImage *)a;
- (NSString *)title;
- (void)setTitle:(NSString *)a;
- (UIButtonConfigurationIndicator)indicator;
- (void)setIndicator:(UIButtonConfigurationIndicator)a;
@end
@interface UINavigationItem : NSObject
- (NSString *)title;
- (void)setTitle:(NSString *)a;
- (UIView *)titleView;
- (void)setTitleView:(UIView *)a;
- (UIBarButtonItem *)leftBarButtonItem;
- (void)setLeftBarButtonItem:(UIBarButtonItem *)a;
- (UIBarButtonItem *)rightBarButtonItem;
- (void)setRightBarButtonItem:(UIBarButtonItem *)a;
- (void)setLeftBarButtonItem:(UIBarButtonItem *)a animated:(BOOL)b;
- (void)setRightBarButtonItem:(UIBarButtonItem *)a animated:(BOOL)b;
- (UINavigationItemStyle)style;
- (void)setStyle:(UINavigationItemStyle)a;
@end
@interface UIFindInteraction : NSObject
- (id<UIFindInteractionDelegate>)delegate;
- (void)presentFindNavigatorShowingReplace:(BOOL)a;
@end
@interface WKPreferences : NSObject
- (BOOL)isElementFullscreenEnabled;
- (void)setElementFullscreenEnabled:(BOOL)a;
@end
@interface WKSecurityOrigin : NSObject
- (NSString *)protocol;
- (NSString *)host;
- (NSInteger)port;
@end
@interface WKBackForwardList : NSObject
- (NSArray *)backList;
- (NSArray *)forwardList;
@end
#define NSURLErrorCancelled (-999)
#define NSURLErrorCannotConnectToHost (-1004)
#define NSURLErrorNetworkConnectionLost (-1005)
#define NSURLErrorSecureConnectionFailed (-1200)
#define NSURLErrorServerCertificateHasUnknownRoot (-1203)
#define NSURLErrorServerCertificateUntrusted (-1202)
#define NSUTF8StringEncoding (4)
extern NSString *const UIKeyboardAnimationCurveUserInfoKey; // ui-kit
extern NSString *const UIKeyboardAnimationDurationUserInfoKey; // ui-kit
extern NSString *const UIKeyboardFrameEndUserInfoKey; // ui-kit
extern NSString *const UIKeyboardWillChangeFrameNotification; // ui-kit
extern NSString *const kCACornerCurveContinuous; // quartz-core
extern BOOL UIAccessibilityIsReduceMotionEnabled(void); // ui-kit
extern NSData * UIImageJPEGRepresentation(UIImage *, CGFloat); // ui-kit
#pragma clang diagnostic pop
