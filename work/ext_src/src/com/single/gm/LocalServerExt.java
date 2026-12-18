package com.single.gm;

import android.util.Log;
import org.json.JSONArray;
import org.json.JSONObject;

import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Random;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Extension layer for the embedded single-player LocalServer.
 * <p>
 * Called from patched LocalServer.handle / handleStateful.  It fills the gaps of the
 * original "single gm server" (empty-dt fallbacks) without touching the working paths.
 */
public class LocalServerExt {
    private static final String TAG = "SgGmServerExt";
    private static final String[] BOT_NAMES = {"夜雨闻铃", "一骑当千", "人中吕布", "锦马超", "卧龙先生", "常山赵子龙", "火凤燎原", "江东小霸王", "乱世枭雄", "鬼谋奉孝", "白毦统领", "虎痴许仲康"};
    private static final int[] ONLINE_DUR = {1, 5, 10, 20, 40, 60, 120};
    private static final Random RND = new Random();

    private static Field fState;
    private static Field fStatic;
    private static Field fStateLock;
    private static Method mSave;
    private static Method mRefresh;
    private static Method mToolCount;
    private static Method mAddTool;
    private static Method mRemoveTool;
    private static Method mHandleStateful;
    private static Method mFullStateCopy;
    private static Method mDefaultTasks;
    private static Method mSimulate;
    private static Method mDropRandomEquip;

    // hero pools per star (color<=6, excludes the color-7 神将 cheats)
    private static int[][] pools;

    private static Field fAppCtx;
    private static Method mReadAsset;
    private static JSONObject sSkillsData;

    // ---------------------------------------------------------------- reflection bridge

    private static JSONObject state() throws Exception {
        if (fState == null) {
            fState = LocalServer.class.getDeclaredField("state");
            fState.setAccessible(true);
        }
        return (JSONObject) fState.get(null);
    }

    private static JSONObject staticData() throws Exception {
        if (fStatic == null) {
            fStatic = LocalServer.class.getDeclaredField("STATIC");
            fStatic.setAccessible(true);
        }
        return (JSONObject) fStatic.get(null);
    }

    private static void save() throws Exception {
        if (mSave == null) {
            mSave = LocalServer.class.getDeclaredMethod("saveState");
            mSave.setAccessible(true);
        }
        mSave.invoke(null);
    }

    private static void refresh(LocalServer.Client c) throws Exception {
        if (mRefresh == null) {
            mRefresh = LocalServer.class.getDeclaredMethod("refresh", LocalServer.Client.class);
            mRefresh.setAccessible(true);
        }
        mRefresh.invoke(null, c);
    }

    private static JSONObject dropRandomEquipExt() throws Exception {
        if (mDropRandomEquip == null) {
            mDropRandomEquip = LocalServer.class.getDeclaredMethod("dropRandomEquip");
            mDropRandomEquip.setAccessible(true);
        }
        return (JSONObject) mDropRandomEquip.invoke(null);
    }

    private static void callStateful(LocalServer.Client c, String act, Object reqId, JSONObject req) throws Exception {
        if (mHandleStateful == null) {
            mHandleStateful = LocalServer.class.getDeclaredMethod("handleStateful", LocalServer.Client.class, String.class, Object.class, JSONObject.class);
            mHandleStateful.setAccessible(true);
        }
        mHandleStateful.invoke(null, c, act, reqId, req);
    }

    private static Object stateLock() throws Exception {
        if (fStateLock == null) {
            fStateLock = LocalServer.class.getDeclaredField("stateLock");
            fStateLock.setAccessible(true);
        }
        return fStateLock.get(null);
    }

    private static JSONObject fullStateCopy() throws Exception {
        if (mFullStateCopy == null) {
            mFullStateCopy = LocalServer.class.getDeclaredMethod("fullStateCopy");
            mFullStateCopy.setAccessible(true);
        }
        return (JSONObject) mFullStateCopy.invoke(null);
    }

    private static JSONArray defaultTasks() throws Exception {
        if (mDefaultTasks == null) {
            mDefaultTasks = LocalServer.class.getDeclaredMethod("defaultTasks");
            mDefaultTasks.setAccessible(true);
        }
        return (JSONArray) mDefaultTasks.invoke(null);
    }

    private static JSONObject simulate(List atk, List def) throws Exception {
        return simulateBattle(atk, def);
    }

    // ---------------------------------------------------------------- battle simulation (with active skills)

    private static Field fUnitPos, fUnitShid, fUnitName, fUnitLv, fUnitMaxhp, fUnitAtk, fUnitSkill;
    private static Map<String, List<Integer>> battleLearned;

    private static class BUnit {
        String pos;
        String name;
        int shid, lv, maxhp, atk, skill;
        int hp, morale;
        boolean isAtk;
        double atkMul = 1.0, dmgMul = 1.0, dmgTakenMul = 1.0;
        double critChance = 0.0, dodgeChance = 0.0, blockChance = 0.0, counterChance = 0.0;
        double huchiPct = 0.0, defDownPct = 0.0, lifestealPct = 0.0;
        double roundAtkPct = 0.0, roundDefPct = 0.0, roundCritPct = 0.0;
        double regenSelfPct = 0.0, regenAllyPct = 0.0, regenAllPct = 0.0;
        int moraleExtra = 0, moraleRoundSelf = 0, moraleRoundAll = 0, moraleStartAll = 0;
        boolean noMoraleGain = false, drainMorale = false, wusheng = false, doubleStrike = false;
        double doubleStrikeChance = 0.0, doubleStrikeScale = 0.3, nextDmgMul = 1.0;
        boolean inDoubleStrike = false;
        List<Integer> buffFx = new ArrayList<Integer>();
    }

    private static void ensureUnitFields() throws Exception {
        if (fUnitPos != null) return;
        Class c = Class.forName("com.single.gm.LocalServer$Unit");
        fUnitPos = c.getDeclaredField("pos"); fUnitPos.setAccessible(true);
        fUnitShid = c.getDeclaredField("shid"); fUnitShid.setAccessible(true);
        fUnitName = c.getDeclaredField("name"); fUnitName.setAccessible(true);
        fUnitLv = c.getDeclaredField("lv"); fUnitLv.setAccessible(true);
        fUnitMaxhp = c.getDeclaredField("maxhp"); fUnitMaxhp.setAccessible(true);
        fUnitAtk = c.getDeclaredField("atk"); fUnitAtk.setAccessible(true);
        fUnitSkill = c.getDeclaredField("skill"); fUnitSkill.setAccessible(true);
    }

    private static List<BUnit> readUnits(List raw, boolean isAtk) throws Exception {
        ensureUnitFields();
        List<BUnit> out = new ArrayList<BUnit>();
        if (raw == null) return out;
        for (int i = 0; i < raw.size(); i++) {
            Object o = raw.get(i);
            if (o == null) continue;
            BUnit b = new BUnit();
            b.pos = (String) fUnitPos.get(o);
            b.shid = fUnitShid.getInt(o);
            b.name = (String) fUnitName.get(o);
            b.lv = Math.max(1, fUnitLv.getInt(o));
            b.maxhp = Math.max(1, fUnitMaxhp.getInt(o));
            b.atk = Math.max(1, fUnitAtk.getInt(o));
            b.skill = fUnitSkill.getInt(o);
            b.hp = b.maxhp;
            b.morale = 0;
            b.isAtk = isAtk;
            out.add(b);
        }
        return out;
    }

    private static JSONObject passiveMeta(int sid) throws Exception {
        JSONObject m = skillsData().optJSONObject("passiveSkills");
        return m == null ? null : m.optJSONObject(String.valueOf(sid));
    }

    private static double pct(String remark, String... pats) {
        if (remark == null) return 0.0;
        for (int i = 0; i < pats.length; i++) {
            try {
                Matcher m = Pattern.compile(pats[i]).matcher(remark);
                if (m.find()) return Double.parseDouble(m.group(1));
            } catch (Throwable ignore) {
            }
        }
        return 0.0;
    }

    private static int passiveFxId(JSONObject meta, String kw, int fallback) {
        if (meta != null) {
            JSONArray fx = meta.optJSONArray("fx");
            if (fx != null) {
                for (int i = 0; i < fx.length(); i++) {
                    JSONObject e = fx.optJSONObject(i);
                    if (e == null) continue;
                    int show = e.optInt("show", 0);
                    if ((show == 1 || show == 3) && e.optString("text", "").contains(kw)) return e.optInt("id", 0);
                }
            }
        }
        if ("生命".equals(kw)) return 255;
        if ("攻击".equals(kw)) return 9043;
        if ("防御".equals(kw)) return 140;
        if ("暴击".equals(kw)) return 9044;
        if ("闪躲".equals(kw) || "闪避".equals(kw)) return 9037;
        if ("反击".equals(kw)) return 9014;
        if ("格挡".equals(kw)) return 282;
        if ("士气".equals(kw)) return 382;
        return fallback;
    }

    private static void addFx(BUnit u, int fx) {
        if (fx > 0 && !u.buffFx.contains(Integer.valueOf(fx)) && u.buffFx.size() < 4) u.buffFx.add(Integer.valueOf(fx));
    }

    private static void applyUnitPassives(BUnit u) throws Exception {
        List<Integer> ids = new ArrayList<Integer>();
        JSONObject sh = staticHero(u.shid);
        if (sh != null) {
            String[] keys = {"skill1", "skill2", "skill3", "skill4"};
            for (int i = 0; i < keys.length; i++) {
                int v = sh.optInt(keys[i], 0);
                if (v > 0) ids.add(Integer.valueOf(v));
            }
        }
        if (battleLearned != null) {
            List<Integer> learned = battleLearned.get(u.pos);
            if (learned != null) ids.addAll(learned);
        }
        for (int i = 0; i < ids.size(); i++) {
            int sid = ids.get(i).intValue();
            JSONObject meta = passiveMeta(sid);
            if (meta == null) continue;
            String r = meta.optString("remark", "");
            if (r.length() == 0) continue;

            double hp = pct(r, "(?:最大)?(?:生命|血量)(?:值|上限)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:最大)?(?:生命|血量)");
            if (hp > 0 && !r.contains("恢复")) {
                int add = Math.max(1, (int) (u.maxhp * hp / 100.0));
                u.maxhp += add;
                u.hp = u.maxhp;
                addFx(u, passiveFxId(meta, "生命", 255));
            }
            double atk = pct(r, "(?:攻击力?)(?:提升|提高|增加)\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*攻击");
            if (atk > 0 && !r.contains("每回合") && !r.contains("减少") && !r.contains("降低") && !r.contains("攻击力比自身低") && !r.contains("普通攻击")) {
                u.atkMul *= (1.0 + atk / 100.0);
                addFx(u, passiveFxId(meta, "攻击", 9043));
            }
            double def = pct(r, "(?:防御力?)(?:提升|提高|增加)\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*防御");
            if (def > 0 && !r.contains("每回合") && !r.contains("减少") && !r.contains("降低") && !r.contains("减少目标")) {
                u.dmgTakenMul *= (1.0 - Math.min(60.0, def) / 100.0);
                addFx(u, passiveFxId(meta, "防御", 140));
            }
            double crit = pct(r, "(?:暴击|爆击)(?:概率|几率)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:暴击|爆击)");
            if (crit > 0 && !r.contains("每回合")) {
                u.critChance = Math.min(0.8, u.critChance + crit / 100.0);
                addFx(u, passiveFxId(meta, "暴击", 9044));
            }
            double dodge = pct(r, "(?:闪躲|闪避)(?:概率|几率)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:闪躲|闪避)");
            if (dodge > 0 && !r.contains("每回合")) {
                u.dodgeChance = Math.min(0.6, u.dodgeChance + dodge / 100.0);
                addFx(u, passiveFxId(meta, "闪躲", 9037));
            }
            double block = pct(r, "(?:格挡)(?:概率|几率)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*格挡");
            if (block > 0 && !r.contains("每回合")) {
                u.blockChance = Math.min(0.8, u.blockChance + block / 100.0);
                addFx(u, passiveFxId(meta, "格挡", 282));
            }
            if (r.contains("反击")) {
                double ctr = pct(r, "反击(?:概率|几率)?(?:增加|提升|提高)?\\s*(\\d+(?:\\.\\d+)?)%",
                        "有(\\d+(?:\\.\\d+)?)%\\s*(?:反击|几率反击)", "(\\d+(?:\\.\\d+)?)%\\s*反击");
                if (ctr > 0 && !r.contains("每回合")) {
                    u.counterChance = Math.min(0.8, u.counterChance + ctr / 100.0);
                    addFx(u, passiveFxId(meta, "反击", 9014));
                }
            }
            if (r.contains("受到伤害")) {
                double red = pct(r, "受到伤害的?(\\d+(?:\\.\\d+)?)%");
                if (red > 0) u.dmgTakenMul *= (1.0 - Math.min(60.0, red) / 100.0);
            }
            if (r.contains("伤害") && (r.contains("提升") || r.contains("提高") || r.contains("增加"))
                    && !r.contains("受到伤害") && !r.contains("攻击力比自身低")) {
                double dm = pct(r, "伤害(?:提升|提高|增加)\\s*(\\d+(?:\\.\\d+)?)%", "(\\d+(?:\\.\\d+)?)%\\s*伤害");
                if (dm > 0) u.dmgMul *= (1.0 + dm / 100.0);
            }
            if (r.contains("攻击力比自身低") && r.contains("伤害")) {
                u.wusheng = true;
                double w = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*伤害");
                if (w > 0) u.dmgMul *= (1.0 + w / 100.0);
            }
            if (r.contains("普通攻击不产生士气")) u.noMoraleGain = true;
            if (r.contains("吸取") && r.contains("士气")) {
                u.drainMorale = true;
                u.noMoraleGain = true;
                addFx(u, 382);
            }
            if (r.contains("减少目标") && r.contains("防御")) {
                double h = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*防御");
                if (h > 0) u.huchiPct = Math.max(u.huchiPct, h);
            }
            if (r.contains("2倍的士气") || r.contains("双倍士气")) u.moraleExtra = Math.max(u.moraleExtra, 25);
            if (r.contains("转化为生命")) {
                double ls = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*的伤害");
                if (ls > 0) u.lifestealPct = Math.max(u.lifestealPct, ls);
            }
            if (r.contains("第二次攻击")) {
                double ch = pct(r, "(\\d+)%\\s*(?:几率|概率)\\s*进行第二次攻击", "普通攻击后有(\\d+)%");
                double sc = pct(r, "原攻击力的(\\d+)%");
                if (ch > 0) {
                    u.doubleStrike = true;
                    u.doubleStrikeChance = Math.max(u.doubleStrikeChance, ch / 100.0);
                    if (sc > 0) u.doubleStrikeScale = sc / 100.0;
                }
            }
            if (r.contains("每回合") && r.contains("恢复") && (r.contains("生命") || r.contains("血量"))) {
                double he = pct(r, "恢复(?:自身)?(?:周围友军|全军|友军)?(\\d+(?:\\.\\d+)?)%");
                if (he > 0) {
                    if (r.contains("全军")) u.regenAllPct = Math.max(u.regenAllPct, he);
                    else if (r.contains("周围友军") || r.contains("友军")) u.regenAllyPct = Math.max(u.regenAllyPct, he);
                    else u.regenSelfPct = Math.max(u.regenSelfPct, he);
                }
            }
            if (r.contains("每回合") && (r.contains("增加") || r.contains("提升"))) {
                if (r.contains("攻击")) {
                    double v = pct(r, "攻击力?(?:提升|增加)?\\s*(\\d+(?:\\.\\d+)?)%", "(\\d+(?:\\.\\d+)?)%\\s*攻击力?");
                    if (v > 0) u.roundAtkPct = Math.max(u.roundAtkPct, v);
                }
                if (r.contains("防御")) {
                    double v = pct(r, "防御力?(?:提升|增加)?\\s*(\\d+(?:\\.\\d+)?)%", "(\\d+(?:\\.\\d+)?)%\\s*防御力?");
                    if (v > 0) u.roundDefPct = Math.max(u.roundDefPct, v);
                }
                if (r.contains("暴击")) {
                    double v = pct(r, "暴击(?:概率|几率)?(?:提升|增加)?\\s*(\\d+(?:\\.\\d+)?)%", "(\\d+(?:\\.\\d+)?)%\\s*暴击");
                    if (v > 0) u.roundCritPct = Math.max(u.roundCritPct, v);
                }
            }
            if (r.contains("初始士气")) {
                double v = pct(r, "初始士气(\\d+)点", "(\\d+)点");
                if (v > 0) u.moraleStartAll = Math.max(u.moraleStartAll, (int) v);
            }
            if (r.contains("每回合") && r.contains("士气")) {
                double v = pct(r, "(?:增加|提升|恢复)(?:全军|自身)?(\\d+)点士气", "(\\d+)点士气");
                if (v > 0) {
                    if (r.contains("全军")) u.moraleRoundAll = Math.max(u.moraleRoundAll, (int) v);
                    else u.moraleRoundSelf = Math.max(u.moraleRoundSelf, (int) v);
                }
            }
            if (r.contains("额外获得") || r.contains("额外恢复")) {
                double v = pct(r, "(\\d+)点士气", "(\\d+)点");
                if (v > 0) u.moraleExtra = Math.max(u.moraleExtra, (int) v);
            }
            if (u.buffFx.isEmpty()) {
                JSONArray fx = meta.optJSONArray("fx");
                if (fx != null) {
                    for (int j = 0; j < fx.length(); j++) {
                        JSONObject e = fx.optJSONObject(j);
                        if (e != null && (e.optInt("show", 0) == 1 || e.optInt("show", 0) == 3)) {
                            addFx(u, e.optInt("id", 0));
                            break;
                        }
                    }
                }
            }
        }
    }

    private static JSONArray passiveStartBuffs(List<BUnit> atk, List<BUnit> def) throws Exception {
        JSONArray arr = new JSONArray();
        addStartBuffs(arr, atk);
        addStartBuffs(arr, def);
        return arr;
    }

    private static void addStartBuffs(JSONArray arr, List<BUnit> units) throws Exception {
        for (int i = 0; i < units.size(); i++) {
            BUnit u = units.get(i);
            if (u.buffFx.isEmpty() || u.hp <= 0) continue;
            for (int j = 0; j < u.buffFx.size(); j++) {
                arr.put(new JSONArray().put(u.pos).put(0).put(u.buffFx.get(j).intValue()).put(-1).put(u.hp));
            }
        }
    }

    private static JSONArray buildComboSkills(List<BUnit> side) throws Exception {
        JSONArray msl = new JSONArray();
        JSONArray combos = skillsData().optJSONArray("comboSkills");
        if (combos == null) return msl;
        Map<Integer, BUnit> byHero = new HashMap<Integer, BUnit>();
        for (int i = 0; i < side.size(); i++) {
            BUnit u = side.get(i);
            int bh = heroBaseId(u.shid);
            if (!byHero.containsKey(Integer.valueOf(bh))) byHero.put(Integer.valueOf(bh), u);
        }
        for (int i = 0; i < combos.length(); i++) {
            JSONObject c = combos.optJSONObject(i);
            if (c == null) continue;
            BUnit starter = byHero.get(Integer.valueOf(c.optInt("heroId", 0)));
            if (starter == null) continue;
            JSONArray need = c.optJSONArray("need");
            if (need == null || need.length() == 0) continue;
            List<BUnit> participants = new ArrayList<BUnit>();
            participants.add(starter);
            boolean ok = true;
            for (int j = 0; j < need.length(); j++) {
                BUnit n = byHero.get(Integer.valueOf(need.optInt(j, 0)));
                if (n == null) { ok = false; break; }
                if (!participants.contains(n)) participants.add(n);
            }
            if (!ok) continue;
            String desc = c.optString("desc", "");
            int skillId = c.optInt("skillId", 0);
            JSONObject sm = passiveMeta(skillId);
            double p = pct(desc, "(?:生命|攻击|防御)(?:提高|提升|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%");
            int fx = passiveFxId(sm, desc.contains("生命") ? "生命" : (desc.contains("攻击") ? "攻击" : "防御"), 0);
            JSONArray comboBuffs = new JSONArray();
            for (int j = 0; j < participants.size(); j++) {
                BUnit p2 = participants.get(j);
                if (desc.contains("生命")) {
                    int add = Math.max(1, (int) (p2.maxhp * p / 100.0));
                    p2.maxhp += add;
                    p2.hp = p2.maxhp;
                } else if (desc.contains("攻击")) {
                    p2.atkMul *= (1.0 + p / 100.0);
                } else if (desc.contains("防御")) {
                    p2.dmgTakenMul *= (1.0 - Math.min(60.0, p) / 100.0);
                }
                if (fx > 0) comboBuffs.put(new JSONArray().put(p2.pos).put(0).put(fx).put(-1).put(p2.hp));
            }
            JSONArray entry = new JSONArray();
            entry.put(new JSONArray().put(starter.pos).put(skillId));
            JSONArray cps = new JSONArray();
            for (int j = 0; j < participants.size(); j++) cps.put(participants.get(j).pos);
            entry.put(cps);
            entry.put(comboBuffs);
            msl.put(entry);
        }
        return msl;
    }

