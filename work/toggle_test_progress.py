import os
import sys
p = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ext_src/src/com/single/gm/LocalServerExt.java')
s = open(p, encoding='utf-8').read()
start = '                    // TEST-PROGRESS-START\n'
end = '                    // TEST-PROGRESS-END\n'
body = '''                    JSONObject tu = st.optJSONObject("uinfo");
                    tu.put("lv", 130);
                    tu.put("exp", 0);
                    JSONArray thls = st.optJSONArray("hls");
                    boolean has733 = false, has1101 = false;
                    for (int ti = 0; ti < thls.length(); ti++) {
                        JSONObject th = thls.optJSONObject(ti);
                        if (th != null && th.optInt("shid", 0) == 733) has733 = true;
                        if (th != null && th.optInt("shid", 0) == 1101) has1101 = true;
                    }
                    if (!has733) {
                        JSONObject th = putHero(st, 733);
                        th.put("lv", 100); th.put("exp", 0);
                        th.put("hp", Math.max(th.optInt("hp", 0), 20000));
                        th.put("pha", Math.max(th.optInt("pha", 0), 3000));
                        th.put("phd", Math.max(th.optInt("phd", 0), 2000));
                    }
                    if (!has1101) {
                        JSONObject th = putHero(st, 1101);
                        th.put("lv", 120); th.put("exp", 0);
                        th.put("hp", Math.max(th.optInt("hp", 0), 40000));
                        th.put("pha", Math.max(th.optInt("pha", 0), 5000));
                        th.put("phd", Math.max(th.optInt("phd", 0), 3000));
                        th.put("sdfid", 0);
                    }
'''
mode = sys.argv[1].lower()
i = s.index(start) + len(start)
j = s.index(end, i)
s = s[:i] + (body if mode == 'on' else '') + s[j:]
open(p, 'w', encoding='utf-8').write(s)
print('test-progress', mode)
