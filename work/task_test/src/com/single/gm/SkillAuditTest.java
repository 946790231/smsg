package com.single.gm;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileInputStream;
import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/** 技能数据 × 战斗结算 回归验证：被动解析、主动技能附加效果、组合技、动态触发。 */
public class SkillAuditTest {
    static int pass = 0, fail = 0;
    static JSONObject staticData;
    static Class<?> buClass;
    static Constructor<?> buCtor;
    static Method mApplyPassives, mApplyStartAuras, mApplyRound, mDoTurn, mBuildCombos, mRollDamage;
    static Object rng;

    static void check(boolean ok, String msg) {
        if (ok) { pass++; }
        else { fail++; System.out.println("FAIL " + msg); }
    }

    static JSONObject load(String path) throws Exception {
        FileInputStream in = new FileInputStream(new File(path));
        java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
        byte[] buf = new byte[8192]; int n;
        while ((n = in.read(buf)) > 0) bos.write(buf, 0, n);
        in.close();
        return new JSONObject(new String(bos.toByteArray(), "UTF-8"));
    }

    static void set(Object o, String f, Object v) throws Exception {
        Field ff = buClass.getDeclaredField(f); ff.setAccessible(true); ff.set(o, v);
    }
    static Object get(Object o, String f) throws Exception {
        Field ff = buClass.getDeclaredField(f); ff.setAccessible(true); return ff.get(o);
    }
    static double num(Object o, String f) throws Exception { return ((Number) get(o, f)).doubleValue(); }
    static int i(Object o, String f) throws Exception { return ((Number) get(o, f)).intValue(); }
    static boolean b(Object o, String f) throws Exception { return ((Boolean) get(o, f)).booleanValue(); }

    static Object makeUnit(String pos, int shid, int lv, int maxhp, int atk, int skill, boolean isAtk, int career) throws Exception {
        Object u = buCtor.newInstance();
        set(u, "pos", pos); set(u, "name", "U" + pos); set(u, "shid", shid); set(u, "lv", lv);
        set(u, "maxhp", maxhp); set(u, "atk", atk); set(u, "skill", skill); set(u, "career", career);
        set(u, "hp", maxhp); set(u, "morale", 0); set(u, "isAtk", isAtk);
        return u;
    }

    static Object passiveUnit(int sid) throws Exception {
        JSONObject fake = new JSONObject().put("systemHeroId", 9900001).put("skill1", sid).put("plan", 10000);
        staticData.getJSONObject("heroes").put("9900001", fake);
        Object u = makeUnit("a1", 9900001, 60, 10000, 1000, 0, true, 1);
        mApplyPassives.invoke(null, u);
        return u;
    }

    static void expectP(int sid, Object... kv) throws Exception {
        Object u = passiveUnit(sid);
        for (int i = 0; i + 1 < kv.length; i += 2) {
            String field = (String) kv[i];
            Object exp = kv[i + 1];
            Field f = buClass.getDeclaredField(field); f.setAccessible(true);
            Object actual = f.get(u);
            boolean ok;
            if (exp instanceof Number && actual instanceof Number) {
                ok = Math.abs(((Number) actual).doubleValue() - ((Number) exp).doubleValue()) < 1e-6;
            } else {
                ok = String.valueOf(actual).equals(String.valueOf(exp));
            }
            check(ok, "passive " + sid + " " + field + " actual=" + actual + " expected=" + exp);
        }
    }

    static void seed(long s) throws Exception {
        ((java.util.Random) rng).setSeed(s);
    }

    static class Scenario {
        Object actor;
        List allies, enemies, atk, def;
        JSONArray atl;
    }

    static Scenario castActive(int id, int career, int enemyHp, int actorHp, int enemyCount) throws Exception {
        return castActiveSeed(id, career, enemyHp, actorHp, enemyCount, 12345L + id);
    }

