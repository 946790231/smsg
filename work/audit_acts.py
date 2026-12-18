import re

src = open('/Users/shuzhiqing/smsg/work/jadx_out/sources/com/single/gm/LocalServer.java').read()
server = set()
for m in re.finditer(r'"([A-Za-z][A-Za-z0-9_]*\.[A-Za-z0-9_]+)"\s*\.equals\(str\)', src):
    server.add(m.group(1))
for m in re.finditer(r'str\s*\.equals\("([A-Za-z][A-Za-z0-9_]*\.[A-Za-z0-9_]+)"\)', src):
    server.add(m.group(1))
# also prefixed switches like "Activity." ? inspect separately

client = set()
for line in open('/Users/shuzhiqing/smsg/work/dec/NetRequestHelper.lua'):
    for m in re.finditer(r'NetReqAct\("([^"]+)"', line):
        client.add(m.group(1))
# extra requests not via NetReqAct
extra = ['Gm.cmd']
client |= set(extra)

print('server handled (%d):' % len(server))
print(' '.join(sorted(server)))
print()
print('client requests (%d):' % len(client))
print(' '.join(sorted(client)))
print()
missing = sorted(client - server)
print('MISSING in server (%d):' % len(missing))
for a in missing:
    print('  ', a)
print()
print('server extra:', sorted(server - client))
