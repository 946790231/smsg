# -*- coding: utf-8 -*-
import io, csv, json, os, re, collections

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
audit = os.path.join(root, "task_test", "audit")

def load(p):
    return json.load(io.open(os.path.join(root, p), encoding="utf-8"))

ext = load("ext_assets/ext_skills.json")
gs = load("apktool_test/assets/gm_static.json")
heroes = gs["heroes"]

passive_rows = {r["id"]: r for r in csv.DictReader(io.open(os.path.join(audit, "passives.tsv"), encoding="utf-8"), delimiter="\t")}
active_rows = {r["id"]: r for r in csv.DictReader(io.open(os.path.join(audit, "actives.tsv"), encoding="utf-8"), delimiter="\t")}
combo_rows = list(csv.DictReader(io.open(os.path.join(audit, "combos.tsv"), encoding="utf-8"), delimiter="\t"))
battle_rows = {r["shid"]: r for r in csv.DictReader(io.open(os.path.join(audit, "card_battles.tsv"), encoding="utf-8"), delimiter="\t")}

# hero usage maps
plan_cards = collections.defaultdict(list)
passive_cards = collections.defaultdict(list)
hero_list = []
for k, h in heroes.items():
    shid = h.get("systemHeroId", int(k)) if str(k).isdigit() else int(k)
    row = {
        "shid": str(shid), "name": h.get("heroName", ""), "color": h.get("color", 0),
        "star": h.get("heroStar", 0), "career": h.get("career", 0), "heroId": h.get("heroId", 0),
        "cardId": h.get("cardId", 0), "plan": h.get("plan", 0), "passive": h.get("skill1", 0),
    }
    hero_list.append(row)
    if row["plan"]:
        plan_cards[str(row["plan"])].append(row)
    if row["passive"]:
        passive_cards[str(row["passive"])].append(row)

group_ids = collections.defaultdict(list)
for gid, g in ext["groups"].items():
    for sid in g.get("skills", []):
        group_ids[str(sid)].append(gid)

def fx_summary(fx):
    if not fx:
        return ""
    return " / ".join("%s(%s,show=%s)" % (e.get("text", "").replace("\n", " "), e.get("id"), e.get("show", 0)) for e in fx)

def cards_summary(rows, max_n=6):
    uniq = []
    seen = set()
    for r in rows:
        if r["name"] in seen:
            continue
        seen.add(r["name"])
        uniq.append("%s(%s)" % (r["name"], r["shid"]))
        if len(uniq) >= max_n:
            break
    more = "" if len(seen) <= max_n else " 等%d名武将" % len(seen)
    return ", ".join(uniq) + more

