#!/usr/bin/env python3
"""Writes apple.h: the classes, protocols and constants of Apple's frameworks that the app uses.

  make_header.py OBJC2 OUT.h [SOURCE...]     only what the sources mention; without sources, everything about the classes

OBJC2 is a folder with the crates objc2-foundation, objc2-core-foundation, objc2-quartz-core and objc2-ui-kit, and a
checkout of WebKit. The crates' Rust bindings are made by a machine from Apple's headers, and WebKit's headers are the
real ones, so the names and types here are exact without needing a Mac. apple.h is kept in the repository; this is only
needed after using something new.
"""
import re, sys, pathlib, json, subprocess

CLASSES = '''NSObject NSString NSMutableString NSArray NSMutableArray NSDictionary NSMutableDictionary NSSet NSMutableSet NSURL NSURLComponents
NSURLQueryItem NSData NSError NSNumber NSValue NSDate NSUserDefaults NSFileManager NSCache NSNotification NSNotificationCenter NSTimer NSRunLoop NSThread
NSURLRequest NSMutableURLRequest NSURLResponse NSHTTPURLResponse NSURLSession NSURLSessionTask NSURLSessionDataTask NSURLSessionConfiguration
NSJSONSerialization NSIndexPath NSBundle NSUUID NSProcessInfo NSAttributedString NSCharacterSet NSLocale NSDateFormatter NSOperationQueue
NSURLCredential NSURLAuthenticationChallenge NSURLProtectionSpace NSPropertyListSerialization
CALayer CATransaction CAGradientLayer CAMediaTimingFunction CAAnimation CADisplayLink
UIResponder UIView UIWindow UIViewController UIControl UIButton UIButtonConfiguration UILabel UIImageView UIImage UIImageConfiguration UIImageSymbolConfiguration UIColor UIFont UITextField UIScrollView
UIVisualEffect UIBlurEffect UIVisualEffectView UITouch UIGestureRecognizer UIPanGestureRecognizer UITapGestureRecognizer UILongPressGestureRecognizer
UISwitch UISegmentedControl UITableView UITableViewCell UIListContentConfiguration UIListContentTextProperties UINavigationController UINavigationItem UINavigationBar UIBarItem UIBarButtonItem
UIAlertController UIAlertAction UIPresentationController UIPopoverPresentationController UISheetPresentationController UISheetPresentationControllerDetent
UIMenuElement UIMenu UIAction UIDeferredMenuElement UIContextMenuConfiguration UIActivityViewController UIActivity UIApplication UIScreen UIDevice UIPasteboard
UIRefreshControl UIActivityIndicatorView UIProgressView UIFeedbackGenerator UIImpactFeedbackGenerator UISelectionFeedbackGenerator UITraitCollection
UIFindInteraction UIContextMenuInteraction UIBezierPath UITextView UIGraphicsImageRenderer UIGraphicsRenderer UIGraphicsRendererFormat UIGraphicsImageRendererFormat UIPopoverPresentationController UITraitCollection
UILayoutGuide NSLayoutDimension NSLayoutAnchor NSLayoutConstraint UIPointerInteraction
WKWebView WKWebViewConfiguration WKPreferences WKWebpagePreferences WKUserContentController WKUserScript WKContentWorld WKContentRuleList WKContentRuleListStore
WKWebsiteDataStore WKNavigation WKNavigationAction WKNavigationResponse WKFrameInfo WKSecurityOrigin WKBackForwardList WKBackForwardListItem WKSnapshotConfiguration
WKWindowFeatures WKContextMenuElementInfo WKDownload WKScriptMessage'''.split()
PROTOCOLS = '''NSCopying NSFastEnumeration UIApplicationDelegate UITextFieldDelegate UIScrollViewDelegate UIGestureRecognizerDelegate UITableViewDataSource UITableViewDelegate
UIContextMenuInteractionDelegate UIAdaptivePresentationControllerDelegate WKNavigationDelegate WKUIDelegate WKDownloadDelegate WKScriptMessageHandler CAMediaTiming
UITextInputTraits UIContentConfiguration UITraitEnvironment UIMenuBuilder UIResponderStandardEditActions UIContentContainer'''.split()