    private static void healUnit(BUnit t, int heal, JSONArray roundBuffs, int fxId) throws Exception {
        if (t == null || t.hp <= 0) return;
        int actual = Math.min(Math.max(0, heal), Math.max(0, t.maxhp - t.hp));
        if (actual <= 0) return;
        t.hp += actual;
        roundBuffs.put(new JSONArray().put(t.pos).put(actual).put(fxId).put(-2).put(t.hp));
    }

    private static JSONArray applyRoundStartEffects(List<BUnit> atk, List<BUnit> def, int round) throws Exception {
        JSONArray out = new JSONArray();
        applySideRoundEffects(atk, round, out);
        applySideRoundEffects(def, round, out);
        return out;
    }

    private static void applySideRoundEffects(List<BUnit> allies, int round, JSONArray out) throws Exception {
        for (int i = 0; i < allies.size(); i++) {
            BUnit u = allies.get(i);
            if (u.hp <= 0) continue;
            if (round == 1 && u.moraleStartAll > 0) {
                for (int j = 0; j < allies.size(); j++) {
                    BUnit a = allies.get(j);
                    if (a.hp > 0) a.morale = Math.min(100, a.morale + u.moraleStartAll);
                }
            }
            if (u.moraleRoundAll > 0) {
                for (int j = 0; j < allies.size(); j++) {
                    BUnit a = allies.get(j);
                    if (a.hp > 0) a.morale = Math.min(100, a.morale + u.moraleRoundAll);
                }
            }
            if (u.moraleRoundSelf > 0) u.morale = Math.min(100, u.morale + u.moraleRoundSelf);
            if (u.roundAtkPct > 0) u.atkMul *= (1.0 + u.roundAtkPct / 100.0);
            if (u.roundDefPct > 0) u.dmgTakenMul *= (1.0 - Math.min(60.0, u.roundDefPct) / 100.0);
            if (u.roundCritPct > 0) u.critChance = Math.min(0.8, u.critChance + u.roundCritPct / 100.0);
            if (u.regenSelfPct > 0) {
                healUnit(u, (int) (u.maxhp * u.regenSelfPct / 100.0), out, 1);
            }
            if (u.regenAllyPct > 0 || u.regenAllPct > 0) {
                double pctV = Math.max(u.regenAllyPct, u.regenAllPct);
                for (int j = 0; j < allies.size(); j++) {
                    BUnit a = allies.get(j);
                    if (a.hp > 0) healUnit(a, (int) (a.maxhp * pctV / 100.0), out, 1);
                }
            }
        }
    }

    private static boolean anyAlive(List<BUnit> list) {
        for (int i = 0; i < list.size(); i++) if (list.get(i).hp > 0) return true;
        return false;
    }

    private static BUnit firstAlive(List<BUnit> list) {
        for (int i = 0; i < list.size(); i++) if (list.get(i).hp > 0) return list.get(i);
        return null;
    }

    private static int posIndex(String pos) {
        if (pos == null || pos.length() == 0) return 0;
        char c = pos.charAt(pos.length() - 1);
        return c >= '0' && c <= '9' ? c - '0' : 0;
    }

    private static int effectiveSkill(BUnit u) throws Exception {
        if (u.skill > 0 && u.skill < 10000) return u.skill;
        JSONObject sh = staticHero(u.shid);
        int plan = sh == null ? 0 : sh.optInt("plan", 0);
        if (plan > 0 && plan < 10000) return plan;
        return 0;
    }

    private static JSONObject activeSkillMeta(int id) throws Exception {
        JSONObject act = skillsData().optJSONObject("active");
        return act == null ? null : act.optJSONObject(String.valueOf(id));
    }

    private static boolean isHealSkill(JSONObject meta) {
        if (meta == null) return false;
        String r = meta.optString("remark", "");
        boolean heal = r.contains("恢复") || r.contains("治疗");
        boolean dmg = r.contains("造成伤害");
        return heal && !dmg;
    }