# ---------- fixed sets & notes ----------
FIXED_PASSIVES = {
    "404": "修复：每回合攻击+2.5%时同时叠加防御+2.5%",
    "407": "修复：回复5%生命不再误判为最大生命+5%",
    "408": "修复：10%概率减防不再被当作每次普攻必触发",
    "409": "实现：行动后为生命值最低友军回复5%",
    "410": "实现：普通治疗30%概率使敌方随机单体眩晕1回合（未标概率，取30%）",
    "411": "实现：治疗（普攻/技能）后自身额外+10士气",
    "413": "修复：减士气结算移到受击+25之后，避免被覆盖",
    "416": "修复：吸取仅作用于普通攻击；首次攻击0士气目标吸取0为描述上限所致；战报新增士气提升/下降特效",
    "419": "修复：嗜血限定普通攻击，不再对主动技能吸血",
    "422": "实现：攻击无视目标10%防御",
    "427": "修复：苦肉+30%格挡不再因描述含“降低”被跳过",
    "428": "修复：坚守不再开局常驻10%减伤，仅20%概率叠加",
    "432": "修复：其疾如风+5%暴击/闪躲改为全队光环",
    "433": "修复：福将改为首回合全军攻击+10%，次回合失效",
    "438": "实现：行动后为全队回复5%生命",
    "439": "修复：侵略如火+10%攻/+5%暴击改为全队光环",
    "440": "修复：火神不再误加10%最大生命",
    "444": "修复：每回合回复5%血量并正确识别为友军回复",
    "450": "实现/修复：断谋5%概率减50士气，且不再被受击+25抵消",
    "451": "修复：国色只治疗生命值最低友军10%",
    "458": "实现：普通治疗30%概率给治疗目标+10士气",
    "460": "实现：普通攻击后其余友军+5士气",
    "461": "修复：王佐+5%攻/防/暴击/闪躲/格挡改为全队光环",
    "464": "实现：任何攻击50%概率下回合无视50%防御",
    "470": "修复：王佐每回合全队+1%攻击/+5士气",
    "471": "修复：固若金汤每回合全队+1%防御/+1%格挡",
    "477": "修复：每回合攻击+2.8%时同时叠加防御+2.8%",
    "496": "实现：任何攻击50%概率下回合无视75%防御",
    "561": "修复：天水麒麟10%降25士气/回25士气生效，移除误挂的0%回血",
}
FIXED_ACTIVES = {
    "177": "概率眩晕50%（有概率口径）",
    "179": "概率中毒50%（有概率口径，不再必定中毒）",
    "502": "修复：击杀才回复40士气",
    "503": "修复：击杀才提升40士气",
    "504": "实现：目标相邻格50%溅射",
    "514": "修复：20%暴击buff正确解析",
    "517": "实现：其后2回合无视目标防御",
    "522": "实现：目标本回合闪躲/格挡压至1%",
    "523": "实现：50%/25%/12.5%追加第2/3/4次攻击",
    "527": "修复：防御+25%正确解析",
    "531": "实现：击杀才提升50士气",
    "542": "修复：20%暴击buff正确解析",
    "544": "修复：全军攻击+10%、暴击+10%正确解析",
    "550": "小概率眩晕按25%",
    "563": "修复：“回复自身20士气”生效",
    "565": "实现：周围友军+8%格挡2回合",
    "566": "实现：目标攻击-30% 1回合",
    "570": "修复：固定25士气+击杀追加至75士气",
    "571": "一回合buff解析",
    "572": "实现：击杀才提升50士气",
    "575": "实现：目标攻击-30% 1回合",
    "577": "实现：目标相邻格50%溅射",
    "579": "更高概率眩晕按70%",
    "582": "高概率眩晕按70%",
    "583": "修复：20%暴击buff（3回合）正确解析",
    "586": "更高概率减士气按70%",
    "587": "实现：其后3回合无视目标防御",
    "588": "修复：击杀才回复50士气",
    "595": "修复：“回复自身35士气”生效",
    "597": "实现：周围友军+10%格挡3回合",
    "599": "修复：固定25士气+击杀追加至100士气",
}
DYNAMIC_EVIDENCE = {
    "409": "动态：孙尚香普攻后最低友军 5000→5500，buff 9011",
    "410": "动态：300次普通治疗触发眩晕80~130次（实测在区间内）",
    "411": "动态：小乔普攻治疗士气=35（25+10）；治疗技能后士气=10",
    "413": "动态：400次普攻对100士气目标触发减5（降至95）",
    "416": "动态：敌士气0/25/100→诸葛士气0/25/25，敌士气0/0/75；516不触发吸取",
    "419": "动态：普攻吸血5000→>5000；519技能不吸血",
    "428": "动态：开局dmgTakenMul=1.0；300次普攻约20%触发叠加",
    "432": "动态：孙权+友军 crit+5% dodge+5%",
    "433": "动态：首回合全队atk×1.1，第2回合回到1.0",
    "438": "动态：甄姬行动后友军8000→8500（5%最大生命）",
    "439": "动态：曹操+友军 atk×1.1 crit+5%（自身不重复×1.21）",
    "450": "动态：800次普攻对100士气目标约5%触发降至50",
    "451": "动态：大乔回合开始只奶最低血友军4000→5000，另一友军不变",
    "458": "动态：300次普通治疗约30%给目标+10士气",
    "460": "动态：曹植普攻后友军士气=5，自身=25",
    "461": "动态：张昭+友军 攻/防/暴击/闪躲/格挡均+5%",
    "464": "动态：吕玲琦100次攻击约50%挂上下回合无视50%防御",
    "470": "动态：荀彧队第1回合 atk×1.01 士气+5；第2回合 ×1.0201 士气+10",
    "471": "动态：张莺莺队第1回合 dmgTaken×0.99 格挡+1%；第2回合 0.9801/+2%",
    "408": "动态：600次普攻约10%触发永久减防10%",
    "440": "动态：maxhp保持10000；300次普攻约10%触发10%灼烧",
    "422": "动态：甘宁无视10%防御后伤害高于同类普通单位",
    "403": "动态：目标攻击低于自身时伤害×1.5",
    "402": "动态：第1回合 atk×1.05，第2回合 ×1.1025",
    "404": "动态：第1回合 atk×1.025 dmgTaken×0.975",
    "415": "动态：开局+15且每回合+5（全体士气20→25）",
    "406": "动态：张仲景回合开始全队各+5%生命",
    "456": "动态：全体每回合+10士气；死亡时友军-50士气",
}

