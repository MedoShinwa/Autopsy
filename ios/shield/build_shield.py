#!/usr/bin/env python3
"""Turns AdGuard's filter lists into the files the iPhone app blocks ads with.

  build_shield.py --converter ConverterTool --registry FiltersRegistry --scriptlets DIR --extended-css DIR --out DIR

ads.json, trackers.json   rules for WebKit's own content blocker, made by AdGuard's SafariConverterLib
sites.txt                 what WebKit cannot do itself: styles and small scripts for single sites, read by ../../src/shield.blood
"""
import argparse, json, re, subprocess, pathlib, collections, tempfile
a = argparse.ArgumentParser()
for k in ('converter', 'registry', 'scriptlets', 'extended-css', 'out'): a.add_argument('--' + k, required=True)
a = a.parse_args()
lists = pathlib.Path(a.registry) / 'platforms/ios/filters'
out = pathlib.Path(a.out); out.mkdir(parents=True, exist_ok=True)

def read(name, skip=()):
    """The rules of a list, without comments and without the sections in `skip`."""
    rules, off = [], False
    for line in (lists / name).read_text('utf-8').splitlines():
        line = line.strip()
        if line.startswith('!'):
            if any(s in line for s in skip): off = True
            elif line.startswith('!---') or 'section' in line.lower() or 'NOTE' in line: off = False
        elif line and not line.startswith('[Adblock') and not off: rules.append(line)
    return rules

def ascii_domain(d):
    """WebKit wants lower case ASCII. None when there is no such form."""
    star, d = d.startswith('*'), d.lstrip('*')
    try: d = '.'.join(p.lower() if p.isascii() else p.lower().encode('idna').decode() for p in d.split('.'))
    except UnicodeError: return None
    return ('*' if star else '') + d