    private static List<BUnit> skillTargets(List<BUnit> enemies, String remark, int prop) {
        List<BUnit> alive = new ArrayList<BUnit>();
        for (int i = 0; i < enemies.size(); i++) if (enemies.get(i).hp > 0) alive.add(enemies.get(i));
        List<BUnit> out = new ArrayList<BUnit>();
        if (alive.isEmpty()) return out;
        if (prop == 8 || remark.contains("全体") || remark.contains("所有敌人") || remark.contains("敌方全体")) {
            out.addAll(alive);
            return out;
        }
        if (remark.contains("随机")) {
            int n = 1;
            if (remark.contains("五名") || remark.contains("5名")) n = 5;
            else if (remark.contains("四名") || remark.contains("4名")) n = 4;
            else if (remark.contains("三名") || remark.contains("3名")) n = 3;
            else if (remark.contains("两名") || remark.contains("2名")) n = 2;
            List<BUnit> pool = new ArrayList<BUnit>(alive);
            while (out.size() < n && !pool.isEmpty()) out.add(pool.remove(RND.nextInt(pool.size())));
            return out;
        }
        if (prop == 2) {
            int idx = posIndex(alive.get(0).pos);
            int row = idx <= 3 ? 0 : 1;
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                int j = posIndex(e.pos);
                if ((j <= 3 ? 0 : 1) == row) out.add(e);
            }
            if (!out.isEmpty()) return out;
        } else if (prop == 4) {
            int idx = posIndex(alive.get(0).pos);
            int col = idx > 0 ? (idx - 1) % 3 : 0;
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                int j = posIndex(e.pos);
                if (j > 0 && (j - 1) % 3 == col) out.add(e);
            }
            if (!out.isEmpty()) return out;
        }
        out.add(alive.get(0));
        return out;
    }

    private static List<BUnit> healTargets(BUnit caster, List<BUnit> allies, String remark) {
        List<BUnit> alive = new ArrayList<BUnit>();
        for (int i = 0; i < allies.size(); i++) if (allies.get(i).hp > 0) alive.add(allies.get(i));
        List<BUnit> out = new ArrayList<BUnit>();
        if (alive.isEmpty()) return out;
        if (remark.contains("全军") || remark.contains("全体") || remark.contains("所有友军")
                || remark.contains("己方全军") || remark.contains("自身周围")) {
            out.addAll(alive);
            return out;
        }
        BUnit best = null;
        double bestPct = 2.0;
        for (int i = 0; i < alive.size(); i++) {
            BUnit a = alive.get(i);
            double pct = a.maxhp <= 0 ? 0 : (double) a.hp / (double) a.maxhp;
            if (best == null || pct < bestPct) {
                best = a;
                bestPct = pct;
            }
        }
        if (best != null) out.add(best);
        return out;
    }

    private static JSONObject moraleMap(List<BUnit> atk, List<BUnit> def) throws Exception {
        JSONObject m = new JSONObject();
        for (int i = 0; i < atk.size(); i++) {
            BUnit u = atk.get(i);
            if (u.hp > 0) m.put(u.pos, u.morale);
        }
        for (int i = 0; i < def.size(); i++) {
            BUnit u = def.get(i);
            if (u.hp > 0) m.put(u.pos, u.morale);
        }
        return m;
    }

    private static int rollDamage(BUnit actor, BUnit target, boolean isSkill, int prop, int targetCount) {
        double base = actor.isAtk
                ? actor.atk * actor.atkMul * (1.9 + RND.nextDouble() * 0.6) + 150.0
                : actor.atk * actor.atkMul * (1.3 + RND.nextDouble() * 0.5) + 60.0;
        if (isSkill) {
            if (prop == 8) base *= 1.2;
            else if (targetCount > 1) base *= 1.25;
            else base *= 1.7;
        }
        base *= actor.dmgMul * actor.nextDmgMul;
        if (target != null) {
            base *= target.dmgTakenMul;
            base *= (1.0 + target.defDownPct);
            if (actor.wusheng && target.atk * target.atkMul < actor.atk * actor.atkMul) base *= 1.5;
        }
        return Math.max(1, (int) base);
    }

    private static void addDamageAction(JSONArray atl, BUnit actor, int skillId, List<BUnit> targets,
                                        boolean isSkill, int prop, List<BUnit> atk, List<BUnit> def) throws Exception {
        JSONArray defs = new JSONArray();
        JSONArray buffs = new JSONArray();
        boolean drained = false;
        for (int i = 0; i < targets.size(); i++) {
            BUnit t = targets.get(i);
            boolean hit = true;
            if (!isSkill && t.dodgeChance > 0 && RND.nextDouble() < t.dodgeChance) hit = false;
            if (!hit) {
                defs.put(new JSONArray().put(t.pos).put(0).put(1).put(0));
                if (t.hp > 0 && !actor.drainMorale) t.morale = Math.min(100, t.morale + 25);
                continue;
            }
            int dmg = rollDamage(actor, t, isSkill, prop, targets.size());
            int critFlag = 1;
            if (t.blockChance > 0 && RND.nextDouble() < t.blockChance) {
                dmg = Math.max(1, dmg / 2);
                critFlag = 3;
            } else if (actor.critChance > 0 && RND.nextDouble() < actor.critChance) {
                dmg = Math.max(1, dmg * 3 / 2);
                critFlag = 2;
            }
            if (dmg > t.hp) dmg = t.hp;
            t.hp = Math.max(0, t.hp - dmg);
            if (actor.lifestealPct > 0 && dmg > 0) {
                int heal = Math.max(1, (int) (dmg * actor.lifestealPct / 100.0));
                actor.hp = Math.min(actor.maxhp, actor.hp + heal);
            }
            if (actor.huchiPct > 0 && !isSkill) {
                t.defDownPct = Math.min(0.5, t.defDownPct + actor.huchiPct / 100.0);
            }
            int counter = 0;
            if (t.hp > 0 && t.counterChance > 0 && RND.nextDouble() < t.counterChance) {
                counter = Math.max(1, (int) (t.atk * t.atkMul * 1.05));
                actor.hp = Math.max(0, actor.hp - counter);
            }
            defs.put(new JSONArray().put(t.pos).put(1).put(critFlag).put(counter));
            buffs.put(new JSONArray().put(t.pos).put(-dmg).put(1).put(-2).put(t.hp));
            if (actor.drainMorale) {
                int take = Math.min(25, t.morale);
                t.morale = Math.max(0, t.morale - 25);
                if (!drained) {
                    drained = true;
                    actor.morale = Math.min(100, actor.morale + take);
                }
            } else {
                t.morale = Math.min(100, t.morale + 25);
            }
        }
        if (isSkill) {
            actor.morale = Math.min(100, actor.moraleExtra);
        } else {
            if (!actor.drainMorale) {
                int gain = actor.noMoraleGain ? 0 : (25 + actor.moraleExtra);
                actor.morale = Math.min(100, actor.morale + gain);
            }
        }
        JSONArray act = new JSONArray();
        act.put(new JSONArray().put(actor.pos).put(actor.hp).put(skillId));
        act.put(defs);
        act.put(buffs);
        act.put(moraleMap(atk, def));
        atl.put(act);
    }

    private static void addHealAction(JSONArray atl, BUnit actor, int skillId, List<BUnit> targets,
                                      List<BUnit> atk, List<BUnit> def) throws Exception {
        int heal = Math.max(1, (int) (actor.atk * 1.5 + actor.lv * 20 + 100));
        JSONArray defs = new JSONArray();
        JSONArray buffs = new JSONArray();
        for (int i = 0; i < targets.size(); i++) {
            BUnit t = targets.get(i);
            int actual = Math.min(heal, Math.max(0, t.maxhp - t.hp));
            t.hp += actual;
            defs.put(new JSONArray().put(t.pos).put(1).put(1).put(0));
            buffs.put(new JSONArray().put(t.pos).put(actual).put(1).put(-2).put(t.hp));
        }
        actor.morale = 0;
        JSONArray act = new JSONArray();
        act.put(new JSONArray().put(actor.pos).put(actor.hp).put(skillId));
        act.put(defs);
        act.put(buffs);
        act.put(moraleMap(atk, def));
        atl.put(act);
    }

    private static void doBattleTurn(BUnit actor, List<BUnit> allies, List<BUnit> enemies, JSONArray atl,
                                     List<BUnit> atk, List<BUnit> def, int round) throws Exception {
        int active = effectiveSkill(actor);
        JSONObject meta = active > 0 ? activeSkillMeta(active) : null;
        boolean canCast = active > 0 && actor.morale >= 100;
        if (canCast && isHealSkill(meta)) {
            String remark = meta == null ? "" : meta.optString("remark", "");
            List<BUnit> targets = healTargets(actor, allies, remark);
            if (!targets.isEmpty()) {
                Log.i(TAG, "battle skill r=" + round + " " + actor.pos + " heal=" + active + " n=" + targets.size());
                addHealAction(atl, actor, active, targets, atk, def);
                return;
            }
        }
        if (canCast) {
            int prop = meta == null ? 1 : meta.optInt("prop", 1);
            String remark = meta == null ? "" : meta.optString("remark", "");
            List<BUnit> targets = skillTargets(enemies, remark, prop);
            if (!targets.isEmpty()) {
                Log.i(TAG, "battle skill r=" + round + " " + actor.pos + " cast=" + active + " n=" + targets.size());
                addDamageAction(atl, actor, active, targets, true, prop, atk, def);
                return;
            }
        }
        BUnit target = firstAlive(enemies);
        if (target == null) return;
        List<BUnit> one = new ArrayList<BUnit>();
        one.add(target);
        addDamageAction(atl, actor, 10000, one, false, 1, atk, def);
        if (actor.doubleStrike && !actor.inDoubleStrike && actor.hp > 0
                && RND.nextDouble() < actor.doubleStrikeChance) {
            BUnit t2 = firstAlive(enemies);
            if (t2 != null) {
                actor.inDoubleStrike = true;
                actor.nextDmgMul = actor.doubleStrikeScale;
                List<BUnit> one2 = new ArrayList<BUnit>();
                one2.add(t2);
                addDamageAction(atl, actor, 10000, one2, false, 1, atk, def);
                actor.nextDmgMul = 1.0;
                actor.inDoubleStrike = false;
            }
        }
    }

    private static JSONArray buildHeroInfo(List<BUnit> units, boolean isAtk) throws Exception {
        JSONArray arr = new JSONArray();
        for (int i = 0; i < units.size(); i++) {
            BUnit u = units.get(i);
            JSONObject sh = staticHero(u.shid);
            String name = u.name == null || u.name.length() == 0
                    ? (sh == null ? "武将" : sh.optString("heroName", "武将")) : u.name;
            int plan = effectiveSkill(u);
            JSONArray row = new JSONArray();
            row.put(u.shid);
            row.put(name);
            row.put(u.lv);
            row.put(0);
            row.put(0);
            row.put(u.maxhp);
            row.put(u.maxhp);
            row.put(0);
            row.put(plan > 0 ? plan : u.skill);
            row.put(u.pos);
            row.put(0);
            row.put(isAtk ? 1 : 5);
            arr.put(row);
        }
        return arr;
    }

    private static void addRoundStart(JSONArray atl, JSONArray buffs, JSONObject morals) throws Exception {
        JSONArray dummy = new JSONArray();
        dummy.put(new JSONArray().put(0).put(0).put(0));
        dummy.put(new JSONArray().put(0).put(0).put(0).put(0));
        dummy.put(buffs == null ? new JSONArray() : buffs);
        dummy.put(morals == null ? new JSONObject() : morals);
        atl.put(dummy);
    }

    /**
     * Replacement for LocalServer.simulate: keeps the original one-action-per-hero round flow,
     * but fills the morale gauge and lets each hero cast its active skill when morale reaches 100.
     */
    public static JSONObject simulateBattle(List atkRaw, List defRaw) throws Exception {
        List<BUnit> atk = readUnits(atkRaw, true);
        List<BUnit> def = readUnits(defRaw, false);
        for (int i = 0; i < atk.size(); i++) applyUnitPassives(atk.get(i));
        for (int i = 0; i < def.size(); i++) applyUnitPassives(def.get(i));
        JSONArray msl = new JSONArray();
        JSONArray atkCombo = buildComboSkills(atk);
        JSONArray defCombo = buildComboSkills(def);
        for (int i = 0; i < atkCombo.length(); i++) msl.put(atkCombo.get(i));
        for (int i = 0; i < defCombo.length(); i++) msl.put(defCombo.get(i));
        JSONArray passBuffs = passiveStartBuffs(atk, def);
        JSONArray ahl = buildHeroInfo(atk, true);
        JSONArray dhl = buildHeroInfo(def, false);
        JSONArray atl = new JSONArray();
        int round = 0;
        while (round < 30 && anyAlive(atk) && anyAlive(def)) {
            round++;
            JSONArray roundBuffs = applyRoundStartEffects(atk, def, round);
            if (round == 1) {
                for (int i = 0; i < passBuffs.length(); i++) roundBuffs.put(passBuffs.get(i));
            }
            addRoundStart(atl, roundBuffs, moraleMap(atk, def));
            for (int i = 0; i < atk.size(); i++) {
                BUnit u = atk.get(i);
                if (u.hp <= 0) continue;
                if (!anyAlive(def)) break;
                doBattleTurn(u, atk, def, atl, atk, def, round);
            }
            for (int i = 0; i < def.size(); i++) {
                BUnit u = def.get(i);
                if (u.hp <= 0) continue;
                if (!anyAlive(atk)) break;
                doBattleTurn(u, def, atk, atl, atk, def, round);
            }
        }
        boolean aAlive = anyAlive(atk);
        boolean dAlive = anyAlive(def);
        int rf = (!dAlive || aAlive) ? (!dAlive ? 1 : 2) : 3;
        JSONObject rp = new JSONObject();
        rp.put("ahl", ahl);
        rp.put("dhl", dhl);
        rp.put("msl", msl);
        rp.put("atl", atl);
        JSONObject out = new JSONObject();
        out.put("rp", rp);
        out.put("rf", rf);
        Log.i(TAG, "battle done rounds=" + round + " rf=" + rf + " atkAlive=" + aAlive + " defAlive=" + dAlive + " combos=" + msl.length() + " passiveFx=" + passBuffs.length());
        return out;
    }

    /** Skill group / skill book metadata (ext_skills.json, bundled in assets). */
    private static JSONObject skillsData() throws Exception {
        if (sSkillsData != null) return sSkillsData;
        if (fAppCtx == null) {
            fAppCtx = LocalServer.class.getDeclaredField("appCtx");
            fAppCtx.setAccessible(true);
        }
        if (mReadAsset == null) {
            mReadAsset = LocalServer.class.getDeclaredMethod("readAsset", android.content.Context.class, String.class);
            mReadAsset.setAccessible(true);
        }
        Object ctx = fAppCtx.get(null);
        String txt = (String) mReadAsset.invoke(null, ctx, "ext_skills.json");
        sSkillsData = new JSONObject(txt);
        return sSkillsData;
    }

    private static JSONObject skillGroup(int gid) throws Exception {
        JSONObject gs = skillsData().optJSONObject("groups");
        return gs == null ? null : gs.optJSONObject(String.valueOf(gid));
    }

    private static int groupIdForBook(int tid) throws Exception {
        JSONObject gs = skillsData().optJSONObject("groups");
        if (gs == null) return 0;
        Iterator<String> it = gs.keys();
        while (it.hasNext()) {
            String k = it.next();
            JSONObject g = gs.optJSONObject(k);
            if (g != null && g.optInt("toolId", 0) == tid) return Integer.parseInt(k);
        }
        return 0;
    }

    private static int firstSkillOfGroup(int gid) throws Exception {
        JSONObject g = skillGroup(gid);
        if (g == null) return 0;
        JSONArray sk = g.optJSONArray("skills");
        return sk == null || sk.length() == 0 ? 0 : sk.optInt(0, 0);
    }

    private static int randomSkillOfGroup(int gid) throws Exception {
        JSONObject g = skillGroup(gid);
        if (g == null) return 0;
        JSONArray sk = g.optJSONArray("skills");
        if (sk == null || sk.length() == 0) return 0;
        return sk.optInt(RND.nextInt(sk.length()), 0);
    }

    private static int pickSkillBook(int minColor, int maxColor) throws Exception {
        JSONObject books = skillsData().optJSONObject("booksByColor");
        if (books == null) return 60001;
        List cand = new ArrayList();
        for (int c = minColor; c <= maxColor; c++) {
            JSONArray arr = books.optJSONArray(String.valueOf(c));
            if (arr != null) {
                for (int i = 0; i < arr.length(); i++) cand.add(Integer.valueOf(arr.optInt(i, 0)));
            }
        }
        if (cand.isEmpty()) return 60001;
        return ((Integer) cand.get(RND.nextInt(cand.size()))).intValue();
    }

    private static JSONArray heroSkills(JSONObject st, long uhid) throws Exception {
        JSONArray all = st.optJSONArray("hskls");
        JSONArray out = new JSONArray();
        if (all == null) return out;
        for (int i = 0; i < all.length(); i++) {
            JSONObject e = all.optJSONObject(i);
            if (e != null && e.optLong("uhid", 0) == uhid) {
                JSONObject c = new JSONObject();
                c.put("hskid", e.optLong("hskid", 0));
                c.put("uhid", e.optLong("uhid", 0));
                c.put("sgid", e.optInt("sgid", 0));
                c.put("skid", e.optInt("skid", 0));
                out.put(c);
            }
        }
        return out;
    }

    private static boolean containsLong(JSONArray arr, long v) {
        if (arr == null) return false;
        for (int i = 0; i < arr.length(); i++) {
            if (arr.optLong(i, -1) == v) return true;
        }
        return false;
    }

    private static int bloodSkillFor(JSONObject hero, int stage) throws Exception {
        int career = 0;
        JSONObject sh = staticHero(hero.optInt("shid", 1));
        if (sh != null) career = sh.optInt("career", 0);
        int tier = stage <= 3 ? 0 : stage <= 6 ? 1 : stage <= 9 ? 2 : 3;
        int base = career == 4 ? 20005 : 20001; // 医者->救赎, 其他->狂暴
        return base + tier;
    }

    // ---------------------------------------------------------------- small utils

    private static long now() {
        return System.currentTimeMillis();
    }

    private static String today() {
        return new SimpleDateFormat("yyyy-MM-dd", Locale.US).format(new Date());
    }

    private static int optInt(JSONObject o, String k, int d) {
        return o == null ? d : o.optInt(k, d);
    }

    private static long optLong(JSONObject o, String k, long d) {
        return o == null ? d : o.optLong(k, d);
    }

    private static JSONObject force(int fid) throws Exception {
        JSONObject fs = staticData().optJSONObject("forces");
        return fs == null ? null : fs.optJSONObject(String.valueOf(fid));
    }

    private static JSONObject staticHero(int shid) throws Exception {
        JSONObject hs = staticData().optJSONObject("heroes");
        return hs == null ? null : hs.optJSONObject(String.valueOf(shid));
    }

    private static int toolCount(JSONObject st, int tid) {
        JSONArray tls = st.optJSONArray("tls");
        if (tls == null) return 0;
        for (int i = 0; i < tls.length(); i++) {
            JSONObject t = tls.optJSONObject(i);
            if (t != null && t.optInt("tid", 0) == tid) return t.optInt("cnt", 0);
        }
        return 0;
    }

    private static void addTool(JSONObject st, int tid, int cnt) throws Exception {
        JSONArray tls = st.optJSONArray("tls");
        if (tls == null) {
            tls = new JSONArray();
            st.put("tls", tls);
        }
        for (int i = 0; i < tls.length(); i++) {
            JSONObject t = tls.optJSONObject(i);
            if (t != null && t.optInt("tid", 0) == tid) {
                t.put("cnt", t.optInt("cnt", 0) + cnt);
                return;
            }
        }
        JSONObject nt = new JSONObject();
        nt.put("tid", tid);
        nt.put("cnt", cnt);
        tls.put(nt);
    }

    private static void addCopper(JSONObject u, long v) throws Exception {
        u.put("co", Math.max(0L, u.optLong("co", 0) + v));
    }

    private static void addGold(JSONObject u, long v) throws Exception {
        u.put("gd", Math.max(0L, u.optLong("gd", 0) + v));
    }

    private static void addExp(JSONObject u, long v) throws Exception {
        u.put("exp", Math.max(0L, u.optLong("exp", 0) + v));
    }

    /** Add user exp with proper level up against the static level_exp table. */
    private static void gainUserExp(JSONObject u, long v) throws Exception {
        long exp = Math.max(0L, u.optLong("exp", 0) + v);
        int lv = Math.max(1, u.optInt("lv", 1));
        JSONObject table = staticData().optJSONObject("level_exp");
        if (table != null) {
            int guard = 0;
            while (guard++ < 200) {
                long need = table.optLong(String.valueOf(lv + 1), 0);
                if (need <= 0 || exp < need) break;
                lv++;
            }
        }
        u.put("lv", lv);
        u.put("exp", exp);
    }

    private static JSONObject toolDrop(int tid, int cnt) throws Exception {
        JSONObject o = new JSONObject();
        o.put("tt", 1001);
        o.put("tid", tid);
        o.put("cnt", cnt);
        return o;
    }

    private static JSONObject drop(long co, long exp, long gd, JSONArray tls) throws Exception {
        JSONObject d = new JSONObject();
        d.put("hls", new JSONArray());
        d.put("eqs", new JSONArray());
        d.put("tls", tls == null ? new JSONArray() : tls);
        d.put("co", co);
        d.put("exp", exp);
        d.put("gd", gd);
        d.put("ulv", 0);
        d.put("hp", 0);
        d.put("pha", 0);
        d.put("phd", 0);
        return d;
    }

    private static void pushUinfo(LocalServer.Client c, JSONObject u) throws Exception {
        JSONObject d = new JSONObject();
        d.put("uinfo", u);
        c.push("User.pushUser", d, 1000);
    }

    // ---------------------------------------------------------------- migration / data repair

    private static JSONObject tavern(int tp) throws Exception {
        JSONObject o = new JSONObject();
        o.put("tp", tp);
        o.put("cd", 0);
        o.put("ts", 99);
        o.put("ds", "");
        o.put("gd", 0);
        o.put("tips", "");
        return o;
    }

    private static JSONArray defaultRpl() throws Exception {
        Calendar cal = Calendar.getInstance();
        cal.set(Calendar.HOUR_OF_DAY, 12);
        cal.set(Calendar.MINUTE, 0);
        cal.set(Calendar.SECOND, 0);
        cal.set(Calendar.MILLISECOND, 0);
        long s1 = cal.getTimeInMillis();
        cal.set(Calendar.HOUR_OF_DAY, 18);
        long s2 = cal.getTimeInMillis();
        JSONArray arr = new JSONArray();
        JSONObject a = new JSONObject();
        a.put("sq", 1); a.put("st", s1); a.put("et", s1 + 7200000L); a.put("ts", 0);
        arr.put(a);
        JSONObject b = new JSONObject();
        b.put("sq", 2); b.put("st", s2); b.put("et", s2 + 7200000L); b.put("ts", 0);
        arr.put(b);
        return arr;
    }

    private static JSONArray defaultCidr() throws Exception {
        JSONArray arr = new JSONArray();
        int[] tools = {11005, 11006, 11007, 11008, 11009};
        for (int day = 1; day <= 30; day++) {
            JSONObject o = new JSONObject();
            o.put("day", day);
            int m = day % 7;
            if (m == 0) {
                o.put("tt", 1); o.put("tid", 0); o.put("tn", 100); o.put("img", 0);
            } else if (m == 1) {
                o.put("tt", 2); o.put("tid", 0); o.put("tn", 20000 + day * 1000); o.put("img", 0);
            } else if (m == 4) {
                o.put("tt", 1); o.put("tid", 0); o.put("tn", 30 + day * 2); o.put("img", 0);
            } else {
                int tool = tools[day % tools.length];
                o.put("tt", 1001); o.put("tid", tool); o.put("tn", 2 + (day % 3)); o.put("img", tool);
            }
            arr.put(o);
        }
        return arr;
    }

    private static void applyVipDefault(JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        if (u == null) return;
        u.put("vl", 11);
        u.put("ve", now() + 3650L * 86400000L);
        if (st.optInt("vip_once", 0) != 1) {
            // 默认最高 VIP11：一次性发放 VIP2~VIP11 的一次性奖励
            addTool(st, 40008, 1);   // VIP2 高级经验卡包
            addTool(st, 20000, 100); // VIP3 契约碎片
            addTool(st, 40009, 1);   // VIP4 超级经验卡包
            addTool(st, 40003, 1);   // VIP5 5星随机武将包
            addTool(st, 30003, 5);   // VIP6 百万银币箱
            addTool(st, 40009, 5);   // VIP7 超级经验卡包
            putHero(st, 125);        // VIP8 貂蝉
            addTool(st, 30012, 1);   // VIP9 橙色素材卡包
            addTool(st, 11051, 100); // VIP10 转生丹
            putHero(st, 86);         // VIP11 吕布
            st.put("vip_once", 1);
        }
    }

    private static boolean handleVipGift(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        int vl = u == null ? 0 : u.optInt("vl", 0);
        if (vl <= 0) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (today().equals(st.optString("vipgd", ""))) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        JSONArray tls = new JSONArray();
        long co = 0;
        int b25 = 0, b35 = 0, hj = 0, tj = 0;
        if (vl >= 11) { b25 = 3; b35 = 2; co = 4000000; tj = 100; }
        else if (vl == 10) { b25 = 3; b35 = 2; co = 2500000; hj = 400; tj = 60; }
        else if (vl == 9) { b25 = 3; b35 = 2; co = 1500000; hj = 300; tj = 50; }
        else if (vl == 8) { b25 = 2; b35 = 1; co = 1000000; hj = 200; tj = 40; }
        else if (vl == 7) { b25 = 2; b35 = 1; co = 500000; hj = 120; tj = 30; }
        else if (vl == 6) { b25 = 2; b35 = 1; co = 350000; hj = 80; tj = 25; }
        else if (vl == 5) { b25 = 2; b35 = 1; co = 200000; hj = 50; tj = 20; }
        else if (vl == 4) { b25 = 1; co = 100000; hj = 40; tj = 15; }
        else if (vl == 3) { b25 = 1; co = 50000; hj = 30; tj = 10; }
        else if (vl == 2) { b25 = 1; co = 30000; hj = 10; tj = 5; }
        else { hj = 5; }
        if (b25 > 0) { addTool(st, 40001, b25); tls.put(toolDrop(40001, b25)); }
        if (b35 > 0) { addTool(st, 40002, b35); tls.put(toolDrop(40002, b35)); }
        if (hj > 0) { addTool(st, 12000, hj); tls.put(toolDrop(12000, hj)); }
        if (tj > 0) { addTool(st, 12001, tj); tls.put(toolDrop(12001, tj)); }
        if (co > 0) addCopper(u, co);
        st.put("vipgd", today());
        save();
        JSONObject dt = new JSONObject();
        dt.put("dr", drop(co, 0, 0, tls));
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    private static JSONArray login7Tools() throws Exception {
        JSONArray arr = new JSONArray();
        int[] tools = {11005, 11006, 11007, 11008, 11009, 11068, 11015};
        for (int i = 0; i < 7; i++) {
            JSONObject o = new JSONObject();
            if (i == 3) {
                o.put("tt", 1001); o.put("tid", 60001); o.put("cnt", 1); // 初级闪躲技能书
            } else if (i == 5) {
                o.put("tt", 1001); o.put("tid", 60005); o.put("cnt", 1); // 初级命中技能书
            } else if (i == 2 || i == 6) {
                o.put("tt", 1); o.put("tid", 0); o.put("cnt", 50 + i * 25);
            } else if (i == 4) {
                o.put("tt", 2); o.put("tid", 0); o.put("cnt", 50000);
            } else {
                o.put("tt", 1001); o.put("tid", tools[i]); o.put("cnt", 3 + i);
            }
            arr.put(o);
        }
        return arr;
    }

    private static JSONArray limitedRewardTools() throws Exception {
        JSONArray arr = new JSONArray();
        JSONObject a = new JSONObject(); a.put("tt", 1); a.put("tid", 0); a.put("cnt", 100); arr.put(a);
        arr.put(toolDrop(11005, 3));
        arr.put(toolDrop(11006, 3));
        arr.put(toolDrop(11007, 2));
        return arr;
    }

    private static JSONArray thirtyGift(int day) throws Exception {
        JSONArray list = new JSONArray();
        JSONObject a = new JSONObject();
        if (day % 5 == 0) {
            a.put("tt", 1); a.put("tid", 0); a.put("cnt", 50 + day * 5);
        } else if (day % 3 == 0) {
            a.put("tt", 2); a.put("tid", 0); a.put("cnt", 10000 + day * 500);
        } else {
            int[] tools = {11005, 11006, 11007, 11008, 11009};
            a.put("tt", 1001); a.put("tid", tools[day % tools.length]); a.put("cnt", 2 + day % 4);
        }
        list.put(a);
        return list;
    }

    private static boolean migrate(JSONObject st) throws Exception {
        boolean changed = false;

        JSONArray tis = st.optJSONArray("tis");
        if (tis == null || tis.length() < 3) {
            JSONArray arr = new JSONArray();
            arr.put(tavern(0));
            arr.put(tavern(1));
            arr.put(tavern(2));
            st.put("tis", arr);
            changed = true;
        }

        JSONArray rpl = st.optJSONArray("rpl");
        if (rpl == null || rpl.length() < 2) {
            st.put("rpl", defaultRpl());
            changed = true;
        }

        JSONArray cidr = st.optJSONArray("cidr");
        if (cidr == null || cidr.length() < 30) {
            st.put("cidr", defaultCidr());
            changed = true;
        }

        JSONObject ciif = st.optJSONObject("ciif");
        if (ciif == null) {
            ciif = new JSONObject();
            ciif.put("day", 1);
            ciif.put("ci", 0);
            ciif.put("fd", 30);
            st.put("ciif", ciif);
            changed = true;
        }
        String td = today();
        if (!td.equals(ciif.optString("d", ""))) {
            if (ciif.optInt("ci", 0) != 0) {
                ciif.put("ci", 0);
            }
            ciif.put("d", td);
            changed = true;
        }
        if (ciif.optInt("day", 0) < 1) {
            ciif.put("day", 1);
            changed = true;
        }
        if (ciif.optInt("day", 0) > 30) {
            ciif.put("day", 1);
            ciif.put("ci", 0);
            changed = true;
        }

        JSONObject olgb = st.optJSONObject("olgb");
        if (olgb == null || olgb.length() == 0 || (olgb.optInt("stp", 0) <= 0 && olgb.optLong("rt", 0) <= 0)) {
            olgb = new JSONObject();
            olgb.put("stp", 1);
            olgb.put("rt", now() + 60000L);
            olgb.put("min", 1);
            st.put("olgb", olgb);
            changed = true;
        }

        JSONObject lor = st.optJSONObject("lor");
        if (lor == null || lor.length() == 0) {
            lor = new JSONObject();
            lor.put("st", 1);
            lor.put("rt", now() + 600000L);
            st.put("lor", lor);
            changed = true;
        }

        JSONArray ac = st.optJSONArray("ac");
        if (ac == null || ac.length() == 0) {
            st.put("ac", acConfigs(now()));
            changed = true;
        } else {
            // keep permanent activity dungeons open (extend season scene windows if expired)
            for (int i = 0; i < ac.length(); i++) {
                JSONObject c = ac.optJSONObject(i);
                if (c != null && c.optLong("edt", 0) < now() + 86400000L) {
                    c.put("opt", now() - 3600000L);
                    c.put("edt", now() + 365L * 86400000L);
                    changed = true;
                }
            }
        }

        String ldToday = today();
        boolean lClaimedToday = ldToday.equals(st.optString("lrd", ""));
        int lri = (st.optInt("lr_claimed", 0) >= 7 || lClaimedToday) ? 1 : 0;
        if (st.optInt("lri", -1) != lri) {
            st.put("lri", lri);
            changed = true;
        }
        boolean uClaimedToday = ldToday.equals(st.optString("ulrd", ""));
        int gulri = st.optInt("ulr_claimed", 0) >= 30 ? 3 : (uClaimedToday ? 2 : 1);
        if (st.optInt("gulri", -1) != gulri) {
            st.put("gulri", gulri);
            changed = true;
        }

        // story/elite dungeons start at force 20101 (original start state); older saves had 0
        if (st.optBoolean("created", false) && st.optInt("efid", 0) == 0) {
            st.put("efid", 20101);
            st.put("eadf", 0);
            changed = true;
        }

        if (st.optJSONObject("deify") == null) {
            JSONObject deify = new JSONObject();
            deify.put("utid", 0);
            deify.put("rid", 0);
            deify.put("st", 0L);
            deify.put("ed", 0L);
            deify.put("ptm", 0L);
            deify.put("dptm", 0L);
            deify.put("ex", 0);
            st.put("deify", deify);
            changed = true;
        }

        if (st.optBoolean("created", false) && (st.optInt("vl", 0) < 11 || st.optInt("vip_once", 0) != 1)) {
            applyVipDefault(st);
            changed = true;
        }

        return changed;
    }

    /**
     * Called from LocalServer.handle() before anything is dispatched.
     * Returns true when this extension fully handled the request (login / create / reset).
     */
    public static boolean beforeHandle(LocalServer.Client client, JSONObject msg) {
        if (msg == null) return false;
        try {
            JSONObject st = state();
            if (st == null) return false;

            // schema v2: wipe the old modded "Lv80 + 25 god heroes" save -> authentic fresh account
            if (st.optInt("ver", 0) < 2) {
                JSONObject blank = blankState();
                replaceState(blank);
                save();
                st = blank;
            }

            boolean changed = migrate(st);
            if (changed) save();

            String act = msg.optString("act", "");
            Object rid = msg.opt("reqId");
            if (rid == JSONObject.NULL) rid = null;
            JSONObject req = msg.optJSONObject("dt");
            if (req == null) req = new JSONObject();

            if (act.equals("User.login")) {
                handleLogin(client, act, rid, st);
                return true;
            }
            if (act.equals("User.reLogin")) {
                if (st.optBoolean("created", false)) {
                    st.put("st", now());
                    client.sendRsp(act, 1000, rid, fullStateCopy());
                } else {
                    client.sendRsp(act, 2001, rid, new JSONObject());
                }
                return true;
            }
            if (act.equals("User.checkName")) {
                client.sendRsp(act, validateName(req.optString("un", "")), rid, new JSONObject());
                return true;
            }
            if (act.equals("User.create")) {
                handleCreate(client, act, rid, req, st);
                return true;
            }
            if (act.equals("Gm.cmd")) {
                String cmd = req.optString("cmd", "");
                if ("reset_save".equals(cmd)) {
                    replaceState(blankState());
                    save();
                    JSONObject dt = new JSONObject();
                    dt.put("ok", true);
                    dt.put("reset", true);
                    client.sendRsp(act, 1000, rid, dt);
                    return true;
                }
                if ("grant_tools".equals(cmd)) {
                    // also bundle a set of skill books so 技能 system can be exercised
                    int[] books = {60001, 60005, 60009, 60013, 60017, 60021, 60025, 60029, 60002, 60006, 60010};
                    for (int i = 0; i < books.length; i++) addTool(st, books[i], 1);
                    save();
                }
                if ("grant_materials".equals(cmd)) {
                    // include materials for 魔化/化神 and card packs for 素材卡 (original handler adds equip mats + saves)
                    addTool(st, 11050, 5);   // 鬼之合约
                    addTool(st, 11051, 500); // 转生丹
                    addTool(st, 40020, 2);   // 白色素材卡包
                    addTool(st, 40007, 2);   // 绿色素材卡包
                    addTool(st, 30004, 2);   // 蓝色素材卡包
                    addTool(st, 30005, 2);   // 紫色素材卡包
                    addTool(st, 30012, 2);   // 橙色素材卡包
                    JSONObject gu = st.optJSONObject("uinfo");
                    if (gu != null) gu.put("md", gu.optInt("md", 0) + 1500000);
                    // TEST-PROGRESS-START
                    // TEST-PROGRESS-END
                }
                if ("max_heroes".equals(cmd)) {
                    // set each hero to its current quality's max level (so 品质进阶 / 魔化 / 神化 stay reachable)
                    JSONArray mh = st.optJSONArray("hls");
                    if (mh != null) {
                        for (int mi = 0; mi < mh.length(); mi++) {
                            JSONObject h = mh.optJSONObject(mi);
                            if (h == null) continue;
                            int hs = h.optInt("shid", 0);
                            JSONObject stat = staticHero(hs);
                            int ml = stat == null ? 149 : stat.optInt("maxLevel", 149);
                            if (ml <= 0) ml = 149;
                            int star = stat == null ? 1 : stat.optInt("heroStar", 1);
                            h.put("lv", ml);
                            h.put("exp", 0);
                            h.put("hp", Math.max(h.optInt("hp", 0), 1000 + ml * 100 + star * 100));
                            h.put("pha", Math.max(h.optInt("pha", 0), 100 + ml * 20 + star * 15));
                            h.put("phd", Math.max(h.optInt("phd", 0), 60 + ml * 12 + star * 8));
                        }
                    }
                    save();
                    JSONObject mdt = new JSONObject();
                    mdt.put("ok", true);
                    client.sendRsp(act, 1000, rid, mdt);
                    refresh(client);
                    return true;
                }
                return false;
            }

            try {
                JSONObject u = st.optJSONObject("uinfo");
                JSONObject swp = st.optJSONObject("swp");
                JSONArray hlsL = st.optJSONArray("hls");
                int hcount = hlsL == null ? 0 : hlsL.length();
                int lastShid = 0;
                if (hlsL != null && hcount > 0) {
                    JSONObject lh = hlsL.optJSONObject(hcount - 1);
                    if (lh != null) lastShid = lh.optInt("shid", 0);
                }
                Log.i(TAG, "pre " + act + " co=" + (u == null ? 0 : u.optLong("co", 0))
                        + " gd=" + (u == null ? 0 : u.optLong("gd", 0))
                        + " fc=" + (u == null ? 0 : u.optInt("fc", 0))
                        + " lv=" + (u == null ? 0 : u.optInt("lv", 0))
                        + " fid=" + st.optInt("fid", 0) + " adf=" + st.optInt("adf", 0)
                        + " hls=" + hcount + "@" + lastShid
                        + " swp=" + (swp == null ? "-" : (swp.optInt("sta", -9) + "/" + swp.optInt("ts", 0))));
            } catch (Throwable ignore) {
            }
        } catch (Throwable t) {
            Log.e(TAG, "beforeHandle error", t);
        }
        return false;
    }

    private static void replaceState(JSONObject st) throws Exception {
        if (fState == null) {
            fState = LocalServer.class.getDeclaredField("state");
            fState.setAccessible(true);
        }
        fState.set(null, st);
    }

    private static int validateName(String un) {
        if (un == null) return 2003;
        String s = un.trim();
        if (s.length() == 0) return 2003;
        if (s.length() > 12) return 2001;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c < 32 || c == '<' || c == '>' || c == '&' || c == '"' || c == '\'') return 2002;
        }
        return 1000;
    }

    private static void handleLogin(LocalServer.Client client, String act, Object rid, JSONObject st) throws Exception {
        if (!st.optBoolean("created", false)) {
            // new account: trigger the client's original "穿越时空的旅行者" name + hero creation flow
            client.sendRsp(act, 2001, rid, null);
            return;
        }
        JSONObject u = st.optJSONObject("uinfo");
        if (u != null) {
            long fat = u.optLong("fat", 0);
            u.put("fat", Math.max(fat, now() + 300000L));
        }
        st.put("st", now());
        client.sendRsp(act, 1000, rid, null);
        client.push("User.pushUserData", fullStateCopy(), 1000);
    }

    private static void handleCreate(LocalServer.Client client, String act, Object rid, JSONObject req, JSONObject st) throws Exception {
        if (st.optBoolean("created", false)) {
            client.sendRsp(act, 2003, rid, new JSONObject());
            return;
        }
        String rn = req.optString("rn", "").trim();
        int rc = validateName(rn);
        if (rc != 1000) {
            client.sendRsp(act, 2002, rid, new JSONObject());
            return;
        }
        int sh = req.optInt("sh", 1);
        if (sh < 1 || sh > 4) sh = 1;
        JSONObject fresh = freshUserState(sh, rn);
        replaceState(fresh);
        save();
        client.sendRsp(act, 1000, rid, new JSONObject());
        client.push("User.pushUserData", fullStateCopy(), 1000);
    }

    // ---------------------------------------------------------------- authentic fresh state

    private static JSONArray taverns() throws Exception {
        JSONArray arr = new JSONArray();
        arr.put(tavern(0));
        arr.put(tavern(1));
        arr.put(tavern(2));
        return arr;
    }

    /** Open activity-dungeon schedule for every sceneType==3 scene (permanent). */
    private static JSONArray acConfigs(long t) throws Exception {
        JSONArray arr = new JSONArray();
        JSONObject scenes = staticData().optJSONObject("scenes");
        if (scenes != null) {
            Iterator<String> it = scenes.keys();
            while (it.hasNext()) {
                String k = it.next();
                JSONObject s = scenes.optJSONObject(k);
                if (s != null && s.optInt("sceneType", 0) == 3) {
                    JSONObject c = new JSONObject();
                    c.put("sid", s.optInt("sceneId", 0));
                    c.put("opt", t - 3600000L);
                    c.put("edt", t + 365L * 86400000L);
                    arr.put(c);
                }
            }
        }
        return arr;
    }

    private static JSONObject blankState() throws Exception {
        long t = now();
        JSONObject st = new JSONObject();
        st.put("ver", 2);
        st.put("created", false);
        JSONObject u = new JSONObject();
        u.put("un", "");
        u.put("lv", 1);
        u.put("exp", 0);
        u.put("gd", 0);
        u.put("co", 0);
        u.put("od", 0);
        u.put("fc", 0);
        u.put("fat", 0);
        u.put("fai", 300000L);
        u.put("ebl", 40);
        u.put("hbl", 40);
        u.put("pid", 0);
        u.put("vl", 0);
        u.put("ve", 0);
        u.put("gs", 0);
        u.put("pm", 0);
        u.put("re", 0);
        u.put("md", 0);
        u.put("fid", 0);
        u.put("blt", 0);
        JSONObject bci = new JSONObject();
        bci.put("ncm", 10);
        bci.put("nco", 50000);
        u.put("bci", bci);
        st.put("uinfo", u);
        st.put("hls", new JSONArray());
        st.put("eqs", new JSONArray());
        st.put("tls", new JSONArray());
        st.put("fid", 0);
        st.put("drt", 1);
        st.put("adf", 0);
        st.put("efid", 0);
        st.put("eadf", 0);
        st.put("tks", new JSONArray());
        st.put("gss", new JSONArray());
        st.put("st", t);
        JSONObject uc = new JSONObject();
        uc.put("sid", "d1");
        uc.put("puid", "1");
        uc.put("rpg", 50);
        st.put("uc", uc);
        st.put("nurl", "");
        st.put("awd", new JSONArray());
        st.put("ac", acConfigs(t));
        st.put("acl", new JSONArray());
        st.put("nbpc", 10);
        st.put("tis", taverns());
        st.put("acs", new JSONArray());
        st.put("rpl", defaultRpl());
        JSONObject ciif = new JSONObject();
        ciif.put("day", 1);
        ciif.put("ci", 0);
        ciif.put("fd", 30);
        ciif.put("d", today());
        st.put("ciif", ciif);
        st.put("cidr", defaultCidr());
        JSONObject swp = new JSONObject();
        swp.put("st", 0L);
        swp.put("et", 0L);
        swp.put("sta", 2);
        swp.put("pw", 0);
        swp.put("ts", 0);
        swp.put("fid", 0);
        st.put("swp", swp);
        JSONObject deify = new JSONObject();
        deify.put("utid", 0);
        deify.put("rid", 0);
        deify.put("st", 0L);
        deify.put("ed", 0L);
        deify.put("ptm", 0L);
        deify.put("dptm", 0L);
        deify.put("ex", 0);
        st.put("deify", deify);
        JSONObject pkif = new JSONObject();
        pkif.put("pkt", 10);
        pkif.put("sc", 1000);
        pkif.put("rk", 3000);
        pkif.put("grk", 3000);
        pkif.put("bpkt", 0);
        st.put("pkif", pkif);
        st.put("rsft", 0);
        st.put("fps", 0);
        JSONObject olgb = new JSONObject();
        olgb.put("stp", 1);
        olgb.put("rt", t + 60000L);
        olgb.put("min", 1);
        st.put("olgb", olgb);
        st.put("hskls", new JSONArray());
        JSONObject arc = new JSONObject();
        arc.put("st", t);
        arc.put("et", t + 86400000L);
        st.put("arc", arc);
        JSONObject scfg = new JSONObject();
        scfg.put("ack", 0);
        scfg.put("rt", 0);
        scfg.put("hbmx", 800);
        st.put("scfg", scfg);
        st.put("rgs", "");
        st.put("dis", 0);
        st.put("emst", 0);
        st.put("gulri", 1);
        st.put("lri", 0);
        st.put("lr_claimed", 0);
        st.put("ulr_claimed", 0);
        st.put("lrd", "");
        st.put("ulrd", "");
        JSONObject lor = new JSONObject();
        lor.put("st", 1);
        lor.put("rt", t + 600000L);
        st.put("lor", lor);
        st.put("bsb", new JSONObject());
        st.put("mxp", new JSONObject());
        st.put("mc", new JSONObject());
        st.put("force_times", new JSONObject());
        st.put("next_ueid", 50001L);
        return st;
    }

    private static JSONObject freshUserState(int shid, String rn) throws Exception {
        JSONObject st = blankState();
        st.put("created", true);
        JSONObject u = st.getJSONObject("uinfo");
        u.put("un", rn);
        u.put("lv", 1);
        u.put("exp", 0);
        u.put("gd", 100);
        u.put("co", 5000);
        u.put("od", 10);
        u.put("fc", 100);
        u.put("fat", now() + 300000L);
        u.put("pid", 1001);
        u.put("ebl", 40);
        u.put("hbl", 40);
        JSONArray hls = st.getJSONArray("hls");
        hls.put(newHeroFromShid(shid, 100001L, 1));
        try {
            st.put("tks", defaultTasks());
        } catch (Throwable ignore) {
        }
        st.put("fid", 101);
        st.put("efid", 20101);
        applyVipDefault(st);
        return st;
    }

    /** Create a level-1 hero object with stats derived from hero star/color (no god cheats). */
    private static JSONObject newHeroFromShid(int shid, long uhid, int pos) throws Exception {
        JSONObject stat = staticHero(shid);
        int star = stat == null ? 1 : stat.optInt("heroStar", 1);
        int color = stat == null ? 0 : stat.optInt("color", 0);
        if (star < 1) star = 1;
        if (color > 6) color = 6;
        int hp = 900 + star * 120 + color * 70;
        int pha = 80 + star * 18 + color * 10;
        int phd = 40 + star * 11 + color * 6;
        JSONObject h = new JSONObject();
        h.put("shid", shid);
        h.put("uhid", uhid);
        h.put("lv", 1);
        h.put("exp", 0);
        h.put("hp", hp);
        h.put("pha", pha);
        h.put("phd", phd);
        h.put("hit", 10000);
        h.put("dk", 80);
        h.put("cri", 60);
        h.put("pry", 40);
        h.put("price", 0);
        h.put("ol", 0);
        h.put("stage", 0);
        h.put("bssid", 0);
        h.put("sskid", 0);
        h.put("ls", 0);
        h.put("pos", pos);
        h.put("dexp", 0);
        h.put("sdfid", 0);
        h.put("iw", 0);
        return h;
    }

    private static long nextUhid(JSONObject st) {
        JSONArray hls = st.optJSONArray("hls");
        long max = 100000;
        if (hls != null) {
            for (int i = 0; i < hls.length(); i++) {
                JSONObject h = hls.optJSONObject(i);
                if (h != null && h.optLong("uhid", 0) > max) max = h.optLong("uhid", 0);
            }
        }
        return max + 1;
    }

    // ---------------------------------------------------------------- hero rarity pools

    private static void ensurePools() throws Exception {
        if (pools != null) return;
        List[] tmp = new List[6];
        for (int i = 0; i < tmp.length; i++) tmp[i] = new ArrayList();
        JSONObject heroes = staticData().optJSONObject("heroes");
        if (heroes != null) {
            Iterator<String> it = heroes.keys();
            while (it.hasNext()) {
                String k = it.next();
                JSONObject h = heroes.optJSONObject(k);
                if (h == null) continue;
                int color = h.optInt("color", 0);
                if (color != 0) continue; // recruits/eggs always give white-quality (color 0) cards
                int star = h.optInt("heroStar", 1);
                if (star < 1) star = 1;
                if (star > 5) star = 5;
                tmp[star].add(Integer.valueOf(h.optInt("systemHeroId", 0)));
            }
        }
        pools = new int[6][];
        for (int i = 1; i <= 5; i++) {
            List l = tmp[i];
            pools[i] = new int[l.size()];
            for (int k = 0; k < l.size(); k++) pools[i][k] = ((Integer) l.get(k)).intValue();
        }
    }

    private static int pickHeroByStar(int star, int nation, int minStar, int maxStar) throws Exception {
        ensurePools();
        if (star < 1) star = 1;
        if (star > 5) star = 5;
        if (nation >= 0) {
            // filter by nation on the fly
            JSONObject heroes = staticData().optJSONObject("heroes");
            List cand = new ArrayList();
            if (heroes != null) {
                Iterator<String> it = heroes.keys();
                while (it.hasNext()) {
                    JSONObject h = heroes.optJSONObject(it.next());
                    if (h == null) continue;
                    if (h.optInt("color", 0) != 0) continue; // eggs/recruits default to white quality
                    int st = h.optInt("heroStar", 1);
                    if (h.optInt("nation", -1) == nation && st >= minStar && st <= maxStar) {
                        cand.add(Integer.valueOf(h.optInt("systemHeroId", 0)));
                    }
                }
            }
            if (!cand.isEmpty()) {
                return ((Integer) cand.get(RND.nextInt(cand.size()))).intValue();
            }
        }
        int[] pool = pools[star];
        if (pool == null || pool.length == 0) {
            // fallback: widen
            for (int s = star; s >= 1; s--) {
                if (pools[s] != null && pools[s].length > 0) {
                    pool = pools[s];
                    break;
                }
            }
        }
        if (pool == null || pool.length == 0) return 1;
        return pool[RND.nextInt(pool.length)];
    }

    private static int rollStar(double[] w) {
        double r = RND.nextDouble();
        double acc = 0;
        for (int i = 0; i < w.length; i++) {
            acc += w[i];
            if (r <= acc) return i + 1;
        }
        return 1;
    }

    private static int pickHeroForRange(int[] weights, int nation) throws Exception {
        // weights for stars 1..5 (percent as doubles summing ~1)
        double[] w = {weights[0], weights[1], weights[2], weights[3], weights[4]};
        int star = rollStar(w);
        int minStar = 1, maxStar = 5;
        for (int i = 0; i < 5; i++) {
            if (weights[i] > 0) {
                if (i + 1 < minStar) minStar = i + 1;
                if (i + 1 > maxStar) maxStar = i + 1;
                break;
            }
        }
        for (int i = 4; i >= 0; i--) {
            if (weights[i] > 0) {
                if (i + 1 > maxStar) maxStar = i + 1;
                break;
            }
        }
        return pickHeroByStar(star, nation, minStar, maxStar);
    }

    private static int pickHeroInStars(int minStar, int maxStar, int nation) throws Exception {
        double[] w = new double[5];
        double total = 0;
        // declining weights for higher stars
        for (int s = minStar; s <= maxStar; s++) {
            w[s - 1] = Math.pow(0.35, s - minStar) * (starBaseWeight(s, minStar, maxStar));
            total += w[s - 1];
        }
        for (int i = 0; i < 5; i++) w[i] = total > 0 ? w[i] / total : 0;
        return pickHeroForRange(toIntPct(w), nation);
    }

    private static double starBaseWeight(int s, int minStar, int maxStar) {
        // simpler: fixed ratios per range
        return 1.0;
    }

    private static int[] toIntPct(double[] w) {
        int[] out = new int[5];
        for (int i = 0; i < 5; i++) out[i] = (int) Math.round(w[i] * 10000);
        return out;
    }

    // ---------------------------------------------------------------- authentic tavern draw

    private static JSONObject tavernRow(JSONObject st, int tp) throws Exception {
        JSONArray tis = st.optJSONArray("tis");
        if (tis == null) {
            tis = taverns();
            st.put("tis", tis);
        }
        for (int i = 0; i < tis.length(); i++) {
            JSONObject o = tis.optJSONObject(i);
            if (o != null && o.optInt("tp", -1) == tp) return o;
        }
        JSONObject o = tavern(tp);
        tis.put(o);
        return o;
    }

    private static boolean handleTavernDraw(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int tp = req.optInt("tp", 0);
        int ts = req.optInt("ts", 1);
        if (tp < 0 || tp > 2 || (ts != 1 && ts != 9)) {
            c.sendRsp(act, 2003, id, new JSONObject());
            return true;
        }
        JSONObject u = st.optJSONObject("uinfo");
        JSONObject row = tavernRow(st, tp);
        long n = now();
        long cd = row.optLong("cd", 0);
        long copperCost = 0;
        long goldCost = 0;
        long newCd = cd;
        if (tp == 0) {
            copperCost = ts == 1 ? 1000 : 9000;
        } else if (tp == 1) {
            if (ts == 1 && n >= cd) {
                newCd = n + 3L * 3600 * 1000;
            } else {
                goldCost = ts == 1 ? 10 : 90;
            }
        } else {
            if (ts == 1 && n >= cd) {
                newCd = n + 6L * 3600 * 1000;
            } else {
                goldCost = ts == 1 ? 50 : 430;
            }
        }
        if (copperCost > 0 && u.optLong("co", 0) < copperCost) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (goldCost > 0 && u.optLong("gd", 0) < goldCost) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        if (copperCost > 0) addCopper(u, -copperCost);
        if (goldCost > 0) addGold(u, -goldCost);

        // star weights (1..5 stars), in 1/10000 units
        int[][] rateTable = {
                {6200, 2800, 850, 140, 10},   // tp0 市井偶遇 (copper)
                {4500, 3200, 1700, 500, 100}, // tp1 广交豪杰
                {2500, 3000, 2700, 1300, 500} // tp2 大摆筵席
        };
        int[] w = rateTable[tp];
        JSONArray hls = st.optJSONArray("hls");
        JSONArray out = new JSONArray();
        boolean gotHigh = false;
        for (int i = 0; i < ts; i++) {
            int star = rollStar(new double[]{w[0] / 10000.0, w[1] / 10000.0, w[2] / 10000.0, w[3] / 10000.0, w[4] / 10000.0});
            if (ts == 9 && tp >= 1 && i == ts - 1 && !gotHigh) {
                // 9+1 style guarantee: last slot at least 4-star
                if (star < 4) star = 4;
            }
            if (star >= 4) gotHigh = true;
            int shid = pickHeroByStar(star, -1, 1, 5);
            JSONObject h = newHeroFromShid(shid, nextUhid(st), 0);
            hls.put(h);
            out.put(h);
        }
        row.put("cd", newCd);
        save();
        JSONObject ti = new JSONObject();
        ti.put("tp", tp);
        ti.put("cd", newCd);
        ti.put("ts", 99);
        ti.put("tips", "");
        ti.put("ds", "");
        JSONObject dt = new JSONObject();
        dt.put("hs", out);
        dt.put("ti", ti);
        c.sendRsp(act, 1000, id, dt);
        pushUinfo(c, u);
        return true;
    }

    // ---------------------------------------------------------------- gift boxes / eggs

    private static boolean handleOpenGiftBoxExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int tid = req.optInt("tid", 0);
        JSONObject tool = staticData().optJSONObject("tools");
        JSONObject t = tool == null ? null : tool.optJSONObject(String.valueOf(tid));
        if (t == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (toolCount(st, tid) <= 0) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        JSONObject u = st.optJSONObject("uinfo");
        JSONArray hlsOut = new JSONArray();
        JSONArray tlsOut = new JSONArray();
        JSONArray eqsOut = new JSONArray();
        long co = 0, gd = 0;
        int heroShid = 0;
        int nation = -1;
        int minStar = 0, maxStar = 0;

        switch (tid) {
            case 11015: minStar = 4; maxStar = 4; break;             // 四星武将礼包
            case 11016: case 30006: nation = 0; minStar = 4; maxStar = 5; break; // 魏
            case 11017: case 30007: nation = 1; minStar = 4; maxStar = 5; break; // 蜀
            case 11018: case 30008: nation = 2; minStar = 4; maxStar = 5; break; // 吴
            case 11019: case 30009: nation = 3; minStar = 4; maxStar = 5; break; // 群
            case 11020: case 40011: minStar = 4; maxStar = 5; break;             // 4~5星彩蛋
            case 40001: minStar = 2; maxStar = 5; break;                         // 2~5星彩蛋
            case 40002: minStar = 3; maxStar = 5; break;                         // 3~5星彩蛋
            case 40003: case 40044: minStar = 5; maxStar = 5; break;             // 五星武将礼包
            case 30001: co = 10000; break;
            case 30002: co = 100000; break;
            case 30003: co = 1000000; break;
            case 30010: u.put("fc", u.optInt("fc", 0) + 50); break;
            case 30011: u.put("fc", u.optInt("fc", 0) + 100); break;
            case 40017: case 40049: case 40053: u.put("fc", u.optInt("fc", 0) + 100); break;
            case 40022: case 40032: u.put("fc", u.optInt("fc", 0) + 10); break;
            case 40023: addTool(st, 12002, 10); tlsOut.put(toolDrop(12002, 10)); break;
            case 40028: gd = 10; break;
            case 40029: gd = 20; break;
            case 40030: gd = 50; break;
            case 40020: heroShid = 681; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 681)); break;
            case 40007: heroShid = 894; hlsOut.put(putHero(st, 894)); break;
            case 40010: heroShid = 894; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 894)); break;
            case 30004: case 40004: heroShid = 895; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 895)); break;
            case 30005: case 40005: heroShid = 1447; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 1447)); break;
            case 30012: heroShid = 1448; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 1448)); break;
            case 40008: heroShid = 1447; hlsOut.put(putHero(st, 1447)); break;
            case 40009: heroShid = 1450; hlsOut.put(putHero(st, 1450)); break;
            case 40025: heroShid = 681; for (int i = 0; i < 10; i++) hlsOut.put(putHero(st, 681)); break;
            case 40026: heroShid = 894; for (int i = 0; i < 10; i++) hlsOut.put(putHero(st, 894)); break;
            case 40027: heroShid = 895; for (int i = 0; i < 10; i++) hlsOut.put(putHero(st, 895)); break;
            case 40021: addTool(st, 11005, 10); tlsOut.put(toolDrop(11005, 10)); break;
            case 40012: { int b = pickSkillBook(1, 1); addTool(st, b, 1); tlsOut.put(toolDrop(b, 1)); break; }
            case 40013: { int b = pickSkillBook(1, 2); addTool(st, b, 1); tlsOut.put(toolDrop(b, 1)); break; }
            case 40014: { int b = pickSkillBook(1, 3); addTool(st, b, 1); tlsOut.put(toolDrop(b, 1)); break; }
            case 40015: { int b = pickSkillBook(2, 3); addTool(st, b, 1); tlsOut.put(toolDrop(b, 1)); break; }
            case 40016: { int b = pickSkillBook(2, 4); addTool(st, b, 1); tlsOut.put(toolDrop(b, 1)); break; }
            default:
                co = 5000;
                addTool(st, 11005, 1);
                tlsOut.put(toolDrop(11005, 1));
                break;
        }
        if (minStar > 0) {
            heroShid = pickHeroInStars(minStar, maxStar, nation);
            JSONObject h = putHero(st, heroShid);
            hlsOut.put(h);
        }
        if (co > 0) addCopper(u, co);
        if (gd > 0) addGold(u, gd);
        addTool(st, tid, -1);
        save();
        JSONObject dr = drop(co, 0, gd, tlsOut);
        dr.put("hls", hlsOut);
        dr.put("eqs", eqsOut);
        JSONObject dt = new JSONObject();
        dt.put("tid", tid);
        dt.put("dr", dr);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    private static JSONObject putHero(JSONObject st, int shid) throws Exception {
        JSONArray hls = st.optJSONArray("hls");
        if (hls == null) {
            hls = new JSONArray();
            st.put("hls", hls);
        }
        JSONObject h = newHeroFromShid(shid, nextUhid(st), 0);
        hls.put(h);
        return h;
    }

    // ---------------------------------------------------------------- activity dungeons

    private static boolean isActivityForce(int fid) throws Exception {
        JSONObject f = force(fid);
        if (f == null) return false;
        int sid = f.optInt("sceneId", 0);
        JSONObject scenes = staticData().optJSONObject("scenes");
        if (scenes == null) return false;
        JSONObject s = scenes.optJSONObject(String.valueOf(sid));
        return s != null && s.optInt("sceneType", 0) == 3;
    }

    private static boolean handleGetForcesTimes(LocalServer.Client c, String act, Object id) throws Exception {
        JSONObject fbm = new JSONObject();
        JSONObject forces = staticData().optJSONObject("forces");
        JSONObject scenes = staticData().optJSONObject("scenes");
        if (forces != null && scenes != null) {
            Iterator<String> it = forces.keys();
            while (it.hasNext()) {
                JSONObject f = forces.optJSONObject(it.next());
                if (f == null) continue;
                JSONObject s = scenes.optJSONObject(String.valueOf(f.optInt("sceneId", 0)));
                if (s != null && s.optInt("sceneType", 0) == 3) {
                    fbm.put(String.valueOf(f.optInt("forcesId", 0)), f.optInt("timesLimit", 3));
                }
            }
        }
        JSONObject dt = new JSONObject();
        dt.put("fbm", fbm);
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    private static JSONObject findHero(JSONObject st, long uhid) {
        JSONArray hls = st.optJSONArray("hls");
        if (hls == null) return null;
        for (int i = 0; i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h != null && h.optLong("uhid", 0) == uhid) return h;
        }
        return null;
    }

    private static java.lang.reflect.Constructor newUnitCtor() throws Exception {
        Class unitCls = Class.forName("com.single.gm.LocalServer$Unit");
        java.lang.reflect.Constructor unitCtor = unitCls.getDeclaredConstructor(String.class, int.class, String.class, int.class, int.class, int.class, int.class);
        unitCtor.setAccessible(true);
        return unitCtor;
    }

    private static boolean isSpecialEnemyImg(int img) {
        return img == 1059 || img == 1060 || img == 1063 || img == 1064;
    }

    private static List<Integer> keywordEnemyPool(String fname) throws Exception {
        List<Integer> out = new ArrayList<Integer>();
        if (fname.contains("稻草人")) { out.add(Integer.valueOf(923)); out.add(Integer.valueOf(924)); out.add(Integer.valueOf(925)); return out; }
        if (fname.contains("木头人")) { out.add(Integer.valueOf(927)); out.add(Integer.valueOf(928)); out.add(Integer.valueOf(929)); return out; }
        if (fname.contains("程序猿")) { out.add(Integer.valueOf(932)); return out; }
        if (fname.contains("设计狮")) { out.add(Integer.valueOf(931)); return out; }
        int shid = 0;
        if (fname.contains("骑兵")) shid = 886;
        else if (fname.contains("谋士") || fname.contains("军师")) shid = 870;
        else if (fname.contains("医者")) shid = 899;
        else if (fname.contains("盾兵")) shid = 871;
        else if (fname.contains("斥候") || fname.contains("弓箭") || fname.contains("弓兵")) shid = 860;
        else if (fname.contains("枪兵") || fname.contains("长枪") || fname.contains("步兵") || fname.contains("近卫")
                || fname.contains("伍长") || fname.contains("什长") || fname.contains("运粮") || fname.contains("材料")
                || fname.contains("刀兵") || fname.contains("队长")) shid = 872;
        else if (fname.contains("小兵") || fname.contains("死士") || fname.contains("屯民") || fname.contains("部队")) shid = 663;
        if (shid > 0) out.add(Integer.valueOf(shid));
        return out;
    }

    private static List<Integer> forceEnemyPool(JSONObject force) throws Exception {
        int img = force.optInt("imgId", 0);
        String fname = force.optString("forcesName", "");
        JSONObject heroes = staticData().optJSONObject("heroes");
        List<Integer> named = new ArrayList<Integer>();
        List<Integer> imgAll = new ArrayList<Integer>();
        List<Integer> imgWhite = new ArrayList<Integer>();
        if (heroes != null) {
            Iterator<String> it = heroes.keys();
            while (it.hasNext()) {
                JSONObject h = heroes.optJSONObject(it.next());
                if (h == null) continue;
                int shid = h.optInt("systemHeroId", 0);
                if (shid <= 0) continue;
                String nm = h.optString("heroName", "");
                if (nm.length() > 0 && fname.contains(nm)) named.add(Integer.valueOf(shid));
                if (img > 0 && h.optInt("imgId", 0) == img) {
                    imgAll.add(Integer.valueOf(shid));
                    if (h.optInt("color", 0) == 0) imgWhite.add(Integer.valueOf(shid));
                }
            }
        }
        List<Integer> pool = new ArrayList<Integer>();
        if (!named.isEmpty()) {
            pool.addAll(named);
        } else if (isSpecialEnemyImg(img) && !imgWhite.isEmpty()) {
            pool.addAll(imgWhite);
        } else {
            List<Integer> kw = keywordEnemyPool(fname);
            if (!kw.isEmpty()) pool.addAll(kw);
            else if (!imgWhite.isEmpty()) pool.addAll(imgWhite);
            else if (!imgAll.isEmpty()) pool.addAll(imgAll);
        }
        List<Integer> whiteOnly = new ArrayList<Integer>();
        for (int i = 0; i < pool.size(); i++) {
            int shid = pool.get(i).intValue();
            JSONObject h = staticHero(shid);
            if (h != null && h.optInt("color", 0) == 0) whiteOnly.add(Integer.valueOf(shid));
        }
        if (!whiteOnly.isEmpty()) pool = whiteOnly;
        if (pool.isEmpty()) pool.add(Integer.valueOf(661));
        Collections.sort(pool);
        return pool;
    }

    private static List buildDefenderUnits(JSONObject force, java.lang.reflect.Constructor unitCtor) throws Exception {
        int lv = Math.max(1, force.optInt("forcesLevel", 1));
        int cnt = lv >= 3 ? 3 : 2;
        List<Integer> pool = forceEnemyPool(force);
        List def = new ArrayList();
        for (int i = 0; i < cnt; i++) {
            int shid = pool.get(i % pool.size()).intValue();
            JSONObject sh = staticHero(shid);
            String name = sh == null ? "敌军" : sh.optString("heroName", "敌军");
            int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
            int hp = lv * 120 + 1300 + i * 200;
            int pha = lv * 4 + 60;
            Log.i(TAG, "enemy force=" + force.optString("forcesName", "") + " pos=d" + (i + 1) + " shid=" + shid + " name=" + name);
            def.add(unitCtor.newInstance("d" + (i + 1), shid, name, lv, hp, pha, skill));
        }
        return def;
    }

    private static List<Integer> learnedSkids(JSONObject st, long uhid) {
        List<Integer> out = new ArrayList<Integer>();
        JSONArray all = st.optJSONArray("hskls");
        if (all == null) return out;
        for (int i = 0; i < all.length(); i++) {
            JSONObject e = all.optJSONObject(i);
            if (e != null && e.optLong("uhid", 0) == uhid) {
                int sk = e.optInt("skid", 0);
                if (sk > 0) out.add(Integer.valueOf(sk));
            }
        }
        return out;
    }

    private static int nextNormalFid(int fid) {
        int i2 = fid / 100;
        if (fid % 100 < 12) return fid + 1;
        if (i2 < 70) return ((i2 + 1) * 100) + 1;
        return 7012;
    }

    private static int nextEliteFid(int fid) {
        int i2 = fid - 20000;
        int i3 = i2 / 100;
        return i2 % 100 < 12 ? fid + 1 : (i3 < 70 ? ((i3 + 1) * 100) + 20001 : 27012);
    }

    private static boolean handleStageBattle(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int fid = 0;
        try {
            fid = Integer.parseInt(req.optString("pa", "0").trim());
        } catch (Throwable ignore) {
        }
        JSONObject f = force(fid);
        if (f == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        java.lang.reflect.Constructor unitCtor = newUnitCtor();
        List atk = new ArrayList();
        Map<String, List<Integer>> learned = new HashMap<String, List<Integer>>();
        for (int i = 1; i <= 6; i++) {
            long uhid = req.optLong("p" + i, 0);
            if (uhid <= 0) continue;
            JSONObject h = findHero(st, uhid);
            if (h == null) continue;
            int shid = h.optInt("shid", 1);
            JSONObject sh = staticHero(shid);
            String name = sh == null ? "武将" : sh.optString("heroName", "武将");
            int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
            String pos = "a" + i;
            atk.add(unitCtor.newInstance(pos, shid, name, h.optInt("lv", 1),
                    Math.max(1, h.optInt("hp", 1000)), Math.max(1, h.optInt("pha", 100)), skill));
            learned.put(pos, learnedSkids(st, uhid));
        }
        if (atk.isEmpty()) {
            c.sendRsp(act, 2103, id, new JSONObject());
            return true;
        }
        List def = buildDefenderUnits(f, unitCtor);
        battleLearned = learned;
        JSONObject sim;
        try {
            sim = simulateBattle(atk, def);
        } finally {
            battleLearned = null;
        }
        int rf = sim.optInt("rf", 3);
        JSONObject rpObj = sim.optJSONObject("rp");
        String rp = rpObj == null ? "{}" : rpObj.toString();
        JSONObject ft = st.optJSONObject("force_times");
        if (ft == null) {
            ft = new JSONObject();
            st.put("force_times", ft);
        }
        ft.put(String.valueOf(fid), ft.optInt(String.valueOf(fid), 0) + 1);
        boolean isElite = fid >= 20000 && fid < 30000;
        int curAdf = st.optInt("adf", 0), curEadf = st.optInt("eadf", 0);
        if (rf == 1) {
            if (isElite) {
                if (fid >= st.optInt("efid", 0)) {
                    st.put("efid", nextEliteFid(fid));
                    st.put("eadf", 1);
                } else {
                    st.put("eadf", curEadf == 1 ? 1 : 0);
                }
            } else {
                if (fid >= st.optInt("fid", 0)) {
                    st.put("fid", nextNormalFid(fid));
                    st.put("adf", 1);
                } else {
                    st.put("adf", curAdf == 1 ? 1 : 0);
                }
            }
        }
        JSONObject u = st.optJSONObject("uinfo");
        int lv = Math.max(1, f.optInt("forcesLevel", 1));
        long co = (isElite ? 1000L : 500L) + lv * 80L;
        long exp = lv * 20L + 80L;
        addCopper(u, co);
        gainUserExp(u, exp);
        JSONArray eqs = new JSONArray();
        if (isElite && rf == 1) {
            try {
                JSONObject eq = dropRandomEquipExt();
                if (eq != null) eqs.put(eq);
            } catch (Throwable ignore) {
            }
        }
        JSONArray tls = new JSONArray();
        int toolCnt = lv / 5 + 1;
        addTool(st, 11001, toolCnt);
        tls.put(toolDrop(11001, toolCnt));
        save();
        JSONObject dr = drop(co, exp, 0, tls);
        dr.put("eqs", eqs);
        JSONObject dt = new JSONObject();
        dt.put("tp", 1);
        dt.put("rf", rf);
        dt.put("rp", rp);
        dt.put("fid", fid);
        dt.put("mfid", st.optInt("fid", 0));
        dt.put("mefid", st.optInt("efid", 0));
        dt.put("adf", st.optInt("adf", 0));
        dt.put("eadf", st.optInt("eadf", 0));
        dt.put("bgid", 1);
        dt.put("dun", f.optString("forcesName", ""));
        dt.put("pkt", 0);
        dt.put("cp", 1);
        dt.put("dr", dr);
        c.sendRsp(act, 1000, id, dt);
        pushUinfo(c, u);
        return true;
    }

    private static boolean handleActivityBattle(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int fid = 0;
        try {
            fid = Integer.parseInt(req.optString("pa", "0").trim());
        } catch (Throwable ignore) {
        }
        JSONObject f = force(fid);
        if (f == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONObject ft = st.optJSONObject("force_times");
        if (ft == null) {
            ft = new JSONObject();
            st.put("force_times", ft);
        }
        int used = ft.optInt(String.valueOf(fid), 0);
        int limit = f.optInt("timesLimit", 1);
        if (used >= limit) {
            c.sendRsp(act, 2004, id, new JSONObject());
            return true;
        }
        java.lang.reflect.Constructor unitCtor = newUnitCtor();
        List atk = new ArrayList();
        Map<String, List<Integer>> learned = new HashMap<String, List<Integer>>();
        for (int i = 1; i <= 6; i++) {
            long uhid = req.optLong("p" + i, 0);
            if (uhid <= 0) continue;
            JSONObject h = findHero(st, uhid);
            if (h == null) continue;
            int shid = h.optInt("shid", 1);
            JSONObject sh = staticHero(shid);
            String name = sh == null ? "武将" : sh.optString("heroName", "武将");
            int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
            String pos = "a" + i;
            atk.add(unitCtor.newInstance(pos, shid, name, h.optInt("lv", 1), Math.max(1, h.optInt("hp", 1000)), Math.max(1, h.optInt("pha", 100)), skill));
            learned.put(pos, learnedSkids(st, uhid));
        }
        if (atk.isEmpty()) {
            c.sendRsp(act, 2103, id, new JSONObject());
            return true;
        }
        int lv = Math.max(1, f.optInt("forcesLevel", 1));
        List def = buildDefenderUnits(f, unitCtor);
        battleLearned = learned;
        JSONObject sim;
        try {
            sim = simulateBattle(atk, def);
        } finally {
            battleLearned = null;
        }
        int rf = sim.optInt("rf", 3);
        String rp = sim.optJSONObject("rp") == null ? "{}" : sim.optJSONObject("rp").toString();
        JSONObject u = st.optJSONObject("uinfo");
        JSONArray tls = new JSONArray();
        long co = 0, exp = 0;
        if (rf == 1) {
            int sid = f.optInt("sceneId", 0);
            if (sid == 30001) {
                co = 6000 + lv * 800;
            } else if (sid == 30002) {
                co = 2000 + lv * 300;
                exp = 800 + lv * 80;
                addTool(st, 12001, 1);
                tls.put(toolDrop(12001, 1));
            } else {
                co = 3000 + lv * 400;
                exp = 500 + lv * 50;
                addTool(st, 11005, 1);
                tls.put(toolDrop(11005, 1));
            }
            if (co > 0) addCopper(u, co);
            if (exp > 0) gainUserExp(u, exp);
            if (RND.nextInt(100) < 20) {
                int boxTid = RND.nextBoolean() ? 40012 : 40013;
                addTool(st, boxTid, 1);
                tls.put(toolDrop(boxTid, 1));
            }
            if (RND.nextInt(100) < 12) {
                addTool(st, 11051, 3);
                tls.put(toolDrop(11051, 3));
            }
            if (RND.nextInt(100) < 4) {
                addTool(st, 11050, 1);
                tls.put(toolDrop(11050, 1));
            }
            ft.put(String.valueOf(fid), used + 1);
            save();
        }
        JSONObject dr = drop(co, exp, 0, tls);
        JSONObject dt = new JSONObject();
        dt.put("tp", 1);
        dt.put("rf", rf);
        dt.put("rp", rp);
        dt.put("fid", fid);
        dt.put("mfid", st.optInt("fid", 0));
        dt.put("mefid", st.optInt("efid", 0));
        dt.put("adf", st.optInt("adf", 0));
        dt.put("eadf", st.optInt("eadf", 0));
        dt.put("bgid", 1);
        dt.put("dun", f.optString("forcesName", "活动副本"));
        dt.put("pkt", 0);
        dt.put("cp", 1);
        dt.put("dr", dr);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    /** Called from LocalServer.handleStateful(); returns true when this extension handled the act. */
    public static boolean handle(LocalServer.Client client, String act, Object reqId, JSONObject req) {
        if (act == null) return false;
        try {
            JSONObject r = req == null ? new JSONObject() : req;
            return dispatch(client, act, reqId, r);
        } catch (Throwable t) {
            Log.e(TAG, "ext handle error act=" + act, t);
            try {
                client.sendRsp(act, 3000, reqId, new JSONObject());
            } catch (Throwable ignore) {
            }
            return true;
        }
    }

    // ---------------------------------------------------------------- dispatch

    private static boolean dispatch(LocalServer.Client c, String act, Object id, JSONObject req) throws Exception {
        JSONObject st = state();

        if (act.equals("Hero.upgradePre") || act.equals("Hero.upgrade")) {
            return handleHeroUpgradeExt(c, act, id, req, st);
        }
        if (act.equals("Hero.transformPre") || act.equals("Hero.contractTransform") || act.equals("Hero.heroTransform")) {
            return handleGhostTransformExt(c, act, id, req, st);
        }
        if (act.equals("Activity.getGiftBagStatus")) {
            int tp = req.optInt("tp", 0);
            JSONObject dt = new JSONObject();
            dt.put("tp", tp);
            int gst = 3;
            if (tp == 1) {
                JSONObject u = st.optJSONObject("uinfo");
                if (u != null && u.optInt("vl", 0) > 0) {
                    gst = today().equals(st.optString("vipgd", "")) ? 2 : 1;
                }
            }
            dt.put("st", gst);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Activity.receiveVipGiftBag")) {
            return handleVipGift(c, act, id, st);
        }

        // ---- scene sweep / reset
        if (act.equals("Scene.sweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.getSweepStatus")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.finishSweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.stopSweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.receiveSweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.resetForcesTimes")) {
            int rsft = st.optInt("rsft", 0) + 1;
            st.put("rsft", rsft);
            JSONArray sids = req.optJSONArray("sids");
            if (sids != null) {
                JSONObject ft = st.optJSONObject("force_times");
                if (ft != null) {
                    // reset elite force times belonging to the selected scenes
                    for (int i = 0; i < sids.length(); i++) {
                        int sid = sids.optInt(i, 0);
                        for (int k = 0; k < 72; k++) {
                            ft.remove(String.valueOf(sid * 100 + k));
                        }
                    }
                }
            }
            save();
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }

        if (act.equals("Battle.pass")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }

        if (act.equals("Rank.getRanks")) return handleRank(c, act, id, st);

        // ---- authentic economy: tavern, gift boxes, activity dungeons
        if (act.equals("Tavern.draw")) return handleTavernDraw(c, act, id, req, st);
        if (act.equals("Tool.openGiftBox")) return handleOpenGiftBoxExt(c, act, id, req, st);
        if (act.equals("Scene.getForcesTimes")) return handleGetForcesTimes(c, act, id);
        if (act.equals("Battle.fight")) {
            if (req.optInt("tp", 1) != 1) return false;
            int fidTry = 0;
            try {
                fidTry = Integer.parseInt(req.optString("pa", "0").trim());
            } catch (Throwable ignore) {
            }
            if (isActivityForce(fidTry)) {
                return handleActivityBattle(c, act, id, req, st);
            }
            return handleStageBattle(c, act, id, req, st);
        }

        // ---- activity
        if (act.equals("Activity.getActivityTaskList")) return activityTaskList(c, act, id, st);
        if (act.equals("Activity.receiveActivityReward")) return receiveActivityReward(c, act, id, req, st);
        if (act.equals("Activity.getHeroExchangeList") || act.equals("Activity.refreshHeroList")) return heroExchangeList(c, act, id, st);
        if (act.equals("Activity.heroExchange")) return heroExchange(c, act, id, req, st);
        if (act.startsWith("Activity.")) return handleActivityExt(c, act, id, req, st);

        // ---- hero
        if (act.equals("Hero.sell")) return handleHeroSell(c, act, id, req, st);
        if (act.equals("Hero.exchangeShard")) return handleExchangeShard(c, act, id, req, st);
        if (act.equals("Hero.studySkill") || act.equals("Hero.getTrainList") || act.equals("Hero.trainSkill")
                || act.equals("Hero.trainSkillSave") || act.equals("Hero.trainSkillCancel")
                || act.equals("Hero.forgetSkill") || act.equals("Hero.upgradeSkill")) {
            return handleSkills(c, act, id, req, st);
        }
        if (act.equals("Hero.bloodSacrificePre") || act.equals("Hero.bloodSacrifice")) {
            return handleBloodSacrificeExt(c, act, id, req, st);
        }

        // ---- tower / chat / email / war misc
        if (act.equals("Tower.usePower")) {
            JSONObject u = st.optJSONObject("uinfo");
            int fc = u.optInt("fc", 0);
            u.put("fc", Math.max(0, fc - 10));
            save();
            JSONObject dt = new JSONObject();
            dt.put("fc", u.optInt("fc", 0));
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Tower.useTool")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        if (act.equals("Chat.sendMessage")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        if (act.equals("Email.read") || act.equals("Email.receive") || act.equals("Email.delete") || act.equals("Email.deleteAll")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        if (act.equals("War.exitWar") || act.equals("War.clearActionCD") || act.equals("War.clearLiftCD")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        if (act.equals("Boss.exitTeam") || act.equals("Boss.dismissTeam") || act.equals("Boss.kickoutTeamMember")
                || act.equals("Boss.ackPrepareToFight") || act.equals("Boss.quickSwapping") || act.equals("Boss.resetCooldown")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        // ---- faction list when not in a faction (original returns empty dt -> blank list)
        if (act.equals("Faction.enterFaction")) {
            JSONObject fac = st.optJSONObject("faction");
            if (fac == null || fac.length() == 0) {
                JSONObject dt = new JSONObject();
                dt.put("fls", factionList());
                c.sendRsp(act, 1000, id, dt);
                return true;
            }
            return false;
        }

        // ---- arena / contest / deify (large subsystems not emulated: graceful "not open" instead of broken panels)
        if (act.equals("Arena.enter")) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (act.equals("Arena.quit") || act.equals("Arena.encourage") || act.equals("Arena.matcher")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        if (act.equals("Contest.getStatus")) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (act.startsWith("Contest.")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        if (act.startsWith("Deify.")) return handleDeifyExt(c, act, id, req, st);

        if (act.equals("User.buyBag") || act.equals("User.buyCopper") || act.equals("User.buyVip")) return handleUserBuy(c, act, id, req, st);
        if (act.equals("System.getApkUrl")) {
            JSONObject dt = new JSONObject();
            dt.put("url", "");
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("System.ack")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }

        return false;
    }

    // ---------------------------------------------------------------- sweep

    private static boolean forcePassed(JSONObject st, int fid) {
        if (fid >= 20000 && fid < 30000) {
            int efid = st.optInt("efid", 0);
            return fid < efid || (fid == efid && st.optInt("eadf", 0) == 1);
        }
        if (fid >= 100 && fid < 20000) {
            int mfid = st.optInt("fid", 0);
            return fid < mfid || (fid == mfid && st.optInt("adf", 0) == 1);
        }
        return false;
    }

    private static boolean handleSweep(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        if (act.equals("Scene.getSweepStatus")) {
            JSONObject swp = st.optJSONObject("swp");
            int sta = 2;
            if (swp != null) {
                sta = swp.optInt("sta", 2);
                if (sta == 0 && now() >= swp.optLong("et", 0)) {
                    sta = 1;
                    swp.put("sta", 1);
                    save();
                }
            }
            JSONObject dt = new JSONObject();
            dt.put("st", sta);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Scene.sweep")) {
            int fid = req.optInt("fid", 0);
            int ts = Math.max(1, Math.min(10, req.optInt("ts", 1)));
            JSONObject f = force(fid);
            if (f == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (!forcePassed(st, fid)) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int needPower = f.optInt("needPower", 5);
            int limit = f.optInt("timesLimit", 20);
            JSONObject u = st.optJSONObject("uinfo");
            int fc = u.optInt("fc", 0);
            if (fc < needPower * ts) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            JSONObject ft = st.optJSONObject("force_times");
            if (ft == null) {
                ft = new JSONObject();
                st.put("force_times", ft);
            }
            int used = ft.optInt(String.valueOf(fid), 0);
            if (used + ts > limit) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            u.put("fc", fc - needPower * ts);
            ft.put(String.valueOf(fid), used + ts);
            long n = now();
            JSONObject swp = new JSONObject();
            swp.put("st", n);
            swp.put("et", n + ts * 2000L);
            swp.put("sta", 0);
            swp.put("pw", needPower * ts);
            swp.put("ts", ts);
            swp.put("fid", fid);
            st.put("swp", swp);
            save();
            c.sendRsp(act, 1000, id, new JSONObject(swp.toString()));
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Scene.finishSweep")) {
            JSONObject swp = st.optJSONObject("swp");
            if (swp == null || swp.optInt("sta", -2) != 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            swp.put("et", now());
            swp.put("sta", 1);
            save();
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        if (act.equals("Scene.stopSweep")) {
            JSONObject swp = st.optJSONObject("swp");
            JSONObject dt = new JSONObject();
            if (swp != null) {
                int fid = swp.optInt("fid", 0);
                swp.put("sta", -1);
                dt.put("fid", fid);
                dt.put("ts", 0);
                save();
            }
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Scene.receiveSweep")) {
            JSONObject swp = st.optJSONObject("swp");
            if (swp == null || swp.optInt("sta", -2) != 1) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int ts = swp.optInt("ts", 1);
            int fid = swp.optInt("fid", 101);
            JSONObject u = st.optJSONObject("uinfo");
            long co = ts * 600L;
            long exp = ts * 60L;
            addCopper(u, co);
            addExp(u, exp);
            JSONArray tls = new JSONArray();
            int tid = 11005 + (ts % 5);
            addTool(st, tid, ts);
            tls.put(toolDrop(tid, ts));
            if (RND.nextInt(100) < 15) {
                addTool(st, 40012, 1);
                tls.put(toolDrop(40012, 1));
            }
            if (RND.nextInt(100) < 12) {
                addTool(st, 11051, 2);
                tls.put(toolDrop(11051, 2));
            }
            swp.put("sta", 2);
            save();
            JSONObject dr = drop(co, exp, 0, tls);
            JSONObject dt = new JSONObject();
            dt.put("dr", dr);
            dt.put("fid", fid);
            dt.put("ts", ts);
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        return false;
    }

    // ---------------------------------------------------------------- rank

    private static JSONArray rankPlayers(JSONObject st, String kind) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        String un = u.optString("un", "单机GM");
        JSONArray hls = st.optJSONArray("hls");
        int bestShid = 1, bestHp = 5000, bestPha = 900, bestPhd = 450, bestLv = 60;
        long totalPower = 0;
        if (hls != null) {
            for (int i = 0; i < hls.length(); i++) {
                JSONObject h = hls.optJSONObject(i);
                if (h == null) continue;
                int pha = h.optInt("pha", 0), phd = h.optInt("phd", 0), hp = h.optInt("hp", 0);
                totalPower += pha + phd + hp;
                if (pha > bestPha) {
                    bestPha = pha; bestPhd = phd; bestHp = hp; bestLv = h.optInt("lv", 1); bestShid = h.optInt("shid", 1);
                }
            }
        }
        JSONArray arr = new JSONArray();
        int n = BOT_NAMES.length < 10 ? BOT_NAMES.length : 10;
        for (int i = 0; i < n + 1; i++) {
            JSONObject o = new JSONObject();
            boolean me = (i == n - 1);
            String name = me ? un : BOT_NAMES[i];
            int rk = me ? 10 : i + 1;
            o.put("rk", rk);
            o.put("un", name);
            if (kind.equals("pr")) {
                o.put("pr", me ? totalPower : (long) (totalPower * (1.3 - i * 0.05)) + 1000);
                o.put("wp", 50 + (i * 3) % 40);
            } else if (kind.equals("wr")) {
                o.put("cp", me ? u.optLong("co", 0) : 8000000L - i * 600000L);
            } else if (kind.equals("fr")) {
                o.put("pc", me ? Math.max(1, st.optInt("fid", 101) - 100) : 30 - i * 2);
            } else {
                JSONObject sh = staticHero(me ? bestShid : (1 + (i * 17) % 40));
                int img = sh == null ? 0 : sh.optInt("imgId", 0);
                o.put("img", img);
                o.put("shid", me ? bestShid : (1 + (i * 17) % 40));
                o.put("hl", me ? bestLv : 50 + i * 5);
                o.put("hn", sh == null ? "武将" : sh.optString("heroName", "武将"));
                if (kind.equals("ar")) o.put("av", me ? bestPha : 1200 - i * 60);
                if (kind.equals("dr")) o.put("dv", me ? bestPhd : 900 - i * 40);
                if (kind.equals("hr")) o.put("hp", me ? bestHp : 40000 - i * 1500);
                if (kind.equals("hcr")) {
                    o.put("hp", me ? bestHp : 30000 - i * 1000);
                    o.put("av", me ? bestPha : 1000 - i * 40);
                    o.put("dv", me ? bestPhd : 800 - i * 30);
                }
            }
            arr.put(o);
        }
        return arr;
    }

    private static boolean handleRank(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        JSONObject dt = new JSONObject();
        dt.put("pr", rankPlayers(st, "pr"));
        dt.put("wr", rankPlayers(st, "wr"));
        dt.put("fr", rankPlayers(st, "fr"));
        dt.put("ar", rankPlayers(st, "ar"));
        dt.put("dr", rankPlayers(st, "dr"));
        dt.put("hr", rankPlayers(st, "hr"));
        dt.put("hcr", rankPlayers(st, "hcr"));
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    // ---------------------------------------------------------------- activity

    private static boolean handleActivityExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");

        if (act.equals("Activity.getReciveInfo")) {
            JSONObject dt = new JSONObject();
            dt.put("st", now());
            dt.put("rpl", st.optJSONArray("rpl"));
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Activity.recivePower")) {
            int sq = req.optInt("sq", 1);
            JSONArray rpl = st.optJSONArray("rpl");
            JSONObject slot = null;
            if (rpl != null) {
                for (int i = 0; i < rpl.length(); i++) {
                    JSONObject o = rpl.optJSONObject(i);
                    if (o != null && o.optInt("sq", 0) == sq) {
                        slot = o;
                        break;
                    }
                }
            }
            long n = now();
            if (slot == null || n < slot.optLong("st", 0) || n > slot.optLong("et", 0)) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (slot.optInt("ts", 0) >= 5) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            slot.put("ts", slot.optInt("ts", 0) + 1);
            int fc = u.optInt("fc", 0) + 10;
            u.put("fc", fc);
            save();
            JSONObject dt = new JSONObject();
            dt.put("fc", fc);
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Activity.checkIn")) {
            JSONObject ciif = st.optJSONObject("ciif");
            if (ciif == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (ciif.optInt("ci", 0) == 1) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int day = ciif.optInt("day", 1);
            if (day > 30) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            JSONObject reward = null;
            JSONArray cidr = st.optJSONArray("cidr");
            if (cidr != null) {
                for (int i = 0; i < cidr.length(); i++) {
                    JSONObject o = cidr.optJSONObject(i);
                    if (o != null && o.optInt("day", 0) == day) {
                        reward = o;
                        break;
                    }
                }
            }
            JSONArray tls = new JSONArray();
            long co = 0, gd = 0;
            if (reward != null) {
                int tt = reward.optInt("tt", 0);
                int tid = reward.optInt("tid", 0);
                int tn = reward.optInt("tn", 0);
                if (tt == 1) gd += tn;
                else if (tt == 2) co += tn;
                else if (tid > 0) {
                    addTool(st, tid, tn);
                    tls.put(toolDrop(tid, tn));
                }
            }
            if (co > 0) addCopper(u, co);
            if (gd > 0) addGold(u, gd);
            ciif.put("ci", 1);
            ciif.put("day", day + 1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("dr", drop(co, 0, gd, tls));
            dt.put("day", day);
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        if (act.equals("Activity.getLoginRewardList")) {
            int claimed = st.optInt("lr_claimed", 0);
            boolean claimedToday = today().equals(st.optString("lrd", ""));
            JSONArray tls = login7Tools();
            JSONArray sts = new JSONArray();
            for (int i = 1; i <= 7; i++) sts.put(i <= claimed ? 1 : 0);
            JSONObject dt = new JSONObject();
            dt.put("tls", tls);
            dt.put("sts", sts);
            dt.put("day", (claimed < 7 && !claimedToday) ? claimed + 1 : 0);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Activity.getLoginReward")) {
            int claimed = st.optInt("lr_claimed", 0);
            if (claimed >= 7 || today().equals(st.optString("lrd", ""))) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            int day = claimed + 1;
            JSONArray tls7 = login7Tools();
            JSONObject item = tls7.optJSONObject(day - 1);
            JSONArray tls = new JSONArray();
            long co = 0, gd = 0;
            if (item != null) {
                int tt = item.optInt("tt", 0);
                int tid = item.optInt("tid", 0);
                int cnt = item.optInt("cnt", 0);
                if (tt == 1) gd += cnt;
                else if (tt == 2) co += cnt;
                else {
                    addTool(st, tid, cnt);
                    tls.put(toolDrop(tid, cnt));
                }
            }
            if (co > 0) addCopper(u, co);
            if (gd > 0) addGold(u, gd);
            st.put("lr_claimed", day);
            st.put("lrd", today());
            st.put("lri", 1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("day", day);
            dt.put("dr", drop(co, 0, gd, tls));
            dt.put("lri", st.optInt("lri", 1));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        if (act.equals("Activity.get30LoginRewardGift")) {
            JSONArray slrl = new JSONArray();
            for (int d = 1; d <= 30; d++) {
                JSONObject o = new JSONObject();
                o.put("day", d);
                o.put("list", thirtyGift(d));
                slrl.put(o);
            }
            JSONObject dt = new JSONObject();
            dt.put("slrl", slrl);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Activity.get30LoginRewardInfo")) {
            int claimed = st.optInt("ulr_claimed", 0);
            boolean claimedToday = today().equals(st.optString("ulrd", ""));
            JSONArray ulri = new JSONArray();
            for (int d = 1; d <= 30; d++) {
                JSONObject o = new JSONObject();
                o.put("day", d);
                o.put("rs", d <= claimed ? 2 : ((d == claimed + 1 && !claimedToday) ? 1 : 0));
                ulri.put(o);
            }
            JSONObject dt = new JSONObject();
            dt.put("ulri", ulri);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Activity.receive30LoginReward")) {
            int day = req.optInt("day", 0);
            if (day < 1 || day > 30) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            int claimed = st.optInt("ulr_claimed", 0);
            if (day <= claimed || today().equals(st.optString("ulrd", ""))) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            if (day > claimed + 1) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONArray list = thirtyGift(day);
            JSONArray tls = new JSONArray();
            long co = 0, gd = 0;
            for (int i = 0; i < list.length(); i++) {
                JSONObject o = list.optJSONObject(i);
                if (o == null) continue;
                int tt = o.optInt("tt", 0), tid = o.optInt("tid", 0), cnt = o.optInt("cnt", 0);
                if (tt == 1) gd += cnt;
                else if (tt == 2) co += cnt;
                else {
                    addTool(st, tid, cnt);
                    tls.put(toolDrop(tid, cnt));
                }
            }
            if (co > 0) addCopper(u, co);
            if (gd > 0) addGold(u, gd);
            if (day == 30) {
                addTool(st, 11051, 100);
                tls.put(toolDrop(11051, 100));
                addTool(st, 11050, 1);
                tls.put(toolDrop(11050, 1));
                u.put("md", u.optInt("md", 0) + 100000);
            }
            st.put("ulr_claimed", day);
            st.put("ulrd", today());
            int gulri = day >= 30 ? 3 : 2;
            st.put("gulri", gulri);
            save();
            JSONObject dt = new JSONObject();
            dt.put("day", day);
            dt.put("dr", drop(co, 0, gd, tls));
            dt.put("gulri", gulri);
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        if (act.equals("Activity.getLimOnlineRewardList")) {
            JSONObject dt = new JSONObject();
            dt.put("tls", limitedRewardTools());
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Activity.getLimOnlineReward")) {
            JSONObject lor = st.optJSONObject("lor");
            long n = now();
            if (lor == null || lor.optInt("st", 0) != 1 || n < lor.optLong("rt", 0)) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONArray tls = new JSONArray();
            addGold(u, 100);
            addTool(st, 11005, 2);
            tls.put(toolDrop(11005, 2));
            lor.put("st", 1);
            lor.put("rt", n + 1800000L);
            save();
            JSONObject dt = new JSONObject();
            dt.put("dr", drop(0, 0, 100, tls));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        if (act.equals("Activity.receiveOnlineGiftBag")) {
            JSONObject olgb = st.optJSONObject("olgb");
            long n = now();
            if (olgb == null || olgb.optInt("stp", 0) <= 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (n < olgb.optLong("rt", 0)) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int stp = olgb.optInt("stp", 1);
            JSONArray tls = new JSONArray();
            long co = 0, gd = 0;
            if (stp == 1) co = 5000;
            else if (stp == 2) { addTool(st, 11001, 2); tls.put(toolDrop(11001, 2)); }
            else if (stp == 3) co = 10000;
            else if (stp == 4) gd = 20;
            else if (stp == 5) { addTool(st, 11005, 2); tls.put(toolDrop(11005, 2)); }
            else if (stp == 6) gd = 50;
            else { addTool(st, 11068, 1); tls.put(toolDrop(11068, 1)); }
            if (co > 0) addCopper(u, co);
            if (gd > 0) addGold(u, gd);
            int next = stp + 1;
            if (next <= 7) {
                olgb.put("stp", next);
                olgb.put("min", ONLINE_DUR[next - 1]);
                olgb.put("rt", n + ONLINE_DUR[next - 1] * 60000L);
            } else {
                olgb.put("stp", 0);
                olgb.put("min", 0);
                olgb.put("rt", 0);
            }
            save();
            JSONObject dt = new JSONObject();
            dt.put("olgb", new JSONObject(olgb.toString()));
            dt.put("dr", drop(co, 0, gd, tls));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        return false;
    }

    // ---------------------------------------------------------------- hero sell

    private static boolean handleHeroSell(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONArray uhids = req.optJSONArray("uhids");
        JSONArray hls = st.optJSONArray("hls");
        JSONObject u = st.optJSONObject("uinfo");
        long co = 0;
        JSONArray kept = new JSONArray();
        if (hls != null && uhids != null) {
            for (int i = 0; i < hls.length(); i++) {
                JSONObject h = hls.optJSONObject(i);
                if (h == null) continue;
                long uhid = h.optLong("uhid", 0);
                boolean remove = false;
                for (int k = 0; k < uhids.length(); k++) {
                    if (uhids.optLong(k, 0) == uhid) {
                        remove = true;
                        break;
                    }
                }
                if (remove) {
                    co += 1000 + h.optInt("lv", 1) * 100;
                } else {
                    kept.put(h);
                }
            }
        }
        st.put("hls", kept);
        addCopper(u, co);
        save();
        JSONObject dt = new JSONObject();
        dt.put("co", co);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    // ---------------------------------------------------------------- activity tasks (活跃度)

    private static boolean containsInt(JSONArray arr, int v) {
        if (arr == null) return false;
        for (int i = 0; i < arr.length(); i++) {
            if (arr.optInt(i, -1) == v) return true;
        }
        return false;
    }

    private static JSONArray claimedArray(JSONObject st) throws Exception {
        JSONArray claimed = st.optJSONArray("al_claimed");
        if (claimed == null) {
            claimed = new JSONArray();
            st.put("al_claimed", claimed);
        }
        return claimed;
    }

    private static boolean activityTaskList(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        int[] need = {1, 1, 1, 2, 2, 1, 2, 5, 1, 1};
        JSONArray atls = new JSONArray();
        for (int i = 0; i < 10; i++) {
            JSONObject o = new JSONObject();
            o.put("atid", i + 1);
            o.put("ft", need[i]);
            atls.put(o);
        }
        JSONArray claimed = claimedArray(st);
        JSONArray rwls = new JSONArray();
        for (int i = 1; i <= 5; i++) {
            JSONObject o = new JSONObject();
            o.put("rid", i);
            o.put("st", containsInt(claimed, i) ? 2 : 1);
            rwls.put(o);
        }
        JSONObject dt = new JSONObject();
        dt.put("atls", atls);
        dt.put("rwls", rwls);
        dt.put("pt", 100);
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    private static boolean receiveActivityReward(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int rid = req.optInt("arid", 0);
        if (rid < 1 || rid > 5) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONArray claimed = claimedArray(st);
        if (containsInt(claimed, rid)) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONObject u = st.optJSONObject("uinfo");
        JSONArray tls = new JSONArray();
        long co = 0, gd = 0;
        if (rid == 1) co = 200000;
        else if (rid == 2) gd = 50;
        else if (rid == 3) { addTool(st, 11005, 20); tls.put(toolDrop(11005, 20)); }
        else if (rid == 4) gd = 100;
        else { addTool(st, 11068, 5); tls.put(toolDrop(11068, 5)); }
        if (co > 0) addCopper(u, co);
        if (gd > 0) addGold(u, gd);
        claimed.put(rid);
        save();
        JSONObject dt = new JSONObject();
        dt.put("dr", drop(co, 0, gd, tls));
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    // ---------------------------------------------------------------- hero exchange (武将兑换)

    private static JSONArray exchangeHelList(int off) throws Exception {
        JSONArray arr = new JSONArray();
        int[] shids = {1387, 1388, 1389, 1390, 1391};
        for (int i = 0; i < shids.length; i++) {
            int shid = shids[(i + off) % shids.length];
            JSONObject sh = staticHero(shid);
            JSONObject o = new JSONObject();
            o.put("eid", i + 1);
            o.put("shid", shid);
            o.put("tid", 20001);
            o.put("tn", 60 + i * 10);
            o.put("life", 30000 + i * 4000);
            o.put("pa", 3000 + i * 400);
            o.put("pd", 1500 + i * 200);
            arr.put(o);
        }
        return arr;
    }

    private static boolean heroExchangeList(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        int off = st.optInt("he_off", 0);
        int ncm;
        JSONObject u = st.optJSONObject("uinfo");
        if (act.equals("Activity.refreshHeroList")) {
            int cost = st.optInt("ncm", 50);
            if (u.optLong("gd", 0) < cost) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            addGold(u, -cost);
            off = off + 1;
            st.put("he_off", off);
            ncm = cost + 50;
            st.put("ncm", ncm);
            save();
        } else {
            ncm = st.optInt("ncm", 50);
            if (ncm <= 0) {
                ncm = 50;
                st.put("ncm", ncm);
                save();
            }
        }
        JSONObject dt = new JSONObject();
        dt.put("hels", exchangeHelList(off));
        dt.put("ncm", ncm);
        c.sendRsp(act, 1000, id, dt);
        if (act.equals("Activity.refreshHeroList")) refresh(c);
        return true;
    }

    private static boolean heroExchange(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int eid = req.optInt("eid", 0);
        if (eid < 1 || eid > 5) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int off = st.optInt("he_off", 0);
        JSONArray list = exchangeHelList(off);
        JSONObject item = list.optJSONObject(eid - 1);
        if (item == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int tid = item.optInt("tid", 20001);
        int tn = item.optInt("tn", 60);
        if (toolCount(st, tid) < tn) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        addTool(st, tid, -tn);
        // create a new hero in player's list (use findFreeUhid via reflection-free scan)
        JSONArray hls = st.optJSONArray("hls");
        if (hls == null) {
            hls = new JSONArray();
            st.put("hls", hls);
        }
        long maxUhid = 1000000;
        for (int i = 0; i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h != null && h.optLong("uhid", 0) > maxUhid) maxUhid = h.optLong("uhid", 0);
        }
        JSONObject hero = new JSONObject();
        int shid = item.optInt("shid", 1387);
        hero.put("shid", shid);
        hero.put("uhid", maxUhid + 1);
        hero.put("lv", 1);
        hero.put("exp", 0);
        hero.put("hp", item.optInt("life", 30000));
        hero.put("pha", item.optInt("pa", 3000));
        hero.put("phd", item.optInt("pd", 1500));
        hero.put("hit", 10000);
        hero.put("dk", 80);
        hero.put("cri", 60);
        hero.put("pry", 40);
        hero.put("price", 0);
        hero.put("ol", 0);
        hero.put("stage", 0);
        hero.put("bssid", 0);
        hero.put("sskid", 0);
        hero.put("ls", 0);
        hero.put("pos", 0);
        hero.put("dexp", 0);
        hero.put("sdfid", 0);
        hero.put("iw", 0);
        hls.put(hero);
        save();
        JSONObject dt = new JSONObject();
        dt.put("hero", hero);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    // ---------------------------------------------------------------- hero shard exchange

    private static boolean handleExchangeShard(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        long uhid = req.optLong("uhid", 0);
        JSONArray hls = st.optJSONArray("hls");
        if (hls == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONObject target = null;
        JSONArray kept = new JSONArray();
        for (int i = 0; i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h == null) continue;
            if (h.optLong("uhid", 0) == uhid) {
                target = h;
            } else {
                kept.put(h);
            }
        }
        if (target == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (target.optInt("ls", 0) == 1) {
            c.sendRsp(act, 2007, id, new JSONObject());
            return true;
        }
        int cnt = 5 + target.optInt("lv", 1) / 10;
        st.put("hls", kept);
        addTool(st, 20000, cnt);
        save();
        JSONObject dt = new JSONObject();
        dt.put("uhid", uhid);
        dt.put("cnt", cnt);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    // ---------------------------------------------------------------- faction

    private static JSONArray factionList() throws Exception {
        String[][] presets = {
                {"901", "桃园结义", "刘备", "不求同年同月同日生，但求同年同月同日死！"},
                {"902", "曹魏铁骑", "曹操", "宁教我负天下人，休教天下人负我。"},
                {"903", "江东子弟", "孙权", "生子当如孙仲谋！"},
                {"904", "五虎上将", "关羽", "过五关斩六将，忠义千秋。"},
                {"905", "卧龙凤雏", "诸葛亮", "卧龙凤雏，得一可安天下。"},
                {"906", "虎豹骑", "许褚", "虎痴领军，冲锋陷阵。"},
                {"907", "白毦兵", "陈到", "名位亚赵云，以忠勇称。"},
                {"908", "西凉铁骑", "马超", "西凉铁骑，纵横天下。"}
        };
        JSONArray arr = new JSONArray();
        for (int i = 0; i < presets.length; i++) {
            String[] p = presets[i];
            JSONObject o = new JSONObject();
            o.put("fid", Integer.parseInt(p[0]));
            o.put("fn", p[1]);
            o.put("fm", p[2]);
            o.put("fnt", p[3]);
            o.put("mn", 8 + (i % 6));
            o.put("ml", 20);
            o.put("fids", "1");
            o.put("fmid", Integer.parseInt(p[0]) * 100 + 1);
            arr.put(o);
        }
        return arr;
    }

    // ---------------------------------------------------------------- user buys

    private static boolean handleUserBuy(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        if (act.equals("User.buyBag")) {
            int tp = req.optInt("tp", 1);
            int cost = 50;
            if (u.optLong("gd", 0) < cost) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            addGold(u, -cost);
            if (tp == 1) u.put("hbl", u.optInt("hbl", 50) + 10);
            else u.put("ebl", u.optInt("ebl", 50) + 10);
            save();
            JSONObject dt = new JSONObject();
            dt.put("num", 10);
            dt.put("tp", tp);
            dt.put("ty", tp);
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("User.buyCopper")) {
            JSONObject bci = u.optJSONObject("bci");
            if (bci == null) {
                bci = new JSONObject();
                bci.put("ncm", 10);
                bci.put("nco", 50000);
                u.put("bci", bci);
            }
            int ncm = bci.optInt("ncm", 10);
            int nco = bci.optInt("nco", 50000);
            if (u.optLong("gd", 0) < ncm) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            addGold(u, -ncm);
            addCopper(u, nco);
            bci.put("ncm", ncm + 10);
            bci.put("nco", nco + 50000);
            save();
            JSONObject dt = new JSONObject(bci.toString());
            dt.put("co", nco);
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        if (act.equals("User.buyVip")) {
            int lv = req.optInt("lv", 1);
            int cur = u.optInt("vl", 0);
            if (lv > cur) {
                u.put("vl", lv);
                u.put("ve", now() + 30L * 24 * 3600 * 1000);
            }
            save();
            JSONObject dt = new JSONObject();
            dt.put("ep", u.optLong("ve", 0));
            dt.put("lv", u.optInt("vl", 0));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        return false;
    }

    // ---------------------------------------------------------------- passive skills (学习/训练/遗忘/升阶)

    private static boolean handleSkills(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        JSONArray hskls = st.optJSONArray("hskls");
        if (hskls == null) {
            hskls = new JSONArray();
            st.put("hskls", hskls);
        }

        if (act.equals("Hero.getTrainList")) {
            JSONArray pending = st.optJSONArray("hsktls");
            JSONObject dt = new JSONObject();
            dt.put("hsktls", pending == null ? new JSONArray() : pending);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }

        if (act.equals("Hero.studySkill")) {
            long uhid = req.optLong("uhid", 0);
            int tid = req.optInt("tid", 0);
            if (findHero(st, uhid) == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (toolCount(st, tid) <= 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int gid = groupIdForBook(tid);
            JSONObject g = skillGroup(gid);
            if (g == null || g.optInt("color", 1) != 1) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int type = g.optInt("type", 0);
            int count = 0;
            for (int i = 0; i < hskls.length(); i++) {
                JSONObject e = hskls.optJSONObject(i);
                if (e == null || e.optLong("uhid", 0) != uhid) continue;
                count++;
                JSONObject eg = skillGroup(e.optInt("sgid", 0));
                if (eg != null && eg.optInt("type", 0) == type) {
                    c.sendRsp(act, 2003, id, new JSONObject());
                    return true;
                }
            }
            if (count >= 6) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            long newId = st.optLong("hsk_next", 0) + 1;
            st.put("hsk_next", newId);
            JSONObject ne = new JSONObject();
            ne.put("hskid", newId);
            ne.put("uhid", uhid);
            ne.put("sgid", gid);
            ne.put("skid", firstSkillOfGroup(gid));
            hskls.put(ne);
            addTool(st, tid, -1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("hskls", heroSkills(st, uhid));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }

        if (act.equals("Hero.trainSkill")) {
            long uhid = req.optLong("uhid", 0);
            if (findHero(st, uhid) == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONArray locked = req.optJSONArray("lhskids");
            List<JSONObject> skills = new ArrayList<JSONObject>();
            for (int i = 0; i < hskls.length(); i++) {
                JSONObject e = hskls.optJSONObject(i);
                if (e != null && e.optLong("uhid", 0) == uhid) skills.add(e);
            }
            if (skills.isEmpty()) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            long cost = 0;
            for (int i = 0; i < skills.size(); i++) {
                JSONObject e = skills.get(i);
                JSONObject g = skillGroup(e.optInt("sgid", 0));
                if (g == null) continue;
                boolean isLocked = containsLong(locked, e.optLong("hskid", 0));
                cost += isLocked ? g.optLong("lock", 20000) : g.optLong("train", 10000);
            }
            if (u.optLong("co", 0) < cost) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            addCopper(u, -cost);
            JSONArray hsktls = new JSONArray();
            for (int i = 0; i < skills.size(); i++) {
                JSONObject e = skills.get(i);
                int gid = e.optInt("sgid", 0);
                boolean isLocked = containsLong(locked, e.optLong("hskid", 0));
                JSONObject t = new JSONObject();
                t.put("hskid", e.optLong("hskid", 0));
                t.put("uhid", uhid);
                t.put("sgid", gid);
                if (isLocked) {
                    t.put("skid", e.optInt("skid", 0));
                    t.put("lk", 1);
                } else {
                    t.put("skid", randomSkillOfGroup(gid));
                    t.put("lk", 0);
                }
                hsktls.put(t);
            }
            st.put("hsktls", hsktls);
            save();
            JSONObject dt = new JSONObject();
            dt.put("hsktls", hsktls);
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }

        if (act.equals("Hero.trainSkillSave")) {
            long uhid = req.optLong("uhid", 0);
            JSONArray pending = st.optJSONArray("hsktls");
            if (pending == null || pending.length() == 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            for (int i = 0; i < pending.length(); i++) {
                JSONObject p = pending.optJSONObject(i);
                if (p == null) continue;
                long hskid = p.optLong("hskid", 0);
                for (int k = 0; k < hskls.length(); k++) {
                    JSONObject e = hskls.optJSONObject(k);
                    if (e != null && e.optLong("hskid", 0) == hskid) {
                        e.put("skid", p.optInt("skid", e.optInt("skid", 0)));
                        break;
                    }
                }
            }
            st.remove("hsktls");
            save();
            JSONObject dt = new JSONObject();
            dt.put("hskls", heroSkills(st, uhid));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }

        if (act.equals("Hero.trainSkillCancel")) {
            st.remove("hsktls");
            save();
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }

        if (act.equals("Hero.forgetSkill")) {
            long uhid = req.optLong("uhid", 0);
            long hskid = req.optLong("hskid", 0);
            JSONArray kept = new JSONArray();
            for (int i = 0; i < hskls.length(); i++) {
                JSONObject e = hskls.optJSONObject(i);
                if (e == null) continue;
                if (e.optLong("hskid", 0) == hskid && e.optLong("uhid", 0) == uhid) continue;
                kept.put(e);
            }
            st.put("hskls", kept);
            save();
            JSONObject dt = new JSONObject();
            dt.put("hskls", heroSkills(st, uhid));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }

        if (act.equals("Hero.upgradeSkill")) {
            long uhid = req.optLong("uhid", 0);
            long hskid = req.optLong("hskid", 0);
            JSONObject target = null;
            for (int i = 0; i < hskls.length(); i++) {
                JSONObject e = hskls.optJSONObject(i);
                if (e != null && e.optLong("hskid", 0) == hskid && e.optLong("uhid", 0) == uhid) {
                    target = e;
                    break;
                }
            }
            if (target == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONObject g = skillGroup(target.optInt("sgid", 0));
            if (g == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int nextGid = g.optInt("up", 0);
            int needTool = g.optInt("upTool", 0);
            if (nextGid <= 0 || needTool <= 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (toolCount(st, needTool) <= 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            addTool(st, needTool, -1);
            target.put("sgid", nextGid);
            target.put("skid", firstSkillOfGroup(nextGid));
            save();
            JSONObject dt = new JSONObject();
            dt.put("hskls", heroSkills(st, uhid));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        return false;
    }

    // ---------------------------------------------------------------- blood sacrifice (血祭)

    private static int heroBaseId(int shid) throws Exception {
        JSONObject sh = staticHero(shid);
        int hid = sh == null ? 0 : sh.optInt("heroId", 0);
        return hid == 0 ? shid : hid;
    }

    private static int heroColorOf(int shid) throws Exception {
        JSONObject sh = staticHero(shid);
        return sh == null ? 0 : sh.optInt("color", 0);
    }

    private static JSONObject lowestSameMaterial(JSONObject st, JSONObject hero) throws Exception {
        JSONArray hls = st.optJSONArray("hls");
        if (hls == null) return null;
        int baseId = heroBaseId(hero.optInt("shid", 0));
        JSONObject best = null;
        for (int i = 0; i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h == null) continue;
            if (h.optLong("uhid", 0) == hero.optLong("uhid", 0)) continue;
            if (heroBaseId(h.optInt("shid", 0)) != baseId) continue;
            if (h.optInt("pos", 0) != 0) continue;
            if (h.optInt("ls", 0) == 1) continue;
            if (heroColorOf(h.optInt("shid", 0)) >= 6) continue;
            if (best == null || h.optInt("lv", 1) < best.optInt("lv", 1)) best = h;
        }
        return best;
    }

    private static long ritualCostExt(int stage) {
        return (stage + 1) * 20000L;
    }

    private static boolean handleBloodSacrificeExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        long uhid = req.optLong("uhid", 0);
        JSONObject hero = findHero(st, uhid);
        if (hero == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int stage = hero.optInt("stage", 0);
        int star = 1;
        JSONObject sh = staticHero(hero.optInt("shid", 1));
        if (sh != null) star = sh.optInt("heroStar", 1);
        int maxStage = star >= 5 ? 14 : (star == 4 ? 9 : (star == 3 ? 5 : 0));

        if (act.equals("Hero.bloodSacrificePre")) {
            JSONObject mat = lowestSameMaterial(st, hero);
            JSONObject bs = new JSONObject();
            bs.put("al", 300);
            bs.put("apa", 80);
            bs.put("apd", 50);
            bs.put("bssid", mat == null ? 0 : bloodSkillFor(hero, stage + 1));
            bs.put("ol", hero.optInt("ol", 0));
            bs.put("tr", new JSONArray());
            bs.put("as", mat == null ? 0 : 1);
            JSONArray dr = new JSONArray();
            if (mat != null) {
                JSONObject h = new JSONObject();
                h.put("tt", 3001);
                h.put("tid", mat.optInt("shid", 0));
                h.put("cnt", 1);
                dr.put(h);
                JSONObject coin = new JSONObject();
                coin.put("tt", 2);
                coin.put("tid", 0);
                coin.put("cnt", ritualCostExt(stage));
                dr.put(coin);
            }
            bs.put("dr", dr);
            JSONObject dt = new JSONObject();
            dt.put("bs", bs);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }

        // Hero.bloodSacrifice
        JSONArray hids = req.optJSONArray("hids");
        List<JSONObject> mats = new ArrayList<JSONObject>();
        if (hids != null) {
            for (int i = 0; i < hids.length(); i++) {
                JSONObject m = findHero(st, hids.optLong(i, 0));
                if (m != null) mats.add(m);
            }
        } else if (req.has("hids")) {
            long mid = 0;
            try {
                mid = Long.parseLong(req.optString("hids", "0"));
            } catch (Throwable ignore) {
            }
            JSONObject m = findHero(st, mid);
            if (m != null) mats.add(m);
        }
        if (mats.isEmpty()) {
            JSONObject m = lowestSameMaterial(st, hero);
            if (m != null) mats.add(m);
        }
        if (mats.isEmpty()) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int targetBaseId = heroBaseId(hero.optInt("shid", 0));
        for (int i = 0; i < mats.size(); i++) {
            JSONObject m = mats.get(i);
            if (m.optLong("uhid", 0) == uhid) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            if (heroBaseId(m.optInt("shid", 0)) != targetBaseId) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (m.optInt("ls", 0) == 1) {
                c.sendRsp(act, 2007, id, new JSONObject());
                return true;
            }
            if (heroColorOf(m.optInt("shid", 0)) >= 6) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
        }
        if (maxStage <= 0 || stage >= maxStage) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        int n = Math.min(mats.size(), maxStage - stage);
        long cost = 0;
        for (int i = 0; i < n; i++) cost += ritualCostExt(stage + i);
        JSONObject u = st.optJSONObject("uinfo");
        if (u.optLong("co", 0) < cost) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        addCopper(u, -cost);
        hero.put("stage", stage + n);
        hero.put("hp", hero.optInt("hp", 0) + 300 * n);
        hero.put("pha", hero.optInt("pha", 0) + 80 * n);
        hero.put("phd", hero.optInt("phd", 0) + 50 * n);
        hero.put("bssid", bloodSkillFor(hero, stage + n));
        // remove materials
        List<Long> removedIds = new ArrayList<Long>();
        for (int i = 0; i < n; i++) removedIds.add(Long.valueOf(mats.get(i).optLong("uhid", 0)));
        JSONArray all = st.optJSONArray("hls");
        JSONArray kept = new JSONArray();
        JSONArray removedJson = new JSONArray();
        if (all != null) {
            for (int i = 0; i < all.length(); i++) {
                JSONObject h = all.optJSONObject(i);
                if (h == null) continue;
                if (removedIds.contains(Long.valueOf(h.optLong("uhid", 0)))) {
                    removedJson.put(h);
                } else {
                    kept.put(h);
                }
            }
        }
        st.put("hls", kept);
        // drop skills belonging to removed heroes
        JSONArray skls = st.optJSONArray("hskls");
        if (skls != null && removedIds.size() > 0) {
            JSONArray sk = new JSONArray();
            for (int i = 0; i < skls.length(); i++) {
                JSONObject e = skls.optJSONObject(i);
                if (e == null) continue;
                if (!removedIds.contains(Long.valueOf(e.optLong("uhid", 0)))) sk.put(e);
            }
            st.put("hskls", sk);
        }
        save();
        JSONObject tel = new JSONObject();
        tel.put("hls", removedJson);
        JSONObject dt = new JSONObject();
        dt.put("hero", hero);
        dt.put("uuhid", removedIds.get(0).longValue());
        dt.put("tel", tel);
        c.sendRsp(act, 1000, id, dt);
        pushUinfo(c, u);
        return true;
    }

    // ---------------------------------------------------------------- hero quality advancement (品质进阶)

    private static JSONObject upgradeData(int shid) throws Exception {
        JSONObject m = skillsData().optJSONObject("heroUpgrade");
        return m == null ? null : m.optJSONObject(String.valueOf(shid));
    }

    private static JSONObject regenData(int shid) throws Exception {
        JSONObject m = skillsData().optJSONObject("regenerate");
        return m == null ? null : m.optJSONObject(String.valueOf(shid));
    }

    private static int staticColor(int shid) throws Exception {
        JSONObject h = staticHero(shid);
        return h == null ? 0 : h.optInt("color", 0);
    }

    private static int staticStar(int shid) throws Exception {
        JSONObject h = staticHero(shid);
        return h == null ? 1 : h.optInt("heroStar", 1);
    }

    private static int staticMaxLevel(int shid) throws Exception {
        JSONObject h = staticHero(shid);
        return h == null ? 150 : h.optInt("maxLevel", 150);
    }

    private static JSONObject qualityPreview(JSONObject hero, int newShid) throws Exception {
        JSONObject c = new JSONObject(hero.toString());
        c.put("shid", newShid);
        int hp = hero.optInt("hp", 0), pha = hero.optInt("pha", 0), phd = hero.optInt("phd", 0);
        c.put("hp", hp + Math.max(150, hp * 18 / 100));
        c.put("pha", pha + Math.max(15, pha * 15 / 100));
        c.put("phd", phd + Math.max(10, phd * 15 / 100));
        return c;
    }

    private static boolean removeHeroesAndSkills(JSONObject st, List<Long> ids) throws Exception {
        boolean removed = false;
        JSONArray all = st.optJSONArray("hls");
        JSONArray kept = new JSONArray();
        if (all != null) {
            for (int i = 0; i < all.length(); i++) {
                JSONObject h = all.optJSONObject(i);
                if (h == null) continue;
                if (ids.contains(Long.valueOf(h.optLong("uhid", 0)))) { removed = true; continue; }
                kept.put(h);
            }
            st.put("hls", kept);
        }
        JSONArray sk = st.optJSONArray("hskls");
        if (sk != null) {
            JSONArray ks = new JSONArray();
            for (int i = 0; i < sk.length(); i++) {
                JSONObject e = sk.optJSONObject(i);
                if (e == null) continue;
                if (ids.contains(Long.valueOf(e.optLong("uhid", 0)))) continue;
                ks.put(e);
            }
            st.put("hskls", ks);
        }
        return removed;
    }

    private static boolean handleHeroUpgradeExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        long uhid = req.optLong("uhid", 0);
        JSONObject hero = findHero(st, uhid);
        if (hero == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int shid = hero.optInt("shid", 0);
        int color = staticColor(shid);
        int star = staticStar(shid);
        int maxLv = staticMaxLevel(shid);
        JSONObject up = upgradeData(shid);
        int nextShid = up == null ? 0 : up.optInt("to", 0);
        if (act.equals("Hero.upgradePre")) {
            if (nextShid <= 0) {
                JSONObject dt = new JSONObject();
                dt.put("hero", hero);
                c.sendRsp(act, 2003, id, dt);
                return true;
            }
            JSONObject dt = new JSONObject();
            dt.put("hero", qualityPreview(hero, nextShid));
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (color >= 5 || nextShid <= 0) {
            c.sendRsp(act, 2003, id, new JSONObject());
            return true;
        }
        if (star < 2 || hero.optInt("lv", 1) < maxLv) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONArray uhids = req.optJSONArray("uhids");
        if (uhids == null || uhids.length() < 4) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        List<Long> mids = new ArrayList<Long>();
        for (int i = 0; i < uhids.length(); i++) {
            long mid = uhids.optLong(i, 0);
            if (mid <= 0 || mid == uhid || mids.contains(Long.valueOf(mid))) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            JSONObject m = findHero(st, mid);
            if (m == null || m.optInt("pos", 0) != 0 || m.optInt("ls", 0) == 1
                    || staticColor(m.optInt("shid", 0)) != color || staticStar(m.optInt("shid", 0)) < 2) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            mids.add(Long.valueOf(mid));
        }
        if (mids.size() != 4) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        JSONObject updated = qualityPreview(hero, nextShid);
        Iterator<String> it = updated.keys();
        while (it.hasNext()) {
            String k = it.next();
            hero.put(k, updated.get(k));
        }
        removeHeroesAndSkills(st, mids);
        save();
        JSONArray outIds = new JSONArray();
        for (int i = 0; i < mids.size(); i++) outIds.put(mids.get(i).longValue());
        JSONObject dt = new JSONObject();
        dt.put("hero", hero);
        dt.put("uhids", outIds);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    // ---------------------------------------------------------------- 魔化 (ghost transform)

    private static JSONObject ghostPreview(JSONObject hero, int newShid) throws Exception {
        JSONObject c = new JSONObject(hero.toString());
        c.put("shid", newShid);
        c.put("lv", 1);
        c.put("exp", 0);
        int hp = hero.optInt("hp", 0), pha = hero.optInt("pha", 0), phd = hero.optInt("phd", 0);
        c.put("hp", (int) (hp * 1.8) + 2000);
        c.put("pha", (int) (pha * 1.8) + 200);
        c.put("phd", (int) (phd * 1.8) + 150);
        c.put("sdfid", 0);
        return c;
    }

    private static int checkGhostEligible(JSONObject hero) throws Exception {
        int shid = hero.optInt("shid", 0);
        if (staticColor(shid) != 5 || staticStar(shid) < 5) return 2001;
        if (hero.optInt("lv", 1) < 100) return 2002;
        if (regenData(shid) == null) return 2003;
        return 1000;
    }

    private static void applyGhostTransform(JSONObject hero, JSONObject regen) throws Exception {
        JSONObject updated = ghostPreview(hero, regen.optInt("to", 0));
        Iterator<String> it = updated.keys();
        while (it.hasNext()) {
            String k = it.next();
            hero.put(k, updated.get(k));
        }
    }

    private static boolean handleGhostTransformExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        long uhid = req.optLong("uhid", 0);
        JSONObject hero = findHero(st, uhid);
        if (hero == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int rc = checkGhostEligible(hero);
        if (rc != 1000) {
            c.sendRsp(act, rc, id, new JSONObject());
            return true;
        }
        int shid = hero.optInt("shid", 0);
        JSONObject regen = regenData(shid);
        if (act.equals("Hero.transformPre")) {
            JSONObject dt = new JSONObject();
            dt.put("hero", ghostPreview(hero, regen.optInt("to", 0)));
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        int pill = regen.optInt("pill", 100);
        int contract = regen.optInt("contract", 1);
        int heroNum = Math.max(1, regen.optInt("hero", 1));
        if (toolCount(st, 11051) < pill) {
            c.sendRsp(act, 2004, id, new JSONObject());
            return true;
        }
        if (act.equals("Hero.contractTransform")) {
            if (toolCount(st, 11050) < contract) {
                c.sendRsp(act, 2005, id, new JSONObject());
                return true;
            }
            addTool(st, 11051, -pill);
            addTool(st, 11050, -contract);
            applyGhostTransform(hero, regen);
            save();
            JSONObject dt = new JSONObject();
            dt.put("hero", hero);
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        // Hero.heroTransform (same-hero material)
        int baseId = heroBaseId(shid);
        JSONArray uhids = req.optJSONArray("uhids");
        List<Long> mids = new ArrayList<Long>();
        if (uhids != null) {
            for (int i = 0; i < uhids.length(); i++) {
                long mid = uhids.optLong(i, 0);
                if (mid <= 0 || mid == uhid || mids.contains(Long.valueOf(mid))) continue;
                JSONObject m = findHero(st, mid);
                if (m == null) continue;
                if (m.optInt("ls", 0) == 1) {
                    c.sendRsp(act, 2007, id, new JSONObject());
                    return true;
                }
                if (m.optInt("pos", 0) != 0) continue;
                if (heroBaseId(m.optInt("shid", 0)) != baseId) continue;
                mids.add(Long.valueOf(mid));
            }
        }
        if (mids.size() < heroNum) {
            c.sendRsp(act, 2006, id, new JSONObject());
            return true;
        }
        List<Long> used = mids.subList(0, heroNum);
        addTool(st, 11051, -pill);
        applyGhostTransform(hero, regen);
        removeHeroesAndSkills(st, used);
        save();
        JSONArray outIds = new JSONArray();
        for (int i = 0; i < used.size(); i++) outIds.put(used.get(i).longValue());
        JSONObject dt = new JSONObject();
        dt.put("hero", hero);
        dt.put("uhids", outIds);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    // ---------------------------------------------------------------- 修神 / 化神 (Deify tower + god ascension)

    private static JSONObject deifyState(JSONObject st) throws Exception {
        JSONObject d = st.optJSONObject("deify");
        if (d == null) {
            d = new JSONObject();
            d.put("utid", 0);
            d.put("rid", 0);
            d.put("st", 0L);
            d.put("ed", 0L);
            d.put("ptm", 0L);
            d.put("dptm", 0L);
            d.put("ex", 0);
            st.put("deify", d);
        }
        return d;
    }

    private static JSONObject deifyTower(int id) throws Exception {
        JSONArray arr = skillsData().optJSONArray("deifyTowers");
        if (arr == null) return null;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject t = arr.optJSONObject(i);
            if (t != null && t.optInt("id", 0) == id) return t;
        }
        return null;
    }

    private static long creditDeify(JSONObject st) throws Exception {
        JSONObject d = deifyState(st);
        int utid = d.optInt("utid", 0);
        long start = d.optLong("st", 0), end = d.optLong("ed", 0);
        if (utid <= 0 || start <= 0) return 0;
        long t = now();
        long upTo = Math.min(t, end);
        long amt = 0;
        if (upTo > start) {
            JSONObject tw = deifyTower(utid);
            int output = tw == null ? 0 : tw.optInt("output", 0);
            long mins = (upTo - start) / 60000L;
            amt = mins * output * (t < d.optLong("dptm", 0) ? 2 : 1);
            if (amt > 0) {
                JSONObject u = st.optJSONObject("uinfo");
                u.put("md", u.optInt("md", 0) + (int) Math.min(2000000000L, amt));
                d.put("st", start + mins * 60000L);
                save();
            }
        }
        if (t >= end) {
            d.put("utid", 0);
            d.put("rid", 0);
            d.put("st", 0L);
            d.put("ed", 0L);
            d.put("ptm", 0L);
            d.put("dptm", 0L);
            d.put("ex", 0);
        }
        return amt;
    }

    private static int firstFightHeroShid(JSONObject st) {
        JSONArray hls = st.optJSONArray("hls");
        if (hls != null) {
            for (int i = 0; i < hls.length(); i++) {
                JSONObject h = hls.optJSONObject(i);
                if (h != null && h.optInt("pos", 0) > 0) return h.optInt("shid", 1);
            }
            if (hls.length() > 0) {
                JSONObject h = hls.optJSONObject(0);
                if (h != null) return h.optInt("shid", 1);
            }
        }
        return 1;
    }

    private static JSONObject deifyRoomObj(JSONObject st, long t, int rid) throws Exception {
        JSONObject d = deifyState(st);
        int towerId = d.optInt("utid", 0);
        JSONObject room = new JSONObject();
        room.put("rid", rid);
        boolean mine = towerId > 0 && d.optInt("rid", 0) == rid && t < d.optLong("ed", 0);
        if (mine) {
            JSONObject u = st.optJSONObject("uinfo");
            room.put("ilu", 1);
            room.put("uid", 1);
            JSONArray sidl = new JSONArray();
            sidl.put(firstFightHeroShid(st));
            room.put("sidl", sidl);
            room.put("isd", t < d.optLong("dptm", 0) ? 1 : 2);
            room.put("isp", t < d.optLong("ptm", 0) ? 1 : 2);
            room.put("ptm", d.optLong("ptm", 0));
            room.put("dptm", d.optLong("dptm", 0));
            room.put("name", u == null ? "" : u.optString("un", ""));
            room.put("level", u == null ? 1 : u.optInt("lv", 1));
        } else {
            room.put("ilu", 0);
            room.put("uid", 0);
        }
        return room;
    }

    private static JSONArray deifyRoomList(JSONObject st, JSONObject tower) throws Exception {
        JSONArray rol = new JSONArray();
        int count = Math.max(1, tower.optInt("roomNum", 1));
        long t = now();
        for (int rid = 1; rid <= count; rid++) rol.put(deifyRoomObj(st, t, rid));
        return rol;
    }

    private static boolean handleDeifyExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        long t = now();
        if (act.equals("Deify.getTowerList")) {
            creditDeify(st);
            JSONObject d = deifyState(st);
            int utid = d.optInt("utid", 0);
            long ed = d.optLong("ed", 0);
            boolean active = utid > 0 && t < ed;
            JSONArray twls = new JSONArray();
            JSONArray towers = skillsData().optJSONArray("deifyTowers");
            if (towers != null) {
                for (int i = 0; i < towers.length(); i++) {
                    JSONObject tw = towers.optJSONObject(i);
                    if (tw == null) continue;
                    int tid = tw.optInt("id", 0);
                    JSONObject o = new JSONObject();
                    o.put("id", tid);
                    o.put("ern", active && utid == tid ? 1 : 0);
                    o.put("rmn", tw.optInt("roomNum", 0));
                    twls.put(o);
                }
            }
            JSONObject dt = new JSONObject();
            dt.put("twls", twls);
            dt.put("cd", active ? ed : 0L);
            dt.put("utid", active ? utid : 0);
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Deify.checkLevel")) {
            int twid = req.optInt("twid", 0);
            JSONObject tw = deifyTower(twid);
            if (tw == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (u.optInt("lv", 1) < tw.optInt("openLevel", 1)) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONObject dt = new JSONObject();
            dt.put("twid", twid);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Deify.getRoomList")) {
            creditDeify(st);
            int twid = req.optInt("twid", 0);
            JSONObject tw = deifyTower(twid);
            if (tw == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONObject dt = new JSONObject();
            dt.put("rol", deifyRoomList(st, tw));
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Deify.getDeifyStatus")) {
            long amt = creditDeify(st);
            JSONObject d = deifyState(st);
            boolean active = d.optInt("utid", 0) > 0 && t < d.optLong("ed", 0);
            JSONObject dt = new JSONObject();
            dt.put("st", active ? 1 : 0);
            dt.put("snum", amt);
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Deify.occupy")) {
            creditDeify(st);
            int twid = req.optInt("twid", 0);
            int rid = req.optInt("rid", 0);
            JSONObject tw = deifyTower(twid);
            if (tw == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int cnt = Math.max(1, tw.optInt("roomNum", 1));
            if (rid < 1 || rid > cnt) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (u.optInt("lv", 1) < tw.optInt("openLevel", 1)) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            long cost = tw.optInt("copper", 0);
            if (u.optLong("co", 0) < cost) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (u.optInt("fc", 0) < 5) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            u.put("co", u.optLong("co", 0) - cost);
            u.put("fc", u.optInt("fc", 0) - 5);
            JSONObject d = deifyState(st);
            d.put("utid", twid);
            d.put("rid", rid);
            d.put("st", t);
            d.put("ed", t + 16L * 3600000L);
            d.put("ptm", 0L);
            d.put("dptm", 0L);
            d.put("ex", 0);
            save();
            JSONObject dt = new JSONObject();
            dt.put("cd", d.optLong("ed", 0));
            dt.put("utid", twid);
            dt.put("rol", deifyRoomList(st, tw));
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Deify.doubleProfit") || act.equals("Deify.protect")) {
            boolean dbl = act.equals("Deify.doubleProfit");
            JSONObject d = deifyState(st);
            int utid = d.optInt("utid", 0);
            int rid = d.optInt("rid", 0);
            JSONObject tw = deifyTower(utid);
            if (tw == null || utid <= 0 || t >= d.optLong("ed", 0)) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            String key = dbl ? "dptm" : "ptm";
            if (t < d.optLong(key, 0)) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            int tp = Math.max(1, Math.min(2, req.optInt("type", 1)));
            long price;
            if (dbl) price = (long) Math.ceil(tw.optInt("doublePrice", 0) * tp * (tp == 2 ? 0.95 : 1.0));
            else price = (long) Math.ceil(tw.optInt("protectPrice", 0) * tp * (tp == 2 ? 0.9 : 1.0));
            long gd = u.optLong("gd", 0);
            if (gd < price) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            addGold(u, -price);
            d.put(key, t + (long) tp * 3600000L);
            save();
            JSONObject dt = new JSONObject();
            dt.put("ro", deifyRoomObj(st, t, rid));
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Deify.buyDeifyTime")) {
            JSONObject d = deifyState(st);
            int utid = d.optInt("utid", 0);
            long ed = d.optLong("ed", 0);
            JSONObject tw = deifyTower(utid);
            if (tw == null || utid <= 0 || t >= ed) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (d.optInt("ex", 0) == 1) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            int type = req.optInt("type", 2);
            long price = type == 1 ? (long) Math.ceil(tw.optInt("buyPrice", 0) * 2.6) : tw.optInt("buyPrice", 0);
            if (u.optLong("gd", 0) < price) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            addGold(u, -price);
            long add = (type == 1 ? 3L : 1L) * 3600000L;
            d.put("ed", ed + add);
            d.put("ex", 1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("cd", d.optLong("ed", 0));
            dt.put("utid", utid);
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Deify.activateNode")) {
            long uhid = req.optLong("uhid", 0);
            int dnl = req.optInt("dnl", 0);
            JSONObject hero = findHero(st, uhid);
            if (hero == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int shid = hero.optInt("shid", 0);
            if (staticColor(shid) != 6) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            int cur = hero.optInt("sdfid", 0);
            if (dnl <= cur) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            if (dnl > cur + 1) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            if (hero.optInt("lv", 1) < 120) {
                c.sendRsp(act, 2006, id, new JSONObject());
                return true;
            }
            JSONObject allNodes = skillsData().optJSONObject("deityNodes");
            JSONArray nodes = allNodes == null ? null : allNodes.optJSONArray(String.valueOf(heroBaseId(shid)));
            JSONObject node = null;
            if (nodes != null) {
                for (int i = 0; i < nodes.length(); i++) {
                    JSONObject n = nodes.optJSONObject(i);
                    if (n != null && n.optInt("level", 0) == dnl) { node = n; break; }
                }
            }
            if (node == null) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            int need = node.optInt("need", 0);
            int mind = u.optInt("md", 0);
            if (mind < need) {
                c.sendRsp(act, 2005, id, new JSONObject());
                return true;
            }
            int newMind = mind - need;
            u.put("md", newMind);
            hero.put("sdfid", dnl);
            if (dnl >= 6) {
                JSONObject gf = skillsData().optJSONObject("godForm");
                int godShid = gf == null ? 0 : gf.optInt(String.valueOf(heroBaseId(shid)), 0);
                if (godShid > 0) hero.put("shid", godShid);
            }
            hero.put("hp", hero.optInt("hp", 0) + node.optInt("life", 0));
            hero.put("pha", hero.optInt("pha", 0) + node.optInt("atk", 0));
            hero.put("phd", hero.optInt("phd", 0) + node.optInt("def", 0));
            save();
            JSONObject dt = new JSONObject();
            dt.put("hero", hero);
            dt.put("nm", newMind);
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        c.sendRsp(act, 2001, id, new JSONObject());
        return true;
    }
}