crates = [pathlib.Path(sys.argv[1]) / c / 'src' for c in ('objc2-foundation', 'objc2-core-foundation', 'objc2-quartz-core', 'objc2-ui-kit')]
text = {}
for c in crates:
    for f in sorted(c.rglob('*.rs')):
        if 'tests' not in f.parts: text[f] = re.sub(r'^\s*///.*\n', lambda m: m[0] if 'Category "' in m[0] else '', f.read_text(), flags=re.M)
        if 'tests' not in f.parts: text[f] = re.sub(r'(#\[deprecated = )"(?:[^"\\]|\\.)*"', r'\1""', text[f])

def balanced(s, i, a, b):
    """The end of the bracket that opens at s[i]."""
    n = 0
    for j in range(i, len(s)):
        if s[j] == a: n += 1
        elif s[j] == b:
            n -= 1
            if n == 0: return j
    raise ValueError(s[i:i + 80])

def split(s):
    parts, n, cur = [], 0, ''
    for k, ch in enumerate(s):
        if ch in '<([': n += 1
        elif ch in ')]' or ch == '>' and s[k - 1] != '-': n -= 1
        if ch == ',' and n == 0: parts.append(cur.strip()); cur = ''
        else: cur += ch
    if cur.strip(): parts.append(cur.strip())
    return parts

enums, constants, statics, functions, aliases, structs, classes, protocols, where = {}, {}, {}, {}, {}, {}, {}, {}, {}
METHOD = re.compile(r'#\[unsafe\(method\(([^)]+)\)\)\]')

def methods(block):
    """Every method in a block of declarations: (class method, selector, arguments, result, optional)."""
    found, last = [], 0
    for m in METHOD.finditer(block):
        head = block[last:m.start()]
        cut = max(head.rfind(';'), head.rfind('{'), head.rfind('}'))
        attributes = head[cut + 1:]
        f = re.compile(r'\bfn (\w+)\s*(<[^(]*>)?\(').search(block, m.end())
        close = balanced(block, f.end() - 1, '(', ')')
        end = min(x for x in (block.find(';', close), block.find('{', close)) if x >= 0)
        ret = block[close + 1:end].strip()
        ret = ret[2:].strip() if ret.startswith('->') else ''
        ret = re.sub(r'\s+where .*', '', ret, flags=re.S)
        args = split(re.sub(r'\s+', ' ', block[f.end():close]).strip())
        last = end
        if 'target_os = "macos"' in attributes and 'not(' not in attributes: continue
        own = bool(args) and (args[0] in ('&self', 'self') or args[0].startswith('this:') or args[0].startswith('self:') or args[0] == '&mut self')
        rest = [a for a in (args[1:] if own else args) if 'MainThreadMarker' not in a]
        found.append((not own, m[1], rest, ret, '#[optional]' in attributes))
    return found