def convert(name, rules):
    with tempfile.TemporaryDirectory() as t:
        t = pathlib.Path(t); (t / 'in').write_text('\n'.join(rules) + '\n', 'utf-8')
        subprocess.run([a.converter, 'convert', '-s', '17.0', '-a', 'true', '--input-path', t / 'in', '--safari-rules-json-path', t / 'json',
                        '--advanced-blocking-rules-path', t / 'adv'], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        kept = []
        for r in json.loads((t / 'json').read_text('utf-8')):
            ok = True
            for k in ('if-domain', 'unless-domain'):
                if k in r['trigger']:
                    r['trigger'][k] = [d for d in map(ascii_domain, r['trigger'][k]) if d]
                    ok = ok and bool(r['trigger'][k])
            if ok: kept.append(r)
        (out / f'{name}.json').write_text(json.dumps(kept, separators=(',', ':')), 'ascii')
        print(f'{name}: {len(rules)} rules in, {len(kept)} for WebKit')
        return (t / 'adv').read_text('utf-8').splitlines()

adv = convert('ads', [r for n in ('2_optimized', '11_optimized', '112_optimized', '20_optimized') for r in read(n + '.txt')])
adv += convert('trackers', read('3.txt', skip=('cname_adservers', 'CNAME disguised')))

# ---- rules for single sites
MARK = re.compile(r'#(@?)(%#|\$\?#|\?#|\$#)')
core = {n: s['scriptlet'] for s in json.loads((pathlib.Path(a.scriptlets) / 'dist/scriptlets.corelibs.json').read_text())['scriptlets'] for n in s['names']}
first = {n: s['names'][0] for s in json.loads((pathlib.Path(a.scriptlets) / 'dist/scriptlets.corelibs.json').read_text())['scriptlets'] for n in s['names']}
rules, undo, bare = {}, collections.defaultdict(set), set()
dropped, left = collections.Counter(), []

def path_test(p):
    """AdGuard's $path as a regular expression for JavaScript."""
    if len(p) > 1 and p[0] == p[-1] == '/' and re.search(r'[\\^$()[\]|+?]', p): return p[1:-1]
    s, e = p.startswith('|'), p.endswith('|')
    p = re.escape(p.strip('|')).replace(r'\*', '.*').replace('/', r'\/').replace(r'\-', '-').replace(r'\_', '_')
    return ('^' if s else '') + p + ('$' if e else '')

def arguments(text):
    """The strings in scriptlet('a', "b"). Quotes inside are escaped with a backslash, other backslashes stay."""
    args, i = [], 0
    while i < len(text):
        q = text[i]
        if q in '\'"':
            j, s = i + 1, ''
            while j < len(text) and text[j] != q:
                if text[j] == '\\' and j + 1 < len(text) and text[j + 1] == q: s += q; j += 2
                else: s += text[j]; j += 1
            if j >= len(text): return None
            args.append(s); i = j + 1
        elif q in ', \t': i += 1
        else: return None
    return args

for line in adv:
    path = ''
    body = line
    extra = []
    if body.startswith('[$'):
        # modifiers end at the first "]" that is followed by a domain or a marker
        m = re.match(r'\[\$(.*?)\](?=[a-z0-9*~#])', body)
        if not m: dropped['modifiers'] += 1; continue
        mods = dict(x.split('=', 1) for x in re.split(r',(?=(?:path|domain|app|url)=)', m[1]) if '=' in x)
        if set(mods) - {'path', 'domain'}: dropped['modifiers'] += 1; continue
        path = path_test(mods.get('path', '')) if 'path' in mods else ''
        extra = mods.get('domain', '').split('|') if 'domain' in mods else []
        body = body[m.end():]
    if body.startswith('@@'):
        m = re.fullmatch(r'@@\|\|([^/^*]+)\^?\$(.*)', body)
        g = re.fullmatch(r'@@(?:\*?)\$(.*)', body)
        kinds = {'generichide', 'ghide', 'elemhide', 'ehide', 'document'}
        if m and set(m[2].split(',')) & kinds: bare.add(m[1])
        elif g and set(g[1].split(',')) & kinds and 'domain=' in g[1]:
            bare |= {d for d in re.search(r'domain=([^,]*)', g[1])[1].split('|') if not d.startswith('~')}
        else: dropped['exceptions'] += 1; left.append(body)
        continue
    m = MARK.search(body)
    if not m: dropped['other'] += 1; continue
    domains = [d for d in body[:m.start()].split(',') if d] + extra
    content, kind = body[m.end():], m[2]
    if any(d.startswith('/') for d in domains): dropped['regular expression domains'] += 1; continue
    on = [ascii_domain(d) for d in domains if not d.startswith('~')]; off = {ascii_domain(d[1:]) for d in domains if d.startswith('~')}
    if None in on or None in off: dropped['domains'] += 1; continue
    if kind == '%#' and content.startswith('//scriptlet('):
        args = arguments(content[len('//scriptlet('):].rstrip()[:-1])
        if not args or args[0] not in core: dropped['scriptlets ' + (args[0] if args else '?')] += 1; continue
        args[0] = first[args[0]]
        key = ('s', json.dumps(args, ensure_ascii=True, separators=(',', ':')), path)
    elif kind == '%#': key = ('j', content, path)
    elif kind == '$#': key = ('c', json.dumps(content), path)
    elif kind == '?#': key = ('e', json.dumps(content + ' { display: none !important; }'), path)
    else: key = ('e', json.dumps(content), path)
    if m[1]:
        undo[key] |= set(on) or {'*'}
        continue
    r = rules.setdefault(key, {'on': set(), 'off': set(), 'all': False})
    r['on'] |= set(on); r['off'] |= off; r['all'] = r['all'] or not on
for k, d in undo.items():
    if k in rules: rules[k]['off'] |= d

# scripts that are not valid would break every other one for the same site
js = [k for k in rules if k[0] == 'j']
check = subprocess.run(['node', '-e', '''const a=JSON.parse(require("fs").readFileSync(0,"utf8"));console.log(JSON.stringify(a.map(s=>{try{new Function(s);return 1}catch(e){return 0}})))'''],
                       input=json.dumps([k[1] for k in js]), capture_output=True, text=True, check=True)
for k, ok in zip(js, json.loads(check.stdout)):
    if not ok or '\n' in k[1]: del rules[k]; dropped['invalid scripts'] += 1

where, lines, used = collections.defaultdict(list), [], {}
for k, r in rules.items():
    kind, payload, path = k
    if '*' in r['off']: dropped['switched off'] += 1; continue
    if r['all']:
        # A script or AdGuard's own CSS engine on every page would slow all of them down for a handful of rules.
        plain = kind == 'e' and payload.endswith(' { display: none !important; }"') and not re.search(r':(?!not|is|where|has|first|last|nth|empty)', payload)
        if plain: kind = 'c'
        elif kind != 'c': dropped['for every site'] += 1; continue
    if kind == 's':
        name = json.loads(payload)[0]
        payload = f'{used.setdefault(name, len(used))}\t{payload}'
    n = len(lines)
    lines.append('\t'.join(['R', kind, ','.join(sorted(r['off'])), path, payload]))
    for d in (['*'] if r['all'] else sorted(r['on'])): where[d].append(n)
css = (pathlib.Path(a.extended_css) / 'dist/extended-css.min.js').read_text('utf-8')
def one_line(s):
    s = '\n'.join(l for l in s.strip().splitlines() if not l.startswith('//'))
    return json.dumps(s, ensure_ascii=True)
with open(out / 'sites.txt', 'w', encoding='utf-8', newline='\n') as f:
    f.write('autopsy-shield\t1\n')
    f.write('X\t' + one_line(css) + '\n')
    for name in used: f.write('S\t' + one_line(core[name]) + '\n')
    f.write('N\t' + ','.join(sorted(bare)) + '\n')
    for l in lines: f.write(l + '\n')
    for d, ns in sorted(where.items()): f.write(f'D\t{d}\t' + ','.join(map(str, ns)) + '\n')
print(f'sites: {len(lines)} rules for {len(where)} sites, {len(used)} scriptlets, {(out / "sites.txt").stat().st_size >> 10} KB; left out: {dict(dropped)}')
