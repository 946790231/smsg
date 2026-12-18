import os
import sys
p = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ext_src/src/com/single/gm/LocalServerExt.java')
s = open(p, encoding='utf-8').read()
marker = '        hls.put(newHeroFromShid(shid, 100001L, 1));\n'
dupe = '        hls.put(newHeroFromShid(shid, 100002L, 0)); // TEST-DUPE\n'
mode = sys.argv[1]
if mode == 'on':
    if 'TEST-DUPE' not in s:
        s = s.replace(marker, marker + dupe, 1)
        open(p, 'w', encoding='utf-8').write(s)
    print('dupe on')
else:
    s = s.replace(dupe, '')
    open(p, 'w', encoding='utf-8').write(s)
    print('dupe off')
