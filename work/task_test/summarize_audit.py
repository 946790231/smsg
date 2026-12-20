# -*- coding: utf-8 -*-
import json, io, os, csv

def load(p):
    with io.open(p, encoding="utf-8") as f:
        return json.load(f)

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ext = load(os.path.join(root, "ext_assets", "ext_skills.json"))
hero = load(os.path.join(root, "static_json", "hero.json"))
n = len(hero["heroName"])
heroes = {}
for i in range(n):
    heroes[hero["systemHeroId"][i]] = {k: hero[k][i] for k in hero}
hero_passive_use = {}
for shid, h in heroes.items():
    for k in ("skill1","skill2","skill3","skill4"):
        if h[k]:
            hero_passive_use.setdefault(str(h[k]), set()).add(h["heroName"])

rows = list(csv.DictReader(io.open(os.path.join(root, "task_test", "audit", "passives.tsv"), encoding="utf-8"), delimiter="\t"))
out = []
w = out.append
w("== HERO PASSIVES: empty diff ==")
for r in rows:
    if r["id"] in hero_passive_use and not r["diff"].strip():
        w("%s %s | %s | used: %s" % (r["id"], r["name"], r["remark"], ",".join(sorted(hero_passive_use[r["id"]]))))
w("\n== ALL PASSIVES: empty diff (non-combo) ==")
empty = [r for r in rows if not r["diff"].strip()]
w("count %d / %d" % (len(empty), len(rows)))
for r in empty[:40]:
    w("%s %s | %s | show=%s" % (r["id"], r["name"], r["remark"], r["has_fx_show"]))
w("\n== HERO PASSIVES table ==")
for r in rows:
    if r["id"] in hero_passive_use:
        w("%-4s %-8s | %s | diff: %s" % (r["id"], r["name"], r["remark"], r["diff"][:400]))

w("\n== ACTIVES ==")
arows = list(csv.DictReader(io.open(os.path.join(root, "task_test", "audit", "actives.tsv"), encoding="utf-8"), delimiter="\t"))
for r in arows:
    w("%-4s %-7s prop=%s c=%s cast=%s n=%s defs=[%s] buffs=[%s] actor=[%s]" % (r["id"], r["name"], r["prop"], r["career"], r["cast_id"], r["defs_n"], r["defs"], r["buffs"], r["actor_states"][:260]))
    w("      remark: " + r["remark"])
    w("      target: " + r["target_states"])

with io.open(os.path.join(root, "task_test", "audit", "summary.txt"), "w", encoding="utf-8") as f:
    f.write("\n".join(out))
print("\n".join(out[:60]))