for f, s in text.items():
    crate = f.relative_to(pathlib.Path(sys.argv[1])).parts[0]
    for m in re.finditer(r'// NS_(?:ENUM|OPTIONS|CLOSED_ENUM|ERROR_ENUM|TYPED_ENUM).*?\n(?:#\[.*\n)*pub struct (\w+)\(pub (\w+)\);', s):
        body = s[m.end():]; stop = body.find('\nunsafe impl Encode'); body = body[:stop]
        items = [(a, re.sub(r'\s+', ' ', v)) for a, _, v in re.findall(r'#\[doc\(alias = "(\w+)"\)\]\s*(?:#\[deprecated[^\]]*\]\s*)?(pub )?const \w+(?:: Self)? = ([^;]+);', body)]
        names = dict(re.findall(r'#\[doc\(alias = "(\w+)"\)\]\s*(?:#\[deprecated[^\]]*\]\s*)?(?:pub )?const (\w+)', body))
        enums[m[1]] = (m[2], items, {v: k for k, v in names.items()})
    for m in re.finditer(r'^pub (?:const|static) (\w+): (\w+) =\s*([^;{]+);', s, flags=re.M): constants[m[1]] = m[3].strip()
    for m in re.finditer(r'pub static (\w+):\s*([^;]+);', s): statics[m[1]] = re.sub(r'\s+', ' ', m[2]); where[m[1]] = crate
    for m in re.finditer(r'pub (?:unsafe )?extern "C-unwind" fn (\w+)\(([^)]*)\)\s*(?:->\s*([^{]+))?\{', s): functions[m[1]] = (split(re.sub(r'\s+', ' ', m[2])), (m[3] or '').strip()); where[m[1]] = crate
    for m in re.finditer(r'pub type (\w+)(?:<[^>]*>)? =\s*([^;]+);', s): aliases[m[1]] = re.sub(r'\s+', ' ', m[2])
    for m in re.finditer(r'#\[repr\(C\)\]\n(?:#\[.*\n)*pub struct (\w+) \{([^}]*)\}', s): structs[m[1]] = re.findall(r'pub (\w+): ([^,\n]+)', re.sub(r'#\[.*\]', '', m[2]))
    for m in re.finditer(r'extern_class!\(', s):
        b = s[m.start():balanced(s, m.end() - 1, '(', ')')]
        n, up = re.search(r'pub struct (\w+)', b), re.search(r'super\((\w+)', b)
        if not n or not up or up[1] in ('NSView', 'NSResponder'): continue
        n = n[1]
        classes.setdefault(n, [None, []])[0] = up[1]
        where[n] = crate
    for m in re.finditer(r'extern_protocol!\(', s):
        b = s[m.start():balanced(s, m.end() - 1, '(', ')')]
        n = re.search(r'pub unsafe trait (\w+)([^{]*)\{', b)
        protocols[n[1]] = ([x for x in re.findall(r'\b(\w+)\b', n[2]) if x not in ('MainThreadOnly', 'NSObjectProtocol', 'AnyThread', 'ClassType')], methods(b))
    for m in re.finditer(r'^impl(?:<[^{]*?>)? (\w+)(?:<[^{]*>)? \{\s*extern_methods!\(', s, flags=re.M):
        a = s.index('(', m.end() - 1); classes.setdefault(m[1], [None, []])[1] += methods(s[a:balanced(s, a, '(', ')')])
    for m in re.finditer(r'Category "\w+" on \[`(\w+)`\]', s):
        a = s.find('extern_methods!(', m.end())
        if a < 0: continue
        a += len('extern_methods!'); classes.setdefault(m[1], [None, []])[1] += methods(s[a:balanced(s, a, '(', ')')])

# Two values differ on Intel Macs, so the bindings keep them elsewhere.
enums['NSTextAlignment'][1].extend([('NSTextAlignmentCenter', '1'), ('NSTextAlignmentRight', '2')])

# ---- WebKit's own headers
IOS = 17.0
too_new = {}
webkit = pathlib.Path(sys.argv[1]) / 'WebKit/Source/WebKit'
def plain(t):
    """An Objective-C type without what only the compiler's advice needs."""
    t = re.sub(r'\b(nullable|nonnull|_Nullable|_Nonnull|null_unspecified|_Null_unspecified|__kindof|null_resettable|NS_NOESCAPE)\b', '', t)
    nested = r'\b(NS\w+)\s*<(?:[^<>]|<[^<>]*>)*>'
    while re.search(nested, t): t = re.sub(nested, r'\1', t)
    return re.sub(r'\s+', ' ', re.sub(r'\bid\s+<', 'id<', t)).replace('* *', '**').strip()
