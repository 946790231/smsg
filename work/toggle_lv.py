import os
import re, sys
p = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ext_src/src/com/single/gm/LocalServerExt.java')
s = open(p, encoding='utf-8').read()
lv = sys.argv[1]
s2 = re.sub(r'(u\.put\("un", rn\);\s*\n\s*u\.put\("lv", )\d+(\);)', r'\g<1>' + lv + r'\g<2>', s)
if s2 == s:
    print('no change (check pattern)')
else:
    print('toggled freshUserState lv ->', lv)
open(p, 'w', encoding='utf-8').write(s2)
