import sys, os, threading, urllib.request, time

url, out = sys.argv[1], sys.argv[2]
nthreads = int(sys.argv[3]) if len(sys.argv) > 3 else 8
req = urllib.request.Request(url, method='HEAD')
with urllib.request.urlopen(req, timeout=30) as r:
    total = int(r.headers['Content-Length'])
have = os.path.getsize(out) if os.path.exists(out) else 0
print('total', total, 'have', have, flush=True)
if have >= total:
    sys.exit(0)
rem = total - have
chunk = (rem + nthreads - 1) // nthreads
parts = [None] * nthreads


def dl(i):
    s = have + i * chunk
    e = min(total - 1, s + chunk - 1)
    if s > e:
        parts[i] = b''
        return
    buf = bytearray()
    for attempt in range(10):
        try:
            rq = urllib.request.Request(url, headers={'Range': f'bytes={s+len(buf)}-{e}'})
            with urllib.request.urlopen(rq, timeout=60) as r:
                while True:
                    b = r.read(65536)
                    if not b:
                        break
                    buf.extend(b)
            if len(buf) == e - s + 1:
                break
        except Exception as ex:
            print('retry', i, ex, flush=True)
            time.sleep(2)
    parts[i] = bytes(buf)


ths = [threading.Thread(target=dl, args=(i,)) for i in range(nthreads)]
for t in ths:
    t.start()
last = time.time()
while any(t.is_alive() for t in ths):
    time.sleep(5)
    if time.time() - last > 15:
        got = sum(len(p) for p in parts if p)
        print(f'progress {have+got}/{total}', flush=True)
        last = time.time()
for t in ths:
    t.join()
with open(out, 'ab') as f:
    for p in parts:
        if p:
            f.write(p)
print('done', os.path.getsize(out), flush=True)