for f in sorted([*webkit.glob('UIProcess/API/Cocoa/WK*.h'), webkit / 'Shared/API/Cocoa/WKSecurityOrigin.h']):
    if re.search('Private|Internal', f.name): continue
    s = re.sub(r'/\*.*?\*/', '', f.read_text(), flags=re.S)
    s = re.sub(r'^\s*#\s*(import|include|define|undef|pragma).*$', '', s, flags=re.M)
    s = subprocess.run(['clang-18', '-E', '-P', '-undef', '-x', 'c', '-DTARGET_OS_IPHONE=1', '-DTARGET_OS_IOS=1', '-DTARGET_OS_OSX=0', '-w', '-D__has_include(x)=0', '-'], input=s, capture_output=True, text=True).stdout
    s = re.sub(r'"[^"\n]*"', '""', re.sub(r'@(class|protocol) [\w, ]+;', '', s))
    def since(t):
        m = re.search(r'(?:WK_)?API_AVAILABLE\(.*?\bios\((\w+(?:\.\d+)?)\)', t, flags=re.S)
        return 0 if not m else float(m[1]) if re.fullmatch(r'[\d.]+', m[1]) else 99
    def strip(t):
        # NS_ENUM and its relatives are needed below, every other macro is advice.
        while True:
            m = re.search(r'\b(?!NS_ENUM|NS_OPTIONS)(?:WK|NS|API)_[A-Z_]+[A-Z]\b\s*(\()?', t)
            if not m: return t
            t = t[:m.start()] + ' ' + t[balanced(t, m.end() - 1, '(', ')') + 1 if m[1] else m.end():]
    for m in re.finditer(r'typedef NS_(?:ENUM|OPTIONS)\((\w+), (\w+)\)[^{;]*\{(.*?)\}', s, flags=re.S):
        items, n = [], -1
        for item in split(strip(m[3])):
            a, _, v = item.partition('='); v = v.strip(); items.append((a.strip(), v or (f'{n} + 1' if n != -1 else '0'))); n = a.strip()
        enums[m[2]] = (m[1], items, {})
    for m in re.finditer(r'WK_EXTERN\s+(\w+)\s*\*\s*(?:_Nonnull )?const\s+(\w+)', s): statics[m[2]] = f"&'static {m[1]}"; where[m[2]] = 'objc2-web-kit'
    for m in re.finditer(r'@(interface|protocol) (\w+)\s*(?::\s*(\w+))?\s*(\(\w*\))?\s*(<[^>]*>)?(.*?)@end', s, flags=re.S):
        group, optional, new = [], False, since(s[max(0, s.rfind(';', 0, m.start())):m.start()])
        for item in re.split(r';|(?<=@optional)|(?<=@required)', m[6]):
            if '@optional' in item: optional = True
            if '@required' in item: optional = False
            item, old = strip(re.sub(r'@optional|@required', '', item)).strip(), max(since(item), new)
            add = []
            if item.startswith('@property'):
                q = re.fullmatch(r'@property\s*(?:\(([^)]*)\))?\s*(.*?)(\w+)\s*', item, flags=re.S)
                if not q: continue
                how, t, n = q[1] or '', plain(q[2]), q[3]
                getter = re.search(r'getter\s*=\s*(\w+)', how)
                shared = bool(re.search(r'\bclass\b', how))
                add.append((shared, getter[1] if getter else n, [], ('objc', t), optional))
                if 'readonly' not in how: add.append((shared, f'set{n[0].upper()}{n[1:]}:', [('objc', t)], ('objc', 'void'), optional))
            elif item[:1] in '+-' and item:
                r = balanced(item, item.index('('), '(', ')'); t, rest, sel, args = plain(item[item.index('(') + 1:r]), item[r + 1:], '', []
                while True:
                    q = re.match(r'\s*(\w+)\s*:\s*\(', rest)
                    if not q: break
                    e = balanced(rest, q.end() - 1, '(', ')'); sel += q[1] + ':'; args.append(('objc', plain(rest[q.end():e]))); rest = re.sub(r'^\s*\w+', '', rest[e + 1:])
                add.append((item[0] == '+', sel or rest.strip(), args, ('objc', t), optional))
            for a in add:
                if old > IOS: too_new[f'{m[2]} {a[1]}'] = old
                else: group.append(a)
        if m[1] == 'protocol': protocols[m[2]] = ([], group)
        else:
            c = classes.setdefault(m[2], [None, []]); c[1] += group; where[m[2]] = 'objc2-web-kit'
            if m[3]: c[0] = m[3]