    static Scenario castActiveSeed(int id, int career, int enemyHp, int actorHp, int enemyCount, long seedVal) throws Exception {
        Scenario s = new Scenario();
        s.actor = makeUnit("a1", 923, 60, 100000, 1000, id, true, career);
        set(s.actor, "hp", actorHp); set(s.actor, "morale", 100);
        Object a2 = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1); set(a2, "hp", 6000);
        Object a4 = makeUnit("a4", 923, 60, 12000, 500, 10000, true, 1);
        s.allies = new ArrayList(); s.allies.add(s.actor); s.allies.add(a2); s.allies.add(a4);
        s.enemies = new ArrayList();
        for (int i = 1; i <= enemyCount; i++) {
            Object e = makeUnit("d" + i, 923, 30, enemyHp, 100, 10000, false, 1);
            set(e, "morale", 25);
            s.enemies.add(e);
        }
        s.atk = s.allies; s.def = s.enemies; s.atl = new JSONArray();
        seed(seedVal);
        mDoTurn.invoke(null, s.actor, s.allies, s.enemies, s.atl, s.atk, s.def, 1);
        return s;
    }

    static JSONArray lastAct(Scenario s) { return s.atl.optJSONArray(s.atl.length() - 1); }
    static int lastSkillId(Scenario s) throws Exception { return lastAct(s).optJSONArray(0).optInt(2, -1); }
    static boolean hasBuff(JSONArray buffs, int effectId) throws Exception {
        if (buffs == null) return false;
        for (int i = 0; i < buffs.length(); i++) {
            JSONArray b = buffs.optJSONArray(i);
            if (b != null && b.optInt(2, -1) == effectId) return true;
        }
        return false;
    }

    static void expectActive(int id, Object... kv) throws Exception {
        // 用指定主动技能对高血量木桩释放一次（career 取第一个拥有该技能的卡牌职业）
        JSONObject heroes = staticData.getJSONObject("heroes");
        int career = 1;
        for (Iterator it = heroes.keys(); it.hasNext(); ) {
            JSONObject h = heroes.getJSONObject(String.valueOf(it.next()));
            if (h.optInt("plan", 0) == id) { career = h.optInt("career", 1); break; }
        }
        Scenario s = castActive(id, career, 2000000, 100000, 4);
        check(lastSkillId(s) == id, "active " + id + " cast id=" + lastSkillId(s));
        for (int i = 0; i + 1 < kv.length; i += 2) {
            String field = (String) kv[i];
            Object exp = kv[i + 1];
            Object actual = get(s.actor, field);
            boolean ok;
            if (exp instanceof Number && actual instanceof Number) {
                ok = Math.abs(((Number) actual).doubleValue() - ((Number) exp).doubleValue()) < 1e-6;
            } else ok = String.valueOf(actual).equals(String.valueOf(exp));
            check(ok, "active " + id + " actor." + field + " actual=" + actual + " expected=" + exp);
        }
    }

    public static void main(String[] args) throws Exception {
        staticData = load("work/apktool_test/assets/gm_static.json");
        LocalServer.STATIC = staticData;
        LocalServer.state = new JSONObject();
        buClass = Class.forName("com.single.gm.LocalServerExt$BUnit");
        buCtor = buClass.getDeclaredConstructor(); buCtor.setAccessible(true);
        mApplyPassives = LocalServerExt.class.getDeclaredMethod("applyUnitPassives", buClass); mApplyPassives.setAccessible(true);
        mApplyStartAuras = LocalServerExt.class.getDeclaredMethod("applyStartAuras", List.class); mApplyStartAuras.setAccessible(true);
        mApplyRound = LocalServerExt.class.getDeclaredMethod("applySideRoundEffects", List.class, int.class, JSONArray.class); mApplyRound.setAccessible(true);
        mDoTurn = LocalServerExt.class.getDeclaredMethod("doBattleTurn", buClass, List.class, List.class, JSONArray.class, List.class, List.class, int.class); mDoTurn.setAccessible(true);
        mBuildCombos = LocalServerExt.class.getDeclaredMethod("buildComboSkills", List.class); mBuildCombos.setAccessible(true);
        mRollDamage = LocalServerExt.class.getDeclaredMethod("rollDamage", buClass, buClass, boolean.class, double.class); mRollDamage.setAccessible(true);
        Field fr = LocalServerExt.class.getDeclaredField("RND"); fr.setAccessible(true); rng = fr.get(null);

        testPassiveParse();
        testActivesBasic();
        testActiveSpecials();
        testCombos();
        testDynamicPassives();
        System.out.println("SKILL AUDIT TEST RESULT pass=" + pass + " fail=" + fail);
        if (fail > 0) System.exit(1);
    }

    static void testPassiveParse() throws Exception {
        expectP(142, "counterChance", 0.21);
        expectP(294, "cleanseRound", true);
        expectP(401, "critChance", 0.15);
        expectP(402, "roundAtkPct", 5.0);
        expectP(403, "wusheng", true, "wushengPct", 50.0);
        expectP(404, "roundAtkPct", 2.5, "roundDefPct", 2.5);
        expectP(405, "selfDefProcChance", 0.2, "selfDefProcAdd", 50.0, "selfDefProcTurns", 1);
        expectP(406, "regenAllPct", 5.0);
        expectP(407, "roundDefPct", 2.5, "regenSelfPct", 5.0, "maxhp", 10000);
        expectP(408, "permDefDownPct", 0.0, "defDownProcChance", 0.1, "defDownProcPct", 0.1);
        expectP(409, "afterActionHealLowestPct", 5.0);
        expectP(410, "healProcStunChance", 0.3);
        expectP(411, "afterHealSelfMorale", 10.0);
        expectP(412, "counterChance", 0.1);
        expectP(413, "moraleDrainProcChance", 0.15, "moraleDrainProc", 5);
        expectP(414, "critChance", 0.15);
        expectP(415, "moraleStartAll", 15, "moraleRoundAll", 5);
        expectP(416, "noMoraleGain", true, "drainMorale", true);
        expectP(417, "critChance", 0.25);
        expectP(418, "counterChance", 0.15);
        expectP(419, "lifestealPct", 10.0);
        expectP(420, "moraleRoundSelf", 10);
        expectP(421, "regenSelfPct", 10.0);
        expectP(422, "permIgnoreDefPct", 0.1);
        expectP(423, "noTargetMorale", true);
        expectP(424, "roundCritPct", 2.0);
        expectP(425, "roundDefPct", 2.5, "regenSelfPct", 5.0);
        expectP(427, "dmgTakenMul", 1.2, "blockChance", 0.3);
        expectP(428, "dmgTakenMul", 1.0, "selfDefStackChance", 0.2, "selfDefStackAdd", 10.0);
        expectP(429, "reviveChance", 0.5, "revivePct", 10.0);
        expectP(430, "deathMoraleAll", 15);
        expectP(431, "healProcChance", 0.2, "healProcPct", 10.0);
        expectP(432, "allyCritPct", 5.0, "allyDodgePct", 5.0);
        expectP(433, "startAllAtkPct", 10.0, "atkMul", 1.0);
        expectP(435, "maxhp", 12000);
        expectP(436, "selfAtkStackChance", 0.5, "selfAtkStackAdd", 5.0);
        expectP(437, "roundAtkPct", 5.0);
        expectP(438, "afterActionRegenAllyPct", 5.0);
        expectP(439, "allyAtkPct", 10.0, "allyCritPct", 5.0, "atkMul", 1.0);
        expectP(440, "maxhp", 10000, "dotProcChance", 0.1, "dotProcPct", 10.0);
        expectP(441, "atkMul", 1.18, "dmgTakenMul", 1.35, "critChance", 0.18);
        expectP(442, "selfCritProcChance", 0.2, "selfCritProcAdd", 5.0, "selfCritProcTurns", 2);
        expectP(443, "moraleExtra", 10);
        expectP(444, "regenAllyPct", 5.0, "maxhp", 10000);
        expectP(445, "moraleRoundAll", 5);
        expectP(446, "dotProcChance", 0.3, "dotProcPct", 5.0, "dotProcTurns", 2);
        expectP(448, "stunProcChance", 5, "stunProcTurns", 1);
        expectP(449, "reviveChance", 0.15, "revivePct", 10.0);
        expectP(450, "moraleDrainProcChance", 0.05, "moraleDrainProc", 50);
        expectP(451, "regenLowestAllyPct", 10.0);
        expectP(453, "roundBlockPct", 2.0);
        expectP(455, "moraleExtra", 5);
        expectP(456, "moraleRoundAll", 10, "deathMoraleAll", -50);
        expectP(458, "healProcAllyMoraleChance", 0.3, "healProcAllyMorale", 10);
        expectP(460, "normalAtkAllyMorale", 5);
        expectP(461, "allyAtkPct", 5.0, "allyDefPct", 5.0, "allyCritPct", 5.0, "allyDodgePct", 5.0, "allyBlockPct", 5.0);
        expectP(463, "hitChance", 0.15, "critChance", 0.1);
        expectP(464, "ignoreDefProcChance", 0.5, "ignoreDefProcPct", 50.0);
        expectP(465, "regenAllyPct", 7.0);
        expectP(466, "doubleStrike", true, "doubleStrikeChance", 0.5, "doubleStrikeScale", 0.3);
        expectP(467, "permDefDownPct", 0.02);
        expectP(468, "moraleExtra", 25);
        expectP(469, "regenSelfPct", 3.0);
        expectP(470, "roundAllyAtkPct", 1.0, "roundAllyMorale", 5);
        expectP(471, "roundAllyDefPct", 1.0, "roundAllyBlockPct", 1.0);
        expectP(473, "regenSelfPct", 15.0);
        expectP(474, "moraleStartAll", 20, "moraleRoundAll", 5);
        expectP(475, "doubleStrikeChance", 0.7, "doubleStrikeScale", 0.35);
        expectP(476, "regenAllPct", 7.0);
        expectP(477, "roundAtkPct", 2.8, "roundDefPct", 2.8);
        expectP(481, "moraleRoundSelf", 15);
        expectP(483, "critChance", 0.25);
        expectP(486, "moraleDrainProcChance", 0.25, "moraleDrainProc", 5);
        expectP(489, "counterChance", 0.3);
        expectP(495, "hitChance", 0.15, "critChance", 0.2);
        expectP(496, "ignoreDefProcChance", 0.5, "ignoreDefProcPct", 75.0);
        expectP(498, "regenSelfPct", 5.0);
        expectP(561, "moraleDrainProcChance", 0.1, "moraleDrainProc", 25, "selfMoraleProc", 25, "healProcChance", 0.0);
    }

    static boolean isHealMeta(JSONObject m) {
        if (m == null) return false;
        String r = m.optString("remark", "");
        boolean heal = r.contains("恢复") || r.contains("治疗") || r.contains("回复");
        boolean enemy = r.contains("敌方") || r.contains("敌军") || r.contains("对敌") || r.contains("敌人");
        return heal && !enemy;
    }

    static void testActivesBasic() throws Exception {
        JSONObject ext = load("work/ext_assets/ext_skills.json");
        JSONObject actives = ext.getJSONObject("active");
        JSONObject heroes = staticData.getJSONObject("heroes");
        Map<Integer, Integer> careerByPlan = new HashMap<Integer, Integer>();
        for (Iterator it = heroes.keys(); it.hasNext(); ) {
            JSONObject h = heroes.getJSONObject(String.valueOf(it.next()));
            int p = h.optInt("plan", 0);
            if (p > 0 && !careerByPlan.containsKey(Integer.valueOf(p))) {
                careerByPlan.put(Integer.valueOf(p), Integer.valueOf(h.optInt("career", 1)));
            }
        }
        int count = 0;
        for (Iterator it = actives.keys(); it.hasNext(); ) {
            int id = Integer.parseInt(String.valueOf(it.next()));
            JSONObject m = actives.getJSONObject(String.valueOf(id));
            int career = careerByPlan.containsKey(Integer.valueOf(id)) ? careerByPlan.get(Integer.valueOf(id)).intValue() : 1;
            Scenario s = castActive(id, career, 2000000, 100000, 4);
            check(lastSkillId(s) == id, "active " + id + " casts itself, got " + lastSkillId(s));
            JSONArray act = lastAct(s);
            JSONArray defs = act.optJSONArray(1);
            if (isHealMeta(m)) {
                boolean allAlly = defs != null && defs.length() > 0;
                if (defs != null) {
                    for (int i = 0; i < defs.length(); i++) {
                        if (!defs.optJSONArray(i).optString(0, "").startsWith("a")) allAlly = false;
                    }
                }
                check(allAlly, "heal active " + id + " targets only allies");
                check(i(s.allies.get(1), "hp") > 6000, "heal active " + id + " heals damaged ally");
                boolean enemiesUntouched = true;
                for (int i = 0; i < s.enemies.size(); i++) if (i(s.enemies.get(i), "hp") != 2000000) enemiesUntouched = false;
                check(enemiesUntouched, "heal active " + id + " does not damage enemies");
            } else {
                check(defs != null && defs.length() >= 1, "damage active " + id + " has targets");
                boolean damaged = false;
                for (int i = 0; i < s.enemies.size(); i++) if (i(s.enemies.get(i), "hp") < 2000000) damaged = true;
                check(damaged, "damage active " + id + " deals damage");
            }
            count++;
        }
        check(count == 92, "all 92 active skills exercised, got " + count);
    }

    static void testActiveSpecials() throws Exception {
        Scenario s;
        // 100% 眩晕
        s = castActive(501, 2, 2000000, 100000, 4);
        check(i(s.enemies.get(3), "stunTurns") == 1, "501 stuns back target 1 turn");
        s = castActive(585, 2, 2000000, 100000, 4);
        check(i(s.enemies.get(3), "stunTurns") == 2, "585 stuns back target 2 turns");
        // 概率眩晕：统计区间（固定种子）
        int stunsAll = 0, castsAll = 0, stunsSmall = 0, castsSmall = 0, stunsHalf = 0, castsHalf = 0;
        for (int k = 0; k < 200; k++) {
            s = castActiveSeed(516, 3, 2000000, 100000, 4, 500 + k);
            castsAll++;
            for (int i = 0; i < 4; i++) if (i(s.enemies.get(i), "stunTurns") > 0) stunsAll++;
            s = castActiveSeed(550, 3, 2000000, 100000, 4, 500 + k);
            castsSmall++;
            for (int i = 0; i < 4; i++) if (i(s.enemies.get(i), "stunTurns") > 0) stunsSmall++;
            s = castActiveSeed(177, 3, 2000000, 100000, 4, 500 + k);
            castsHalf++;
            for (int i = 0; i < 4; i++) if (i(s.enemies.get(i), "stunTurns") > 0) stunsHalf++;
        }
        double rAll = (double) stunsAll / (castsAll * 4), rSmall = (double) stunsSmall / (castsSmall * 4), rHalf = (double) stunsHalf / (castsHalf * 4);
        check(rAll > 0.55 && rAll < 0.85, "516 high-prob stun rate ~0.7, got " + rAll);
        check(rSmall > 0.12 && rSmall < 0.40, "550 low-prob stun rate ~0.25, got " + rSmall);
        check(rHalf > 0.38 && rHalf < 0.62, "177 stun rate ~0.5, got " + rHalf);

        // 持续伤害
        int[] dots = {179, 507, 520, 540, 581, 592};
        double[] dotPct = {5, 10, 8, 5, 8, 13};
        int[] dotTurns = {3, 2, 2, 2, 3, 2};
        for (int di = 0; di < dots.length; di++) {
            boolean found = false;
            for (int k = 0; k < 20 && !found; k++) {
                s = castActiveSeed(dots[di], 1, 2000000, 100000, 4, 700 + k);
                for (int i = 0; i < s.enemies.size(); i++) {
                    if (num(s.enemies.get(i), "dotPct") == dotPct[di] && i(s.enemies.get(i), "dotTurns") == dotTurns[di]) found = true;
                }
            }
            check(found, "active " + dots[di] + " applies dot " + dotPct[di] + "% for " + dotTurns[di] + " turns");
        }
        // 减防
        int[] defDowns = {533, 543, 569, 598};
        double[] ddPct = {0.2, 0.4, 0.5, 0.5};
        for (int di = 0; di < defDowns.length; di++) {
            s = castActive(defDowns[di], 1, 2000000, 100000, 4);
            boolean found = false;
            for (int i = 0; i < s.enemies.size(); i++) if (Math.abs(num(s.enemies.get(i), "defDownPct") - ddPct[di]) < 1e-6 && i(s.enemies.get(i), "defDownTurns") > 0) found = true;
            check(found, "active " + defDowns[di] + " applies defense down " + ddPct[di]);
        }
        // 减士气
        s = castActive(519, 1, 2000000, 100000, 4);
        boolean m519 = true; for (int i = 0; i < 4; i++) if (i(s.enemies.get(i), "morale") != 45) m519 = false;
        check(m519, "519 reduces all target morale by 5");
        s = castActive(591, 1, 2000000, 100000, 4);
        boolean m591 = true; for (int i = 0; i < 4; i++) if (i(s.enemies.get(i), "morale") != 35) m591 = false;
        check(m591, "591 reduces all target morale by 15");
        boolean hitAny = false;
        for (int k = 0; k < 30 && !hitAny; k++) {
            int[] ms = {181, 513, 541, 586, 549};
            for (int mi = 0; mi < ms.length && !hitAny; mi++) {
                s = castActiveSeed(ms[mi], 1, 2000000, 100000, 4, 900 + k);
                for (int i = 0; i < s.enemies.size(); i++) {
                    int mor = i(s.enemies.get(i), "morale");
                    if (ms[mi] == 181 && mor < 50) hitAny = true;
                    if (ms[mi] == 513 && mor == 40) hitAny = true;
                    if (ms[mi] == 541 && mor == 25) hitAny = true;
                    if (ms[mi] == 586 && mor == 40) hitAny = true;
                    if (ms[mi] == 549 && mor == 25) hitAny = true;
                }
            }
        }
        check(hitAny, "probability morale-reduction actives (181/513/541/586/549) take effect");

        // 自身增益
        expectActive(505, "dmgTakenMul", 0.6, "defBuffTurns", 2);
        expectActive(578, "dmgTakenMul", 0.6, "defBuffTurns", 3);
        expectActive(509, "critChance", 0.2, "critBuffTurns", 3);
        expectActive(584, "critChance", 0.2, "critBuffTurns", 4);
        expectActive(514, "critChance", 0.2, "critBuffTurns", 3);
        expectActive(542, "critChance", 0.2, "critBuffTurns", 3);
        expectActive(583, "critChance", 0.2, "critBuffTurns", 4);
        expectActive(524, "critChance", 0.1, "critBuffTurns", 3);
        expectActive(525, "blockChance", 0.1, "blockBuffTurns", 2);
        expectActive(553, "blockChance", 0.1, "blockBuffTurns", 3);
        expectActive(527, "dmgTakenMul", 0.75, "defBuffTurns", 3);
        expectActive(536, "atkMul", 1.25, "atkBuffTurns", 3);
        expectActive(556, "atkMul", 1.2, "atkBuffTurns", 3);
        expectActive(571, "dodgeChance", 0.15, "dodgeBuffTurns", 2);
        expectActive(600, "dodgeChance", 0.25, "dodgeBuffTurns", 2);
        expectActive(517, "ignoreDefPct", 1.0, "ignoreDefTurns", 3, "morale", 25);
        expectActive(587, "ignoreDefPct", 1.0, "ignoreDefTurns", 4, "morale", 25);
        expectActive(500, "morale", 40);
        expectActive(580, "morale", 50);
        expectActive(563, "morale", 20);
        expectActive(595, "morale", 35);
        // 544 御剑术：全军攻击/暴击 +10%
        s = castActive(544, 3, 2000000, 100000, 4);
        for (int i = 0; i < 3; i++) {
            Object a = s.allies.get(i);
            check(Math.abs(num(a, "atkMul") - 1.1) < 1e-6 && Math.abs(num(a, "critChance") - 0.1) < 1e-6
                    && i(a, "atkBuffTurns") == 2 && i(a, "critBuffTurns") == 2,
                    "544 buffs ally " + i + " atk+10% crit+10% for 1 round");
        }
        // 565/597 仁义：周围友军格挡
        s = castActive(565, 4, 2000000, 100000, 4);
        for (int i = 0; i < 3; i++) check(Math.abs(num(s.allies.get(i), "blockChance") - 0.08) < 1e-6 && i(s.allies.get(i), "blockBuffTurns") == 3, "565 grants 8% block to ally " + i);
        s = castActive(597, 4, 2000000, 100000, 4);
        for (int i = 0; i < 3; i++) check(Math.abs(num(s.allies.get(i), "blockChance") - 0.10) < 1e-6 && i(s.allies.get(i), "blockBuffTurns") == 4, "597 grants 10% block to ally " + i);
        // 治疗技能附加：506/576 防御、510/593 士气、511/594 回春、521/573 攻击
        s = castActive(506, 4, 2000000, 100000, 4);
        check(Math.abs(num(s.allies.get(1), "dmgTakenMul") - 0.8) < 1e-6 && i(s.allies.get(1), "defBuffTurns") == 3, "506 heals and grants 20% def 2 rounds");
        s = castActive(576, 4, 2000000, 100000, 4);
        check(Math.abs(num(s.allies.get(1), "dmgTakenMul") - 0.8) < 1e-6 && i(s.allies.get(1), "defBuffTurns") == 3, "576 heals and grants 20% def 2 rounds");
        s = castActive(510, 4, 2000000, 100000, 4);
        check(i(s.allies.get(1), "morale") == 25 && i(s.allies.get(2), "morale") == 25 && i(s.actor, "morale") == 0, "510 gives +25 morale to other allies");
        s = castActive(593, 4, 2000000, 100000, 4);
        check(i(s.allies.get(1), "morale") == 25 && i(s.allies.get(2), "morale") == 25 && i(s.actor, "morale") == 0, "593 gives +25 morale to other allies");
        s = castActive(511, 4, 2000000, 100000, 4);
        check(num(s.allies.get(1), "hotPct") == 5.0 && i(s.allies.get(1), "hotTurns") == 3, "511 applies 5% hot 3 rounds");
        s = castActive(594, 4, 2000000, 100000, 4);
        check(num(s.allies.get(1), "hotPct") == 8.0 && i(s.allies.get(1), "hotTurns") == 3, "594 applies 8% hot 3 rounds");
        s = castActive(521, 4, 2000000, 100000, 4);
        for (int i = 0; i < 3; i++) check(Math.abs(num(s.allies.get(i), "atkMul") - 1.25) < 1e-6, "521 grants team 25% atk");
        s = castActive(573, 4, 2000000, 100000, 4);
        for (int i = 0; i < 3; i++) check(Math.abs(num(s.allies.get(i), "atkMul") - 1.25) < 1e-6, "573 grants team 25% atk");
        // 532 神来一箭：自身 15% 回血
        s = castActive(532, 2, 2000000, 50000, 4);
        check(i(s.actor, "hp") == 65000, "532 heals self 15% (50000->65000), got " + i(s.actor, "hp"));
        // 击杀条件士气
        s = castActive(502, 1, 2000000, 100000, 4);
        check(i(s.actor, "morale") == 0, "502 no kill -> no morale");
        s = castActive(502, 1, 1, 100000, 4);
        check(i(s.actor, "morale") == 40, "502 kill -> +40 morale, got " + i(s.actor, "morale"));
        s = castActive(503, 1, 2000000, 100000, 4);
        check(i(s.actor, "morale") == 0, "503 no kill -> no morale");
        s = castActive(503, 1, 1, 100000, 4);
        check(i(s.actor, "morale") == 40, "503 kill -> +40 morale, got " + i(s.actor, "morale"));
        s = castActive(531, 1, 1, 100000, 4);
        check(i(s.actor, "morale") == 50, "531 kill -> +50 morale, got " + i(s.actor, "morale"));
        s = castActive(572, 1, 1, 100000, 4);
        check(i(s.actor, "morale") == 50, "572 kill -> +50 morale, got " + i(s.actor, "morale"));
        s = castActive(588, 1, 1, 100000, 4);
        check(i(s.actor, "morale") == 50, "588 kill -> +50 morale, got " + i(s.actor, "morale"));
        s = castActive(570, 3, 2000000, 100000, 4);
        check(i(s.actor, "morale") == 25, "570 no kill -> +25 morale");
        s = castActive(570, 3, 1, 100000, 4);
        check(i(s.actor, "morale") == 75, "570 kill -> 75 morale, got " + i(s.actor, "morale"));
        s = castActive(599, 3, 2000000, 100000, 4);
        check(i(s.actor, "morale") == 25, "599 no kill -> +25 morale");
        s = castActive(599, 3, 1, 100000, 4);
        check(i(s.actor, "morale") == 100, "599 kill -> 100 morale, got " + i(s.actor, "morale"));
        // 溅射
        int[] splashes = {504, 577};
        for (int si = 0; si < splashes.length; si++) {
            s = castActive(splashes[si], 1, 2000000, 100000, 4);
            JSONArray defs = lastAct(s).optJSONArray(1);
            check(defs.length() == 3, "active " + splashes[si] + " splash hits 3 targets, got " + defs.length());
            int primaryLoss = 2000000 - i(s.enemies.get(0), "hp");
            int d2Loss = 2000000 - i(s.enemies.get(1), "hp");
            int d3Loss = 2000000 - i(s.enemies.get(2), "hp");
            int d4Loss = 2000000 - i(s.enemies.get(3), "hp");
            check(d3Loss == 0 && Math.abs(d2Loss - primaryLoss / 2) <= 1 && Math.abs(d4Loss - primaryLoss / 2) <= 1,
                    "active " + splashes[si] + " splash is 50% on adjacent cells");
        }
        // 522 杀意箭：本回合闪躲/格挡压到 1%
        s = castActive(522, 2, 2000000, 100000, 4);
        check(i(s.enemies.get(3), "suppressEvadeTurns") == 1, "522 suppresses target evade/block for current round");
        // 523 诸葛连弩：连击 1~4 次
        int maxHits = 0; boolean multi = false;
        for (int k = 0; k < 120; k++) {
            s = castActiveSeed(523, 2, 20000000, 100000, 4, 3000 + k);
            int hits = 0;
            for (int i = 0; i < s.atl.length(); i++) {
                JSONArray a = s.atl.optJSONArray(i);
                if (a != null && a.optJSONArray(0) != null && a.optJSONArray(0).optInt(2, -1) == 523) hits++;
            }
            if (hits > maxHits) maxHits = hits;
            if (hits > 1) multi = true;
            check(hits >= 1 && hits <= 4, "523 hits between 1 and 4, got " + hits);
        }
        check(multi && maxHits >= 2, "523 triggers extra strikes (max hits=" + maxHits + ")");
        // 566/575 贯穿射击：降攻 30%
        int[] shots = {566, 575};
        for (int si = 0; si < shots.length; si++) {
            s = castActive(shots[si], 2, 2000000, 100000, 4);
            check(Math.abs(num(s.enemies.get(0), "atkDownPct") - 0.3) < 1e-6 && i(s.enemies.get(0), "atkDownTurns") > 0
                    && Math.abs(num(s.enemies.get(3), "atkDownPct") - 0.3) < 1e-6 && num(s.enemies.get(1), "atkDownPct") == 0.0,
                    "active " + shots[si] + " reduces column target attack by 30%");
        }
    }

    static int baseShid(int baseId) throws Exception {
        JSONObject heroes = staticData.getJSONObject("heroes");
        int best = 0;
        for (Iterator it = heroes.keys(); it.hasNext(); ) {
            JSONObject h = heroes.getJSONObject(String.valueOf(it.next()));
            if (h.optInt("heroId", 0) == baseId) {
                int sh = h.optInt("systemHeroId", 0);
                if (best == 0 || sh < best) best = sh;
            }
        }
        return best;
    }

    static Object heroUnit(int shid, String pos, boolean isAtk) throws Exception {
        JSONObject sh = staticData.getJSONObject("heroes").getJSONObject(String.valueOf(shid));
        int plan = sh.optInt("plan", 10000);
        int career = sh.optInt("career", 1);
        Object u = makeUnit(pos, shid, 60, 10000, 1000, plan, isAtk, career);
        mApplyPassives.invoke(null, u);
        return u;
    }

    static JSONObject statData() throws Exception { return load("work/ext_assets/ext_skills.json"); }

    static void testCombos() throws Exception {
        // 五虎上将：5 人组合只应触发 1 次，攻击 x1.25（不是 1.25^5）
        int[] wuhu = {65, 85, 94, 96, 90};
        List side = new ArrayList();
        for (int i = 0; i < wuhu.length; i++) side.add(makeUnit("a" + (i + 1), baseShid(wuhu[i]), 60, 10000, 1000, 10000, true, 1));
        JSONArray msl = (JSONArray) mBuildCombos.invoke(null, side);
        check(msl.length() == 1, "五虎上将 triggers exactly once (got " + msl.length() + ")");
        for (int i = 0; i < side.size(); i++) check(Math.abs(num(side.get(i), "atkMul") - 1.25) < 1e-6, "五虎上将 atk x1.25 on member " + i);
        // 桃园结义：3 人组合只触发 1 次，生命 x1.2
        int[] taoyuan = {2, 85, 94};
        side = new ArrayList();
        for (int i = 0; i < taoyuan.length; i++) side.add(makeUnit("a" + (i + 1), baseShid(taoyuan[i]), 60, 10000, 1000, 10000, true, 1));
        msl = (JSONArray) mBuildCombos.invoke(null, side);
        check(msl.length() == 1, "桃园结义 triggers exactly once (got " + msl.length() + ")");
        for (int i = 0; i < side.size(); i++) check(i(side.get(i), "maxhp") == 12000, "桃园结义 maxhp 12000 on member " + i);
        // 三曹：3 人只触发 1 次，防御 x0.85
        int[] sancao = {1, 97, 53};
        side = new ArrayList();
        for (int i = 0; i < sancao.length; i++) side.add(makeUnit("a" + (i + 1), baseShid(sancao[i]), 60, 10000, 1000, 10000, true, 1));
        msl = (JSONArray) mBuildCombos.invoke(null, side);
        check(msl.length() == 1, "三曹 triggers exactly once (got " + msl.length() + ")");
        for (int i = 0; i < side.size(); i++) check(Math.abs(num(side.get(i), "dmgTakenMul") - 0.85) < 1e-6, "三曹 def x0.85 on member " + i);
        // 五子良将（含乐进数据修正）+ 行伍出身：共 2 条，攻击 x1.25 全体，行伍出身只给 于禁/乐进 防御 x0.9
        int[] wuzi = {9, 70, 93, 95, 134};
        side = new ArrayList();
        for (int i = 0; i < wuzi.length; i++) side.add(makeUnit("a" + (i + 1), baseShid(wuzi[i]), 60, 10000, 1000, 10000, true, 1));
        msl = (JSONArray) mBuildCombos.invoke(null, side);
        check(msl.length() == 2, "五子良将 team triggers 2 combos (五子良将 + 行伍出身), got " + msl.length());
        for (int i = 0; i < side.size(); i++) check(Math.abs(num(side.get(i), "atkMul") - 1.25) < 1e-6, "五子良将 atk x1.25 on member " + i);
        check(Math.abs(num(side.get(0), "dmgTakenMul") - 0.9) < 1e-6 && Math.abs(num(side.get(4), "dmgTakenMul") - 0.9) < 1e-6
                && num(side.get(1), "dmgTakenMul") == 1.0 && num(side.get(2), "dmgTakenMul") == 1.0 && num(side.get(3), "dmgTakenMul") == 1.0,
                "行伍出身 def x0.9 only on 于禁 & 乐进");
        // 三顾茅庐：刘备/诸葛亮各有不同效果（防+15%、生命+15%），应各触发一次
        int[] sangu = {2, 45};
        side = new ArrayList();
        for (int i = 0; i < sangu.length; i++) side.add(makeUnit("a" + (i + 1), baseShid(sangu[i]), 60, 10000, 1000, 10000, true, 1));
        msl = (JSONArray) mBuildCombos.invoke(null, side);
        check(msl.length() == 2, "三顾茅庐 pair triggers its 2 distinct effects, got " + msl.length());
        for (int i = 0; i < side.size(); i++) check(i(side.get(i), "maxhp") == 11500 && Math.abs(num(side.get(i), "dmgTakenMul") - 0.85) < 1e-6, "三顾茅庐 hp+15% & def+15% on member " + i);
    }

    static void testDynamicPassives() throws Exception {
        Method mDeath = LocalServerExt.class.getDeclaredMethod("applyDeathEffects", buClass, List.class);
        mDeath.setAccessible(true);

        // --- 卧龙 416 ---
        for (int enemyMorale : new int[]{0, 25, 100}) {
            seed(11);
            Object zg = heroUnit(45, "a1", true);
            Object en = makeUnit("d1", 923, 30, 2000000, 100, 10000, false, 1);
            set(en, "morale", enemyMorale);
            List al = new ArrayList(); al.add(zg);
            List el = new ArrayList(); el.add(en);
            JSONArray atl = new JSONArray();
            mDoTurn.invoke(null, zg, al, el, atl, al, el, 1);
            int expectTake = Math.min(25, enemyMorale);
            int expectEnemy = enemyMorale - expectTake;
            check(i(zg, "morale") == expectTake, "卧龙 normal attack steals " + expectTake + " from enemy(" + enemyMorale + ") got " + i(zg, "morale"));
            check(i(en, "morale") == expectEnemy, "卧龙 enemy morale " + enemyMorale + " -> " + i(en, "morale") + " expected " + expectEnemy);
            // 自身士气只来自吸取量（无基础 +25），上面已校验 equals expectTake
            JSONArray buffs = atl.optJSONArray(0).optJSONArray(2);
            if (expectTake > 0) {
                check(hasBuff(buffs, 382) && hasBuff(buffs, 244), "卧龙 drain shows 士气提升/下降 buff entries");
            }
        }
        // 卧龙主动技能不应触发吸取，也不能把目标 morale 当普攻处理
        seed(12);
        Object zg2 = heroUnit(45, "a1", true);
        set(zg2, "morale", 100);
        Object en2 = makeUnit("d1", 923, 30, 2000000, 100, 10000, false, 1);
        set(en2, "morale", 100);
        List al2 = new ArrayList(); al2.add(zg2);
        List el2 = new ArrayList(); el2.add(en2);
        JSONArray atl2 = new JSONArray();
        mDoTurn.invoke(null, zg2, al2, el2, atl2, al2, el2, 1);
        check(atl2.optJSONArray(0).optJSONArray(0).optInt(2) == 516, "卧龙 casts 516 at full morale");
        check(i(zg2, "morale") == 0, "卧龙 active skill ends with 0 morale");
        check(i(en2, "morale") == 100, "卧龙 active skill does not drain enemy morale");
        check(!hasBuff(atl2.optJSONArray(0).optJSONArray(2), 244), "卧龙 active skill emits no drain buff entry");

        // --- 福将 433 ---
        Object fu = heroUnit(89, "a1", true);
        Object fa = makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1);
        List fs = new ArrayList(); fs.add(fu); fs.add(fa);
        mApplyStartAuras.invoke(null, fs);
        check(Math.abs(num(fu, "atkMul") - 1.1) < 1e-6 && Math.abs(num(fa, "atkMul") - 1.1) < 1e-6, "福将 gives whole team +10% atk");
        JSONArray rout = new JSONArray(); mApplyRound.invoke(null, fs, 1, rout);
        check(Math.abs(num(fa, "atkMul") - 1.1) < 1e-6, "福将 still active in round 1");
        rout = new JSONArray(); mApplyRound.invoke(null, fs, 2, rout);
        check(Math.abs(num(fa, "atkMul") - 1.0) < 1e-6, "福将 expires after round 1, got " + num(fa, "atkMul"));

        // --- 光环：曹操 439 / 孙权 432 / 张昭 461 / 荀彧 470 / 张莺莺 471 ---
        Object cc = heroUnit(1, "a1", true);
        Object ca = makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1);
        List cs = new ArrayList(); cs.add(cc); cs.add(ca);
        mApplyStartAuras.invoke(null, cs);
        check(Math.abs(num(cc, "atkMul") - 1.1) < 1e-6 && Math.abs(num(ca, "atkMul") - 1.1) < 1e-6
                && Math.abs(num(cc, "critChance") - 0.05) < 1e-6 && Math.abs(num(ca, "critChance") - 0.05) < 1e-6,
                "439 侵略如火 gives self+ally atk+10% crit+5% (not self x1.21)");
        Object sq = heroUnit(3, "a1", true);
        Object sa = makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1);
        List ss = new ArrayList(); ss.add(sq); ss.add(sa);
        mApplyStartAuras.invoke(null, ss);
        check(Math.abs(num(sq, "critChance") - 0.05) < 1e-6 && Math.abs(num(sq, "dodgeChance") - 0.05) < 1e-6
                && Math.abs(num(sa, "critChance") - 0.05) < 1e-6 && Math.abs(num(sa, "dodgeChance") - 0.05) < 1e-6,
                "432 其疾如风 gives team crit+5% dodge+5%");
        Object zz = heroUnit(716, "a1", true);
        Object za = makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1);
        List zs = new ArrayList(); zs.add(zz); zs.add(za);
        mApplyStartAuras.invoke(null, zs);
        check(Math.abs(num(za, "atkMul") - 1.05) < 1e-6 && Math.abs(num(za, "dmgTakenMul") - 0.95) < 1e-6
                && Math.abs(num(za, "critChance") - 0.05) < 1e-6 && Math.abs(num(za, "dodgeChance") - 0.05) < 1e-6
                && Math.abs(num(za, "blockChance") - 0.05) < 1e-6, "461 王佐 gives team 5 stats +5%");
        Object xy = heroUnit(1313, "a1", true);
        Object xa = makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1);
        List xs = new ArrayList(); xs.add(xy); xs.add(xa);
        rout = new JSONArray(); mApplyRound.invoke(null, xs, 1, rout);
        check(Math.abs(num(xa, "atkMul") - 1.01) < 1e-6 && i(xa, "morale") == 5 && i(xy, "morale") == 5, "470 王佐 round1 team atk+1% morale+5");
        rout = new JSONArray(); mApplyRound.invoke(null, xs, 2, rout);
        check(Math.abs(num(xa, "atkMul") - 1.0201) < 1e-6 && i(xa, "morale") == 10, "470 王佐 round2 stacks atk & morale");
        Object zy = heroUnit(1380, "a1", true);
        Object zya = makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1);
        List zys = new ArrayList(); zys.add(zy); zys.add(zya);
        rout = new JSONArray(); mApplyRound.invoke(null, zys, 1, rout);
        check(Math.abs(num(zya, "dmgTakenMul") - 0.99) < 1e-6 && Math.abs(num(zya, "blockChance") - 0.01) < 1e-6, "471 固若金汤 round1 team def+1% block+1%");
        rout = new JSONArray(); mApplyRound.invoke(null, zys, 2, rout);
        check(Math.abs(num(zya, "dmgTakenMul") - 0.9801) < 1e-6 && Math.abs(num(zya, "blockChance") - 0.02) < 1e-6, "471 固若金汤 round2 stacks");

        // --- 行动后 / 治疗类 ---
        Object sxs = heroUnit(68, "a1", true); // 孙尚香 409 career 2
        Object low = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1); set(low, "hp", 5000);
        Object high = makeUnit("a4", 923, 60, 10000, 500, 10000, true, 1); set(high, "hp", 9000);
        Object en = makeUnit("d1", 923, 30, 2000000, 1, 10000, false, 1);
        List al = new ArrayList(); al.add(sxs); al.add(low); al.add(high);
        List el = new ArrayList(); el.add(en);
        JSONArray atl = new JSONArray();
        mDoTurn.invoke(null, sxs, al, el, atl, al, el, 1);
        check(i(low, "hp") == 5500 && i(high, "hp") == 9000, "409 联姻 heals lowest ally 5% after action, low=" + i(low, "hp") + " high=" + i(high, "hp"));
        check(hasBuff(atl.optJSONArray(0).optJSONArray(2), 9011), "409 联姻 emits heal buff 9011");

        Object zj = heroUnit(127, "a1", true); // 甄姬 438 career 4
        Object jlow = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1); set(jlow, "hp", 5000);
        Object jhigh = makeUnit("a4", 923, 60, 10000, 500, 10000, true, 1); set(jhigh, "hp", 8000);
        List jal = new ArrayList(); jal.add(zj); jal.add(jlow); jal.add(jhigh);
        List jel = new ArrayList(); jel.add(makeUnit("d1", 923, 30, 2000000, 1, 10000, false, 1));
        JSONArray jatl = new JSONArray();
        mDoTurn.invoke(null, zj, jal, jel, jatl, jal, jel, 1); // 医者普攻治疗 + 行动后洛神
        check(i(jhigh, "hp") == 8500, "438 洛神 heals all allies 5% maxhp after action (8000->8500), got " + i(jhigh, "hp"));
        check(hasBuff(jatl.optJSONArray(0).optJSONArray(2), 9042), "438 洛神 emits heal buff 9042");

        Object xq = heroUnit(126, "a1", true); // 小乔 411 career 4
        Object qlow = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1); set(qlow, "hp", 5000);
        List qal = new ArrayList(); qal.add(xq); qal.add(qlow);
        List qel = new ArrayList(); qel.add(makeUnit("d1", 923, 30, 2000000, 1, 10000, false, 1));
        JSONArray qatl = new JSONArray();
        mDoTurn.invoke(null, xq, qal, qel, qatl, qal, qel, 1);
        check(i(xq, "morale") == 35, "411 天香 normal heal gives self 25+10 morale, got " + i(xq, "morale"));
        set(xq, "morale", 100); set(qlow, "hp", 5000);
        qatl = new JSONArray();
        mDoTurn.invoke(null, xq, qal, qel, qatl, qal, qel, 1);
        check(qatl.optJSONArray(0).optJSONArray(0).optInt(2) == 511, "小乔 casts 511 heal skill");
        check(i(xq, "morale") == 10, "411 天香 after heal skill leaves 10 morale, got " + i(xq, "morale"));

        Object bls = heroUnit(130, "a1", true); // 步练师 458 career 4
        Object tgt = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1);
        List bal = new ArrayList(); bal.add(bls); bal.add(tgt);
        List bel = new ArrayList(); bel.add(makeUnit("d1", 923, 30, 2000000, 1, 10000, false, 1));
        int procs458 = 0;
        for (int k = 0; k < 300; k++) {
            set(bls, "morale", 0); set(tgt, "hp", 5000); set(tgt, "morale", 0);
            JSONArray batl = new JSONArray();
            mDoTurn.invoke(null, bls, bal, bel, batl, bal, bel, 1);
            if (i(tgt, "morale") >= 10) procs458++;
        }
        check(procs458 >= 50 && procs458 <= 140, "458 归心 30% normal-heal morale proc count=" + procs458 + "/300");

        Object dc = heroUnit(125, "a1", true); // 貂蝉 410 career 4
        Object dlow = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1);
        List dal = new ArrayList(); dal.add(dc); dal.add(dlow);
        List del = new ArrayList(); del.add(makeUnit("d1", 923, 30, 2000000, 1, 10000, false, 1));
        int procs410 = 0;
        for (int k = 0; k < 300; k++) {
            set(dc, "morale", 0); set(dlow, "hp", 5000); set(el0(del), "stunTurns", 0);
            JSONArray datl = new JSONArray();
            mDoTurn.invoke(null, dc, dal, del, datl, dal, del, 1);
            if (i(el0(del), "stunTurns") > 0) procs410++;
        }
        check(procs410 >= 50 && procs410 <= 140, "410 美人计 30% normal-heal stun proc count=" + procs410 + "/300");

        Object cz = heroUnit(53, "a1", true); // 曹植 460
        Object cza = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1);
        Object cze = makeUnit("d1", 923, 30, 2000000, 1, 10000, false, 1);
        List czal = new ArrayList(); czal.add(cz); czal.add(cza);
        List czel = new ArrayList(); czel.add(cze);
        JSONArray czatl = new JSONArray();
        mDoTurn.invoke(null, cz, czal, czel, czatl, czal, czel, 1);
        check(i(cza, "morale") == 5 && i(cz, "morale") == 25, "460 诗词歌赋 gives ally +5 morale on normal attack (ally=" + i(cza, "morale") + " self=" + i(cz, "morale") + ")");

        // --- 条件触发被动 ---
        Object mc = heroUnit(90, "a1", true); // 马超 408 枪魂
        check(num(mc, "permDefDownPct") == 0.0, "408 枪魂 starts without unconditional def down");
        int procs408 = 0;
        for (int k = 0; k < 600; k++) {
            Object e = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1);
            List a = new ArrayList(); a.add(mc); List d = new ArrayList(); d.add(e);
            set(mc, "morale", 0);
            JSONArray t = new JSONArray();
            mDoTurn.invoke(null, mc, a, d, t, a, d, 1);
            if (num(e, "permDefDownPct") > 0) procs408++;
        }
        check(procs408 >= 30 && procs408 <= 110, "408 枪魂 10% proc count=" + procs408 + "/600");

        Object yj0 = heroUnit(9, "a1", true); // 于禁 428 坚守
        check(Math.abs(num(yj0, "dmgTakenMul") - 1.0) < 1e-6, "428 坚守 has no permanent base damage reduction");
        int procs428 = 0;
        for (int k = 0; k < 300; k++) {
            Object yj = heroUnit(9, "a1", true);
            Object e = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1);
            List a = new ArrayList(); a.add(yj); List d = new ArrayList(); d.add(e);
            set(yj, "morale", 0);
            JSONArray t = new JSONArray();
            mDoTurn.invoke(null, yj, a, d, t, a, d, 1);
            if (num(yj, "dmgTakenMul") < 0.999) procs428++;
        }
        check(procs428 >= 30 && procs428 <= 100, "428 坚守 20% proc count=" + procs428 + "/300");

        Object gn = heroUnit(66, "a1", true); // 甘宁 422
        check(Math.abs(num(gn, "permIgnoreDefPct") - 0.1) < 1e-6, "422 锦帆 permIgnoreDefPct=0.1");
        Object tan = makeUnit("d1", 923, 30, 100000, 100, 10000, false, 1);
        set(tan, "dmgTakenMul", 0.5);
        seed(777); int dmgIgnore = ((Number) mRollDamage.invoke(null, gn, tan, false, 1.0)).intValue();
        seed(777); int dmgPlain = ((Number) mRollDamage.invoke(null, makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1), tan, false, 1.0)).intValue();
        check(dmgIgnore > dmgPlain, "422 锦帆 ignores 10% defense -> dmg " + dmgIgnore + " > " + dmgPlain);

        Object zr = heroUnit(64, "a1", true); // 祝融 440
        check(i(zr, "maxhp") == 10000, "440 火神 does not add 10% maxhp");
        int procs440 = 0;
        for (int k = 0; k < 300; k++) {
            Object e = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1);
            List a = new ArrayList(); a.add(zr); List d = new ArrayList(); d.add(e);
            set(zr, "morale", 0);
            JSONArray t = new JSONArray();
            mDoTurn.invoke(null, zr, a, d, t, a, d, 1);
            if (num(e, "dotPct") == 10.0) procs440++;
        }
        check(procs440 >= 15 && procs440 <= 60, "440 火神 10% burn proc count=" + procs440 + "/300");

        Object llq = heroUnit(1180, "a1", true); // 吕玲琦 464 人王传承
        int procs464 = 0;
        for (int k = 0; k < 100; k++) {
            Object e = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1);
            List a = new ArrayList(); a.add(llq); List d = new ArrayList(); d.add(e);
            set(llq, "morale", 0); set(llq, "ignoreDefTurns", 0); set(llq, "ignoreDefPct", 0.0);
            JSONArray t = new JSONArray();
            mDoTurn.invoke(null, llq, a, d, t, a, d, 1);
            if (i(llq, "ignoreDefTurns") > 0 && Math.abs(num(llq, "ignoreDefPct") - 0.5) < 1e-6) procs464++;
        }
        check(procs464 >= 30 && procs464 <= 70, "464 人王传承 50% ignore-def proc count=" + procs464 + "/100");

        Object gy = heroUnit(85, "a1", true); // 关羽 403 武圣
        Object lowAtk = makeUnit("d1", 923, 30, 100000, 100, 10000, false, 1);
        Object highAtk = makeUnit("d2", 923, 30, 100000, 2000, 10000, false, 1);
        seed(888); int w1 = ((Number) mRollDamage.invoke(null, gy, lowAtk, false, 1.0)).intValue();
        seed(888); int w2 = ((Number) mRollDamage.invoke(null, gy, highAtk, false, 1.0)).intValue();
        check(Math.abs((double) w1 / w2 - 1.5) < 0.05, "403 武圣 +50% damage vs lower-atk target, ratio=" + ((double) w1 / w2));

        Object lm = heroUnit(87, "a1", true); // 吕蒙 402 克己
        List lms = new ArrayList(); lms.add(lm);
        JSONArray o1 = new JSONArray(); mApplyRound.invoke(null, lms, 1, o1);
        check(Math.abs(num(lm, "atkMul") - 1.05) < 1e-6, "402 克己 round1 atk x1.05");
        JSONArray o2 = new JSONArray(); mApplyRound.invoke(null, lms, 2, o2);
        check(Math.abs(num(lm, "atkMul") - 1.1025) < 1e-6, "402 克己 round2 stacks x1.05");

        Object dw = heroUnit(6, "a1", true); // 典韦 404 古之恶来
        List dws = new ArrayList(); dws.add(dw);
        JSONArray dwo = new JSONArray(); mApplyRound.invoke(null, dws, 1, dwo);
        check(Math.abs(num(dw, "atkMul") - 1.025) < 1e-6 && Math.abs(num(dw, "dmgTakenMul") - 0.975) < 1e-6, "404 古之恶来 round1 atk+2.5% def+2.5%");

        Object sm = heroUnit(43, "a1", true); // 司马懿 415 鬼谋
        Object sma = makeUnit("a2", 923, 60, 10000, 1000, 10000, true, 1);
        List sms = new ArrayList(); sms.add(sm); sms.add(sma);
        JSONArray smo = new JSONArray(); mApplyRound.invoke(null, sms, 1, smo);
        check(i(sm, "morale") == 20 && i(sma, "morale") == 20, "415 鬼谋 round1 initial15 + round5 = 20");
        smo = new JSONArray(); mApplyRound.invoke(null, sms, 2, smo);
        check(i(sm, "morale") == 25 && i(sma, "morale") == 25, "415 鬼谋 round2 +5");

        Object zl = heroUnit(70, "a1", true); // 张辽 413
        int procs413 = 0;
        for (int k = 0; k < 400; k++) {
            Object e = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1); set(e, "morale", 100);
            List a = new ArrayList(); a.add(zl); List d = new ArrayList(); d.add(e);
            set(zl, "morale", 0);
            JSONArray t = new JSONArray(); mDoTurn.invoke(null, zl, a, d, t, a, d, 1);
            if (i(e, "morale") == 95) procs413++;
        }
        check(procs413 >= 35 && procs413 <= 95, "413 古之召虎 15% drain-5 proc count=" + procs413 + "/400");

        Object xshu = heroUnit(57, "a1", true); // 徐庶 450 断谋
        int procs450 = 0;
        for (int k = 0; k < 800; k++) {
            Object e = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1); set(e, "morale", 100);
            List xsa = new ArrayList(); xsa.add(xshu); List xsd = new ArrayList(); xsd.add(e);
            set(xshu, "morale", 0);
            JSONArray t = new JSONArray(); mDoTurn.invoke(null, xshu, xsa, xsd, t, xsa, xsd, 1);
            if (i(e, "morale") == 50) procs450++;
        }
        check(procs450 >= 15 && procs450 <= 75, "450 断谋 5% drain-50 proc count=" + procs450 + "/800");

        Object huang = heroUnit(67, "a1", true); // 黄月英 423 奇才
        Object he = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1);
        List ha = new ArrayList(); ha.add(huang); List hd = new ArrayList(); hd.add(he);
        JSONArray ht = new JSONArray(); mDoTurn.invoke(null, huang, ha, hd, ht, ha, hd, 1);
        check(i(he, "morale") == 0, "423 奇才 target gains no morale from normal attack, got " + i(he, "morale"));

        Object zf = heroUnit(94, "a1", true); // 张飞 419 嗜血
        Object ze = makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1);
        List za2 = new ArrayList(); za2.add(zf); List zd = new ArrayList(); zd.add(ze);
        set(zf, "hp", 5000);
        JSONArray zt = new JSONArray(); mDoTurn.invoke(null, zf, za2, zd, zt, za2, zd, 1);
        check(i(zf, "hp") > 5000, "419 嗜血 heals on normal attack hp=" + i(zf, "hp"));
        Object zf2 = heroUnit(94, "a1", true); set(zf2, "hp", 5000); set(zf2, "morale", 100);
        List za3 = new ArrayList(); za3.add(zf2); List zd3 = new ArrayList(); zd3.add(makeUnit("d1", 923, 30, 20000000, 1, 10000, false, 1));
        JSONArray zt2 = new JSONArray(); mDoTurn.invoke(null, zf2, za3, zd3, zt2, za3, zd3, 1);
        check(zt2.optJSONArray(0).optJSONArray(0).optInt(2) == 519 && i(zf2, "hp") == 5000, "419 嗜血 does not lifesteal on active skill");

        // --- 回合恢复类 ---
        Object zzj = heroUnit(874, "a1", true); // 张仲景 406
        Object zz1 = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1); set(zz1, "hp", 5000);
        Object zz2 = makeUnit("a4", 923, 60, 10000, 500, 10000, true, 1); set(zz2, "hp", 6000);
        List zzas = new ArrayList(); zzas.add(zzj); zzas.add(zz1); zzas.add(zz2);
        JSONArray zzo = new JSONArray(); mApplyRound.invoke(null, zzas, 1, zzo);
        check(i(zz1, "hp") == 5500 && i(zz2, "hp") == 6500, "406 医圣 round heal all allies 5%");
        Object dq = heroUnit(124, "a1", true); // 大乔 451 国色
        Object dq1 = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1); set(dq1, "hp", 4000);
        Object dq2 = makeUnit("a4", 923, 60, 10000, 500, 10000, true, 1); set(dq2, "hp", 8000);
        List dqs = new ArrayList(); dqs.add(dq); dqs.add(dq1); dqs.add(dq2);
        JSONArray dqo = new JSONArray(); mApplyRound.invoke(null, dqs, 1, dqo);
        check(i(dq1, "hp") == 5000 && i(dq2, "hp") == 8000, "451 国色 heals only lowest-hp ally by 10%");
        Object cp = heroUnit(97, "a1", true); // 曹丕 456 开国
        Object cpa = makeUnit("a2", 923, 60, 10000, 500, 10000, true, 1);
        List cps = new ArrayList(); cps.add(cp); cps.add(cpa);
        JSONArray cpo = new JSONArray(); mApplyRound.invoke(null, cps, 1, cpo);
        check(i(cp, "morale") == 10 && i(cpa, "morale") == 10, "456 开国 team +10 morale per round");
        set(cpa, "morale", 60);
        mDeath.invoke(null, cp, cps);
        check(i(cpa, "morale") == 10, "456 开国 death reduces ally morale by 50 (60->10), got " + i(cpa, "morale"));
    }

    static Object el0(List l) { return l.get(0); }

    // === END ===
}