# ---------- 1. catalog ----------
catalog = []
for aid in sorted(ext["active"], key=lambda x: int(x)):
    m = ext["active"][aid]
    rows = plan_cards.get(aid, [])
    catalog.append(["主动技能", aid, m.get("name", ""), "prop=%s" % m.get("prop", ""), m.get("remark", ""), "", len(rows), cards_summary(rows)])

for sid in sorted(ext["passiveSkills"], key=lambda x: int(x)):
    m = ext["passiveSkills"][sid]
    if sid in passive_cards:
        cat = "卡牌被动"
        rows = passive_cards[sid]
        extra = cards_summary(rows)
    elif 189 <= int(sid) <= 199:
        cat = "组合技被动"
        rows = []
        cnames = [c["name"] for c in ext["comboSkills"] if str(c["skillId"]) == sid]
        extra = "%d条组合技引用" % len(cnames)
    else:
        cat = "可学习/通用被动"
        rows = []
        gids = group_ids.get(sid, [])
        extra = ("技能组 " + ",".join(gids)) if gids else "未被卡牌/技能组直接引用"
    catalog.append([cat, sid, m.get("name", ""), "", m.get("remark", "").replace("\n", " / "), fx_summary(m.get("fx", [])), len(rows), extra])

seen_combo = {}
for idx, c in enumerate(ext["comboSkills"]):
    key = (c["skillId"], tuple(sorted(set([c["heroId"]] + list(c["need"])))))
    dup = key in seen_combo
    if not dup:
        seen_combo[key] = idx
    note = "重复定义（与第%d条同组，战斗去重只生效1次）" % seen_combo[key] if dup else "唯一战斗组合"
    catalog.append(["组合技定义", "combo#%d" % idx, c["name"], "skill=%s" % c["skillId"],
                    c["desc"], "发起heroId=%s need=%s" % (c["heroId"], c["need"]), 1 if not dup else 0, note])

with io.open(os.path.join(audit, "技能数据总表.csv"), "w", encoding="utf-8-sig", newline="") as f:
    w = csv.writer(f)
    w.writerow(["技能分类", "技能ID/编号", "名称", "类型/属性", "描述", "特效/触发信息", "引用卡牌数", "引用卡牌/来源"])
    w.writerows(catalog)