classes.setdefault('NSObject', [None, []])[0] = None
PLAIN = {'bool': 'BOOL', 'Bool': 'BOOL', 'c_void': 'void', 'c_char': 'char', 'c_int': 'int', 'c_uint': 'unsigned', 'c_float': 'float', 'f32': 'float', 'f64': 'double', 'u8': 'uint8_t', 'u32': 'uint32_t', 'c_long': 'long', 'c_ulong': 'unsigned long',
         'c_longlong': 'long long', 'c_ulonglong': 'unsigned long long', 'c_double': 'double', 'c_short': 'short', 'c_ushort': 'unsigned short', 'c_uchar': 'unsigned char', 'c_schar': 'signed char', 'i64': 'int64_t', 'u64': 'uint64_t', 'i32': 'int32_t', 'usize': 'size_t', 'unichar': 'unsigned short',
         'NSInteger': 'NSInteger', 'NSUInteger': 'NSUInteger', 'CGFloat': 'CGFloat', 'Sel': 'SEL', 'NSRange': 'NSRange', 'NSComparisonResult': 'NSInteger', 'CGColor': 'struct CGColor', 'CGImage': 'struct CGImage', 'CGPath': 'struct CGPath', 'CGContext': 'struct CGContext'}
KNOWN = {'CGPoint', 'CGSize', 'CGRect', 'CGAffineTransform', 'UIEdgeInsets', 'NSDirectionalEdgeInsets', 'UIOffset', 'NSTimeInterval'}
used_enums, used_classes, used_protocols, used_structs = set(), set(), set(), set()

class Unknown(Exception): pass

def objects(t):
    """The type of a pointer to `t` when `t` is an Objective-C object, otherwise None."""
    t = t.strip()
    if t in ('AnyObject', 'dyn NSObjectProtocol') or re.fullmatch(r'(Object|Key|Value|Element|Candidate|Anchor)Type|KeyType: .*', t): return 'id'
    if t == 'AnyClass': return 'Class'
    if t == 'Self': return 'instancetype'
    m = re.fullmatch(r'ProtocolObject<dyn ([\w +]+)>', t)
    if m:
        ps = [p.strip() for p in m[1].split('+') if p.strip() not in ('NSObjectProtocol', 'MainThreadOnly')]
        used_protocols.update(ps)
        return f"id<{', '.join(ps)}>" if ps else 'id'
    b = re.match(r'(\w+)', t)[1] if re.match(r'(\w+)', t) else ''
    if b in classes: used_classes.add(b); return b + ' *'
    if b in aliases and b not in PLAIN and b not in KNOWN: return objects(aliases[b])
    return None

def block(t):
    m = re.fullmatch(r'(?:block2::)?DynBlock< ?dyn Fn\((.*)\)(?:\s*->\s*(.+?))?(?: \+ (?:[\w ]+|\'_))?,? ?>', t.strip(), flags=re.S)
    if not m: return None
    return f"{conv(m[2]) if m[2] else 'void'} (^)({', '.join(conv(x) for x in split(m[1])) or 'void'})"

def conv(t):
    t = re.sub(r'\s+', ' ', t).strip().rstrip(',').strip()
    t = re.sub(r"&'(?:static|_) ", '&', t)
    if t in ('', '()'): return 'void'
    if t in PLAIN: return PLAIN[t]
    if t in KNOWN: return t
    if t in enums: used_enums.add(t); return t
    if t.startswith('Option<'): return conv(t[7:-1])
    if t.startswith('Retained<'):
        o = objects(t[9:-1])
        if o: return o
        raise Unknown(t)
    if t == 'Allocated<Self>': return 'instancetype'
    for p in ('&mut ', '&', '*mut ', '*const ', 'NonNull<'):
        if t.startswith(p):
            inner = t[len(p):-1] if p == 'NonNull<' else t[len(p):]
            b = block(inner)
            if b: return b
            if inner.startswith('Option<Retained<') or inner.startswith('Retained<'): return conv(inner).replace('instancetype', 'id') + '*'
            o = objects(inner)
            if o: return o
            c = conv(inner)
            return ('const ' if p in ('*const ', '&') and not c.endswith('*') else '') + c + ' *'
    if t.startswith('dyn'): raise Unknown(t)
    if t in aliases:
        a = aliases[t]
        b = block(re.sub(r'^\*mut ', '', a))
        return b if b else conv(a)
    raise Unknown(t)

