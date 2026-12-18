import re, sys

path = '/Users/shuzhiqing/smsg/work/dec/NetResponseHelper.lua'
src = open(path).read()
lines = src.split('\n')

# map act -> callback name
act2cb = {}
for m in re.finditer(r'\["([^"]+)"\]\s*=\s*Callback\.(\w+)', src):
    act2cb[m.group(1)] = m.group(2)

# function bodies
funcs = {}
cur = None
buf = []
for l in lines:
    m = re.match(r'^function (Callback\.\w+|\w+)\s*\(', l)
    if m:
        cur = m.group(1).split('.')[-1]
        buf = [l]
    elif cur is not None:
        buf.append(l)
        if l.startswith('end'):
            funcs[cur] = '\n'.join(buf)
            cur = None

for arg in sys.argv[1:]:
    if arg + 'Rq' in act2cb:
        cb = act2cb[arg + 'Rq']
        print('=' * 20, arg, '->', cb)
        print(funcs.get(cb, 'NO FUNC ' + cb))
    else:
        print('=' * 20, arg, 'NO CALLBACK MAPPING')