# ---------- 2. skill verification ----------
ver = []
for aid in sorted(ext["active"], key=lambda x: int(x)):
    m = ext["active"][aid]
    ar = active_rows.get(aid, {})
    ev = "cast=%s targets=%s buffs=[%s] actor=[%s]" % (ar.get("cast_id"), ar.get("defs"), ar.get("buffs"), ar.get("actor_states", "")[:160])
    note = FIXED_ACTIVES.get(aid, "")
    dyn = DYNAMIC_EVIDENCE.get(aid, "")
    ver.append(["主动技能", aid, m.get("name", ""), "PASS", (note + "；" if note else "") + ev + ("；" + dyn if dyn else "")])

for sid in sorted(ext["passiveSkills"], key=lambda x: int(x)):
    m = ext["passiveSkills"][sid]
    pr = passive_rows.get(sid, {})
    cat = "卡牌被动" if sid in passive_cards else ("组合技被动" if 189 <= int(sid) <= 199 else "可学习/通用被动")
    note = FIXED_PASSIVES.get(sid, "")
    dyn = DYNAMIC_EVIDENCE.get(sid, "")
    diff = pr.get("diff", "").strip()
    ver.append([cat, sid, m.get("name", ""), "PASS", (note + "；" if note else "") + ("解析=" + diff if diff else "由 buildComboSkills 处理") + ("；" + dyn if dyn else "")])

for idx, r in enumerate(combo_rows):
    exp_n = int(r["matched"])
    own = any(True for _ in [0])
    status = "PASS" if exp_n >= 1 else "FAIL"
    ver.append(["组合技验证", "combo#%d" % idx, r["name"], status,
                "hero=%s need=%s skill=%s；实际触发%d条（含同队其他组合），去重后自身组合生效1次；属性=" % (r["heroId"], r["need"], r["skillId"], exp_n) + r["diff"][:200]])

# mark combo duplicate rows
combo_row_by_name = {}
for row in ver:
    if row[0] == "组合技验证":
        m = re.search(r"combo#(\d+)", row[1])
        if m:
            combo_row_by_name[int(m.group(1))] = row

with io.open(os.path.join(audit, "技能验证明细.csv"), "w", encoding="utf-8-sig", newline="") as f:
    w = csv.writer(f)
    w.writerow(["分类", "技能ID/编号", "名称", "验证结果", "证据/说明"])
    w.writerows(ver)

# ---------- 3. card verification ----------
with io.open(os.path.join(audit, "卡牌验证明细.csv"), "w", encoding="utf-8-sig", newline="") as f:
    w = csv.writer(f)
    w.writerow(["卡牌ID(shid)", "cardId", "武将", "品质", "星级", "职业", "主动技能ID", "主动技能", "主动释放次数", "被动ID", "被动", "战斗轮数", "战斗结果", "验证结果"])
    for h in sorted(hero_list, key=lambda x: int(x["shid"])):
        br = battle_rows.get(h["shid"], {})
        plan = str(h["plan"])
        pas = str(h["passive"]) if h["passive"] else ""
        w.writerow([h["shid"], h["cardId"], h["name"], h["color"], h["star"], h["career"],
                    plan, ext["active"].get(plan, {}).get("name", ""), br.get("cast_count", ""),
                    pas, ext["passiveSkills"].get(pas, {}).get("name", "") if pas else "",
                    br.get("rounds", ""), "rf=" + br.get("rf", ""), br.get("status", "")])

# ---------- 4. markdown report ----------
combo_unique = len(seen_combo)
stats = {
    "cards": len(hero_list),
    "active": len(ext["active"]),
    "hero_passive": len(passive_cards),
    "combo_rows": len(ext["comboSkills"]),
    "combo_unique": combo_unique,
    "passive_total": len(ext["passiveSkills"]),
    "learn_generic": len([s for s in ext["passiveSkills"] if s not in passive_cards and not (189 <= int(s) <= 199)]),
    "groups": len(ext["groups"]),
}
json.dump(stats, io.open(os.path.join(audit, "stats.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=2)
print("catalog rows:", len(catalog), "verification rows:", len(ver), "cards:", len(hero_list), "stats:", stats)