def value_of(c, rust_name):
    alias = enums[c][2].get(rust_name)
    return '(' + next((value(c, v) for a, v in enums[c][1] if a == alias), rust_name) + ')'

def value(c, expr):
    base, items, names = enums[c]
    expr = re.sub(r'\b(?:Self|%s)\((.*)\)$' % c, r'\1', expr).strip()
    expr = re.sub(r'\b(?:Self|%s)::(\w+)(?:\.0|\.bits\(\))?' % c, lambda m: names.get(m[1], m[1]), expr)
    expr = re.sub(r'\b(\w+)::(\w+)(?:\.0|\.bits\(\))?', lambda m: value_of(m[1], m[2]) if m[1] in enums else m[0], expr)
    expr = re.sub(r'(\d)_(?=\d)', r'\1', expr)
    expr = re.sub(r' as _', '', expr)
    m = re.fullmatch(r'(\w+)\.0', expr)
    return m[1] if m else expr.replace('!', '~').replace('NSUInteger::MAX', '~0UL').replace('NSInteger::MAX', '0x7fffffffffffffffL')

SKIP = {'init', 'new', 'alloc', 'retain', 'release', 'autorelease', 'dealloc', 'load', 'initialize'}
def declare(m):
    is_class, sel, args, ret, _ = m
    if isinstance(ret, tuple):
        if 'NSProgressReporting' in str(m): raise Unknown(sel)
        types, result, keys = [a[1] for a in args], ret[1], sel.split(':')[:-1]
        for t in types + [result]: used_classes.update(re.findall(r'\b[NUW]\w+(?= \*)', t)); used_protocols.update(re.findall(r'id<(\w+)>', t))
        return sel, f"{'+' if is_class else '-'} ({result}){'' if keys else sel}" + ' '.join(f'{k}:({t}){chr(97 + i)}' for i, (k, t) in enumerate(zip(keys, types))), result, types
    error = sel.endswith(':_') or sel == '_'
    if error: sel = sel[:-1]
    types = [conv(a.split(':', 1)[1]) for a in args]
    if error:
        types.append('NSError **'); used_classes.add('NSError')
        inner = split(re.fullmatch(r'Result<(.*)>', ret, flags=re.S)[1])[0]
        result = 'BOOL' if inner == '()' else conv(inner)
    else: result = conv(ret)
    # Lists of objects on the stack: not places to write to.
    if 'arrayWithObjects:' in sel or 'dictionaryWithObjects:' in sel or 'initWithObjects:' in sel: types = [re.sub(r'^(id(?:<\w+>)?) ?\*$', r'const \1 *', t) for t in types]
    keys = sel.split(':')[:-1]
    if len(keys) != len(types): raise Unknown(f'{sel} {types}')
    line = f"{'+' if is_class else '-'} ({result}){'' if keys else sel}" + ' '.join(f'{k}:({t}){chr(97 + i)}' for i, (k, t) in enumerate(zip(keys, types)))
    return sel, line, result, types

EACH = '- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)a objects:(id __unsafe_unretained [])b count:(NSUInteger)c;'
BY_HAND = {
    'NSValue': ['- (CGRect)CGRectValue;'],
    'NSArray': [EACH],
    'NSSet': [EACH],
    'NSObject': ['+ (instancetype)alloc;', '- (instancetype)init;', '- (id)copy;', '+ (BOOL)instancesRespondToSelector:(SEL)a;'],
    'NSString': ['+ (instancetype)stringWithFormat:(NSString *)a, ...;', '- (const char *)UTF8String;'],
    'NSMutableArray': ['- (void)setObject:(id)a atIndexedSubscript:(NSUInteger)b;'],
    'NSDictionary': [EACH, '- (id)objectForKeyedSubscript:(id)a;'],
    'NSMutableDictionary': ['- (void)setObject:(id)a forKeyedSubscript:(id<NSCopying>)b;'],
}
HEAD = '''// The parts of Apple's frameworks that the app uses. Written by make_header.py, do not edit.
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
'''

