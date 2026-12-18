#!/usr/bin/env python3
import subprocess, sys, re, time, os, xml.etree.ElementTree as ET

DEV = os.environ.get('ADB_DEV', '47RUN24B29G05435')


def adb(*args, **kw):
    return subprocess.run(['adb', '-s', DEV] + list(args), capture_output=True, text=True, timeout=kw.get('timeout', 30))


def dump():
    adb('shell', 'uiautomator', 'dump', '/sdcard/ui.xml')
    r = adb('shell', 'cat', '/sdcard/ui.xml')
    txt = r.stdout
    i = txt.find('<?xml')
    if i < 0:
        return []
    try:
        root = ET.fromstring(txt[i:])
    except Exception:
        return []
    nodes = []
    for n in root.iter('node'):
        b = n.get('bounds', '')
        m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', b)
        if not m:
            continue
        x1, y1, x2, y2 = map(int, m.groups())
        nodes.append({'text': n.get('text', ''), 'desc': n.get('content-desc', ''), 'x': (x1 + x2) // 2, 'y': (y1 + y2) // 2, 'bounds': b})
    return nodes


def find(nodes, s):
    for n in nodes:
        if n['text'] == s or n['desc'] == s:
            return n
    for n in nodes:
        if s in n['text'] or s in n['desc']:
            return n
    return None


def main():
    cmd = sys.argv[1]
    if cmd == 'texts':
        for n in dump():
            if n['text'] or n['desc']:
                print(n['x'], n['y'], repr(n['text'] or n['desc']))
    elif cmd == 'tap':
        s = sys.argv[2]
        nodes = dump()
        n = find(nodes, s)
        if not n:
            print('NOT FOUND:', s)
            for x in nodes:
                if x['text'] or x['desc']:
                    print('  ', x['x'], x['y'], repr(x['text'] or x['desc']))
            sys.exit(1)
        print('tap', s, n['x'], n['y'])
        adb('shell', 'input', 'tap', str(n['x']), str(n['y']))
    elif cmd == 'tap_xy':
        adb('shell', 'input', 'tap', sys.argv[2], sys.argv[3])
    elif cmd == 'shot':
        name = sys.argv[2]
        raw = subprocess.run(['adb', '-s', DEV, 'exec-out', 'screencap', '-p'], capture_output=True).stdout
        with open('/tmp/_shot.png', 'wb') as f:
            f.write(raw)
        subprocess.run(['sips', '-Z', sys.argv[3] if len(sys.argv) > 3 else '900', '/tmp/_shot.png', '--out', name], capture_output=True)
        print('saved', name)
    elif cmd == 'wait_text':
        s = sys.argv[2]
        t = int(sys.argv[3]) if len(sys.argv) > 3 else 15
        for _ in range(t):
            n = find(dump(), s)
            if n:
                print('found', s, n['x'], n['y'])
                return
            time.sleep(1)
        print('timeout waiting', s)


if __name__ == '__main__':
    main()
