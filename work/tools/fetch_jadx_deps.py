import os, re, sys, urllib.request, xml.etree.ElementTree as ET

BASE = 'https://maven.aliyun.com/repository/public/'
GROUPS = ['https://maven.aliyun.com/repository/public/', 'https://maven.aliyun.com/repository/google/']
OUT = '/Users/shuzhiqing/smsg/work/tools/jadxlibs'
os.makedirs(OUT, exist_ok=True)
seen = set()
queue = []


def fetch(url):
    req = urllib.request.Request(url)
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read()


def add_dep(g, a, v, scope='runtime', optional=False):
    if optional:
        return
    key = (g, a, v)
    if key in seen:
        return
    seen.add(key)
    queue.append(key)


def resolve_pom(g, a, v, prop):
    path = f'{g.replace(".", "/")}/{a}/{v}/{a}-{v}.pom'
    txt = None
    for base in GROUPS:
        try:
            txt = fetch(base + path).decode('utf-8', 'ignore')
            break
        except Exception as e:
            pass
    if txt is None:
        print('NO POM', g, a, v)
        return
    # crude property resolution
    root = ET.fromstring(txt)
    ns = root.tag.split('}')[0] + '}' if '}' in root.tag else ''
    def t(x):
        el = root.find(ns + x)
        return el.text if el is not None else None
    pvals = dict(prop)
    pv = root.find(ns + 'properties')
    if pv is not None:
        for c in pv:
            name = c.tag.split('}')[-1]
            pvals[name] = (c.text or '').strip()
    pvals.setdefault('project.version', v)
    pvals.setdefault('project.groupId', g)
    pvals.setdefault('version', v)
    def sub(s):
        if not s: return s
        for _ in range(5):
            s2 = re.sub(r'\$\{([^}]+)\}', lambda m: pvals.get(m.group(1), m.group(0)), s)
            if s2 == s: break
            s = s2
        return s
    deps = root.find(ns + 'dependencies')
    if deps is None:
        return
    for d in deps.findall(ns + 'dependency'):
        dg = sub((d.findtext(ns + 'groupId') or '').strip())
        da = sub((d.findtext(ns + 'artifactId') or '').strip())
        dv = sub((d.findtext(ns + 'version') or '').strip())
        ds = (d.findtext(ns + 'scope') or 'compile').strip()
        opt = (d.findtext(ns + 'optional') or 'false').strip() == 'true'
        if ds in ('test', 'provided', 'system') or opt or not dg or not da or not dv:
            continue
        add_dep(dg, da, dv)


prop = {}
resolve_pom('io.github.skylot', 'jadx-cli', '1.5.1', prop)
while True:
    if not queue:
        break
    g, a, v = queue.pop(0)
    resolve_pom(g, a, v, prop)
    jpath = f'{g.replace(".", "/")}/{a}/{v}/{a}-{v}.jar'
    out = os.path.join(OUT, f'{a}-{v}.jar')
    if os.path.exists(out) and os.path.getsize(out) > 1000:
        continue
    ok = False
    for base in GROUPS:
        try:
            data = fetch(base + jpath)
            open(out, 'wb').write(data)
            print('got', a, v, len(data))
            ok = True
            break
        except Exception as e:
            pass
    if not ok:
        print('MISSING JAR', g, a, v)

# also download jadx-cli jar itself
for g, a, v in [('io.github.skylot', 'jadx-cli', '1.5.1')]:
    p = f'{g.replace(".", "/")}/{a}/{v}/{a}-{v}.jar'
    out = os.path.join(OUT, f'{a}-{v}.jar')
    open(out, 'wb').write(fetch(BASE + p))
    print('got cli')
print('DONE', len(os.listdir(OUT)))