def main():
    sources = [pathlib.Path(p).read_text() for p in sys.argv[3:]]
    words = set(re.findall(r'\w+', '\n'.join(sources))) if sources else None
    unseen = {'objectAtIndexedSubscript:', 'setObject:atIndexedSubscript:', 'objectForKeyedSubscript:', 'setObject:forKeyedSubscript:', 'countByEnumeratingWithState:objects:count:'}
    def wanted(sel):
        if words is None or sel in unseen: return True
        def one(k):
            # x.name = y calls setName:, and x.name may be the method isName
            return k in words or k.startswith('set') and len(k) > 3 and (k[3].lower() + k[4:] in words or k[3:] in words) or k.startswith('is') and len(k) > 2 and k[2].lower() + k[3:] in words
        return all(one(k) for k in sel.split(':') if k)
    skipped, bodies, model = [], {}, {}
    for c in CLASSES:
        if c not in classes: print('unknown class', c)
    todo = [c for c in dict.fromkeys(CLASSES) if c in classes]
    if words is not None:
        # what the sources name, and what the things they name give them
        todo, more = [c for c in todo if c in words or c in BY_HAND], True
        while more:
            used_classes.clear()
            for c in todo:
                for m in classes[c][1]:
                    if wanted(m[1].rstrip('_')):
                        try: declare(m)
                        except Unknown: pass
            for p in PROTOCOLS:
                if p in words:
                    for m in protocols[p][1]:
                        if wanted(m[1]): declare(m)
            more = [c for c in CLASSES if c in used_classes and c not in todo and any(wanted(m[1].rstrip('_')) for m in classes[c][1])]
            todo += more
    # superclasses come first
    order = []
    def visit(c):
        if c in order or c is None: return
        visit(classes[c][0]); order.append(c)
    for c in todo: visit(c)
    for c in order:
        lines, seen = list(BY_HAND.get(c, [])), set()
        for m in classes[c][1]:
            if m[1].split(':')[0] in SKIP and ':' not in m[1] or (m[0], m[1]) in seen: continue
            try: sel, line, result, types = declare(m)
            except Unknown as e:
                if wanted(m[1].rstrip('_')): skipped.append(f'{c} {m[1]}: {e}')
                continue
            seen.add((m[0], m[1]))
            if wanted(sel): lines.append(line + ';'); model.setdefault(c, []).append([m[0], sel, result, types])
        bodies[c] = list(dict.fromkeys(lines))
    protos = {}
    for p in PROTOCOLS:
        if words is not None and p not in words and p not in ('NSCopying', 'NSFastEnumeration', 'CAMediaTiming', 'UITextInputTraits', 'UITraitEnvironment', 'UIResponderStandardEditActions', 'UIContentContainer'): continue
        if p not in protocols: continue
        need, may = [], []
        for m in protocols[p][1]:
            try: sel, line, result, types = declare(m)
            except Unknown as e: continue
            if wanted(sel): (may if m[4] else need).append(line + ';'); model.setdefault('@' + p, []).append([m[0], sel, result, types])
        protos[p] = (need, may)
    out = [HEAD]
    text_so_far = '\n'.join(l for b in bodies.values() for l in b) + '\n'.join(l for b in protos.values() for x in b for l in x)
    source_text = '\n'.join(sources)
    for e in sorted(enums):
        base, items, names = enums[e]
        # Trimmed: only the values that the sources name, and what those are made of.
        if words is None: keep = [i for i in items] if re.search(r'\b%s\b' % e, text_so_far) else []
        else:
            keep, need = [], {a for a, _ in items if a in words}
            for a, v in reversed(items):
                if a in need: need |= set(re.findall(r'\w+', value(e, v)))
            keep = [i for i in items if i[0] in need]
        if not keep and not re.search(r'\b%s\b' % e, text_so_far + source_text): continue
        out.append(f"typedef {PLAIN.get(base, base)} {e};" + (' enum : %s { %s };' % (e, ', '.join(f'{a} = {value(e, v)}' for a, v in keep)) if keep else ''))
    names = set(order) | {c for c in used_classes if re.search(r'\b%s\b' % c, text_so_far)}
    out.append('\n@class ' + ', '.join(sorted(names)) + ';')
    used = {p.strip() for l in re.findall(r'id<([\w, ]+)>', text_so_far + source_text) for p in l.split(',')} - {'NSObject'}
    out.append('@protocol ' + ', '.join(sorted(used | set(protos))) + ';\n')
    out.append('// Classes are looked up by name when the app runs, so it does not matter which framework holds them.')
    out.append('extern Class objc_getClass(const char *name);\n#define K(T) ((Class)objc_getClass(#T))\n')
    out.append('@protocol NSObject\n- (BOOL)respondsToSelector:(SEL)a;\n- (BOOL)isEqual:(id)a;\n- (BOOL)isKindOfClass:(Class)a;\n- (NSUInteger)hash;\n- (Class)class;\n- (NSString *)description;\n- (instancetype)self;\n@end')
    for p in sorted(protos, key=lambda p: (len([x for x in protocols[p][0] if x in protos]), p)):
        need, may = protos[p]
        parents = ['NSObject'] + [x for x in protocols[p][0] if x in protos]
        out.append(f"@protocol {p} <{', '.join(parents)}>\n" + '\n'.join(need) + ('\n@optional\n' + '\n'.join(may) if may else '') + '\n@end')
    for c in order:
        if c == 'NSObject': out.append('// The compiler counts on NSObject being one pointer long.\n__attribute__((objc_root_class)) @interface NSObject <NSObject> {\n    Class isa;\n}')
        else:
            extra = [p for p in {'UIResponder': ['UIResponderStandardEditActions'], 'CALayer': ['CAMediaTiming'], 'CAAnimation': ['CAMediaTiming'], 'UITextField': ['UITextInputTraits'], 'UITextView': ['UITextInputTraits'], 'NSString': ['NSCopying'], 'NSNumber': ['NSCopying'], 'NSURL': ['NSCopying'], 'NSArray': ['NSFastEnumeration'], 'NSSet': ['NSFastEnumeration'], 'NSDictionary': ['NSFastEnumeration'], 'NSIndexPath': ['NSCopying'], 'UIView': ['UITraitEnvironment'], 'UIViewController': ['UITraitEnvironment', 'UIContentContainer'], 'NSUUID': ['NSCopying']}.get(c, []) if p in protos]
            out.append(f"@interface {c} : {classes[c][0]}" + (f" <{', '.join(extra)}>" if extra else ''))
        out.append('\n'.join(bodies[c]) + '\n@end')
        if c == 'NSString': out.append('@interface NSConstantString : NSString\n@end')
    for n, v in sorted(constants.items()):
        if words is not None and n in words and re.fullmatch(r'-?\w+', v): out.append(f'#define {n} ({v})')
    for n in sorted(statics):
        if words is None or n in words:
            try: t = conv(statics[n])
            except Unknown: continue
            if '(^' in t: continue
            if words is not None or where.get(n) in ('objc2-ui-kit', 'objc2-web-kit', 'objc2-foundation'): out.append(f"extern {t}{'' if t.endswith('*') else ' '}{'const ' if t.endswith('*') else ''}{n}; // {where[n][6:]}")
    for n in sorted(functions):
        if words is None or words is not None and n not in words: continue
        if 'WritingTools' in n: continue
        try: out.append(f"extern {conv(functions[n][1])} {n}({', '.join(conv(a.split(':', 1)[1]) for a in functions[n][0] if 'MainThreadMarker' not in a) or 'void'}); // {where[n][6:]}")
        except (Unknown, IndexError): continue
    out.append('#pragma clang diagnostic pop\n')
    pathlib.Path(sys.argv[2]).write_text('\n'.join(out))
    pathlib.Path(sys.argv[2]).with_suffix('.json').write_text(json.dumps({'classes': {c: [classes[c][0], model.get(c, [])] for c in order}, 'protocols': {p: model.get('@' + p, []) for p in protos}, 'where': where}))
    if words is not None:
        for k, v in too_new.items():
            if wanted(k.split()[1]): print(f'   needs iOS {v}: {k}')
    print(f"{len(order)} classes, {sum(len(b) for b in bodies.values())} methods, {len(protos)} protocols; not written: {len(skipped)}")
    for s in skipped[:400 if '-v' in sys.argv else 25]: print('  ', s)
main()
