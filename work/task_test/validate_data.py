# -*- coding: utf-8 -*-
import io, csv, json, os, re, collections

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def load(p):
    return json.load(io.open(os.path.join(root, p), encoding="utf-8"))

ext = load("ext_assets/ext_skills.json")
gs = load("apktool_test/assets/gm_static.json")
heroes = gs["heroes"]

# ---------- learnable passives validation ----------
rows = list(csv.DictReader(io.open(os.path.join(root, "task_test", "audit", "passives.tsv"), encoding="utf-8"), delimiter="\t"))
group_skill_ids = set()
for g in ext["groups"].values():
    for sid in g.get("skills", []):
        group_skill_ids.add(str(sid))

def parse_diff(s):
    d = {}
    for part in s.split(";"):
        if "=" in part:
            k, v = part.split("=", 1)
            d[k] = v
    return d

def num(x):
    try:
        return float(x)
    except Exception:
        return None

mismatches = []
checked = 0
for r in rows:
    sid = r["id"]
    if sid not in group_skill_ids and not (8001 <= int(sid) <= 8379):
        continue
    checked += 1
    first = r["remark"].split(" / ")[0].strip()
    diff = parse_diff(r["diff"])
    exp = None
    if "闪躲概率增加" in first:
        exp = ("dodgeChance", num(re.search(r"增加(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif "命中概率" in first:
        m = re.search(r"增加(\d+(?:\.\d+)?)%", first)
        exp = ("hitChance", num(m.group(1)) / 100)
    elif "暴击概率增加" in first:
        exp = ("critChance", num(re.search(r"增加(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif "格挡概率增加" in first:
        exp = ("blockChance", num(re.search(r"增加(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif "反击概率增加" in first:
        exp = ("counterChance", num(re.search(r"增加(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif "最大生命值" in first and "%" in first:
        exp = ("maxhp", 10000 * (1 + num(re.search(r"(\d+(?:\.\d+)?)%", first).group(1)) / 100))
    elif "最大攻击力" in first and "%" in first:
        exp = ("atkMul", 1 + num(re.search(r"(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif ("最大防御力" in first or "最攻防御力" in first) and "%" in first:
        exp = ("dmgTakenMul", 1 - num(re.search(r"(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif "最大生命值" in first:
        exp = ("maxhp", 10000 + num(re.search(r"(\d+)", first).group(1)))
    elif "最大攻击力" in first:
        exp = ("flatAtk", num(re.search(r"(\d+)", first).group(1)))
    elif "最大防御力" in first or "最攻防御力" in first:
        v = num(re.search(r"(\d+)", first).group(1))
        exp = ("dmgTakenMul", 1 - min(0.4, v / (v + 8000.0)))
    elif "被目标反击的几率减少" in first:
        exp = ("hideChance", num(re.search(r"(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif "被目标格挡的几率减少" in first:
        exp = ("breakChance", num(re.search(r"(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    elif "受到爆击伤害的几率减少" in first or "受到暴击伤害的几率减少" in first:
        exp = ("critResist", num(re.search(r"(\d+(?:\.\d+)?)%", first).group(1)) / 100)
    if exp is None:
        mismatches.append((sid, first, "UNPARSED-RULE", r["diff"]))
        continue
    k, v = exp
    got = num(diff.get(k))
    if got is None or abs(got - v) > 1e-4:
        mismatches.append((sid, first, f"{k} expected {v} got {got}", r["diff"]))
print("learnable checked:", checked, "mismatches:", len(mismatches))
for m in mismatches[:20]:
    print("  ", m)

# ---------- combo consistency ----------
combos = ext["comboSkills"]
sig_map = collections.defaultdict(list)
for idx, c in enumerate(combos):
    key = (c["skillId"], tuple(sorted(set([c["heroId"]] + list(c["need"])))))
    sig_map[key].append((idx, c["heroId"], c["name"], c["desc"]))
print("\ncombo raw rows:", len(combos), "unique combat combos (skillId + member set):", len(sig_map))
self_need = [c for c in combos if c["heroId"] in c["need"]]
print("combo rows with self in need:", len(self_need))
# duplicate signatures with differing desc effect
diff_effect = []
for k, v in sig_map.items():
    stats = set()
    for _, _, nm, desc in v:
        m = re.search(r"(生命|攻击|防御)(?:提高|提升|增加)?\s*(\d+)%", desc)
        stats.add((m.group(1), m.group(2)) if m else desc)
    if len(stats) > 1:
        diff_effect.append((k, v, stats))
print("duplicate signature groups with differing effect text:", len(diff_effect))
for d in diff_effect[:10]:
    print("  ", d)

# verify combos.tsv matched == expected unique combos in participant set
crows = list(csv.DictReader(io.open(os.path.join(root, "task_test", "audit", "combos.tsv"), encoding="utf-8"), delimiter="\t"))
base_sets = collections.defaultdict(list)
for k, v in sig_map.items():
    base_sets[k[0]].append(set(k[1]))
bad = 0
for r in crows:
    members = set([int(r["heroId"])] + json.loads(r["need"]))
    exp = 0
    for sid, sets in base_sets.items():
        for s in sets:
            if s <= members and s in sets:
                # count unique key once
                pass
    exp = sum(1 for (sid, mem) in sig_map if set(mem) <= members)
    if exp != int(r["matched"]):
        bad += 1
        if bad <= 10:
            print("combo expected mismatch", r["index"], r["name"], "expected", exp, "matched", r["matched"])
print("combo matched-count mismatches:", bad, "/", len(crows))
print("combo verification rows with own combo matched:", sum(1 for r in crows if int(r["matched"]) >= 1))
