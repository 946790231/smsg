import shutil, os, sys

BASE = os.path.dirname(os.path.abspath(__file__))
src = os.path.join(BASE, 'smali_out')
dst = os.path.join(BASE, 'smali_patched')
if os.path.exists(dst):
    shutil.rmtree(dst)
shutil.copytree(src, dst)

p = os.path.join(dst, 'com/single/gm/LocalServer.smali')
s = open(p, encoding='utf-8').read()

# 1) hook LocalServer.handle() entry -> LocalServerExt.beforeHandle (boolean: true = fully handled)
needle = """.method private static handle(Lcom/single/gm/LocalServer$Client;Lorg/json/JSONObject;)V
    .registers 14
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

"""
repl = needle + """    invoke-static {p0, p1}, Lcom/single/gm/LocalServerExt;->beforeHandle(Lcom/single/gm/LocalServer$Client;Lorg/json/JSONObject;)Z

    move-result v0

    if-eqz v0, :cond_ext_handle

    return-void

    :cond_ext_handle
"""
if needle not in s:
    print('ERROR: handle() needle not found')
    sys.exit(1)
s = s.replace(needle, repl, 1)

# 2) hook LocalServer.handleStateful() entry -> LocalServerExt.handle()
needle2 = """.method private static handleStateful(Lcom/single/gm/LocalServer$Client;Ljava/lang/String;Ljava/lang/Object;Lorg/json/JSONObject;)V
    .registers 31
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    move-object/from16 v2, p2

    move-object/from16 v3, p3

    const-string v4, "Scene.loadForces"
"""
repl2 = """.method private static handleStateful(Lcom/single/gm/LocalServer$Client;Ljava/lang/String;Ljava/lang/Object;Lorg/json/JSONObject;)V
    .registers 31
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    move-object/from16 v2, p2

    move-object/from16 v3, p3

    invoke-static {v0, v1, v2, v3}, Lcom/single/gm/LocalServerExt;->handle(Lcom/single/gm/LocalServer$Client;Ljava/lang/String;Ljava/lang/Object;Lorg/json/JSONObject;)Z

    move-result v4

    if-eqz v4, :cond_ext_cont

    return-void

    :cond_ext_cont
    const-string v4, "Scene.loadForces"
"""
if needle2 not in s:
    print('ERROR: handleStateful() needle not found')
    sys.exit(1)
s = s.replace(needle2, repl2, 1)

# 3) replace LocalServer.simulate() with LocalServerExt.simulateBattle() (active-skill battle reports)
start = s.find('.method private static simulate(Ljava/util/List;Ljava/util/List;)Lorg/json/JSONObject;')
if start < 0:
    print('ERROR: simulate() needle not found')
    sys.exit(1)
end = s.find('.end method', start)
if end < 0:
    print('ERROR: simulate() end not found')
    sys.exit(1)
end += len('.end method')
new_method = """.method private static simulate(Ljava/util/List;Ljava/util/List;)Lorg/json/JSONObject;
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    invoke-static {p0, p1}, Lcom/single/gm/LocalServerExt;->simulateBattle(Ljava/util/List;Ljava/util/List;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0
.end method"""
s = s[:start] + new_method + s[end:]

open(p, 'w', encoding='utf-8').write(s)

# 4) normalize outgoing uhid/uhids to strings in LocalServer$Client.send before serialization
p2 = os.path.join(dst, 'com/single/gm/LocalServer$Client.smali')
s2 = open(p2, encoding='utf-8').read()
needle3 = ".method send(Lorg/json/JSONObject;)V\n    .registers 6\n"
repl3 = needle3 + "\n    invoke-static {p1}, Lcom/single/gm/LocalServerExt;->normalizeOutgoing(Lorg/json/JSONObject;)V\n"
if needle3 not in s2:
    print('ERROR: Client.send() needle not found')
    sys.exit(1)
s2 = s2.replace(needle3, repl3, 1)
open(p2, 'w', encoding='utf-8').write(s2)
print('patched ok')
