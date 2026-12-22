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
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Random;
import java.util.Set;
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
    private static final int TASK_VER = 2;
    private static final int TASK_WINDOW = 12;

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
        try {
            JSONObject st = state();
            if (st != null && ensureTasks(st)) save();
        } catch (Throwable ignore) {
        }
        mRefresh.invoke(null, c);
    }

    private static void pushTaskOne(LocalServer.Client c, int tp, JSONObject tk) throws Exception {
        if (c == null || tk == null) return;
        JSONObject d = new JSONObject();
        d.put("tp", tp);
        d.put("tk", tk);
        c.push("Task.pushTask", d, 1000);
    }

    /** 轻量刷新：只推送用户基础信息（uinfo）与发生变化的单个任务，避免每个操作都整档下发全量存档造成客户端排队超时。 */
    private static void refreshLight(LocalServer.Client c) throws Exception {
        JSONObject st = null;
        JSONArray oldTasks = null;
        boolean tasksChanged = false;
        try {
            st = state();
            oldTasks = st == null ? null : st.optJSONArray("tks");
            if (st != null && ensureTasks(st)) {
                tasksChanged = true;
                save();
            }
        } catch (Throwable ignore) {
        }
        if (st == null) return;
        if (tasksChanged && c != null) {
            JSONArray now = st.optJSONArray("tks");
            if (now != null) {
                for (int i = 0; i < now.length(); i++) {
                    JSONObject nt = now.optJSONObject(i);
                    if (nt == null) continue;
                    JSONObject ot = findTask(oldTasks, nt.optInt("tid", 0));
                    if (ot == null) {
                        pushTaskOne(c, 1, nt);
                    } else if (!ot.toString().equals(nt.toString())) {
                        pushTaskOne(c, 0, nt);
                    }
                }
            }
        }
        pushUinfo(c, st.optJSONObject("uinfo"));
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

    /**
     * 客户端 Lua 把 武将/装备的 uhid 当作字符串使用（如 #userHeroId 排序、与 "873" 等字面量比较）。
     * 原单机服务端用 JSON 数字下发 uhid，会导致背包（装备页）排序时报 “attempt to get length of a number”，
     * 面板无法打开。这里在每条下发消息（Client.send）前统一把 uhid / uhids 规范为字符串。
     */
    public static void normalizeOutgoing(JSONObject envelope) {
        try {
            normalizeOutgoingNode(envelope);
        } catch (Throwable ignore) {
        }
    }

    private static boolean normalizeUhidInArray(JSONArray arr) {
        if (arr == null) return false;
        boolean changed = false;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o == null) continue;
            Object u = o.opt("uhid");
            if (u instanceof Number) {
                long id = ((Number) u).longValue();
                try {
                    o.put("uhid", id <= 0 ? "" : String.valueOf(id));
                    changed = true;
                } catch (Throwable ignore) {
                }
            }
        }
        return changed;
    }

    /**
     * 校场教头/神级经验卡专用吞噬经验（原版经验卡数值）：
     * 白5000 / 绿10000 / 蓝20000 / 橙50000 / 红100000 / 黑200000；神级经验卡 1 亿。
     * 返回 -1 表示按普通武将公式计算。
     */
    private static int specialDevourExp(JSONObject sh) {
        if (sh == null) return -1;
        String nm = sh.optString("heroName", "");
        if (sh.optInt("systemHeroId", 0) == 99999 || sh.optInt("heroId", 0) == 10021 || nm.contains("神级经验卡")) {
            return 100000000;
        }
        if (sh.optInt("heroId", 0) == 100021 || nm.contains("校场教头")) {
            int color = sh.optInt("color", 0);
            if (color == 0) return 5000;
            if (color == 1) return 10000;
            if (color == 2) return 20000;
            if (color == 3) return 30000;
            if (color == 4) return 50000;
            if (color == 5) return 100000;
            if (color == 6) return 200000;
            return 5000;
        }
        return -1;
    }

    /**
     * 吞噬经验预览：客户端 DataTranslater.tranHero 读取 hero.dexp -> forUpdateExp。
     * 普通武将：等级×60 + 120 + 品质×150；校场教头与神级经验卡使用原版专用经验值。
     * 返回 -1 表示该对象不是武将数据。
     */
    private static int devourExpForHero(JSONObject j) {
        if (j == null) return -1;
        if (!j.has("uhid") || !j.has("shid") || !j.has("lv")) return -1;
        int lv = Math.max(1, j.optInt("lv", 1));
        int color = 0;
        try {
            JSONObject sh = staticHero(j.optInt("shid", 0));
            if (sh != null) {
                int special = specialDevourExp(sh);
                if (special > 0) return special;
                color = Math.max(0, sh.optInt("color", 0));
            }
        } catch (Throwable ignore) {
        }
        return lv * 60 + 120 + color * 150;
    }

    private static void normalizeOutgoingNode(Object o) {
        if (o instanceof JSONObject) {
            JSONObject j = (JSONObject) o;
            try {
                int dexp = devourExpForHero(j);
                if (dexp >= 0 && j.optInt("dexp", -1) != dexp) j.put("dexp", dexp);
            } catch (Throwable ignore) {
            }
            List<String> keys = new ArrayList<String>();
            Iterator<String> it = j.keys();
            while (it.hasNext()) keys.add(it.next());
            for (int i = 0; i < keys.size(); i++) {
                String k = keys.get(i);
                Object v = j.opt(k);
                if ("uhid".equals(k)) {
                    if (v instanceof Number) {
                        try {
                            j.put(k, String.valueOf(((Number) v).longValue()));
                        } catch (Throwable ignore) {
                        }
                    }
                } else if ("uhids".equals(k) && v instanceof JSONArray) {
                    JSONArray src = (JSONArray) v;
                    JSONArray conv = new JSONArray();
                    for (int n = 0; n < src.length(); n++) {
                        Object e = src.opt(n);
                        if (e instanceof Number) {
                            try {
                                conv.put(String.valueOf(((Number) e).longValue()));
                            } catch (Throwable ignore) {
                            }
                        } else {
                            conv.put(e);
                        }
                    }
                    try {
                        j.put(k, conv);
                    } catch (Throwable ignore) {
                    }
                } else if (v instanceof JSONObject || v instanceof JSONArray) {
                    normalizeOutgoingNode(v);
                }
            }
        } else if (o instanceof JSONArray) {
            JSONArray a = (JSONArray) o;
            for (int i = 0; i < a.length(); i++) {
                Object e = a.opt(i);
                if (e instanceof JSONObject || e instanceof JSONArray) normalizeOutgoingNode(e);
            }
        }
    }

    // ---------------------------------------------------------------- battle simulation (with active skills)

    private static Field fUnitPos, fUnitShid, fUnitName, fUnitLv, fUnitMaxhp, fUnitAtk, fUnitSkill;
    private static Map<String, List<Integer>> battleLearned;

    private static class BUnit {
        String pos;
        String name;
        int shid, lv, maxhp, atk, skill, career;
        int hp, morale;
        boolean isAtk;
        double atkMul = 1.0, dmgMul = 1.0, dmgTakenMul = 1.0;
        double critChance = 0.0, dodgeChance = 0.0, blockChance = 0.0, counterChance = 0.0;
        double hitChance = 0.0, hideChance = 0.0, breakChance = 0.0, critResist = 0.0;
        double huchiPct = 0.0, permDefDownPct = 0.0, defDownPct = 0.0, lifestealPct = 0.0;
        double flatAtk = 0.0;
        double roundAtkPct = 0.0, roundDefPct = 0.0, roundCritPct = 0.0, roundBlockPct = 0.0;
        double regenSelfPct = 0.0, regenAllyPct = 0.0, regenAllPct = 0.0;
        int moraleExtra = 0, moraleRoundSelf = 0, moraleRoundAll = 0, moraleStartAll = 0;
        boolean noMoraleGain = false, drainMorale = false, wusheng = false, doubleStrike = false, noTargetMorale = false;
        double wushengPct = 0.0;
        double doubleStrikeChance = 0.0, doubleStrikeScale = 0.3, nextDmgMul = 1.0;
        boolean inDoubleStrike = false;
        int hotTurns = 0;
        double hotPct = 0.0;
        int atkBuffTurns = 0;
        double atkBuffPct = 0.0;
        int defBuffTurns = 0;
        double defBuffFactor = 1.0;
        int critBuffTurns = 0;
        double critBuffAdd = 0.0;
        int dodgeBuffTurns = 0;
        double dodgeBuffAdd = 0.0;
        int blockBuffTurns = 0;
        double blockBuffAdd = 0.0;
        int defDownTurns = 0;
        int stunTurns = 0;
        int dotTurns = 0;
        double dotPct = 0.0;
        boolean cleanseRound = false;
        double reviveChance = 0.0, revivePct = 0.0;
        boolean revived = false;
        int deathMoraleAll = 0;
        double dotProcChance = 0.0, dotProcPct = 0.0;
        int dotProcTurns = 0;
        int stunProcChance = 0, stunProcTurns = 0;
        double selfDefProcChance = 0.0, selfDefProcAdd = 0.0;
        int selfDefProcTurns = 0;
        double selfDefStackChance = 0.0, selfDefStackAdd = 0.0;
        double selfAtkStackChance = 0.0, selfAtkStackAdd = 0.0;
        double selfCritProcChance = 0.0, selfCritProcAdd = 0.0;
        int selfCritProcTurns = 0;
        double healProcChance = 0.0, healProcPct = 0.0;
        double moraleDrainProcChance = 0.0;
        int moraleDrainProc = 0, selfMoraleProc = 0;
        double defDownProcChance = 0.0, defDownProcPct = 0.0;
        // 被动光环 / 行动后效果 / 主动技能附加状态
        double allyAtkPct = 0.0, allyDefPct = 0.0, allyCritPct = 0.0, allyDodgePct = 0.0, allyBlockPct = 0.0;
        double startAllAtkPct = 0.0;
        double roundAllyAtkPct = 0.0, roundAllyDefPct = 0.0, roundAllyBlockPct = 0.0;
        int roundAllyMorale = 0;
        double regenLowestAllyPct = 0.0;
        double afterActionHealLowestPct = 0.0, afterActionRegenAllyPct = 0.0;
        double afterHealSelfMorale = 0.0;
        double healProcStunChance = 0.0;
        double healProcAllyMoraleChance = 0.0;
        int healProcAllyMorale = 0;
        int normalAtkAllyMorale = 0;
        double permIgnoreDefPct = 0.0;
        double ignoreDefPct = 0.0;
        int ignoreDefTurns = 0;
        double ignoreDefProcChance = 0.0, ignoreDefProcPct = 0.0;
        double atkDownPct = 0.0;
        int atkDownTurns = 0;
        int suppressEvadeTurns = 0;
        int lastActionKills = 0;
        // 每回合被动对应的飘字特效 id（战斗报告中每回合展示一次）
        int fxCleanse = 0, fxRoundAtk = 0, fxRoundDef = 0, fxRoundCrit = 0, fxRoundBlock = 0;
        int fxMoraleRound = 0, fxRegenSelf = 0, fxRegenAlly = 0, fxRegenAll = 0, fxRegenLowest = 0;
        int fxRoundAllyAtk = 0, fxRoundAllyDef = 0, fxRoundAllyBlock = 0, fxRoundAllyMorale = 0;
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
            JSONObject defHero = staticHero(b.shid);
            b.career = defHero == null ? 0 : defHero.optInt("career", 0);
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

    private static int firstFxId(JSONObject meta, String kw, int fallback) {
        int id = passiveFxId(meta, kw, 0);
        if (id > 0) return id;
        if (meta != null) {
            JSONArray fx = meta.optJSONArray("fx");
            if (fx != null) {
                for (int i = 0; i < fx.length(); i++) {
                    JSONObject e = fx.optJSONObject(i);
                    if (e == null) continue;
                    int show = e.optInt("show", 0);
                    if ((show == 1 || show == 3) && e.optInt("id", 0) > 0) return e.optInt("id", 0);
                }
            }
        }
        return fallback;
    }

    private static void addFx(BUnit u, int fx) {
        if (fx > 0 && !u.buffFx.contains(Integer.valueOf(fx)) && u.buffFx.size() < 6) u.buffFx.add(Integer.valueOf(fx));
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

            boolean attackProc = r.contains("普通攻击") || r.contains("攻击后") || r.contains("技能攻击后") || r.contains("行动后");
            boolean isChance = r.contains("概率") || r.contains("几率") || r.contains("机率");
            boolean isAura = r.contains("周围") && (r.contains("友军") || r.contains("自身周围"));
            boolean isRound = r.contains("每回合");
            boolean healWord = r.contains("恢复") || r.contains("回复");
            boolean auraAllFive = isAura && !isRound && r.contains("攻击力") && r.contains("防御力") && r.contains("格挡");
            boolean auraAtkCrit = isAura && !isRound && r.contains("攻击") && r.contains("暴击");
            boolean auraCritDodge = isAura && !isRound && r.contains("暴击") && (r.contains("闪躲") || r.contains("闪避"));

            // ---- 百分比基础属性：最大生命 / 最大攻击 / 最大防御 ----
            double hp = pct(r,
                    "(?:最大)?(?:生命|血量)(?:值|上限)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:最大)?(?:生命|血量)",
                    "提升(?:自身)?(\\d+(?:\\.\\d+)?)%\\s*最大(?:生命|血量)");
            if (hp > 0 && !healWord && !isRound && !isChance && !attackProc && !isAura
                    && !r.contains("伤害") && !r.contains("造成") && !r.contains("消耗")) {
                int add = Math.max(1, (int) (u.maxhp * hp / 100.0));
                u.maxhp += add;
                u.hp = u.maxhp;
                addFx(u, passiveFxId(meta, "生命", 255));
            }
            double atk = pct(r,
                    "(?:最大)?攻击力?(?:提升|提高|增加)\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:最大)?攻击",
                    "提升(?:自身)?(\\d+(?:\\.\\d+)?)%\\s*最大攻击力");
            if (atk > 0 && !isRound && !isChance && !attackProc && !isAura && !r.contains("持续")
                    && !r.contains("减少") && !r.contains("降低")
                    && !r.contains("攻击力比自身低") && !r.contains("普通攻击") && !r.contains("技能攻击")) {
                u.atkMul *= (1.0 + atk / 100.0);
                addFx(u, passiveFxId(meta, "攻击", 9043));
            }
            double def = pct(r,
                    "(?:最大|最攻)?防御力?(?:提升|提高|增加)\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:最大|最攻)?防御",
                    "提升(?:自身)?(\\d+(?:\\.\\d+)?)%\\s*(?:最大|最攻)?防御力");
            if (def > 0 && !isRound && !isChance && !attackProc && !isAura && !r.contains("持续")
                    && !r.contains("减少") && !r.contains("降低")
                    && !r.contains("减少目标") && !r.contains("无视")) {
                u.dmgTakenMul *= (1.0 - Math.min(60.0, def) / 100.0);
                addFx(u, passiveFxId(meta, "防御", 140));
            }
            // 福将：战斗开始前增加全军攻击，持续 1 回合（由 applyStartAuras 统一施加）
            if (r.contains("战斗开始") && r.contains("全军") && r.contains("攻击")) {
                double v = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*攻击");
                if (v > 0) {
                    u.startAllAtkPct = Math.max(u.startAllAtkPct, v);
                    addFx(u, passiveFxId(meta, "攻击", 9264));
                }
            }
            // 固定值：强身/进攻/防守
            if (!r.contains("%")) {
                double fhp = pct(r, "提升(?:自身)?(\\d+)(?:点)?最大生命值");
                if (fhp > 0) {
                    u.maxhp += (int) fhp;
                    u.hp = u.maxhp;
                    addFx(u, passiveFxId(meta, "生命", 255));
                }
                double fatk = pct(r, "提升(?:自身)?(\\d+)(?:点)?(?:最大)?攻击力");
                if (fatk > 0) {
                    u.flatAtk += fatk;
                    addFx(u, passiveFxId(meta, "攻击", 9043));
                }
                double fdef = pct(r, "提升(?:自身)?(\\d+)(?:点)?(?:最大|最攻)?防御力");
                if (fdef > 0) {
                    double red = fdef / (fdef + 8000.0);
                    u.dmgTakenMul *= (1.0 - Math.min(0.40, red));
                    addFx(u, passiveFxId(meta, "防御", 140));
                }
            }
            // 自身减防的负面被动（陷阵营/苦肉）
            if (r.contains("自身") && r.contains("防御") && (r.contains("减少") || r.contains("降低")) && !r.contains("目标")) {
                double nd = pct(r, "(\\d+(?:\\.\\d+)?)%");
                if (nd > 0) {
                    u.dmgTakenMul *= (1.0 + Math.min(60.0, nd) / 100.0);
                    addFx(u, passiveFxId(meta, "防御", 9030));
                }
            }

            // ---- 光环类被动：自身周围友军（开局/每回合团队增益） ----
            if (auraAllFive) {
                double v = pct(r, "(\\d+(?:\\.\\d+)?)%");
                if (v > 0) {
                    u.allyAtkPct = Math.max(u.allyAtkPct, v);
                    u.allyDefPct = Math.max(u.allyDefPct, v);
                    u.allyCritPct = Math.max(u.allyCritPct, v);
                    u.allyDodgePct = Math.max(u.allyDodgePct, v);
                    u.allyBlockPct = Math.max(u.allyBlockPct, v);
                    addFx(u, 9069); addFx(u, 9070); addFx(u, 9071); addFx(u, 9073);
                }
            } else if (auraAtkCrit) {
                double av = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*攻击");
                double cv = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*(?:暴击|爆击)");
                if (av > 0) { u.allyAtkPct = Math.max(u.allyAtkPct, av); addFx(u, passiveFxId(meta, "攻击", 9043)); }
                if (cv > 0) { u.allyCritPct = Math.max(u.allyCritPct, cv); addFx(u, passiveFxId(meta, "暴击", 9044)); }
            } else if (auraCritDodge) {
                double cv = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*(?:暴击|爆击)");
                double dv = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*(?:暴击、)?\\s*(?:闪躲|闪避)");
                if (cv > 0) { u.allyCritPct = Math.max(u.allyCritPct, cv); addFx(u, passiveFxId(meta, "暴击", 9036)); }
                if (dv > 0) { u.allyDodgePct = Math.max(u.allyDodgePct, dv); addFx(u, passiveFxId(meta, "闪躲", 9037)); }
            }

            // ---- 暴击 / 闪躲 / 格挡 / 反击 / 命中 / 隐匿 / 破击 / 韧性 ----
            double crit = pct(r,
                    "(?:暴击|爆击)(?:概率|几率)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:的)?(?:暴击|爆击)");
            if (crit > 0 && !isRound && !attackProc && !isAura && !r.contains("持续")) {
                u.critChance = Math.min(0.8, u.critChance + crit / 100.0);
                addFx(u, passiveFxId(meta, "暴击", 9044));
            }
            double dodge = pct(r,
                    "(?:闪躲|闪避)(?:概率|几率)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*(?:闪躲|闪避)");
            if (dodge > 0 && !isRound && !attackProc && !isAura && !r.contains("持续")) {
                u.dodgeChance = Math.min(0.6, u.dodgeChance + dodge / 100.0);
                addFx(u, passiveFxId(meta, "闪躲", 9037));
            }
            double block = pct(r,
                    "(?:格挡)(?:概率|几率)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                    "(\\d+(?:\\.\\d+)?)%\\s*格挡");
            if (block > 0 && !isRound && !attackProc && !isAura && !r.contains("持续") && !r.contains("目标")) {
                u.blockChance = Math.min(0.8, u.blockChance + block / 100.0);
                addFx(u, passiveFxId(meta, "格挡", 282));
            }
            if (r.contains("反击") && !r.contains("被目标反击")) {
                double ctr = pct(r, "反击(?:概率|几率)?(?:增加|提升|提高)?\\s*(\\d+(?:\\.\\d+)?)%",
                        "有(\\d+(?:\\.\\d+)?)%\\s*(?:反击|几率反击)", "(\\d+(?:\\.\\d+)?)%\\s*反击");
                if (ctr > 0 && !r.contains("每回合") && !attackProc) {
                    u.counterChance = Math.min(0.8, u.counterChance + ctr / 100.0);
                    addFx(u, passiveFxId(meta, "反击", 9014));
                }
            }
            if (r.contains("命中")) {
                double hit = pct(r, "增加(\\d+(?:\\.\\d+)?)%命中概率", "提升(?:自身)?(\\d+(?:\\.\\d+)?)%(?:的)?命中", "(\\d+(?:\\.\\d+)?)%\\s*命中");
                if (hit > 0) {
                    u.hitChance = Math.min(0.8, u.hitChance + hit / 100.0);
                    addFx(u, 9252);
                }
            }
            if (r.contains("隐匿") || r.contains("被目标反击的几率减少")) {
                double hide = pct(r, "被目标反击的几率减少(\\d+(?:\\.\\d+)?)%", "反击的几率减少(\\d+(?:\\.\\d+)?)%");
                if (hide > 0) u.hideChance = Math.min(0.8, u.hideChance + hide / 100.0);
            }
            if (r.contains("破击") || r.contains("被目标格挡的几率减少")) {
                double brk = pct(r, "被目标格挡的几率减少(\\d+(?:\\.\\d+)?)%");
                if (brk > 0) u.breakChance = Math.min(0.8, u.breakChance + brk / 100.0);
            }
            if (r.contains("韧性") || r.contains("受到爆击伤害的几率减少") || r.contains("受到暴击伤害的几率减少")) {
                double res = pct(r, "受到(?:爆击|暴击)伤害的几率减少(\\d+(?:\\.\\d+)?)%");
                if (res > 0) u.critResist = Math.min(0.8, u.critResist + res / 100.0);
            }
            // 陷阵营：攻击力及暴击提高 18%
            if (r.contains("攻击力及暴击") || r.contains("攻击及暴击")) {
                double both = pct(r, "(?:攻击力?及暴击|攻击及暴击)(?:提高|提升|增加)\\s*(\\d+(?:\\.\\d+)?)%",
                        "(?:攻击力?及暴击|攻击及暴击)[^\\d]*(\\d+(?:\\.\\d+)?)%");
                if (both > 0) {
                    if (atk <= 0) u.atkMul *= (1.0 + both / 100.0);
                    if (crit <= 0) u.critChance = Math.min(0.8, u.critChance + both / 100.0);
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
                // 武圣：条件乘区，不能在全局 dmgMul 里预先乘法
                double w = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*伤害", "提升(\\d+(?:\\.\\d+)?)%伤害");
                u.wusheng = true;
                u.wushengPct = Math.max(u.wushengPct, w > 0 ? w : 50.0);
            }
            if (r.contains("普通攻击不产生士气")) u.noMoraleGain = true;
            if (r.contains("普通攻击不会令目标产生任何")) u.noTargetMorale = true;
            if (r.contains("吸取") && r.contains("士气")) {
                u.drainMorale = true;
                u.noMoraleGain = true;
                addFx(u, 382);
            }
            if (r.contains("减少目标") && r.contains("防御")) {
                double h = pct(r, "减少目标(\\d+(?:\\.\\d+)?)%\\s*防御");
                if (h > 0) u.permDefDownPct = Math.max(u.permDefDownPct, h / 100.0);
            }
            if (r.contains("降低敌方防御力") || r.contains("降低敌方防御")) {
                double h = pct(r, "降低敌方防御力?(\\d+(?:\\.\\d+)?)%");
                if (h > 0 && !(isChance && attackProc)) u.permDefDownPct = Math.max(u.permDefDownPct, h / 100.0);
            }
            // 锦帆：攻击无视目标 10% 防御
            if (r.contains("无视") && r.contains("防御") && !r.contains("下回合") && !r.contains("无视敌军")) {
                double ig = pct(r, "无视(?:目标)?(\\d+(?:\\.\\d+)?)%(?:的)?防御");
                if (ig > 0) u.permIgnoreDefPct = Math.max(u.permIgnoreDefPct, ig / 100.0);
            }
            // 人王传承：任何攻击 50% 概率使下回合无视敌军 X% 防御
            if (r.contains("任何攻击") && r.contains("无视敌军") && r.contains("防御")) {
                double ch = pct(r, "有(\\d+(?:\\.\\d+)?)%(?:概率|几率|机率)");
                double ig = pct(r, "无视敌军(\\d+(?:\\.\\d+)?)%防御");
                if (ch > 0) u.ignoreDefProcChance = Math.max(u.ignoreDefProcChance, ch / 100.0);
                if (ig > 0) u.ignoreDefProcPct = Math.max(u.ignoreDefProcPct, ig);
            }
            if (r.contains("2倍的士气") || r.contains("双倍士气")) u.moraleExtra = Math.max(u.moraleExtra, 25);
            if (r.contains("转化为生命")) {
                double ls = pct(r, "(\\d+(?:\\.\\d+)?)%\\s*的伤害", "(\\d+(?:\\.\\d+)?)%");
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
            // 行动后 / 普通治疗类被动（联姻、洛神、天香、美人计、归心、诗词歌赋）
            if (r.contains("行动后") && healWord && (r.contains("生命") || r.contains("血量") || r.contains("体力"))) {
                double v = pct(r, "(?:恢复|回复)(?:自身)?(?:周围友军|周围|友军)?(\\d+(?:\\.\\d+)?)%");
                if (v > 0) {
                    if (r.contains("生命值最低") || r.contains("血量最低")) u.afterActionHealLowestPct = Math.max(u.afterActionHealLowestPct, v);
                    else u.afterActionRegenAllyPct = Math.max(u.afterActionRegenAllyPct, v);
                }
            }
            if (r.contains("治疗") && r.contains("自身") && r.contains("士气")
                    && (r.contains("额外增加") || r.contains("额外恢复"))) {
                double v = pct(r, "(?:增加|恢复|提升)(\\d+)点?士气");
                if (v > 0) u.afterHealSelfMorale = Math.max(u.afterHealSelfMorale, v);
            }
            if (r.contains("普通治疗")) {
                double ch = pct(r, "(\\d+(?:\\.\\d+)?)%(?:概率|机率|几率)");
                if (r.contains("晕眩") || r.contains("眩晕")) {
                    u.healProcStunChance = Math.max(u.healProcStunChance, (ch > 0 ? ch : 30.0) / 100.0);
                }
                if (r.contains("治疗目标") && r.contains("士气")) {
                    u.healProcAllyMoraleChance = Math.max(u.healProcAllyMoraleChance, ch > 0 ? ch / 100.0 : 0.30);
                    double mv = pct(r, "治疗目标(\\d+)点?士气", "提升治疗目标(\\d+)点");
                    if (mv > 0) u.healProcAllyMorale = Math.max(u.healProcAllyMorale, (int) mv);
                }
            }
            if (r.contains("普通攻击") && r.contains("友军") && r.contains("士气")
                    && !r.contains("降低") && !r.contains("减少")) {
                double v = pct(r, "友军(\\d+)点?士气");
                if (v > 0) u.normalAtkAllyMorale = Math.max(u.normalAtkAllyMorale, (int) v);
            }
            if (isRound && healWord && (r.contains("生命") || r.contains("血量"))) {
                double he = pct(r,
                        "(?:恢复|回复)(?:生命值?|血量)?最低(?:的)?(?:友军|友方)?(\\d+(?:\\.\\d+)?)%",
                        "(?:恢复|回复)(?:自身)?(?:周围友军|周围|全军|友军)?(\\d+(?:\\.\\d+)?)%",
                        "(?:恢复|回复)[^\\d]{0,12}(?:友军|全军)(\\d+(?:\\.\\d+)?)%");
                if (he > 0) {
                    int hfx = firstFxId(meta, "生命", 255);
                    if (r.contains("生命值最低") || r.contains("血量最低")) { u.regenLowestAllyPct = Math.max(u.regenLowestAllyPct, he); if (u.fxRegenLowest <= 0) u.fxRegenLowest = hfx; }
                    else if (r.contains("全军")) { u.regenAllPct = Math.max(u.regenAllPct, he); if (u.fxRegenAll <= 0) u.fxRegenAll = hfx; }
                    else if (r.contains("周围") || r.contains("友军")) { u.regenAllyPct = Math.max(u.regenAllyPct, he); if (u.fxRegenAlly <= 0) u.fxRegenAlly = hfx; }
                    else { u.regenSelfPct = Math.max(u.regenSelfPct, he); if (u.fxRegenSelf <= 0) u.fxRegenSelf = hfx; }
                }
            }
            if (isRound && (r.contains("增加") || r.contains("提升") || r.contains("提高"))) {
                if (isAura) {
                    double v = pct(r, "(?:增加|提升|提高)(?:自身及周围友军|自身周围友军|周围友军|自身)?(\\d+(?:\\.\\d+)?)%",
                            "(\\d+(?:\\.\\d+)?)%");
                    if (v > 0) {
                        if (r.contains("攻击")) { u.roundAllyAtkPct = Math.max(u.roundAllyAtkPct, v); if (u.fxRoundAllyAtk <= 0) u.fxRoundAllyAtk = passiveFxId(meta, "攻击", 9404); addFx(u, 9404); }
                        if (r.contains("防御")) { u.roundAllyDefPct = Math.max(u.roundAllyDefPct, v); if (u.fxRoundAllyDef <= 0) u.fxRoundAllyDef = passiveFxId(meta, "防御", 9540); addFx(u, 9540); }
                        if (r.contains("格挡")) { u.roundAllyBlockPct = Math.max(u.roundAllyBlockPct, v); if (u.fxRoundAllyBlock <= 0) u.fxRoundAllyBlock = passiveFxId(meta, "格挡", 9541); addFx(u, 9541); }
                    }
                    double mv = pct(r, "(\\d+)点士气");
                    if (mv > 0 && r.contains("士气")) { u.roundAllyMorale = Math.max(u.roundAllyMorale, (int) mv); if (u.fxRoundAllyMorale <= 0) u.fxRoundAllyMorale = passiveFxId(meta, "士气", 9405); addFx(u, 9405); }
                } else {
                    if (r.contains("攻击")) {
                        double v = pct(r, "攻击力?(?:提升|增加|提高)?\\s*(\\d+(?:\\.\\d+)?)%", "(\\d+(?:\\.\\d+)?)%\\s*攻击力?",
                                "(?:提升|增加|提高)(?:自身)?(\\d+(?:\\.\\d+)?)%(?:的)?攻击", "增加自身攻击力?(\\d+(?:\\.\\d+)?)%");
                        if (v > 0) {
                            u.roundAtkPct = Math.max(u.roundAtkPct, v);
                            if (u.fxRoundAtk <= 0) u.fxRoundAtk = passiveFxId(meta, "攻击", 9003);
                            if (r.contains("防御") && (r.contains("与防御") || r.contains("及防御") || r.contains("和防御"))) {
                                u.roundDefPct = Math.max(u.roundDefPct, v);
                                if (u.fxRoundDef <= 0) u.fxRoundDef = passiveFxId(meta, "防御", 9006);
                            }
                        }
                    }
                    if (r.contains("防御")) {
                        double v = pct(r, "防御力?(?:提升|增加|提高)?\\s*(\\d+(?:\\.\\d+)?)%", "(\\d+(?:\\.\\d+)?)%\\s*防御力?",
                                "(?:提升|增加|提高)(?:自身)?(\\d+(?:\\.\\d+)?)%(?:的)?防御");
                        if (v > 0) { u.roundDefPct = Math.max(u.roundDefPct, v); if (u.fxRoundDef <= 0) u.fxRoundDef = passiveFxId(meta, "防御", 9006); }
                    }
                    if (r.contains("暴击")) {
                        double v = pct(r, "暴击(?:概率|几率)?(?:提升|增加|提高)?\\s*(\\d+(?:\\.\\d+)?)%",
                                "(\\d+(?:\\.\\d+)?)%\\s*暴击", "增加(\\d+(?:\\.\\d+)?)%暴击");
                        if (v > 0) { u.roundCritPct = Math.max(u.roundCritPct, v); if (u.fxRoundCrit <= 0) u.fxRoundCrit = passiveFxId(meta, "暴击", 9027); }
                    }
                    if (r.contains("格挡")) {
                        double v = pct(r, "格挡(?:提升|增加|提高)?\\s*(\\d+(?:\\.\\d+)?)%",
                                "(\\d+(?:\\.\\d+)?)%\\s*格挡", "增加(\\d+(?:\\.\\d+)?)%格挡");
                        if (v > 0) { u.roundBlockPct = Math.max(u.roundBlockPct, v); if (u.fxRoundBlock <= 0) u.fxRoundBlock = passiveFxId(meta, "格挡", 9059); }
                    }
                }
            }
            // 鬼谋等：战斗开始全军初始士气 + 其后每回合全军士气
            if (r.contains("初始士气")) {
                double v = pct(r, "初始士气(\\d+)点", "初始士气(\\d+)");
                if (v > 0) u.moraleStartAll = Math.max(u.moraleStartAll, (int) v);
            }
            if (r.contains("每回合") && r.contains("士气")) {
                double v = pct(r,
                        "(?:增加|提升|恢复|回复)(?:全军|自身|所有友军|友军)?(\\d+)点士气",
                        "(?:增加|提升|恢复|回复)(?:全军|自身)?士气(\\d+)点",
                        "每回合增加(?:全军|自身)?士气(\\d+)点");
                if (v > 0) {
                    if (r.contains("全军") || r.contains("所有友军")) u.moraleRoundAll = Math.max(u.moraleRoundAll, (int) v);
                    else u.moraleRoundSelf = Math.max(u.moraleRoundSelf, (int) v);
                    if (u.fxMoraleRound <= 0) u.fxMoraleRound = passiveFxId(meta, "士气", 9018);
                }
            }
            if (r.contains("额外获得") || r.contains("额外恢复")) {
                double v = pct(r, "(\\d+)点士气", "(\\d+)点");
                if (v > 0) u.moraleExtra = Math.max(u.moraleExtra, (int) v);
            }
            if (r.contains("自动清除自身负面")) {
                u.cleanseRound = true;
                if (u.fxCleanse <= 0) u.fxCleanse = firstFxId(meta, "清除", 418);
            }

            // ---- 死亡触发 ----
            if (r.contains("死亡时发动") || r.contains("死亡后")) {
                if (r.contains("不死") || r.contains("几率恢复") || r.contains("机率恢复")) {
                    double ch = pct(r, "有(\\d+(?:\\.\\d+)?)%(?:机率|几率)", "(\\d+(?:\\.\\d+)?)%");
                    double pv = pct(r, "恢复(\\d+(?:\\.\\d+)?)%(?:血量|生命)");
                    if (ch > 0) {
                        u.reviveChance = Math.max(u.reviveChance, ch / 100.0);
                        u.revivePct = Math.max(u.revivePct, pv > 0 ? pv : 10.0);
                    }
                }
                if (r.contains("士气上升") || r.contains("士气增加") || r.contains("士气提升")) {
                    double v = pct(r, "(?:上升|增加|提升)(\\d+)点");
                    if (v > 0) u.deathMoraleAll += (int) v;
                }
                if (r.contains("士气减少") || r.contains("士气下降")) {
                    double v = pct(r, "(?:减少|下降)(\\d+)点?");
                    if (v > 0) u.deathMoraleAll -= (int) v;
                }
            }

            // ---- 普通攻击触发 ----
            if (attackProc) {
                double chance = pct(r, "有(\\d+(?:\\.\\d+)?)%(?:机率|几率|概率)", "(\\d+(?:\\.\\d+)?)%(?:机率|几率|概率)",
                        "普通攻击有(\\d+(?:\\.\\d+)?)%");
                if (chance > 0) {
                    if (r.contains("灼烧")) {
                        u.dotProcChance = Math.max(u.dotProcChance, chance / 100.0);
                        double dp = pct(r, "造成(\\d+(?:\\.\\d+)?)%血量");
                        u.dotProcPct = Math.max(u.dotProcPct, dp > 0 ? dp : 10.0);
                        u.dotProcTurns = Math.max(u.dotProcTurns, parseTurns(r));
                    } else if (r.contains("中毒")) {
                        u.dotProcChance = Math.max(u.dotProcChance, chance / 100.0);
                        u.dotProcPct = Math.max(u.dotProcPct, 5.0);
                        u.dotProcTurns = Math.max(u.dotProcTurns, parseTurns(r));
                    } else if (r.contains("晕眩") || r.contains("眩晕")) {
                        u.stunProcChance = Math.max(u.stunProcChance, (int) chance);
                        u.stunProcTurns = Math.max(u.stunProcTurns, parseTurns(r));
                    } else if (r.contains("自身") && r.contains("防御") && r.contains("持续")) {
                        u.selfDefProcChance = Math.max(u.selfDefProcChance, chance / 100.0);
                        double up = pct(r, "防御力?(\\d+(?:\\.\\d+)?)%", "防御力?(?:提升|增加|提高)(\\d+(?:\\.\\d+)?)%");
                        if (up <= 0) up = pct(r, "(\\d+(?:\\.\\d+)?)%(?:的)?防御");
                        u.selfDefProcAdd = Math.max(u.selfDefProcAdd, up > 0 ? up : 10.0);
                        u.selfDefProcTurns = Math.max(u.selfDefProcTurns, parseTurns(r));
                    } else if (r.contains("自身") && r.contains("防御") && r.contains("叠加")) {
                        u.selfDefStackChance = Math.max(u.selfDefStackChance, chance / 100.0);
                        double up = pct(r, "自身(\\d+(?:\\.\\d+)?)%(?:的)?防御", "(\\d+(?:\\.\\d+)?)%防御");
                        if (up > 0) u.selfDefStackAdd = Math.max(u.selfDefStackAdd, up);
                    } else if (r.contains("自身") && r.contains("攻击") && r.contains("叠加")) {
                        u.selfAtkStackChance = Math.max(u.selfAtkStackChance, chance / 100.0);
                        double up = pct(r, "自身(\\d+(?:\\.\\d+)?)%攻击", "(\\d+(?:\\.\\d+)?)%攻击");
                        if (up > 0) u.selfAtkStackAdd = Math.max(u.selfAtkStackAdd, up);
                    } else if (r.contains("自身") && r.contains("暴击") && r.contains("持续")) {
                        u.selfCritProcChance = Math.max(u.selfCritProcChance, chance / 100.0);
                        double up = pct(r, "自身(\\d+(?:\\.\\d+)?)%暴击", "(\\d+(?:\\.\\d+)?)%暴击");
                        u.selfCritProcAdd = Math.max(u.selfCritProcAdd, up > 0 ? up : 5.0);
                        u.selfCritProcTurns = Math.max(u.selfCritProcTurns, parseTurns(r));
                    } else if (r.contains("恢复自身") && (r.contains("血量") || r.contains("生命"))) {
                        u.healProcChance = Math.max(u.healProcChance, chance / 100.0);
                        double hpv = pct(r, "恢复自身(\\d+(?:\\.\\d+)?)%(?:血量|生命)");
                        if (hpv > 0) u.healProcPct = Math.max(u.healProcPct, hpv);
                    }
                    if ((r.contains("降低") || r.contains("减少")) && r.contains("士气")) {
                        if (u.moraleDrainProcChance <= 0 || chance / 100.0 > u.moraleDrainProcChance) {
                            u.moraleDrainProcChance = chance / 100.0;
                            double drain = pct(r, "(?:降低|减少)(?:敌方|对方|目标)?(\\d+)点士气");
                            if (drain > 0) u.moraleDrainProc = (int) drain;
                            double selfUp = pct(r, "恢复自身(\\d+)点?士气");
                            if (selfUp > 0) u.selfMoraleProc = (int) selfUp;
                        }
                    }
                    if (r.contains("降低") && r.contains("防御")) {
                        u.defDownProcChance = Math.max(u.defDownProcChance, chance / 100.0);
                        double dn = pct(r, "降低(?:敌方|对方|目标)?(?:防御力?)?(\\d+(?:\\.\\d+)?)%", "(\\d+(?:\\.\\d+)?)%(?:的)?防御");
                        if (dn > 0) u.defDownProcPct = Math.max(u.defDownProcPct, dn / 100.0);
                    }
                }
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

    /** 开局光环：自身周围友军加成、福将首回合全军攻击。由 applyUnitPassives 记录，战前统一施加。 */
    private static void applyStartAuras(List<BUnit> side) throws Exception {
        for (int i = 0; i < side.size(); i++) {
            BUnit src = side.get(i);
            if (src.hp <= 0) continue;
            for (int j = 0; j < side.size(); j++) {
                BUnit a = side.get(j);
                if (a.hp <= 0) continue;
                if (src.allyAtkPct > 0) { a.atkMul *= (1.0 + src.allyAtkPct / 100.0); addFx(a, 9043); }
                if (src.allyDefPct > 0) { a.dmgTakenMul *= (1.0 - Math.min(60.0, src.allyDefPct) / 100.0); addFx(a, 140); }
                if (src.allyCritPct > 0) { a.critChance = Math.min(0.8, a.critChance + src.allyCritPct / 100.0); addFx(a, 9044); }
                if (src.allyDodgePct > 0) { a.dodgeChance = Math.min(0.6, a.dodgeChance + src.allyDodgePct / 100.0); addFx(a, 9037); }
                if (src.allyBlockPct > 0) { a.blockChance = Math.min(0.8, a.blockChance + src.allyBlockPct / 100.0); addFx(a, 282); }
                if (src.startAllAtkPct > 0) {
                    applyAtkBuff(a, src.startAllAtkPct, 2); // 第 2 回合开始时递减为 0，仅生效首回合
                    addFx(a, 9264);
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
        // 原始组合技表按“参与武将”各存一条（如五虎上将存 5 条），同一组合同一侧只应生效一次
        Set<String> applied = new HashSet<String>();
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
            // 去重键 = 组合技能 ID + 参与者的基础武将 ID 集合（与触发顺序/发起者无关）
            List<Integer> memberIds = new ArrayList<Integer>();
            for (int j = 0; j < participants.size(); j++) {
                memberIds.add(Integer.valueOf(heroBaseId(participants.get(j).shid)));
            }
            Collections.sort(memberIds);
            StringBuilder keySb = new StringBuilder(String.valueOf(skillId));
            for (int j = 0; j < memberIds.size(); j++) keySb.append(':').append(memberIds.get(j).intValue());
            String comboKey = keySb.toString();
            if (!applied.add(comboKey)) continue;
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

    private static void emitOneTimeBuff(JSONArray out, BUnit u, int val, int fx) throws Exception {
        if (out == null || u == null || fx <= 0) return;
        out.put(new JSONArray().put(u.pos).put(val).put(fx).put(-1).put(u.hp));
    }

    private static JSONArray applyRoundStartEffects(List<BUnit> atk, List<BUnit> def, int round) throws Exception {
        JSONArray out = new JSONArray();
        applySideRoundEffects(atk, round, out);
        applySideRoundEffects(def, round, out);
        return out;
    }

    private static boolean applyDeathEffects(BUnit dead, List<BUnit> allies) {
        if (!dead.revived && dead.reviveChance > 0 && RND.nextDouble() < dead.reviveChance) {
            dead.hp = Math.max(1, (int) (dead.maxhp * (dead.revivePct > 0 ? dead.revivePct : 10.0) / 100.0));
            dead.revived = true;
            dead.dotTurns = 0;
            dead.dotPct = 0.0;
            dead.stunTurns = 0;
            return true;
        }
        dead.hp = 0;
        if (dead.deathMoraleAll != 0) {
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a != dead && a.hp > 0) {
                    a.morale = clampInt(a.morale + dead.deathMoraleAll, 0, 100);
                }
            }
        }
        return false;
    }

    private static void applySideRoundEffects(List<BUnit> allies, int round, JSONArray out) throws Exception {
        for (int i = 0; i < allies.size(); i++) {
            BUnit u = allies.get(i);
            if (u.hp <= 0) continue;
            if (u.cleanseRound) {
                boolean hadDebuff = u.dotTurns > 0 || u.defDownTurns > 0 || u.stunTurns > 0
                        || u.atkDownTurns > 0 || u.suppressEvadeTurns > 0;
                u.dotTurns = 0;
                u.dotPct = 0.0;
                u.defDownPct = 0.0;
                u.defDownTurns = 0;
                u.stunTurns = 0;
                u.atkDownPct = 0.0;
                u.atkDownTurns = 0;
                u.suppressEvadeTurns = 0;
                if (hadDebuff) emitOneTimeBuff(out, u, 0, u.fxCleanse > 0 ? u.fxCleanse : 418);
            }
            if (u.atkBuffTurns > 0) {
                u.atkBuffTurns--;
                if (u.atkBuffTurns == 0 && u.atkBuffPct > 0) {
                    u.atkMul /= (1.0 + u.atkBuffPct);
                    u.atkBuffPct = 0.0;
                }
            }
            if (u.defBuffTurns > 0) {
                u.defBuffTurns--;
                if (u.defBuffTurns == 0 && u.defBuffFactor < 1.0) {
                    u.dmgTakenMul /= u.defBuffFactor;
                    u.defBuffFactor = 1.0;
                }
            }
            if (u.critBuffTurns > 0) {
                u.critBuffTurns--;
                if (u.critBuffTurns == 0 && u.critBuffAdd > 0) {
                    u.critChance = Math.max(0.0, u.critChance - u.critBuffAdd);
                    u.critBuffAdd = 0.0;
                }
            }
            if (u.dodgeBuffTurns > 0) {
                u.dodgeBuffTurns--;
                if (u.dodgeBuffTurns == 0 && u.dodgeBuffAdd > 0) {
                    u.dodgeChance = Math.max(0.0, u.dodgeChance - u.dodgeBuffAdd);
                    u.dodgeBuffAdd = 0.0;
                }
            }
            if (u.blockBuffTurns > 0) {
                u.blockBuffTurns--;
                if (u.blockBuffTurns == 0 && u.blockBuffAdd > 0) {
                    u.blockChance = Math.max(0.0, u.blockChance - u.blockBuffAdd);
                    u.blockBuffAdd = 0.0;
                }
            }
            if (u.defDownTurns > 0) {
                u.defDownTurns--;
                if (u.defDownTurns == 0) u.defDownPct = 0.0;
            }
            if (u.atkDownTurns > 0) {
                u.atkDownTurns--;
                if (u.atkDownTurns == 0) u.atkDownPct = 0.0;
            }
            if (u.suppressEvadeTurns > 0) u.suppressEvadeTurns--;
            if (u.ignoreDefTurns > 0) {
                u.ignoreDefTurns--;
                if (u.ignoreDefTurns == 0) u.ignoreDefPct = 0.0;
            }
            // 持续伤害：灼烧 / 中毒 / 流血
            if (u.dotTurns > 0 && u.dotPct > 0) {
                int dotDmg = Math.max(1, (int) (u.maxhp * u.dotPct / 100.0));
                u.hp = Math.max(0, u.hp - dotDmg);
                u.dotTurns--;
                if (u.dotTurns == 0) u.dotPct = 0.0;
                if (u.hp <= 0) applyDeathEffects(u, allies);
                out.put(new JSONArray().put(u.pos).put(-dotDmg).put(1).put(-2).put(u.hp));
                if (u.hp <= 0) continue;
            }
            if (u.hotTurns > 0 && u.hotPct > 0) {
                healUnit(u, (int) (u.maxhp * u.hotPct / 100.0), out, 1);
                u.hotTurns--;
                if (u.hotTurns == 0) u.hotPct = 0.0;
            }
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
                emitOneTimeBuff(out, u, u.moraleRoundAll, u.fxMoraleRound > 0 ? u.fxMoraleRound : 382);
            }
            if (u.moraleRoundSelf > 0) {
                u.morale = Math.min(100, u.morale + u.moraleRoundSelf);
                emitOneTimeBuff(out, u, u.moraleRoundSelf, u.fxMoraleRound > 0 ? u.fxMoraleRound : 382);
            }
            if (u.roundAtkPct > 0) {
                u.atkMul *= (1.0 + u.roundAtkPct / 100.0);
                emitOneTimeBuff(out, u, 0, u.fxRoundAtk > 0 ? u.fxRoundAtk : 9003);
            }
            if (u.roundDefPct > 0) {
                u.dmgTakenMul *= (1.0 - Math.min(60.0, u.roundDefPct) / 100.0);
                emitOneTimeBuff(out, u, 0, u.fxRoundDef > 0 ? u.fxRoundDef : 140);
            }
            if (u.roundCritPct > 0) {
                u.critChance = Math.min(0.8, u.critChance + u.roundCritPct / 100.0);
                emitOneTimeBuff(out, u, 0, u.fxRoundCrit > 0 ? u.fxRoundCrit : 9044);
            }
            if (u.roundBlockPct > 0) {
                u.blockChance = Math.min(0.8, u.blockChance + u.roundBlockPct / 100.0);
                emitOneTimeBuff(out, u, 0, u.fxRoundBlock > 0 ? u.fxRoundBlock : 282);
            }
            if (u.regenSelfPct > 0) {
                int fx = u.fxRegenSelf > 0 ? u.fxRegenSelf : 255;
                int before = u.hp;
                healUnit(u, (int) (u.maxhp * u.regenSelfPct / 100.0), out, fx);
                if (u.hp == before) emitOneTimeBuff(out, u, 0, fx);
            }
            if (u.regenAllyPct > 0 || u.regenAllPct > 0) {
                double pctV = Math.max(u.regenAllyPct, u.regenAllPct);
                int fx = (u.regenAllPct >= u.regenAllyPct && u.fxRegenAll > 0) ? u.fxRegenAll
                        : (u.fxRegenAlly > 0 ? u.fxRegenAlly : 255);
                boolean healed = false;
                for (int j = 0; j < allies.size(); j++) {
                    BUnit a = allies.get(j);
                    if (a.hp <= 0) continue;
                    int before = a.hp;
                    healUnit(a, (int) (a.maxhp * pctV / 100.0), out, fx);
                    if (a.hp > before) healed = true;
                }
                if (!healed) emitOneTimeBuff(out, u, 0, fx);
            }
            // 国色：每回合只恢复生命值最低的友军
            if (u.regenLowestAllyPct > 0) {
                int fx = u.fxRegenLowest > 0 ? u.fxRegenLowest : 9057;
                BUnit low = null;
                double best = 2.0;
                for (int j = 0; j < allies.size(); j++) {
                    BUnit a = allies.get(j);
                    if (a.hp <= 0) continue;
                    double p = a.maxhp <= 0 ? 0.0 : (double) a.hp / (double) a.maxhp;
                    if (low == null || p < best) { low = a; best = p; }
                }
                if (low != null) {
                    int before = low.hp;
                    healUnit(low, (int) (low.maxhp * u.regenLowestAllyPct / 100.0), out, fx);
                    if (low.hp == before) emitOneTimeBuff(out, u, 0, fx);
                }
            }
            // 王佐/固若金汤：每回合为自身及周围友军叠加攻/防/格挡/士气
            if (u.roundAllyAtkPct > 0 || u.roundAllyDefPct > 0 || u.roundAllyBlockPct > 0 || u.roundAllyMorale > 0) {
                if (u.roundAllyAtkPct > 0) emitOneTimeBuff(out, u, 0, u.fxRoundAllyAtk > 0 ? u.fxRoundAllyAtk : 9404);
                if (u.roundAllyDefPct > 0) emitOneTimeBuff(out, u, 0, u.fxRoundAllyDef > 0 ? u.fxRoundAllyDef : 9540);
                if (u.roundAllyBlockPct > 0) emitOneTimeBuff(out, u, 0, u.fxRoundAllyBlock > 0 ? u.fxRoundAllyBlock : 9541);
                if (u.roundAllyMorale > 0) emitOneTimeBuff(out, u, u.roundAllyMorale, u.fxRoundAllyMorale > 0 ? u.fxRoundAllyMorale : 9405);
                for (int j = 0; j < allies.size(); j++) {
                    BUnit a = allies.get(j);
                    if (a.hp <= 0) continue;
                    if (u.roundAllyAtkPct > 0) { a.atkMul *= (1.0 + u.roundAllyAtkPct / 100.0); addFx(a, 9404); }
                    if (u.roundAllyDefPct > 0) { a.dmgTakenMul *= (1.0 - Math.min(60.0, u.roundAllyDefPct) / 100.0); addFx(a, 9540); }
                    if (u.roundAllyBlockPct > 0) { a.blockChance = Math.min(0.8, a.blockChance + u.roundAllyBlockPct / 100.0); addFx(a, 9541); }
                    if (u.roundAllyMorale > 0) a.morale = Math.min(100, a.morale + u.roundAllyMorale);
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

    /**
     * 普攻/单体目标规则：
     * 1. 前排（1~3 号位）只要还有存活敌人，只能打前排，优先打正对列的前排，其次其他前排；
     * 2. 前排全灭后才允许打后排，优先打正对列的后排（同列），其次最近列；
     * 3. 最后回退到首个存活敌人。
     */
    private static BUnit pickOppositeTarget(BUnit actor, List<BUnit> list) {
        if (list == null) return null;
        int idx = actor == null ? 0 : posIndex(actor.pos);
        int col = idx > 0 ? (idx - 1) % 3 : 0;
        BUnit frontSame = null, frontOther = null;
        int bestFrontDist = 99;
        BUnit backSame = null, backOther = null;
        int bestBackDist = 99;
        for (int i = 0; i < list.size(); i++) {
            BUnit e = list.get(i);
            if (e == null || e.hp <= 0) continue;
            int j = posIndex(e.pos);
            if (j <= 0) continue;
            int ecol = (j - 1) % 3;
            int dist = Math.abs(ecol - col);
            if (j <= 3) {
                if (ecol == col && frontSame == null) frontSame = e;
                if (dist < bestFrontDist) {
                    bestFrontDist = dist;
                    frontOther = e;
                }
            } else {
                if (ecol == col && backSame == null) backSame = e;
                if (dist < bestBackDist) {
                    bestBackDist = dist;
                    backOther = e;
                }
            }
        }
        if (frontSame != null) return frontSame;
        if (frontOther != null) return frontOther;
        if (backSame != null) return backSame;
        if (backOther != null) return backOther;
        return firstAlive(list);
    }

    /** 后排技能目标：优先与施法者同列的后排，其次最近列的后排。 */
    private static BUnit pickBackRowTarget(BUnit actor, List<BUnit> alive) {
        if (alive == null) return null;
        int idx = actor == null ? 0 : posIndex(actor.pos);
        int col = idx > 0 ? (idx - 1) % 3 : 0;
        BUnit nearest = null;
        int best = 99;
        for (int i = 0; i < alive.size(); i++) {
            BUnit e = alive.get(i);
            if (e == null || e.hp <= 0) continue;
            int j = posIndex(e.pos);
            if (j <= 3) continue;
            int ecol = (j - 1) % 3;
            if (ecol == col) return e;
            int dist = Math.abs(ecol - col);
            if (dist < best) {
                best = dist;
                nearest = e;
            }
        }
        return nearest;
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

    private static final int[] HEAL_SKILL_IDS = {185, 187, 506, 510, 511, 521, 565, 573, 576, 593, 594, 597};

    private static boolean isHealSkill(JSONObject meta, int skillId) {
        // 纯治疗/回复技能：只作用于己方，绝不能命中敌方
        for (int i = 0; i < HEAL_SKILL_IDS.length; i++) {
            if (HEAL_SKILL_IDS[i] == skillId) return true;
        }
        if (meta == null) return false;
        String r = meta.optString("remark", "");
        boolean heal = r.contains("恢复") || r.contains("治疗") || r.contains("回复");
        boolean enemy = r.contains("敌方") || r.contains("敌军") || r.contains("对敌") || r.contains("敌人");
        return heal && !enemy;
    }

    private static boolean isHealSkill(JSONObject meta) {
        return meta != null && isHealSkill(meta, meta.optInt("skillId", 0));
    }

    private static List<BUnit> skillTargets(BUnit actor, List<BUnit> enemies, String remark, int prop) {
        List<BUnit> alive = new ArrayList<BUnit>();
        for (int i = 0; i < enemies.size(); i++) if (enemies.get(i).hp > 0) alive.add(enemies.get(i));
        List<BUnit> out = new ArrayList<BUnit>();
        if (alive.isEmpty()) return out;
        String r = remark == null ? "" : remark;
        int actorIdx = actor == null ? 0 : posIndex(actor.pos);
        int actorCol = actorIdx > 0 ? (actorIdx - 1) % 3 : 0;
        boolean isAll = r.contains("全体") || r.contains("全军") || r.contains("所有敌人")
                || r.contains("敌方全体") || r.contains("敌方全军");
        boolean isBack = r.contains("后方") || r.contains("后排");

        // 后排技能（弓箭手等）：优先攻击敌方后排；后排全灭时才回退到前排/普通规则
        if (isBack) {
            if (isAll || r.contains("横排") || r.contains("所有")) {
                for (int i = 0; i < alive.size(); i++) {
                    BUnit e = alive.get(i);
                    int j = posIndex(e.pos);
                    if (j >= 4) out.add(e);
                }
                if (!out.isEmpty()) return out;
                out.addAll(alive);
                return out;
            }
            BUnit bt = pickBackRowTarget(actor, alive);
            if (bt != null) {
                out.add(bt);
                return out;
            }
            BUnit fb = pickOppositeTarget(actor, alive);
            if (fb != null) out.add(fb);
            return out;
        }

        if (isAll) {
            out.addAll(alive);
            return out;
        }

        if (r.contains("随机")) {
            int n = 1;
            if (r.contains("五名") || r.contains("5名")) n = 5;
            else if (r.contains("四名") || r.contains("4名")) n = 4;
            else if (r.contains("三名") || r.contains("3名")) n = 3;
            else if (r.contains("两名") || r.contains("2名")) n = 2;
            List<BUnit> pool = new ArrayList<BUnit>(alive);
            while (out.size() < n && !pool.isEmpty()) out.add(pool.remove(RND.nextInt(pool.size())));
            return out;
        }

        // 生命百分比最低 / 生命值最低
        if (r.contains("生命百分比最低") || r.contains("生命值百分比最低") || r.contains("血量百分比最低")) {
            BUnit best = null;
            double bestPct = 2.0;
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                double p = e.maxhp <= 0 ? 0.0 : (double) e.hp / (double) e.maxhp;
                if (best == null || p < bestPct) {
                    best = e;
                    bestPct = p;
                }
            }
            if (best != null) out.add(best);
            return out;
        }
        if (r.contains("生命值最低") || r.contains("生命最低") || r.contains("血量最低")) {
            BUnit best = null;
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                if (best == null || e.hp < best.hp) best = e;
            }
            if (best != null) out.add(best);
            return out;
        }

        // 一排 / 前排：优先敌方前排（1~3 号位），前排全灭后才打后排
        if (r.contains("前排") || r.contains("一排") || r.contains("横排") || prop == 2) {
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                int j = posIndex(e.pos);
                if (j > 0 && j <= 3) out.add(e);
            }
            if (!out.isEmpty()) return out;
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                int j = posIndex(e.pos);
                if (j >= 4) out.add(e);
            }
            if (!out.isEmpty()) return out;
        }

        // 一列：与施法者同列（含前后排）
        if (r.contains("一列") || prop == 4) {
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                int j = posIndex(e.pos);
                if (j > 0 && (j - 1) % 3 == actorCol) out.add(e);
            }
            if (!out.isEmpty()) return out;
            // 同列全灭：找最近的列
            int bestDist = 99;
            BUnit nearest = null;
            for (int i = 0; i < alive.size(); i++) {
                BUnit e = alive.get(i);
                int j = posIndex(e.pos);
                if (j <= 0) continue;
                int d = Math.abs(((j - 1) % 3) - actorCol);
                if (d < bestDist) {
                    bestDist = d;
                    nearest = e;
                }
            }
            if (nearest != null) {
                int nc = (posIndex(nearest.pos) - 1) % 3;
                for (int i = 0; i < alive.size(); i++) {
                    BUnit e = alive.get(i);
                    int j = posIndex(e.pos);
                    if (j > 0 && (j - 1) % 3 == nc) out.add(e);
                }
                return out;
            }
        }

        if (prop == 8) {
            out.addAll(alive);
            return out;
        }

        // 普通单体：前排优先，正对列优先；前排全灭后才打后排正对位置
        BUnit t = pickOppositeTarget(actor, alive);
        if (t != null) out.add(t);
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

    /** 主动技能倍率：优先读取描述中的显式百分比，否则按实际目标类型/数量读取。 */
    private static double skillMultiplier(JSONObject meta, int skillId, String remark, int prop, int targetCount) {
        String r = remark == null ? "" : remark;
        double explicit = pct(r, "造成(\\d+(?:\\.\\d+)?)%伤害");
        if (explicit > 0) return Math.max(0.5, Math.min(5.0, explicit / 100.0));
        if (prop == 8 || r.contains("全体") || r.contains("全军") || r.contains("所有敌人")) return 1.15;
        if (prop == 2 || prop == 4) return 1.35;
        if (r.contains("随机")) {
            int n = targetCount > 0 ? targetCount : 1;
            if (n >= 5) return 1.12;
            if (n == 4) return 1.22;
            if (n == 3) return 1.35;
            if (n == 2) return 1.45;
            return 1.3;
        }
        return 1.65;
    }

    /** 攻守统一的基础伤害公式（不再对玩家额外 +150 / 1.9~2.5 倾斜）。 */
    private static int rollDamage(BUnit actor, BUnit target, boolean isSkill, double skillMul) {
        double base = (actor.atk + actor.flatAtk) * actor.atkMul * (1.6 + RND.nextDouble() * 0.5) + 80.0;
        if (isSkill && skillMul > 0) base *= skillMul;
        base *= actor.dmgMul * actor.nextDmgMul;
        if (actor.atkDownTurns > 0 && actor.atkDownPct > 0) base *= (1.0 - Math.min(0.9, actor.atkDownPct));
        if (target != null) {
            double taken = target.dmgTakenMul;
            // 无视防御：抵消目标由防御类被动提供的减伤比例（锦帆常驻 / 飞龙在天·人王传承临时）
            double igPct = Math.max(actor.permIgnoreDefPct, actor.ignoreDefTurns > 0 ? actor.ignoreDefPct : 0.0);
            if (igPct > 0 && taken < 1.0) {
                taken = 1.0 - (1.0 - taken) * (1.0 - Math.min(0.9, igPct));
            }
            base *= taken;
            base *= (1.0 + target.defDownPct + target.permDefDownPct);
            if (actor.wusheng) {
                double ta = (target.atk + target.flatAtk) * target.atkMul;
                double aa = (actor.atk + actor.flatAtk) * actor.atkMul;
                if (ta < aa) base *= (1.0 + actor.wushengPct / 100.0);
            }
        }
        return Math.max(1, (int) base);
    }

    private static double procChance(String remark, double fallback) {
        if (remark == null) return fallback;
        double c = pct(remark, "有(\\d+(?:\\.\\d+)?)%(?:的)?(?:概率|机率|几率)", "(\\d+(?:\\.\\d+)?)%\\s*(?:概率|机率|几率)");
        if (c > 0) return Math.min(1.0, c / 100.0);
        if (remark.contains("100%")) return 1.0;
        if (remark.contains("更高概率") || remark.contains("高概率")) return 0.7;
        if (remark.contains("小概率")) return 0.25;
        return fallback;
    }

    /** 读取主动技能描述中某个属性的百分比（兼容“提升自身20%概率暴击”“提升自身防御25%”“提升全军10%暴击、10%攻击”等写法）。 */
    private static double parseStatBuffPct(String remark, String statRegex) {
        if (remark == null) return 0.0;
        String s = "(?:" + statRegex + ")";
        return pct(remark,
                "(?:提升|提高|增加)[^，。；]{0,14}?(\\d+(?:\\.\\d+)?)%(?:的)?(?:概率|几率|机率)?\\s*" + s,
                s + "(?:力)?(?:提升|提高|增加)?\\s*(\\d+(?:\\.\\d+)?)%",
                "(\\d+(?:\\.\\d+)?)%(?:的)?(?:概率|几率|机率)?\\s*" + s);
    }

    private static void applyAtkBuff(BUnit a, double pctVal, int turns) {
        if (a.hp <= 0 || pctVal <= 0) return;
        if (a.atkBuffTurns == 0) {
            a.atkMul *= (1.0 + pctVal / 100.0);
            a.atkBuffPct = pctVal / 100.0;
        }
        a.atkBuffTurns = Math.max(a.atkBuffTurns, turns);
    }

    private static void applyDefBuff(BUnit a, double pctVal, int turns) {
        if (a.hp <= 0 || pctVal <= 0) return;
        double f = 1.0 - Math.min(60.0, pctVal) / 100.0;
        if (a.defBuffTurns == 0) {
            a.dmgTakenMul *= f;
            a.defBuffFactor = f;
        }
        a.defBuffTurns = Math.max(a.defBuffTurns, turns);
    }

    private static void applyCritBuff(BUnit a, double pctVal, int turns) {
        if (a.hp <= 0 || pctVal <= 0) return;
        double add = pctVal / 100.0;
        a.critChance = Math.min(0.8, a.critChance + add);
        a.critBuffAdd += add;
        a.critBuffTurns = Math.max(a.critBuffTurns, turns);
    }

    private static void applyDodgeBuff(BUnit a, double pctVal, int turns) {
        if (a.hp <= 0 || pctVal <= 0) return;
        double add = pctVal / 100.0;
        a.dodgeChance = Math.min(0.8, a.dodgeChance + add);
        a.dodgeBuffAdd += add;
        a.dodgeBuffTurns = Math.max(a.dodgeBuffTurns, turns);
    }

    private static void applyBlockBuff(BUnit a, double pctVal, int turns) {
        if (a.hp <= 0 || pctVal <= 0) return;
        double add = pctVal / 100.0;
        a.blockChance = Math.min(0.8, a.blockChance + add);
        a.blockBuffAdd += add;
        a.blockBuffTurns = Math.max(a.blockBuffTurns, turns);
    }

    /** 主动技能命中后的控制/持续伤害/减防/减士气。 */
    private static void applyActiveTargetEffects(BUnit actor, BUnit t, String remark, JSONArray buffs) {
        if (t == null || t.hp <= 0 || remark == null || remark.length() == 0) return;
        if (remark.contains("眩晕") || remark.contains("晕眩")) {
            if (RND.nextDouble() < procChance(remark, 0.5)) {
                int turns = parseTurns(remark);
                t.stunTurns = Math.max(t.stunTurns, turns);
                buffs.put(new JSONArray().put(t.pos).put(0).put(236).put(turns).put(t.hp));
            }
        }
        if (remark.contains("中毒") || remark.contains("灼烧") || remark.contains("流血")) {
            double p = pct(remark, "每回合降低(\\d+(?:\\.\\d+)?)%(?:的)?(?:生命|血量)");
            if (p <= 0) p = remark.contains("灼烧") ? 8.0 : 5.0;
            int turns = parseTurns(remark);
            if (remark.contains("中毒") && turns <= 1 && !remark.contains("回合")) turns = 3;
            if (remark.contains("灼烧") && !remark.contains("回合")) turns = 2;
            double dotChance = (remark.contains("概率") || remark.contains("机率") || remark.contains("几率"))
                    ? procChance(remark, 0.5) : 1.0;
            if (RND.nextDouble() < dotChance) {
                t.dotPct = Math.max(t.dotPct, p);
                t.dotTurns = Math.max(t.dotTurns, turns);
            }
        }
        if (remark.contains("降低") && remark.contains("防御")) {
            double dp = pct(remark, "(\\d+(?:\\.\\d+)?)%(?:的)?防御");
            if (dp > 0) {
                t.defDownPct = Math.max(t.defDownPct, Math.min(0.8, dp / 100.0));
                t.defDownTurns = Math.max(t.defDownTurns, parseTurns(remark) + 1);
            }
        }
        if ((remark.contains("降低") || remark.contains("减少")) && remark.contains("士气")) {
            double drain = pct(remark, "(?:降低|减少)(?:所有目标|全部目标|目标|敌军|敌方)?(\\d+)点士气");
            if (drain > 0) t.morale = Math.max(0, t.morale - (int) drain);
        }
        // 贯穿射击：降低目标攻击力
        if ((remark.contains("降低") || remark.contains("减少")) && remark.contains("攻击") && !remark.contains("攻击力比自身低")) {
            double ap = pct(remark, "(\\d+(?:\\.\\d+)?)%(?:的)?攻击");
            if (ap > 0) {
                t.atkDownPct = Math.max(t.atkDownPct, Math.min(0.8, ap / 100.0));
                t.atkDownTurns = Math.max(t.atkDownTurns, parseTurns(remark) + 1);
            }
        }
        // 杀意箭：令目标本回合闪躲、格挡概率降低为 1%
        if (remark.contains("闪躲") && remark.contains("格挡") && remark.contains("降低为1%")) {
            t.suppressEvadeTurns = Math.max(t.suppressEvadeTurns, 1);
        }
    }

    /** 主动技能附带的自身/全军增益与自身回血、回士气（含击杀条件士气）。 */
    private static void applyActiveSelfEffects(BUnit actor, List<BUnit> allies, String remark, JSONArray atl) throws Exception {
        if (remark == null || remark.length() == 0) return;
        int turns = parseTurns(remark) + 1;
        boolean selfMention = remark.contains("自身");
        boolean allMention = remark.contains("全军") || remark.contains("所有友军") || remark.contains("除自身外");
        boolean hasBuff = remark.contains("提升") || remark.contains("提高") || remark.contains("增加");
        if ((selfMention || allMention) && (remark.contains("持续") || remark.contains("回合")) && hasBuff) {
            double atkP = parseStatBuffPct(remark, "攻击");
            double defP = parseStatBuffPct(remark, "防御");
            double critP = parseStatBuffPct(remark, "暴击|爆击");
            double dodgeP = parseStatBuffPct(remark, "闪躲|闪避");
            double blockP = parseStatBuffPct(remark, "格挡");
            if (allMention) {
                for (int i = 0; i < allies.size(); i++) {
                    BUnit a = allies.get(i);
                    if (a.hp <= 0) continue;
                    applyAtkBuff(a, atkP, turns);
                    applyDefBuff(a, defP, turns);
                    applyCritBuff(a, critP, turns);
                    applyDodgeBuff(a, dodgeP, turns);
                    applyBlockBuff(a, blockP, turns);
                }
            } else {
                applyAtkBuff(actor, atkP, turns);
                applyDefBuff(actor, defP, turns);
                applyCritBuff(actor, critP, turns);
                applyDodgeBuff(actor, dodgeP, turns);
                applyBlockBuff(actor, blockP, turns);
            }
        }
        // 士气：处理“恢复/回复自身X点士气”“士气增加X”以及“若击杀则恢复/提升X士气”
        boolean killCond = remark.contains("若成功击杀") || remark.contains("如击杀");
        if (killCond) {
            double baseMv = 0.0, killMv = 0.0;
            if (remark.contains("如击杀")) {
                baseMv = pct(remark, "恢复自身(\\d+)点?士气");
                killMv = pct(remark, "如击杀[^。]*?(?:恢复|提升)(\\d+)点?士气");
            } else {
                killMv = pct(remark, "(?:恢复自身|回复自身)(\\d+)点?士气",
                        "自身(?:提升|恢复|增加)(\\d+)点?士气", "(?:提升|恢复)(\\d+)点?士气");
            }
            double gain = actor.lastActionKills > 0 ? killMv : baseMv;
            if (gain > 0) actor.morale = Math.min(100, actor.morale + (int) gain);
        } else if (remark.contains("士气") && (remark.contains("恢复自身") || remark.contains("回复自身")
                || remark.contains("自身士气增加") || remark.contains("自身提升"))) {
            double mv = pct(remark, "(?:恢复自身|回复自身)(\\d+)点?士气", "恢复自身士气(?:增加)?(\\d+)",
                    "(?:提升|增加)(\\d+)点?士气");
            if (mv > 0) actor.morale = Math.min(100, actor.morale + (int) mv);
        }
        // 飞龙在天：其后 N 回合攻击无视目标防御
        if (remark.contains("无视目标防御")) {
            int igTurns = parseTurns(remark) + 1;
            actor.ignoreDefPct = Math.max(actor.ignoreDefPct, 1.0);
            actor.ignoreDefTurns = Math.max(actor.ignoreDefTurns, igTurns);
        }
        if ((remark.contains("恢复自身") || remark.contains("回复自身")) && (remark.contains("血量") || remark.contains("生命"))) {
            double hpv = pct(remark, "(?:恢复|回复)自身(\\d+(?:\\.\\d+)?)%(?:血量|生命)");
            if (hpv > 0 && actor.hp > 0) {
                int heal = Math.min((int) (actor.maxhp * hpv / 100.0), Math.max(0, actor.maxhp - actor.hp));
                if (heal > 0) {
                    actor.hp += heal;
                    if (atl.length() > 0) {
                        JSONArray last = atl.optJSONArray(atl.length() - 1);
                        if (last != null) {
                            JSONArray bf = last.optJSONArray(2);
                            if (bf != null) bf.put(new JSONArray().put(actor.pos).put(heal).put(184).put(-2).put(actor.hp));
                        }
                    }
                }
            }
        }
    }

    /** 普通攻击命中后的被动触发：灼烧/中毒/眩晕、减士气、减防、叠攻防暴击、回血等。 */
    private static void applyNormalHitProcs(BUnit actor, BUnit t, JSONArray buffs) {
        if (actor.dotProcChance > 0 && t.hp > 0 && RND.nextDouble() < actor.dotProcChance) {
            t.dotPct = Math.max(t.dotPct, actor.dotProcPct > 0 ? actor.dotProcPct : 5.0);
            t.dotTurns = Math.max(t.dotTurns, actor.dotProcTurns > 0 ? actor.dotProcTurns : 1);
            buffs.put(new JSONArray().put(t.pos).put(0).put(1).put(t.dotTurns).put(t.hp));
        }
        if (actor.stunProcChance > 0 && t.hp > 0 && RND.nextInt(100) < actor.stunProcChance) {
            int turns = Math.max(1, actor.stunProcTurns);
            t.stunTurns = Math.max(t.stunTurns, turns);
            buffs.put(new JSONArray().put(t.pos).put(0).put(236).put(turns).put(t.hp));
        }
        if (actor.moraleDrainProcChance > 0 && t.hp > 0 && RND.nextDouble() < actor.moraleDrainProcChance) {
            if (actor.moraleDrainProc > 0) t.morale = Math.max(0, t.morale - actor.moraleDrainProc);
            if (actor.selfMoraleProc > 0) actor.morale = Math.min(100, actor.morale + actor.selfMoraleProc);
        }
        if (actor.defDownProcChance > 0 && t.hp > 0 && RND.nextDouble() < actor.defDownProcChance) {
            t.permDefDownPct = Math.min(0.8, t.permDefDownPct + actor.defDownProcPct);
        }
        if (actor.selfDefProcChance > 0 && RND.nextDouble() < actor.selfDefProcChance) {
            applyDefBuff(actor, actor.selfDefProcAdd, Math.max(2, actor.selfDefProcTurns + 1));
        }
        if (actor.selfDefStackChance > 0 && RND.nextDouble() < actor.selfDefStackChance) {
            actor.dmgTakenMul *= (1.0 - Math.min(50.0, actor.selfDefStackAdd) / 100.0);
        }
        if (actor.selfAtkStackChance > 0 && RND.nextDouble() < actor.selfAtkStackChance) {
            actor.atkMul *= (1.0 + actor.selfAtkStackAdd / 100.0);
        }
        if (actor.selfCritProcChance > 0 && RND.nextDouble() < actor.selfCritProcChance) {
            applyCritBuff(actor, actor.selfCritProcAdd, Math.max(2, actor.selfCritProcTurns + 1));
            buffs.put(new JSONArray().put(actor.pos).put(0).put(9044).put(Math.max(1, actor.selfCritProcTurns)).put(actor.hp));
        }
        if (actor.healProcChance > 0 && actor.hp > 0 && RND.nextDouble() < actor.healProcChance) {
            int heal = Math.min((int) (actor.maxhp * actor.healProcPct / 100.0), Math.max(0, actor.maxhp - actor.hp));
            if (heal > 0) {
                actor.hp += heal;
                buffs.put(new JSONArray().put(actor.pos).put(heal).put(184).put(-2).put(actor.hp));
            }
        }
    }

    /** 6 格站位中“目标周围”的相邻格：同排左右相邻 + 同列另一排。 */
    private static boolean isAdjacentPos(BUnit a, BUnit b) {
        int ia = posIndex(a.pos), ib = posIndex(b.pos);
        if (ia <= 0 || ib <= 0) return false;
        int ca = (ia - 1) % 3, cb = (ib - 1) % 3;
        boolean fa = ia <= 3, fb = ib <= 3;
        return (fa == fb && Math.abs(ca - cb) == 1) || (ca == cb && fa != fb);
    }

    private static void addDamageAction(JSONArray atl, BUnit actor, int skillId, List<BUnit> targets,
                                        boolean isSkill, double skillMul, String remark,
                                        List<BUnit> atk, List<BUnit> def) throws Exception {
        JSONArray defs = new JSONArray();
        JSONArray buffs = new JSONArray();
        boolean drained = false;
        // 卧龙等“吸取士气”只作用于普通攻击，主动技能不再误触发
        boolean drainOnAction = actor.drainMorale && !isSkill;
        actor.lastActionKills = 0;
        int[] primaryDmg = new int[targets.size()];
        for (int i = 0; i < targets.size(); i++) {
            BUnit t = targets.get(i);
            boolean hit = true;
            double dodge = Math.max(0.0, t.dodgeChance - actor.hitChance);
            if (t.suppressEvadeTurns > 0) dodge = Math.min(dodge, 0.01);
            if (!isSkill && dodge > 0 && RND.nextDouble() < dodge) hit = false;
            if (!hit) {
                defs.put(new JSONArray().put(t.pos).put(0).put(1).put(0));
                if (t.hp > 0 && !drainOnAction && !actor.noTargetMorale) t.morale = Math.min(100, t.morale + 25);
                continue;
            }
            int dmg = rollDamage(actor, t, isSkill, skillMul);
            int critFlag = 1;
            double block = Math.max(0.0, t.blockChance - actor.breakChance);
            if (t.suppressEvadeTurns > 0) block = Math.min(block, 0.01);
            double crit = Math.max(0.0, actor.critChance - t.critResist);
            if (block > 0 && RND.nextDouble() < block) {
                dmg = Math.max(1, dmg / 2);
                critFlag = 3;
            } else if (crit > 0 && RND.nextDouble() < crit) {
                dmg = Math.max(1, dmg * 3 / 2);
                critFlag = 2;
            }
            if (dmg > t.hp) dmg = t.hp;
            t.hp = Math.max(0, t.hp - dmg);
            primaryDmg[i] = dmg;
            if (!isSkill && actor.lifestealPct > 0 && dmg > 0) {
                int heal = Math.max(1, (int) (dmg * actor.lifestealPct / 100.0));
                actor.hp = Math.min(actor.maxhp, actor.hp + heal);
            }
            // 受击/吸取士气先结算，再结算主动技能减士气与普攻触发类减士气，避免减士气被 +25 覆盖
            if (t.hp > 0) {
                if (drainOnAction) {
                    int take = Math.min(25, t.morale);
                    if (take > 0) {
                        t.morale = Math.max(0, t.morale - take);
                        if (!drained) {
                            drained = true;
                            actor.morale = Math.min(100, actor.morale + take);
                            // 一次性特效：自身“士气提升”、目标“士气下降”，让卧龙被动在战报中可见
                            buffs.put(new JSONArray().put(actor.pos).put(0).put(382).put(-1).put(actor.hp));
                            buffs.put(new JSONArray().put(t.pos).put(0).put(244).put(-1).put(t.hp));
                        }
                    }
                } else if (!actor.noTargetMorale) {
                    t.morale = Math.min(100, t.morale + 25);
                }
            }
            if (isSkill) {
                applyActiveTargetEffects(actor, t, remark, buffs);
            } else if (actor.permDefDownPct > 0 && t.hp > 0) {
                t.permDefDownPct = Math.min(0.8, t.permDefDownPct + actor.permDefDownPct);
            }
            if (!isSkill && t.hp > 0) applyNormalHitProcs(actor, t, buffs);
            int counter = 0;
            if (t.hp > 0 && t.career != 4) {
                double effCounter = Math.max(0.0, t.counterChance - actor.hideChance);
                if (effCounter > 0 && RND.nextDouble() < effCounter) {
                    counter = Math.max(1, (int) ((t.atk + t.flatAtk) * t.atkMul * (1.1 + RND.nextDouble() * 0.3) + 30.0));
                    counter = (int) (counter * actor.dmgTakenMul);
                    actor.hp = Math.max(0, actor.hp - counter);
                }
            }
            if (t.hp <= 0) {
                List<BUnit> tAllies = t.isAtk ? atk : def;
                boolean alive = applyDeathEffects(t, tAllies);
                if (alive) t.hp = Math.max(1, t.hp);
                else actor.lastActionKills++;
            }
            if (actor.hp <= 0) {
                List<BUnit> aAllies = actor.isAtk ? atk : def;
                applyDeathEffects(actor, aAllies);
            }
            defs.put(new JSONArray().put(t.pos).put(1).put(critFlag).put(counter));
            buffs.put(new JSONArray().put(t.pos).put(-dmg).put(1).put(-2).put(t.hp));
        }
        // 威震八方：目标周围受到 50% 技能伤害
        if (isSkill && remark != null && remark.contains("溅射")) {
            List<BUnit> splashed = new ArrayList<BUnit>();
            for (int i = 0; i < targets.size(); i++) {
                BUnit primary = targets.get(i);
                if (primaryDmg[i] <= 0) continue;
                List<BUnit> pool = primary.isAtk ? atk : def;
                int splash = Math.max(1, primaryDmg[i] / 2);
                for (int j = 0; j < pool.size(); j++) {
                    BUnit e = pool.get(j);
                    if (e == null || e.hp <= 0 || e == primary) continue;
                    if (targets.contains(e) || splashed.contains(e)) continue;
                    if (!isAdjacentPos(primary, e)) continue;
                    int real = Math.min(splash, e.hp);
                    e.hp = Math.max(0, e.hp - real);
                    if (e.hp <= 0) {
                        boolean alive = applyDeathEffects(e, pool);
                        if (alive) e.hp = Math.max(1, e.hp);
                        else actor.lastActionKills++;
                    }
                    splashed.add(e);
                    defs.put(new JSONArray().put(e.pos).put(1).put(1).put(0));
                    buffs.put(new JSONArray().put(e.pos).put(-real).put(1).put(-2).put(e.hp));
                }
            }
        }
        // 人王传承：任何攻击后 50% 概率使下回合无视敌军 X% 防御
        if (actor.ignoreDefProcChance > 0 && actor.ignoreDefProcPct > 0 && actor.hp > 0
                && RND.nextDouble() < actor.ignoreDefProcChance) {
            actor.ignoreDefPct = Math.max(actor.ignoreDefPct, actor.ignoreDefProcPct / 100.0);
            actor.ignoreDefTurns = Math.max(actor.ignoreDefTurns, 2);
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

    /**
     * 治疗技能战报：defs 必须为空（客户端把 defs 当作“被攻击目标”播放受击动画），
     * 回血全部通过正数 buff 作用在己方棋子身上，保证治疗只给己方回血、不会攻击敌方。
     */
    /** 治疗 buff 在 skill_effect_list 中对应的恢复生命效果 ID（effectId=4）。 */
    private static int healEffectId(int skillId) {
        switch (skillId) {
            case 185: return 249;
            case 187: return 251;
            case 506: return 9088;
            case 510: return 9098;
            case 511: return 9100;
            case 521: return 9119;
            case 565: return 9371;
            case 573: return 9553;
            case 576: return 9548;
            case 593: return 9584;
            case 594: return 9587;
            case 597: return 9611;
            default: return 184; // 10002 医者普通攻击 / 恢复生命
        }
    }

    private static void addHealAction(JSONArray atl, BUnit actor, int skillId, List<BUnit> targets,
                                      List<BUnit> allies, List<BUnit> atk, List<BUnit> def,
                                      String remark) throws Exception {
        int heal = Math.max(1, (int) (actor.atk * 1.6 + actor.lv * 22 + 120));
        int effId = healEffectId(skillId);
        // 目标写己方治疗对象（命中=1 且不暴击/格挡/反击）：客户端会播放医者/技能出手动画与治疗特效，
        // 但不会把治疗目标当作敌方受击；回血仍通过正数 buff 落在己方目标上。
        JSONArray defs = new JSONArray();
        JSONArray buffs = new JSONArray();
        for (int i = 0; i < targets.size(); i++) {
            BUnit t = targets.get(i);
            if (t.hp <= 0) continue;
            defs.put(new JSONArray().put(t.pos).put(1).put(0).put(0));
            int actual = Math.min(heal, Math.max(0, t.maxhp - t.hp));
            t.hp += actual;
            if (actual > 0) {
                buffs.put(new JSONArray().put(t.pos).put(actual).put(effId).put(-2).put(t.hp));
            }
            // 回春诀：附带每回合恢复 5%/8% 生命，持续 3 回合
            if (skillId == 511 || skillId == 594) {
                t.hotTurns = 3;
                t.hotPct = skillId == 594 ? 8.0 : 5.0;
            }
            // 仲景之术：目标防御提升 20%，持续 2 回合
            if (skillId == 506 || skillId == 576) {
                if (t.defBuffTurns == 0) {
                    t.dmgTakenMul *= 0.8;
                    t.defBuffFactor = 0.8;
                }
                t.defBuffTurns = 3;
            }
        }
        // 仁义：周围友军格挡 +8%/10%，持续 2/3 回合
        if (skillId == 565 || skillId == 597) {
            double bp = skillId == 597 ? 10.0 : 8.0;
            int bturns = parseTurns(remark) + 1;
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a.hp > 0) applyBlockBuff(a, bp, bturns);
            }
        }
        // 曼舞：除自身外所有己方友军 +25 士气
        if (skillId == 510 || skillId == 593) {
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a.hp > 0 && a != actor) a.morale = Math.min(100, a.morale + 25);
            }
        }
        // 续命诀：全军攻击提升 25%，持续 1 回合
        if (skillId == 521 || skillId == 573) {
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a.hp <= 0) continue;
                if (a.atkBuffTurns == 0) {
                    a.atkMul *= 1.25;
                    a.atkBuffPct = 0.25;
                }
                a.atkBuffTurns = 2;
            }
        }
        actor.morale = 0;
        // 天香：治疗（含技能治疗）后自身额外获得士气
        if (actor.afterHealSelfMorale > 0 && actor.hp > 0) {
            actor.morale = Math.min(100, (int) actor.afterHealSelfMorale);
        }
        JSONArray act = new JSONArray();
        act.put(new JSONArray().put(actor.pos).put(actor.hp).put(skillId));
        act.put(defs);
        act.put(buffs);
        act.put(moraleMap(atk, def));
        atl.put(act);
    }

    private static void addMedicNormalHeal(JSONArray atl, BUnit actor, BUnit target, List<BUnit> enemies,
                                           List<BUnit> atk, List<BUnit> def) throws Exception {
        int heal = Math.max(1, (int) (actor.atk * 1.0 + actor.lv * 15 + 80));
        // 10002 = 普通攻击(医者)，客户端走医者普攻的出手动画（heroDoctorShake）
        JSONArray defs = new JSONArray();
        defs.put(new JSONArray().put(target.pos).put(1).put(0).put(0));
        JSONArray buffs = new JSONArray();
        int actual = Math.min(heal, Math.max(0, target.maxhp - target.hp));
        target.hp += actual;
        if (actual > 0) {
            buffs.put(new JSONArray().put(target.pos).put(actual).put(184).put(-2).put(target.hp));
        }
        // 医者普通治疗同样积攒士气，攒满后释放治疗技能
        if (!actor.noMoraleGain) {
            actor.morale = Math.min(100, actor.morale + 25 + actor.moraleExtra);
        }
        // 天香：普通治疗后自身额外士气
        if (actor.afterHealSelfMorale > 0 && actor.hp > 0) {
            actor.morale = Math.min(100, actor.morale + (int) actor.afterHealSelfMorale);
        }
        // 归心：普通治疗有概率提升治疗目标士气
        if (actor.healProcAllyMoraleChance > 0 && actor.healProcAllyMorale > 0
                && RND.nextDouble() < actor.healProcAllyMoraleChance) {
            target.morale = Math.min(100, target.morale + actor.healProcAllyMorale);
        }
        // 美人计：每次普通治疗有概率使敌方随机单体眩晕 1 回合
        if (actor.healProcStunChance > 0 && RND.nextDouble() < actor.healProcStunChance) {
            List<BUnit> alive = new ArrayList<BUnit>();
            for (int i = 0; i < enemies.size(); i++) if (enemies.get(i).hp > 0) alive.add(enemies.get(i));
            if (!alive.isEmpty()) {
                BUnit e = alive.get(RND.nextInt(alive.size()));
                e.stunTurns = Math.max(e.stunTurns, 1);
                buffs.put(new JSONArray().put(e.pos).put(0).put(236).put(1).put(e.hp));
            }
        }
        JSONArray act = new JSONArray();
        act.put(new JSONArray().put(actor.pos).put(actor.hp).put(10002));
        act.put(defs);
        act.put(buffs);
        act.put(moraleMap(atk, def));
        atl.put(act);
    }

    /** 行动后被动：联姻/洛神回复、诗词歌赋给友军加士气。 */
    private static void applyAfterActionPassives(BUnit actor, List<BUnit> allies, JSONArray atl, boolean normalAtk) throws Exception {
        if (actor.hp <= 0 || atl.length() == 0) return;
        JSONArray last = atl.optJSONArray(atl.length() - 1);
        if (last == null) return;
        JSONArray buffs = last.optJSONArray(2);
        if (buffs == null) { buffs = new JSONArray(); last.put(2, buffs); }
        if (actor.afterActionHealLowestPct > 0) {
            BUnit low = null;
            double best = 2.0;
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a.hp <= 0) continue;
                double p = a.maxhp <= 0 ? 0.0 : (double) a.hp / (double) a.maxhp;
                if (low == null || p < best) { low = a; best = p; }
            }
            if (low != null) healUnit(low, (int) (low.maxhp * actor.afterActionHealLowestPct / 100.0), buffs, 9011);
        }
        if (actor.afterActionRegenAllyPct > 0) {
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a.hp > 0) healUnit(a, (int) (a.maxhp * actor.afterActionRegenAllyPct / 100.0), buffs, 9042);
            }
        }
        if (normalAtk && actor.normalAtkAllyMorale > 0) {
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a.hp > 0 && a != actor) a.morale = Math.min(100, a.morale + actor.normalAtkAllyMorale);
            }
        }
        JSONObject mm = last.optJSONObject(3);
        if (mm != null) {
            for (int i = 0; i < allies.size(); i++) {
                BUnit a = allies.get(i);
                if (a.hp > 0) mm.put(a.pos, a.morale);
            }
        }
    }

    private static void doBattleTurn(BUnit actor, List<BUnit> allies, List<BUnit> enemies, JSONArray atl,
                                     List<BUnit> atk, List<BUnit> def, int round) throws Exception {
        if (actor.hp <= 0) return;
        if (actor.stunTurns > 0) {
            actor.stunTurns--;
            JSONArray defs = new JSONArray();
            defs.put(new JSONArray().put("0").put(0).put(0).put(0));
            JSONArray act = new JSONArray();
            act.put(new JSONArray().put(actor.pos).put(actor.hp).put(10000));
            act.put(defs);
            act.put(new JSONArray());
            act.put(moraleMap(atk, def));
            atl.put(act);
            return;
        }
        int active = effectiveSkill(actor);
        JSONObject meta = active > 0 ? activeSkillMeta(active) : null;
        boolean canCast = active > 0 && actor.morale >= 100;
        // 军医职业（career == 4）只治疗己方，绝不攻击敌方：
        // 满士气释放治疗技能；普通行动则治疗己方当前生命百分比最低的角色。
        if (actor.career == 4) {
            String medicRemark = meta == null ? "" : meta.optString("remark", "");
            if (canCast) {
                List<BUnit> healList = healTargets(actor, allies, medicRemark);
                if (!healList.isEmpty()) {
                    Log.i(TAG, "battle medic skill r=" + round + " " + actor.pos + " heal=" + active + " n=" + healList.size());
                    addHealAction(atl, actor, active, healList, allies, atk, def, medicRemark);
                    applyAfterActionPassives(actor, allies, atl, false);
                    return;
                }
            }
            List<BUnit> low = healTargets(actor, allies, "");
            if (!low.isEmpty()) {
                addMedicNormalHeal(atl, actor, low.get(0), enemies, atk, def);
                applyAfterActionPassives(actor, allies, atl, false);
            }
            return;
        }
        if (canCast && isHealSkill(meta, active)) {
            String remark = meta == null ? "" : meta.optString("remark", "");
            List<BUnit> targets = healTargets(actor, allies, remark);
            if (!targets.isEmpty()) {
                Log.i(TAG, "battle skill r=" + round + " " + actor.pos + " heal=" + active + " n=" + targets.size());
                addHealAction(atl, actor, active, targets, allies, atk, def, remark);
                applyAfterActionPassives(actor, allies, atl, false);
                return;
            }
        }
        if (canCast) {
            int prop = meta == null ? 1 : meta.optInt("prop", 1);
            String remark = meta == null ? "" : meta.optString("remark", "");
            List<BUnit> targets = skillTargets(actor, enemies, remark, prop);
            if (!targets.isEmpty()) {
                Log.i(TAG, "battle skill r=" + round + " " + actor.pos + " cast=" + active + " n=" + targets.size());
                double skillMul = skillMultiplier(meta, active, remark, prop, targets.size());
                addDamageAction(atl, actor, active, targets, true, skillMul, remark, atk, def);
                if (actor.hp > 0) applyActiveSelfEffects(actor, allies, remark, atl);
                // 诸葛连弩：50% 第二次攻击、25% 第三次、12.5% 第四次
                if (active == 523 && actor.hp > 0) {
                    double[] extraProb = {0.5, 0.25, 0.125};
                    for (int hi = 0; hi < extraProb.length && actor.hp > 0 && anyAlive(enemies); hi++) {
                        if (RND.nextDouble() >= extraProb[hi]) break;
                        BUnit bt = pickBackRowTarget(actor, enemies);
                        if (bt == null) bt = pickOppositeTarget(actor, enemies);
                        if (bt == null) break;
                        List<BUnit> extraOne = new ArrayList<BUnit>();
                        extraOne.add(bt);
                        addDamageAction(atl, actor, active, extraOne, true, 1.0, "", atk, def);
                    }
                }
                applyAfterActionPassives(actor, allies, atl, false);
                return;
            }
        }
        BUnit target = pickOppositeTarget(actor, enemies);
        if (target == null) return;
        List<BUnit> one = new ArrayList<BUnit>();
        one.add(target);
        addDamageAction(atl, actor, 10000, one, false, 1.0, "", atk, def);
        if (actor.doubleStrike && !actor.inDoubleStrike && actor.hp > 0
                && RND.nextDouble() < actor.doubleStrikeChance) {
            BUnit t2 = pickOppositeTarget(actor, enemies);
            if (t2 != null) {
                actor.inDoubleStrike = true;
                actor.nextDmgMul = actor.doubleStrikeScale;
                List<BUnit> one2 = new ArrayList<BUnit>();
                one2.add(t2);
                addDamageAction(atl, actor, 10000, one2, false, 1.0, "", atk, def);
                actor.nextDmgMul = 1.0;
                actor.inDoubleStrike = false;
            }
        }
        applyAfterActionPassives(actor, allies, atl, true);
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
        applyStartAuras(atk);
        applyStartAuras(def);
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
                c.put("uhid", String.valueOf(e.optLong("uhid", 0)));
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

    // ---------------------------------------------------------------- vip / power / daily reset

    private static final int[] FALLBACK_POWER_MAX = {100, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200};
    private static final int[] FALLBACK_BUY_POWER = {1, 1, 3, 3, 3, 6, 6, 6, 21, 21, 46, 46};
    private static final int[] FALLBACK_RESET_FORCES = {0, 0, 0, 0, 1, 1, 2, 2, 2, 3, 3, 4};

    private static int vipInt(JSONObject st, String field, int[] fallback) throws Exception {
        int vl = 0;
        JSONObject u = st.optJSONObject("uinfo");
        if (u != null) vl = u.optInt("vl", 0);
        if (vl < 0) vl = 0;
        if (vl >= fallback.length) vl = fallback.length - 1;
        JSONObject vips = staticData().optJSONObject("vipLevels");
        if (vips != null) {
            JSONObject v = vips.optJSONObject(String.valueOf(vl));
            if (v != null && v.has(field)) return v.optInt(field, fallback[vl]);
        }
        return fallback[vl];
    }

    private static int powerMax(JSONObject st) throws Exception {
        return Math.max(1, vipInt(st, "powerMax", FALLBACK_POWER_MAX));
    }

    private static int buyPowerLimit(JSONObject st) throws Exception {
        return Math.max(1, vipInt(st, "buyPowerLimit", FALLBACK_BUY_POWER));
    }

    private static int resetForcesLimit(JSONObject st) throws Exception {
        return Math.max(0, vipInt(st, "resetForcesTimesLimit", FALLBACK_RESET_FORCES));
    }

    private static JSONObject defaultBci() throws Exception {
        JSONObject bci = new JSONObject();
        bci.put("ncm", 10);
        bci.put("nco", 50000);
        return bci;
    }

    /** 自然日重置：每日次数、活跃度领取、兑换刷新、吃包子时段、在线礼包与限时奖励。 */
    private static boolean dailyReset(JSONObject st, String td) throws Exception {
        boolean changed = false;
        String last = st.optString("daily_date", "");
        if (!td.equals(last)) {
            st.put("daily_date", td);
            st.put("force_times", new JSONObject());
            st.put("rsft", 0);
            st.put("elrst", 0);
            st.put("elboss_day", td);
            st.put("elboss_used", new JSONArray());
            st.put("al_claimed", new JSONArray());
            st.put("he_off", 0);
            st.put("ncm", 50);
            st.put("nbpc", 10);
            st.put("pbuy_cnt", 0);
            st.put("pbuy_date", td);
            st.put("rpl", defaultRpl());
            JSONObject olgb = st.optJSONObject("olgb");
            if (olgb == null) {
                olgb = new JSONObject();
                st.put("olgb", olgb);
            }
            olgb.put("stp", 1);
            olgb.put("min", 1);
            olgb.put("rt", now() + 60000L);
            JSONObject lor = st.optJSONObject("lor");
            if (lor == null) {
                lor = new JSONObject();
                st.put("lor", lor);
            }
            lor.put("st", 1);
            lor.put("rt", now() + 600000L);
            JSONObject u = st.optJSONObject("uinfo");
            if (u != null) u.put("bci", defaultBci());
            st.put("tk_daily", new JSONObject());
            st.put("tk_daily_claimed", new JSONArray());
            changed = true;
        }
        return changed;
    }

    /** 体力自然恢复：按 fai 间隔恢复，封顶为当前 VIP 的 powerMax。 */
    private static boolean tickPower(JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        if (u == null) return false;
        int max = powerMax(st);
        int fc = Math.max(0, u.optInt("fc", 0));
        long fai = Math.max(1000L, u.optLong("fai", 300000L));
        long fat = u.optLong("fat", 0L);
        long n = now();
        boolean changed = false;
        if (fc >= max) {
            if (fc != max) {
                fc = max;
                u.put("fc", fc);
                changed = true;
            }
            if (fat < n + fai) {
                // 满体力时只滚动下次恢复时间，不触发每请求整档写盘，避免慢设备上请求超时
                u.put("fat", n + fai);
            }
            return changed;
        }
        if (fat <= 0L) {
            u.put("fat", n + fai);
            return true;
        }
        if (n >= fat) {
            long steps = (n - fat) / fai + 1L;
            int nf = (int) Math.min((long) max, (long) fc + steps);
            u.put("fc", nf);
            u.put("fat", nf >= max ? n + fai : fat + steps * fai);
            changed = true;
        }
        return changed;
    }

    private static int clampInt(int v, int lo, int hi) {
        return v < lo ? lo : (v > hi ? hi : v);
    }

    private static int cnNum(String s) {
        if (s == null) return 0;
        if ("一".equals(s)) return 1;
        if ("二".equals(s) || "两".equals(s)) return 2;
        if ("三".equals(s)) return 3;
        if ("四".equals(s)) return 4;
        if ("五".equals(s)) return 5;
        if ("六".equals(s)) return 6;
        if ("七".equals(s)) return 7;
        try {
            return Integer.parseInt(s);
        } catch (Throwable ignore) {
            return 0;
        }
    }

    private static int parseTurns(String remark) {
        if (remark == null) return 1;
        Matcher m = Pattern.compile("持续(\\d+|[一二两三四五六])回合").matcher(remark);
        if (m.find()) {
            int v = cnNum(m.group(1));
            if (v > 0) return v;
        }
        m = Pattern.compile("(\\d+|[一二两三四五六])回合").matcher(remark);
        if (m.find()) {
            int v = cnNum(m.group(1));
            if (v > 0) return v;
        }
        return 1;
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

    /** 一次性升级/吞噬材料补给：经验卡包 + 校场教头素材卡包。 */
    private static void grantUpgradeMaterials(JSONObject st) throws Exception {
        addTool(st, 40008, 20); // 高级经验卡包（高级经验卡）
        addTool(st, 40009, 20); // 超级经验卡包（超级经验卡）
        addTool(st, 40025, 10); // 初级经验卡包 x10 白色校场教头
        addTool(st, 40026, 10); // 高级经验卡包 x10 绿色校场教头
        addTool(st, 40027, 10); // 超级经验卡包 x10 蓝色校场教头
        addTool(st, 40020, 10); // 白色素材卡包
        addTool(st, 40007, 10); // 绿色素材卡包
        addTool(st, 30004, 10); // 蓝色素材卡包
        addTool(st, 30005, 5);  // 紫色素材卡包
        addTool(st, 30012, 5);  // 橙色素材卡包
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
        int expPack = vl >= 11 ? 10 : (vl >= 8 ? 6 : (vl >= 4 ? 3 : 1));
        addTool(st, 40008, expPack * 2);
        tls.put(toolDrop(40008, expPack * 2));
        addTool(st, 40009, expPack);
        tls.put(toolDrop(40009, expPack));
        if (co > 0) addCopper(u, co);
        st.put("vipgd", today());
        save();
        JSONObject dt = new JSONObject();
        dt.put("dr", drop(co, 0, 0, tls));
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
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

        // uhid 统一为字符串（客户端 Lua 用 #userHeroId 判断是否穿戴，数字会导致背包/装备页报错打不开）
        if (normalizeUhidInArray(st.optJSONArray("hls"))) changed = true;
        if (normalizeUhidInArray(st.optJSONArray("eqs"))) changed = true;
        if (normalizeUhidInArray(st.optJSONArray("hskls"))) changed = true;
        JSONArray hlsMigr = st.optJSONArray("hls");
        if (hlsMigr != null) {
            for (int i = 0; i < hlsMigr.length(); i++) {
                JSONObject hm = hlsMigr.optJSONObject(i);
                if (hm == null || hm.optLong("price", 0L) > 0L) continue;
                int shid = hm.optInt("shid", 0);
                JSONObject sh = staticHero(shid);
                int color = sh == null ? 0 : sh.optInt("color", 0);
                int star = sh == null ? 1 : sh.optInt("heroStar", 1);
                hm.put("price", baseHeroPrice(shid, color, star));
                changed = true;
            }
        }

        JSONArray tis = st.optJSONArray("tis");
        JSONObject tisRow1 = null, tisRow2 = null;
        if (tis != null) {
            for (int i = 0; i < tis.length(); i++) {
                JSONObject o = tis.optJSONObject(i);
                if (o == null) continue;
                int tp = o.optInt("tp", -1);
                if (tp == 1 && tisRow1 == null) tisRow1 = o;
                else if (tp == 2 && tisRow2 == null) tisRow2 = o;
            }
        }
        // 客户端 _taverndata[1]=广交豪杰(tp=1)、[2]=大摆筵席(tp=2)；多出的 tp=0 会让冷却索引错位导致广交豪杰永远免费
        if (tis == null || tis.length() != 2 || tisRow1 == null || tisRow2 == null) {
            if (tisRow1 == null) tisRow1 = tavern(1);
            if (tisRow2 == null) tisRow2 = tavern(2);
            JSONArray arr = new JSONArray();
            arr.put(tisRow1);
            arr.put(tisRow2);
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
        if (olgb == null || olgb.length() == 0) {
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

        // 背包修复：原版单机初始背包上限 200；老存档若被压到 40 或装备已超出上限则补到足够空间
        if (st.optBoolean("created", false)) {
            JSONObject mu = st.optJSONObject("uinfo");
            if (mu != null) {
                JSONArray meqs = st.optJSONArray("eqs");
                JSONArray mhls = st.optJSONArray("hls");
                int eqn = meqs == null ? 0 : meqs.length();
                int hln = mhls == null ? 0 : mhls.length();
                int ebl = Math.max(BAG_DEFAULT, Math.max(mu.optInt("ebl", 0), eqn + 20));
                int hbl = Math.max(BAG_DEFAULT, Math.max(mu.optInt("hbl", 0), hln + 20));
                if (mu.optInt("ebl", 0) != ebl) {
                    mu.put("ebl", ebl);
                    changed = true;
                }
                if (mu.optInt("hbl", 0) != hbl) {
                    mu.put("hbl", hbl);
                    changed = true;
                }
            }
        }

        JSONObject vipUser = st.optJSONObject("uinfo");
        int vipLevelNow = vipUser == null ? 0 : vipUser.optInt("vl", 0);
        if (st.optBoolean("created", false) && (vipLevelNow < 11 || st.optInt("vip_once", 0) != 1)) {
            applyVipDefault(st);
            changed = true;
        }
        if (st.optBoolean("created", false) && st.optInt("upgrade_kit", 0) != 1) {
            grantUpgradeMaterials(st);
            st.put("upgrade_kit", 1);
            changed = true;
        }

        // 任务中心 v2：保留老存档已领过的 1~3 号初始任务，重建成长任务与每日任务
        if (st.optBoolean("created", false)) {
            if (st.optInt("tk_ver", 0) < TASK_VER) {
                JSONArray oldTks = st.optJSONArray("tks");
                JSONArray oldClaimed = new JSONArray();
                // 只有存在旧任务列表时才能判断哪些初始任务已领；列表缺失视为旧存档尚无任务，不误判为已领
                if (oldTks != null) {
                    for (int id = 1; id <= 3; id++) {
                        boolean present = false;
                        for (int i = 0; i < oldTks.length(); i++) {
                            JSONObject ot = oldTks.optJSONObject(i);
                            if (ot != null && ot.optInt("tid", 0) == id && ot.optInt("st", 0) != 2) {
                                present = true;
                                break;
                            }
                        }
                        if (!present) oldClaimed.put(id);
                    }
                }
                st.put("tk_claimed", oldClaimed);
                st.put("tk_daily_claimed", new JSONArray());
                st.put("tk_daily", new JSONObject());
                st.put("tk_stats", new JSONObject());
                st.put("tk_ver", TASK_VER);
                changed = true;
            }
            ensureTaskFields(st);
            if (ensureTasks(st)) changed = true;
        }

        // 布阵持久化：旧存档把 lineup 里的站位同步到武将 pos，并只迁移一次
        if (st.optBoolean("created", false) && st.optInt("embattle_ver", 0) < 1) {
            JSONObject lu = st.optJSONObject("lineup");
            if (lu != null && lu.length() > 0) {
                applyLineupObject(st, lu);
            }
            st.put("embattle_ver", 1);
            changed = true;
        }

        if (st.optJSONArray("sls") == null) {
            st.put("sls", new JSONArray());
            changed = true;
        }
        if (!st.has("se")) {
            st.put("se", 0L);
            changed = true;
        }
        if (!st.has("smid")) {
            st.put("smid", 1);
            changed = true;
        }
        if (!st.has("next_usid")) {
            st.put("next_usid", 1L);
            changed = true;
        }
        if (!st.has("elrst")) {
            st.put("elrst", 0);
            changed = true;
        }
        if (st.optJSONArray("elboss_used") == null) {
            st.put("elboss_used", new JSONArray());
            st.put("elboss_day", today());
            changed = true;
        }
        if (st.optJSONArray("vip_packs") == null) {
            st.put("vip_packs", new JSONArray());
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
            synchronized (stateLock()) {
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
            boolean dailyChanged = dailyReset(st, today());
            if (dailyChanged) {
                try {
                    if (ensureTasks(st)) save();
                } catch (Throwable ignore) {
                }
                changed = true;
            }
            if (tickPower(st)) changed = true;
            if (changed) save();

            String act = msg.optString("act", "");
            Object rid = msg.opt("reqId");
            if (rid == JSONObject.NULL) rid = null;
            JSONObject req = msg.optJSONObject("dt");
            if (req == null) req = new JSONObject();

            if (dailyChanged && client != null && st.optBoolean("created", false)
                    && !act.equals("User.login") && !act.equals("User.reLogin") && !act.equals("User.create")) {
                try {
                    client.push("User.pushMidnightData", fullStateCopy(), 1000);
                } catch (Throwable ignore) {
                }
            }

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
            if (act.equals("Embattle.amend")) {
                handleEmbattleAmend(client, act, rid, req, st);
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
                    addTool(st, 40008, 50);  // 高级经验卡包
                    addTool(st, 40009, 50);  // 超级经验卡包
                    addTool(st, 40025, 20);  // 初级经验卡包
                    addTool(st, 40026, 20);  // 高级经验卡包
                    addTool(st, 40027, 20);  // 超级经验卡包
                    addTool(st, 40020, 10);  // 白色素材卡包
                    addTool(st, 40007, 10);  // 绿色素材卡包
                    addTool(st, 30004, 10);  // 蓝色素材卡包
                    addTool(st, 30005, 5);   // 紫色素材卡包
                    addTool(st, 30012, 5);   // 橙色素材卡包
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

    /** 清空站位并按 lineup 对象（键 "1".."6" -> 武将 uhid）写入武将 pos。 */
    private static void applyLineupObject(JSONObject st, JSONObject lineup) throws Exception {
        JSONArray hls = st.optJSONArray("hls");
        if (hls == null) return;
        for (int i = 0; i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h != null) h.put("pos", 0);
        }
        if (lineup == null) return;
        for (int i = 1; i <= 6; i++) {
            long uhid = jsonLong(lineup.opt(String.valueOf(i)));
            if (uhid <= 0) continue;
            JSONObject h = findHero(st, uhid);
            if (h != null) h.put("pos", i);
        }
    }

    /**
     * 从请求 p1..p6 提取布阵并写回武将 pos 与 state.lineup。
     * 返回 true 表示请求里确实带了布阵字段。
     */
    private static boolean applyLineupFromReq(JSONObject st, JSONObject req) throws Exception {
        if (st == null || req == null) return false;
        boolean any = false;
        JSONObject lineup = new JSONObject();
        for (int i = 1; i <= 6; i++) {
            String key = "p" + i;
            if (!req.has(key)) continue;
            any = true;
            long uhid = jsonLong(req.opt(key));
            if (uhid > 0) lineup.put(String.valueOf(i), String.valueOf(uhid));
        }
        if (!any) return false;
        applyLineupObject(st, lineup);
        st.put("lineup", lineup);
        st.put("embattle_ver", 1);
        return true;
    }

    private static void handleEmbattleAmend(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        applyLineupFromReq(st, req);
        save();
        JSONObject dt = new JSONObject();
        dt.put("ts", now() + "001");
        c.sendRsp(act, 1000, id, dt);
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
        u.put("ebl", BAG_DEFAULT);
        u.put("hbl", BAG_DEFAULT);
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
        st.put("daily_date", today());
        st.put("al_claimed", new JSONArray());
        st.put("he_off", 0);
        st.put("ncm", 50);
        st.put("pbuy_cnt", 0);
        st.put("pbuy_date", today());
        st.put("next_ueid", 50001L);
        st.put("tk_ver", TASK_VER);
        st.put("tk_claimed", new JSONArray());
        st.put("tk_daily_claimed", new JSONArray());
        st.put("tk_daily", new JSONObject());
        st.put("tk_stats", new JSONObject());
        st.put("embattle_ver", 1);
        st.put("lineup", new JSONObject());
        st.put("sls", new JSONArray());
        st.put("se", 0L);
        st.put("smid", 1);
        st.put("next_usid", 1L);
        st.put("elrst", 0);
        st.put("elboss_day", today());
        st.put("elboss_used", new JSONArray());
        st.put("vip_packs", new JSONArray());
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
        u.put("ebl", BAG_DEFAULT);
        u.put("hbl", BAG_DEFAULT);
        JSONArray hls = st.getJSONArray("hls");
        hls.put(newHeroFromShid(shid, 100001L, 1));
        JSONObject initLineup = new JSONObject();
        initLineup.put("1", "100001");
        st.put("lineup", initLineup);
        st.put("embattle_ver", 1);
        try {
            st.put("tks", defaultTasks());
        } catch (Throwable ignore) {
        }
        st.put("fid", 101);
        st.put("efid", 20101);
        applyVipDefault(st);
        grantUpgradeMaterials(st);
        st.put("upgrade_kit", 1);
        ensureTaskFields(st);
        ensureTasks(st);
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
        h.put("uhid", String.valueOf(uhid));
        h.put("lv", 1);
        h.put("exp", 0);
        h.put("hp", hp);
        h.put("pha", pha);
        h.put("phd", phd);
        h.put("hit", 10000);
        h.put("dk", 80);
        h.put("cri", 60);
        h.put("pry", 40);
        h.put("price", baseHeroPrice(shid, color, star));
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

    private static long baseHeroPrice(int shid, int color, int star) {
        if (shid == 873 || shid == 892 || shid == 893 || shid == 1445 || shid == 1446) {
            return 10000L * (Math.max(0, color) + 1);
        }
        if (shid == 880 || shid == 881 || shid == 882 || shid == 883 || shid == 884 || shid == 885) return 2000L;
        return 500L + Math.max(0, color) * 250L + Math.max(1, star) * 100L;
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
                if (h.optString("heroName", "").contains("吕氏鬼枪")) continue; // 新章节专用敌人卡，不进招募池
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
                    if (h.optString("heroName", "").contains("吕氏鬼枪")) continue;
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
        int lastPositive = 0;
        for (int i = 0; i < w.length; i++) {
            if (w[i] <= 0) continue;
            lastPositive = i + 1;
            acc += w[i];
            if (r < acc) return i + 1;
        }
        return lastPositive > 0 ? lastPositive : 1;
    }

    private static int pickHeroForRange(int[] weights, int nation) throws Exception {
        // weights for stars 1..5; normalize to 0..1 probabilities before rolling
        double total = 0;
        for (int i = 0; i < 5; i++) if (weights[i] > 0) total += weights[i];
        if (total <= 0) return pickHeroByStar(1, nation, 1, 5);
        double[] w = new double[5];
        int minStar = 0, maxStar = 0;
        for (int i = 0; i < 5; i++) {
            if (weights[i] > 0) {
                if (minStar == 0) minStar = i + 1;
                maxStar = i + 1;
                w[i] = weights[i] / total;
            }
        }
        if (minStar == 0) {
            minStar = 1;
            maxStar = 5;
        }
        int star = rollStar(w);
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
        if (tp == 0) return tavern(0); // 市井偶遇（银币抽）不参与免费冷却列表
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
        bumpTaskCounters(st, "recruit", ts);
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
        refreshLight(c);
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
        int chestKey = 0;
        if (tid == 90005) chestKey = 11066;      // 白银宝箱 -> 白银钥匙
        else if (tid == 90006) chestKey = 11067; // 黄金宝箱 -> 黄金钥匙
        if (chestKey > 0) {
            if (toolCount(st, tid) <= 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (toolCount(st, chestKey) <= 0) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
        } else if (toolCount(st, tid) <= 0) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        if (tid >= 40033 && tid <= 40043) {
            return openVipPackExt(c, act, id, st, tid - 40032);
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
            case 40020: heroShid = 880; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 880)); break; // 白色素材卡包 -> 白老军医x4
            case 40007: heroShid = 881; hlsOut.put(putHero(st, 881)); break; // 绿色素材卡包 -> 老军医x1
            case 40010: heroShid = 881; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 881)); break; // 绿色素材卡包 -> 老军医x4
            case 30004: case 40004: heroShid = 882; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 882)); break; // 蓝色素材卡包 -> 老军医x4
            case 30005: case 40005: heroShid = 883; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 883)); break; // 紫色素材卡包 -> 老军医x4
            case 30012: heroShid = 884; for (int i = 0; i < 4; i++) hlsOut.put(putHero(st, 884)); break; // 橙色素材卡包 -> 老军医x4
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
            case 40050: { // 新春红包
                int roll = RND.nextInt(100);
                if (roll < 35) { addTool(st, 40025, 2); tlsOut.put(toolDrop(40025, 2)); }
                else if (roll < 60) { addTool(st, 40026, 1); tlsOut.put(toolDrop(40026, 1)); }
                else if (roll < 75) { addTool(st, 40027, 1); tlsOut.put(toolDrop(40027, 1)); }
                else if (roll < 88) { addTool(st, 20000, 80); tlsOut.put(toolDrop(20000, 80)); }
                else { addTool(st, 40003, 1); tlsOut.put(toolDrop(40003, 1)); }
                break;
            }
            case 40051: { // 新春福袋
                int roll = RND.nextInt(100);
                if (roll < 30) { addTool(st, 40026, 3); tlsOut.put(toolDrop(40026, 3)); }
                else if (roll < 55) { addTool(st, 40027, 2); tlsOut.put(toolDrop(40027, 2)); }
                else if (roll < 70) { addTool(st, 40009, 3); tlsOut.put(toolDrop(40009, 3)); }
                else if (roll < 85) { addTool(st, 20000, 200); tlsOut.put(toolDrop(20000, 200)); }
                else { addTool(st, 40003, 2); tlsOut.put(toolDrop(40003, 2)); }
                break;
            }
            case 90005: { // 白银宝箱（消耗1枚白银钥匙）
                co = 30000;
                int roll = RND.nextInt(100);
                if (roll < 45) { addTool(st, 11068, 5); tlsOut.put(toolDrop(11068, 5)); }
                else if (roll < 70) { addTool(st, 40008, 1); tlsOut.put(toolDrop(40008, 1)); }
                else if (roll < 90) { addTool(st, 11007, 1); tlsOut.put(toolDrop(11007, 1)); }
                else { addTool(st, 11008, 1); tlsOut.put(toolDrop(11008, 1)); }
                break;
            }
            case 90006: { // 黄金宝箱（消耗1枚黄金钥匙）
                co = 100000;
                int roll = RND.nextInt(100);
                if (roll < 40) {
                    addTool(st, 11008, 1); tlsOut.put(toolDrop(11008, 1));
                    addTool(st, 11068, 10); tlsOut.put(toolDrop(11068, 10));
                } else if (roll < 70) { addTool(st, 11009, 1); tlsOut.put(toolDrop(11009, 1)); }
                else if (roll < 90) { addTool(st, 40009, 1); tlsOut.put(toolDrop(40009, 1)); }
                else { addTool(st, 40003, 1); tlsOut.put(toolDrop(40003, 1)); }
                break;
            }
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
        if (chestKey > 0) addTool(st, chestKey, -1);
        addTool(st, tid, -1);
        save();
        JSONObject dr = drop(co, 0, gd, tlsOut);
        dr.put("hls", hlsOut);
        dr.put("eqs", eqsOut);
        JSONObject dt = new JSONObject();
        dt.put("tid", tid);
        dt.put("dr", dr);
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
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

    // ---------------------------------------------------------------- stage difficulty scaling

    private static final int BAG_DEFAULT = 200;
    private static final Map<String, List<Integer>> heroPoolCache = new HashMap<String, List<Integer>>();

    private static int storyChapter(int fid) {
        if (fid >= 20000 && fid < 30000) return (fid - 20000) / 100;
        return fid / 100;
    }

    private static int storyStageIdx(int fid) {
        if (fid >= 20000 && fid < 30000) return (fid - 20000) % 100;
        return fid % 100;
    }

    private static boolean isEliteForce(int fid) {
        return fid >= 20000 && fid < 30000;
    }

    private static int[] parseLevelRange(String info) {
        if (info == null) return null;
        Matcher m = Pattern.compile("(\\d+)").matcher(info);
        List<Integer> nums = new ArrayList<Integer>();
        while (m.find() && nums.size() < 2) {
            try {
                nums.add(Integer.valueOf(Integer.parseInt(m.group(1))));
            } catch (Throwable ignore) {
            }
        }
        if (nums.isEmpty()) return null;
        int lo = nums.get(0).intValue();
        int hi = nums.size() > 1 ? nums.get(1).intValue() : lo;
        if (hi < lo) { int t = lo; lo = hi; hi = t; }
        return new int[]{Math.max(1, lo), Math.max(1, hi)};
    }

    private static int[] chapterLevelRange(int chapter, boolean elite) throws Exception {
        JSONObject scenes = staticData().optJSONObject("scenes");
        int sid = elite ? 20000 + chapter : chapter;
        JSONObject sc = scenes == null ? null : scenes.optJSONObject(String.valueOf(sid));
        int[] r = sc == null ? null : parseLevelRange(sc.optString("levelInfo", ""));
        if (r == null) {
            int lo = Math.max(1, (chapter - 1) * 2 + 1);
            return new int[]{lo, lo + 1};
        }
        return r;
    }

    /** 剧情/精英关按章节推荐等级与关卡序号推算实际等级，形成 1~140 级难度梯度。 */
    private static int recommendedLevel(int fid) throws Exception {
        if (fid >= 30000) {
            JSONObject f = force(fid);
            return f == null ? 1 : activityEnemyLevel(f);
        }
        int chapter = storyChapter(fid);
        if (chapter < 1) chapter = 1;
        int idx = storyStageIdx(fid);
        if (idx < 1) idx = 1;
        if (idx > 12) idx = 12;
        int[] r = chapterLevelRange(chapter, isEliteForce(fid));
        double frac = (idx - 1) / 11.0;
        int lv = (int) Math.round(r[0] + (r[1] - r[0]) * frac);
        if (isEliteForce(fid)) lv += 1;
        return Math.max(1, lv);
    }

    private static int colorTierForLevel(int lv) {
        if (lv < 20) return 0;
        if (lv < 40) return 1;
        if (lv < 60) return 2;
        if (lv < 80) return 3;
        if (lv < 100) return 4;
        return 5;
    }

    private static int bossColorFor(int chapter, int tier) {
        if (chapter >= 66) return 7;   // 神将
        if (chapter >= 56) return 6;   // 魔将
        return Math.min(5, tier + 1);  // 红/橙/紫/蓝/绿
    }

    private static String normalizeHeroName(String n) {
        if (n == null) return "";
        String s = n.trim();
        s = s.replace("鬼", "").replace("镜像", "");
        s = s.replace("训练关", "").replace("禁卫", "").replace("亲兵", "").replace("副将", "").trim();
        return s;
    }

    /** 同名武将卡的指定品质变体（color 0~7），用于给关底 BOSS 与敌人配高品质武将卡。 */
    private static int heroVariant(String name, int wantColor) throws Exception {
        String base = normalizeHeroName(name);
        if (base.length() == 0) return 0;
        boolean ghost = name.contains("鬼");
        JSONObject heroes = staticData().optJSONObject("heroes");
        if (heroes == null) return 0;
        int best = 0, bestDiff = 99, bestColor = -1, bestStar = -1;
        Iterator<String> it = heroes.keys();
        while (it.hasNext()) {
            JSONObject h = heroes.optJSONObject(it.next());
            if (h == null) continue;
            if (!base.equals(h.optString("heroName", ""))) continue;
            int shid = h.optInt("systemHeroId", 0);
            if (shid <= 0 || shid >= 9900) continue;
            int color = h.optInt("color", 0);
            if (ghost && color < 6) continue;
            int star = h.optInt("heroStar", 1);
            int diff = Math.abs(color - wantColor);
            if (diff < bestDiff || (diff == bestDiff && (color > bestColor || (color == bestColor && star > bestStar)))) {
                bestDiff = diff; best = shid; bestColor = color; bestStar = star;
            }
        }
        return best;
    }

    private static List<Integer> qualityHeroPool(int color, int minStar) throws Exception {
        int c = Math.max(0, Math.min(5, color));
        String key = c + ":" + minStar;
        List<Integer> cached = heroPoolCache.get(key);
        if (cached != null) return cached;
        List<Integer> pool = new ArrayList<Integer>();
        JSONObject heroes = staticData().optJSONObject("heroes");
        if (heroes != null) {
            Iterator<String> it = heroes.keys();
            while (it.hasNext()) {
                JSONObject h = heroes.optJSONObject(it.next());
                if (h == null) continue;
                int shid = h.optInt("systemHeroId", 0);
                if (shid <= 0 || shid >= 9900 || shid == 681 || shid == 873 || shid == 892 || shid == 893 || shid == 894 || shid == 895) continue;
                if (h.optInt("color", -1) != c) continue;
                if (h.optInt("heroStar", 1) < minStar) continue;
                pool.add(Integer.valueOf(shid));
            }
        }
        Collections.sort(pool);
        heroPoolCache.put(key, pool);
        return pool;
    }

    private static int pickPoolHero(int color, int seed) throws Exception {
        List<Integer> p = qualityHeroPool(color, 3);
        if (p.isEmpty()) p = qualityHeroPool(color, 1);
        if (p.isEmpty() && color > 0) p = qualityHeroPool(color - 1, 1);
        if (p.isEmpty()) return 661;
        return p.get(Math.abs(seed) % p.size()).intValue();
    }

    private static String[] chapterHeroNames(int chapter) throws Exception {
        JSONObject scenes = staticData().optJSONObject("scenes");
        JSONObject sc = scenes == null ? null : scenes.optJSONObject(String.valueOf(chapter));
        String info = sc == null ? "" : sc.optString("heroInfo", "");
        if (info.length() == 0) return new String[0];
        String[] raw = info.split("[、,，/]");
        List<String> out = new ArrayList<String>();
        for (int i = 0; i < raw.length; i++) {
            String s = raw[i].trim();
            if (s.length() > 0) out.add(s);
        }
        return out.toArray(new String[out.size()]);
    }

    private static boolean sameBaseName(String a, String b) {
        String na = normalizeHeroName(a), nb = normalizeHeroName(b);
        return na.length() > 0 && na.equals(nb);
    }

    private static String heroNameInForce(String fname) throws Exception {
        if (fname == null || fname.length() == 0) return null;
        String clean = fname.replace("镜像", "");
        JSONObject heroes = staticData().optJSONObject("heroes");
        if (heroes == null) return null;
        String best = null;
        Iterator<String> it = heroes.keys();
        while (it.hasNext()) {
            JSONObject h = heroes.optJSONObject(it.next());
            if (h == null) continue;
            int shid = h.optInt("systemHeroId", 0);
            if (shid <= 0 || shid >= 9900) continue;
            String nm = h.optString("heroName", "");
            if (nm.length() < 2) continue;
            if (clean.contains(nm) && (best == null || nm.length() > best.length())) best = nm;
        }
        return best;
    }

    private static String bossNameFor(String fname, String[] chHeroes) {
        String clean = fname == null ? "" : fname.replace("镜像", "");
        for (int i = 0; i < chHeroes.length; i++) {
            String b = normalizeHeroName(chHeroes[i]);
            if (b.length() > 0 && clean.contains(b)) return chHeroes[i];
        }
        if (chHeroes.length > 0) return chHeroes[chHeroes.length - 1];
        return fname;
    }

    private static int lineupCount(int chapter, int stageIdx, boolean boss) {
        if (chapter <= 1) return boss ? 3 : 2;
        if (boss) {
            if (chapter <= 10) return 4;
            if (chapter <= 40) return 5;
            return 6;
        }
        if (chapter <= 3) return stageIdx <= 4 ? 2 : 3;
        if (chapter <= 40) return stageIdx <= 3 ? 3 : (stageIdx <= 8 ? 4 : 5);
        return stageIdx <= 3 ? 3 : (stageIdx <= 8 ? 4 : 5);
    }

    /** 原版装备进阶材料：武魂（11005~11009 以及红色之后的黑色武魂 11021）。 */
    private static int soulToolForLevel(int lv) {
        if (lv < 20) return 11005;
        if (lv < 45) return 11006;
        if (lv < 70) return 11007;
        if (lv < 95) return 11008;
        if (lv < 120) return 11009;
        return 11021;
    }

    private static class DefDraft {
        int shid, lv, hp, atk, skill, career, color;
        String name;
        boolean boss;
    }

    private static boolean isFrontCareer(int career) {
        return career == 0 || career == 1; // 0 禁卫/近卫, 1 铁骑/战士
    }

    private static boolean isRolePoolExcluded(int shid, JSONObject h) {
        if (shid == 681 || shid == 873 || shid == 892 || shid == 893 || shid == 894 || shid == 895) return true;
        if (shid >= 880 && shid <= 885) return true;
        if (shid >= 1445 && shid <= 1451) return true;
        if (shid == 943 || shid == 973 || shid == 981 || shid == 989 || shid == 997) return true;
        String nm = h == null ? "" : h.optString("heroName", "");
        return nm.contains("草人") || nm.contains("木头人") || nm.contains("程序猿") || nm.contains("设计狮") || nm.contains("宝塔");
    }

    private static int pickRoleHero(int wantColor, boolean front, int seed, Set<Integer> exclude) throws Exception {
        JSONObject heroes = staticData().optJSONObject("heroes");
        if (heroes == null) return 0;
        for (int pass = 0; pass < 2; pass++) {
            List<Integer> best = new ArrayList<Integer>();
            int bestDiff = 99;
            Iterator<String> it = heroes.keys();
            while (it.hasNext()) {
                JSONObject h = heroes.optJSONObject(it.next());
                if (h == null) continue;
                int shid = h.optInt("systemHeroId", 0);
                if (shid <= 0 || shid >= 9900) continue;
                if (exclude != null && exclude.contains(Integer.valueOf(shid))) continue;
                if (isRolePoolExcluded(shid, h)) continue;
                int career = h.optInt("career", 0);
                if (isFrontCareer(career) != front) continue;
                if (pass == 0 && h.optInt("heroStar", 1) < 2) continue;
                int color = h.optInt("color", 0);
                if (color > 5) continue;
                int diff = Math.abs(color - wantColor);
                if (diff < bestDiff) { bestDiff = diff; best.clear(); }
                if (diff == bestDiff) best.add(Integer.valueOf(shid));
            }
            if (!best.isEmpty()) {
                Collections.sort(best);
                return best.get(Math.abs(seed) % best.size()).intValue();
            }
        }
        return 0;
    }

    private static int lastNonBossIndex(List<DefDraft> list) {
        for (int i = list.size() - 1; i >= 0; i--) if (!list.get(i).boss) return i;
        return -1;
    }

    private static void sortBossFirst(List<DefDraft> list) {
        for (int i = 1; i < list.size(); i++) {
            if (list.get(i).boss) {
                DefDraft b = list.remove(i);
                list.add(0, b);
                return;
            }
        }
    }

    private static int nextFreeSlot(boolean[] used, int start) {
        for (int i = start; i < used.length; i++) if (!used[i]) return i;
        for (int i = 0; i < start; i++) if (!used[i]) return i;
        return -1;
    }

    private static DefDraft makeRoleDraft(int shid, DefDraft old, int fid, int lv, boolean elite,
                                          boolean bossStage, int chapter, int stageIdx, int idx) throws Exception {
        JSONObject sh = staticHero(shid);
        DefDraft d = new DefDraft();
        d.shid = shid;
        d.name = sh == null ? "敌军" : sh.optString("heroName", "敌军");
        d.lv = lv;
        d.skill = sh == null ? 10000 : sh.optInt("plan", 10000);
        d.career = sh == null ? 0 : sh.optInt("career", 0);
        d.color = sh == null ? old.color : sh.optInt("color", old.color);
        d.boss = false;
        int star = sh == null ? 1 : Math.max(1, sh.optInt("heroStar", 1));
        double prog = 0.92 + 0.16 * (stageIdx - 1) / 11.0;
        double hpGrowth = 1.0 + Math.min(0.45, lv / 300.0);
        double atkGrowth = 1.0 + Math.min(0.30, lv / 450.0);
        double baseHp = (1220.0 + 86.0 * lv) * hpGrowth * 1.12;
        double baseAtk = (54.0 + 4.3 * lv) * atkGrowth * 1.08;
        double colorHp = 1.0 + d.color * 0.055 + Math.max(0, star - 2) * 0.035;
        double colorAtk = 1.0 + d.color * 0.045 + Math.max(0, star - 2) * 0.03;
        double hpM = prog * colorHp * (elite ? 1.32 : 1.0);
        double atkM = prog * colorAtk * (elite ? 1.18 : 1.0);
        if (bossStage) { hpM *= 1.12; atkM *= 1.06; }
        d.hp = Math.max(1, (int) (baseHp * hpM) + idx * (int) (18 + lv * 1.2));
        d.atk = Math.max(1, (int) (baseAtk * atkM) + idx * (int) (1 + lv * 0.05));
        return d;
    }

    private static void placeDraft(List def, java.lang.reflect.Constructor unitCtor, DefDraft d, String slot,
                                   boolean[] used, String fname) throws Exception {
        int idx = slot.charAt(1) - '1';
        if (idx < 0 || idx >= used.length || used[idx]) return;
        used[idx] = true;
        Log.i(TAG, "enemy force=" + fname + " lv=" + d.lv + " boss=" + d.boss + " pos=" + slot
                + " shid=" + d.shid + " name=" + d.name + " color=" + d.color + " career=" + d.career
                + " hp=" + d.hp + " atk=" + d.atk);
        def.add(unitCtor.newInstance(slot, d.shid, d.name, d.lv, Math.max(1, d.hp), Math.max(1, d.atk), d.skill));
    }

    private static List buildDefenderUnits(JSONObject force, java.lang.reflect.Constructor unitCtor) throws Exception {
        int fid = force.optInt("forcesId", 0);
        if (fid >= 30000) return buildActivityDefenderUnits(force, unitCtor);

        int chapter = Math.max(1, storyChapter(fid));
        int stageIdx = Math.max(1, Math.min(12, storyStageIdx(fid)));
        boolean elite = isEliteForce(fid);
        boolean bossStage = stageIdx == 12;
        int lv = recommendedLevel(fid);
        int count = lineupCount(chapter, stageIdx, bossStage);
        int tier = colorTierForLevel(chapter == 1 ? 1 : lv);
        String fname = force.optString("forcesName", "");
        boolean monsterStage = fname.contains("稻草人") || fname.contains("木头人") || fname.contains("程序猿") || fname.contains("设计狮");

        List def = new ArrayList();
        String[] slots = {"d1", "d2", "d3", "d4", "d5", "d6"};
        if (monsterStage) {
            List<Integer> mpool = keywordEnemyPool(fname);
            if (mpool.isEmpty()) mpool.add(Integer.valueOf(661));
            for (int i = 0; i < count; i++) {
                int shid = mpool.get(i % mpool.size()).intValue();
                JSONObject sh = staticHero(shid);
                String name = sh == null ? "敌军" : sh.optString("heroName", "敌军");
                int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
                double prog = chapter == 1 ? 0.92 + 0.16 * (stageIdx - 1) / 11.0 : 1.0;
                int hp = (int) (((1220.0 + 86.0 * lv) * prog) * 1.12) + i * (24 + lv * 2);
                int pha = (int) (((54.0 + 4.3 * lv) * prog) * 1.08) + i * 2;
                Log.i(TAG, "enemy force=" + fname + " lv=" + lv + " boss=" + bossStage + " pos=" + slots[i]
                        + " shid=" + shid + " name=" + name + " hp=" + hp + " atk=" + pha);
                def.add(unitCtor.newInstance(slots[i], shid, name, lv, Math.max(1, hp), Math.max(1, pha), skill));
            }
            return def;
        }

        String[] chHeroes = chapterHeroNames(chapter);
        String bossName = bossStage ? bossNameFor(fname, chHeroes) : null;
        String namedRegular = bossStage ? null : heroNameInForce(fname);
        List<String> names = new ArrayList<String>();
        if (bossStage) {
            names.add(bossName);
            for (int i = 0; i < chHeroes.length && names.size() < count; i++) {
                boolean dup = false;
                for (int j = 0; j < names.size(); j++) if (sameBaseName(names.get(j), chHeroes[i])) { dup = true; break; }
                if (!dup) names.add(chHeroes[i]);
            }
        } else {
            if (namedRegular != null) names.add(namedRegular);
            if (chHeroes.length > 0 && names.size() < count) {
                int addHero = chapter == 1 ? 0 : (stageIdx >= 5 ? 2 : 1);
                int k = 0;
                for (int i = 0; i < chHeroes.length && addHero > 0 && names.size() < count; i++) {
                    boolean dup = false;
                    for (int j = 0; j < names.size(); j++) if (sameBaseName(names.get(j), chHeroes[i])) { dup = true; break; }
                    if (dup) continue;
                    if (chapter >= 2 && (k++ % 2) == 0) { names.add(chHeroes[i]); addHero--; }
                }
            }
        }
        while (names.size() < count) names.add(null);

        double prog = 0.92 + 0.16 * (stageIdx - 1) / 11.0;
        double hpGrowth = 1.0 + Math.min(0.45, lv / 300.0);
        double atkGrowth = 1.0 + Math.min(0.30, lv / 450.0);
        // 1.4.5：关卡敌人整体小幅加强（生命 +12%，攻击 +8%）
        double baseHp = (1220.0 + 86.0 * lv) * hpGrowth * 1.12;
        double baseAtk = (54.0 + 4.3 * lv) * atkGrowth * 1.08;
        int bossColor = bossColorFor(chapter, tier);
        Set<Integer> usedShid = new HashSet<Integer>();
        List<DefDraft> drafts = new ArrayList<DefDraft>();
        for (int i = 0; i < count; i++) {
            int wantColor;
            if (bossStage && i == 0) {
                wantColor = bossColor;
            } else if (bossStage) {
                wantColor = Math.max(0, Math.min(5, tier + (i == 1 ? 1 : 0) - (i >= 4 ? 1 : 0)));
            } else {
                wantColor = tier;
                if (i == 0 && stageIdx >= 9) wantColor = Math.min(5, tier + 1);
                if (i >= count - 1 && count >= 4 && stageIdx <= 8) wantColor = Math.max(0, tier - 1);
            }
            if (elite) wantColor = Math.min(bossStage && i == 0 ? 7 : 5, wantColor + 1);
            if (chapter == 1) wantColor = 0;

            String nm = names.get(i);
            int shid = 0;
            if (nm != null) shid = heroVariant(nm, wantColor);
            if (shid <= 0) {
                int seedColor = wantColor;
                if (bossStage && i == 0 && chapter >= 66) seedColor = 5;
                shid = pickPoolHero(seedColor, fid * 131 + i * 37 + chapter * 11);
            }
            JSONObject sh = staticHero(shid);
            String name = sh == null ? (nm == null ? "敌军" : nm) : sh.optString("heroName", "敌军");
            int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
            int color = sh == null ? 0 : sh.optInt("color", 0);
            int star = sh == null ? 1 : Math.max(1, sh.optInt("heroStar", 1));
            int career = sh == null ? 0 : sh.optInt("career", 0);
            boolean boss = bossStage && i == 0;
            double colorHp = 1.0 + color * 0.055 + Math.max(0, star - 2) * 0.035;
            double colorAtk = 1.0 + color * 0.045 + Math.max(0, star - 2) * 0.03;
            double hpM = prog * colorHp * (elite ? 1.32 : 1.0);
            double atkM = prog * colorAtk * (elite ? 1.18 : 1.0);
            if (chapter == 1) {
                hpM = prog * (boss ? 1.40 : 1.0);
                atkM = prog * (boss ? 1.18 : 1.0);
            } else if (boss) {
                double bossHpMul = chapter <= 5 ? 1.75 : (chapter <= 20 ? 2.15 : (chapter <= 40 ? 2.45 : 3.00));
                double bossAtkMul = chapter <= 5 ? 1.22 : (chapter <= 20 ? 1.42 : (chapter <= 40 ? 1.52 : 1.68));
                // 关底 BOSS 额外增强：生命 ×1.22、攻击 ×1.12
                hpM *= bossHpMul * 1.22;
                atkM *= bossAtkMul * 1.12;
            } else if (bossStage) {
                hpM *= 1.12;
                atkM *= 1.06;
            }
            DefDraft d = new DefDraft();
            d.shid = shid; d.name = name; d.lv = lv; d.skill = skill; d.career = career; d.color = color; d.boss = boss;
            d.hp = Math.max(1, (int) (baseHp * hpM) + i * (int) (18 + lv * 1.2));
            d.atk = Math.max(1, (int) (baseAtk * atkM) + i * (int) (1 + lv * 0.05));
            drafts.add(d);
            usedShid.add(Integer.valueOf(shid));
        }

        // 合理布阵：前排放近卫/战士（career 0/1），后排放射手/谋士/军医（career 2/3/4）
        int nBack = count <= 2 ? 0 : (count == 3 ? 1 : count - 3);
        int nFront = count - nBack;
        List<DefDraft> front = new ArrayList<DefDraft>();
        List<DefDraft> back = new ArrayList<DefDraft>();
        for (int i = 0; i < drafts.size(); i++) {
            DefDraft d = drafts.get(i);
            if (isFrontCareer(d.career)) front.add(d); else back.add(d);
        }
        while (front.size() > nFront && back.size() < nBack) {
            int idx = lastNonBossIndex(front);
            if (idx < 0) break;
            DefDraft old = front.get(idx);
            int repl = pickRoleHero(old.color, false, fid * 131 + idx * 37 + chapter * 11, usedShid);
            if (repl <= 0) break;
            front.remove(idx);
            back.add(makeRoleDraft(repl, old, fid, lv, elite, bossStage, chapter, stageIdx, idx));
            usedShid.add(Integer.valueOf(repl));
        }
        while (back.size() > nBack && front.size() < nFront) {
            int idx = lastNonBossIndex(back);
            if (idx < 0) break;
            DefDraft old = back.get(idx);
            int repl = pickRoleHero(old.color, true, fid * 131 + idx * 41 + chapter * 13, usedShid);
            if (repl <= 0) break;
            back.remove(idx);
            front.add(makeRoleDraft(repl, old, fid, lv, elite, bossStage, chapter, stageIdx, idx));
            usedShid.add(Integer.valueOf(repl));
        }
        sortBossFirst(front);
        sortBossFirst(back);
        boolean[] used = new boolean[6];
        for (int i = 0; i < front.size() && i < 3; i++) placeDraft(def, unitCtor, front.get(i), slots[i], used, fname);
        for (int i = 0; i < back.size() && i < 3; i++) placeDraft(def, unitCtor, back.get(i), slots[3 + i], used, fname);
        int overflowFront = Math.max(0, front.size() - 3);
        for (int i = 0; i < overflowFront; i++) {
            int slot = nextFreeSlot(used, 3);
            if (slot >= 0) placeDraft(def, unitCtor, front.get(3 + i), slots[slot], used, fname);
        }
        int overflowBack = Math.max(0, back.size() - 3);
        for (int i = 0; i < overflowBack; i++) {
            int slot = nextFreeSlot(used, 0);
            if (slot >= 0) placeDraft(def, unitCtor, back.get(3 + i), slots[slot], used, fname);
        }
        return def;
    }

    private static int activityTierIndex(JSONObject force) {
        int fid = force.optInt("forcesId", 0);
        int suffix = fid % 10;
        if (suffix >= 1 && suffix <= 6) return suffix - 1;
        String n = force.optString("forcesName", "");
        if (n.contains("普通") || n.contains("藏锋")) return 0;
        if (n.contains("精英") || n.contains("亮剑")) return 1;
        if (n.contains("史诗") || n.contains("威武")) return 2;
        if (n.contains("传奇") || n.contains("神圣")) return 3;
        if (n.contains("地狱")) return 4;
        return 0;
    }

    private static int activityTierCount(int sceneId) throws Exception {
        int max = 0;
        JSONObject forces = staticData().optJSONObject("forces");
        if (forces != null) {
            Iterator<String> it = forces.keys();
            while (it.hasNext()) {
                JSONObject f = forces.optJSONObject(it.next());
                if (f != null && f.optInt("sceneId", 0) == sceneId) {
                    max = Math.max(max, activityTierIndex(f) + 1);
                }
            }
        }
        return Math.max(1, max);
    }

    private static int[] activityLevelRange(int sceneId) throws Exception {
        JSONObject scenes = staticData().optJSONObject("scenes");
        JSONObject sc = scenes == null ? null : scenes.optJSONObject(String.valueOf(sceneId));
        int[] r = sc == null ? null : parseLevelRange(sc.optString("levelInfo", ""));
        if (r != null) return r;
        int base = sc == null ? 1 : Math.max(1, sc.optInt("sceneLevel", 1));
        return new int[]{base, base};
    }

    /** 活动副本敌人等级：固定等级场景按难度逐级 +10；区间场景按难度均分到各档位。 */
    private static int activityEnemyLevel(JSONObject force) throws Exception {
        int sceneId = force.optInt("sceneId", 0);
        int tier = activityTierIndex(force);
        int tierCount = activityTierCount(sceneId);
        if (tier >= tierCount) tier = tierCount - 1;
        int[] r = activityLevelRange(sceneId);
        int lv;
        if (r[1] <= r[0]) {
            int step = Math.max(10, (int) Math.round(r[0] * 0.5));
            lv = r[0] + tier * step;
        } else {
            double frac = (tier + 0.5) / (double) tierCount;
            lv = (int) Math.round(r[0] + (r[1] - r[0]) * frac);
        }
        lv = Math.max(1, Math.min(180, lv));
        int baseLv = Math.max(1, force.optInt("forcesLevel", 1));
        return Math.max(baseLv, lv);
    }

    /** 活动难度对应的敌人卡品质：普通/精英/史诗/传奇/地狱逐级提升。 */
    private static int activityDesiredColor(int sceneId, int tier, int tierCount) {
        if (sceneId == 31011) {
            int[] cs = {5, 6, 7, 7}; // 鬼神乱斗：藏锋/亮剑/威武/神圣
            return cs[Math.max(0, Math.min(tier, cs.length - 1))];
        }
        if (tierCount >= 5) {
            int[] cs = {0, 1, 2, 3, 5};
            return cs[Math.max(0, Math.min(tier, cs.length - 1))];
        }
        if (tierCount == 4) {
            int[] cs = {0, 1, 3, 5};
            return cs[Math.max(0, Math.min(tier, cs.length - 1))];
        }
        if (tierCount == 3) {
            int[] cs = {1, 3, 5};
            return cs[Math.max(0, Math.min(tier, cs.length - 1))];
        }
        if (tierCount == 2) {
            int[] cs = {1, 5};
            return cs[Math.max(0, Math.min(tier, cs.length - 1))];
        }
        return Math.min(5, Math.max(0, tier));
    }

    /** 活动部队对应主题的可选武将卡（保留全部品质变体）。 */
    private static List<Integer> activityHeroPool(JSONObject force) throws Exception {
        JSONObject heroes = staticData().optJSONObject("heroes");
        List<Integer> named = new ArrayList<Integer>();
        List<Integer> byImg = new ArrayList<Integer>();
        if (heroes != null) {
            String fname = force.optString("forcesName", "");
            int img = force.optInt("imgId", 0);
            Iterator<String> it = heroes.keys();
            while (it.hasNext()) {
                JSONObject h = heroes.optJSONObject(it.next());
                if (h == null) continue;
                int shid = h.optInt("systemHeroId", 0);
                if (shid <= 0 || shid >= 9900) continue;
                String nm = h.optString("heroName", "");
                if (nm.length() >= 2 && fname.contains(nm)) named.add(Integer.valueOf(shid));
                if (img > 0 && h.optInt("imgId", 0) == img) byImg.add(Integer.valueOf(shid));
            }
        }
        List<Integer> pool = new ArrayList<Integer>();
        if (!named.isEmpty()) pool.addAll(named);
        else if (!byImg.isEmpty()) pool.addAll(byImg);
        else {
            List<Integer> kw = keywordEnemyPool(force.optString("forcesName", ""));
            if (!kw.isEmpty()) pool.addAll(kw);
        }
        if (!pool.isEmpty()) Collections.sort(pool);
        return pool;
    }

    private static int activityVariantForColor(List<Integer> pool, int wantColor) throws Exception {
        int best = 0, bestDiff = 99, bestColor = -1, bestStar = -1;
        for (int i = 0; i < pool.size(); i++) {
            int shid = pool.get(i).intValue();
            JSONObject h = staticHero(shid);
            if (h == null) continue;
            int color = h.optInt("color", 0);
            int star = h.optInt("heroStar", 1);
            int diff = Math.abs(color - wantColor);
            if (diff < bestDiff || (diff == bestDiff && (color > bestColor || (color == bestColor && star > bestStar)))) {
                bestDiff = diff;
                best = shid;
                bestColor = color;
                bestStar = star;
            }
        }
        return best;
    }

    private static int activityUnitShid(List<Integer> pool, int actualColor, int seed) throws Exception {
        if (pool == null || pool.isEmpty()) return 0;
        List<Integer> same = new ArrayList<Integer>();
        for (int i = 0; i < pool.size(); i++) {
            int shid = pool.get(i).intValue();
            JSONObject h = staticHero(shid);
            if (h != null && h.optInt("color", 0) == actualColor) same.add(Integer.valueOf(shid));
        }
        if (same.isEmpty()) same = pool;
        return same.get(Math.abs(seed) % same.size()).intValue();
    }

    private static List buildActivityDefenderUnits(JSONObject force, java.lang.reflect.Constructor unitCtor) throws Exception {
        int fid = force.optInt("forcesId", 0);
        int sceneId = force.optInt("sceneId", 0);
        int tier = activityTierIndex(force);
        int tierCount = activityTierCount(sceneId);
        if (tier >= tierCount) tier = tierCount - 1;
        int lv = activityEnemyLevel(force);
        int cnt = Math.min(6, 2 + Math.max(0, tier));
        int wantColor = activityDesiredColor(sceneId, tier, tierCount);
        List<Integer> pool = activityHeroPool(force);
        int actualColor = wantColor;
        if (!pool.isEmpty()) {
            int baseShid = activityVariantForColor(pool, wantColor);
            JSONObject bh = staticHero(baseShid);
            if (bh != null) actualColor = bh.optInt("color", 0);
        }
        double hpGrowth = 1.0 + Math.min(0.45, lv / 300.0);
        double atkGrowth = 1.0 + Math.min(0.30, lv / 450.0);
        double baseHp = (1220.0 + 86.0 * lv) * hpGrowth * 1.12;
        double baseAtk = (54.0 + 4.3 * lv) * atkGrowth * 1.08;
        List def = new ArrayList();
        for (int i = 0; i < cnt; i++) {
            int seed = fid * 131 + i * 37 + sceneId * 11;
            int shid = activityUnitShid(pool, actualColor, seed);
            if (shid <= 0) {
                List<Integer> qp = qualityHeroPool(actualColor, 3);
                if (qp.isEmpty()) qp = qualityHeroPool(actualColor, 1);
                if (qp.isEmpty() && actualColor > 0) qp = qualityHeroPool(Math.max(0, actualColor - 1), 1);
                shid = qp.isEmpty() ? pickPoolHero(actualColor, seed) : qp.get(Math.abs(seed) % qp.size()).intValue();
            }
            JSONObject sh = staticHero(shid);
            String name = sh == null ? "敌军" : sh.optString("heroName", "敌军");
            int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
            int color = sh == null ? 0 : sh.optInt("color", 0);
            int star = sh == null ? 1 : Math.max(1, sh.optInt("heroStar", 1));
            int career = sh == null ? 0 : sh.optInt("career", 0);
            boolean backRole = career == 2 || career == 3 || career == 4;
            String pos = backRole ? (i < 3 ? ("d" + (i + 4)) : ("d" + (i - 2))) : ("d" + (i + 1));
            double colorHp = 1.0 + color * 0.055 + Math.max(0, star - 2) * 0.035;
            double colorAtk = 1.0 + color * 0.045 + Math.max(0, star - 2) * 0.03;
            double hpM = colorHp;
            double atkM = colorAtk;
            if (i == 0) {
                hpM *= 1.16 + tier * 0.04;
                atkM *= 1.08 + tier * 0.03;
            } else if (cnt >= 3 && i == cnt - 1) {
                hpM *= 0.94;
                atkM *= 0.96;
            }
            int hp = (int) (baseHp * hpM) + i * (int) (18 + lv * 1.2);
            int pha = (int) (baseAtk * atkM) + i * (int) (1 + lv * 0.05);
            Log.i(TAG, "activity enemy force=" + force.optString("forcesName", "") + " scene=" + sceneId + " tier=" + tier + " lv=" + lv + " pos=" + pos + " shid=" + shid + " name=" + name + " color=" + color + " career=" + career + " hp=" + hp + " atk=" + pha);
            def.add(unitCtor.newInstance(pos, shid, name, lv, Math.max(1, hp), Math.max(1, pha), skill));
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
        if (i2 < 80) return ((i2 + 1) * 100) + 1;
        return 8012;
    }

    private static int nextEliteFid(int fid) {
        int i2 = fid - 20000;
        int i3 = i2 / 100;
        return i2 % 100 < 12 ? fid + 1 : (i3 < 80 ? ((i3 + 1) * 100) + 20001 : 28012);
    }

    /** 精英副本“快速突击”：与原版一致给武魂材料，不再一次塞多件成品红装导致背包爆满。 */
    private static boolean handleSceneAssaultExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int sid = req.optInt("sid", 0);
        JSONObject scenes = staticData().optJSONObject("scenes");
        JSONObject sc = scenes == null ? null : scenes.optJSONObject(String.valueOf(sid));
        if (sc == null || sc.optInt("sceneType", 0) != 2) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (toolCount(st, 12001) < 1) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        JSONObject forces = staticData().optJSONObject("forces");
        JSONObject ft = st.optJSONObject("force_times");
        if (ft == null) {
            ft = new JSONObject();
            st.put("force_times", ft);
        }
        List<Integer> assaultable = new ArrayList<Integer>();
        if (forces != null) {
            Iterator<String> it = forces.keys();
            while (it.hasNext()) {
                JSONObject f = forces.optJSONObject(it.next());
                if (f == null) continue;
                int fid = f.optInt("forcesId", 0);
                if (fid <= 0 || f.optInt("sceneId", 0) != sid) continue;
                if (!forcePassed(st, fid)) continue; // 只突击已通关部队，未通关/前沿关卡不处理
                if (ft.optInt(String.valueOf(fid), 0) < f.optInt("timesLimit", 1)) assaultable.add(Integer.valueOf(fid));
            }
        }
        Collections.sort(assaultable);
        if (assaultable.isEmpty()) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        addTool(st, 12001, -1);
        for (int i = 0; i < assaultable.size(); i++) {
            int fid = assaultable.get(i).intValue();
            JSONObject f = force(fid);
            ft.put(String.valueOf(fid), f == null ? 1 : f.optInt("timesLimit", 1));
        }
        int chapter = Math.max(1, sid >= 20000 ? sid - 20000 : sid);
        int[] r = chapterLevelRange(chapter, true);
        int lv = Math.max(1, r[1]);
        int soulTid = soulToolForLevel(lv);
        int soulCnt = assaultable.size() + (RND.nextInt(100) < 50 ? 1 : 0);
        addTool(st, soulTid, soulCnt);
        JSONArray tls = new JSONArray();
        tls.put(toolDrop(soulTid, soulCnt));
        int toolCnt = assaultable.size() * Math.max(1, lv / 20 + 1);
        addTool(st, 11001, toolCnt);
        tls.put(toolDrop(11001, toolCnt));
        if (lv >= 90 && RND.nextInt(100) < 25) {
            addTool(st, 11021, 1);
            tls.put(toolDrop(11021, 1));
        }
        JSONObject u = st.optJSONObject("uinfo");
        long co = assaultable.size() * 200L;
        long exp = assaultable.size() * 50L;
        addCopper(u, co);
        gainUserExp(u, exp);
        save();
        JSONObject dr = drop(co, exp, 0, tls);
        JSONArray emptyHls = new JSONArray();
        dr.put("hls", emptyHls);
        dr.put("eqs", new JSONArray());
        JSONObject dt = new JSONObject();
        dt.put("dr", dr);
        dt.put("mfid", st.optInt("fid", 0));
        dt.put("mefid", st.optInt("efid", 0));
        dt.put("adf", st.optInt("adf", 0));
        dt.put("eadf", st.optInt("eadf", 0));
        dt.put("sid", sid);
        dt.put("elite", eliteStatusExt(st, sid));
        dt.put("fs", buildForcesState(st));
        c.sendRsp(act, 1000, id, dt);
        pushUinfo(c, u);
        return true;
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
        tickPower(st);
        if (!forceOpen(st, fid)) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        JSONObject ftPre = st.optJSONObject("force_times");
        if (ftPre == null) {
            ftPre = new JSONObject();
            st.put("force_times", ftPre);
        }
        int usedPre = ftPre.optInt(String.valueOf(fid), 0);
        int limitPre = Math.max(1, f.optInt("timesLimit", 20));
        if (usedPre >= limitPre) {
            c.sendRsp(act, 2004, id, new JSONObject());
            return true;
        }
        int needPower = Math.max(0, f.optInt("needPower", 5));
        JSONObject uPre = st.optJSONObject("uinfo");
        if (uPre.optInt("fc", 0) < needPower) {
            c.sendRsp(act, 2003, id, new JSONObject());
            return true;
        }
        applyLineupFromReq(st, req);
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
                    Math.max(1, h.optInt("hp", 1000) + soulAttrBonus(st, uhid, 3)),
                    Math.max(1, h.optInt("pha", 100) + soulAttrBonus(st, uhid, 1)), skill));
            learned.put(pos, learnedSkids(st, uhid));
        }
        if (atk.isEmpty()) {
            c.sendRsp(act, 2103, id, new JSONObject());
            return true;
        }
        uPre.put("fc", Math.max(0, uPre.optInt("fc", 0) - needPower));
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
        boolean isElite = fid >= 20000 && fid < 30000;
        int curAdf = st.optInt("adf", 0), curEadf = st.optInt("eadf", 0);
        JSONObject u = st.optJSONObject("uinfo");
        int lv = recommendedLevel(fid);
        long co = 0, exp = 0;
        JSONArray eqs = new JSONArray();
        JSONArray tls = new JSONArray();
        if (rf == 1) {
            ft.put(String.valueOf(fid), ft.optInt(String.valueOf(fid), 0) + 1);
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
            co = (isElite ? 1000L : 500L) + lv * 80L;
            exp = lv * 20L + 80L;
            addCopper(u, co);
            gainUserExp(u, exp);
            // 原版剧情/精英副本只掉装备进阶材料（武魂），不再直接送完整武器/神装，避免背包被成品装备塞满
            int toolCnt = lv / 10 + 1;
            addTool(st, 11001, toolCnt);
            tls.put(toolDrop(11001, toolCnt));
            int expPack = isElite ? 2 : 1;
            addTool(st, 40008, expPack);
            tls.put(toolDrop(40008, expPack));
            if (isElite) {
                addTool(st, 40009, 1);
                tls.put(toolDrop(40009, 1));
            }
            int soulTid = soulToolForLevel(lv);
            int soulCnt = 0;
            if (isElite) {
                soulCnt = 2 + (RND.nextInt(100) < 35 ? 1 : 0);
            } else if (RND.nextInt(100) < 55) {
                soulCnt = 1;
            }
            if (storyStageIdx(fid) == 12 && RND.nextInt(100) < 40) soulCnt += 1;
            if (soulCnt > 0) {
                addTool(st, soulTid, soulCnt);
                tls.put(toolDrop(soulTid, soulCnt));
            }
            if (lv >= 90 && RND.nextInt(100) < 10) {
                addTool(st, 11021, 1);
                tls.put(toolDrop(11021, 1));
            }
            bumpTaskCounters(st, "stage", 1);
        }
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
        refreshLight(c);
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
        tickPower(st);
        int needPower = Math.max(0, f.optInt("needPower", 5));
        JSONObject uPre = st.optJSONObject("uinfo");
        if (uPre.optInt("fc", 0) < needPower) {
            c.sendRsp(act, 2003, id, new JSONObject());
            return true;
        }
        applyLineupFromReq(st, req);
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
                    Math.max(1, h.optInt("hp", 1000) + soulAttrBonus(st, uhid, 3)),
                    Math.max(1, h.optInt("pha", 100) + soulAttrBonus(st, uhid, 1)), skill));
            learned.put(pos, learnedSkids(st, uhid));
        }
        if (atk.isEmpty()) {
            c.sendRsp(act, 2103, id, new JSONObject());
            return true;
        }
        uPre.put("fc", Math.max(0, uPre.optInt("fc", 0) - needPower));
        int lv = activityEnemyLevel(f);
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
        JSONArray hlsOut = new JSONArray();
        JSONArray eqsOut = new JSONArray();
        long co = 0, exp = 0, gd = 0;
        if (rf == 1) {
            // 按活动副本对应 force 的原版潜在掉落表发放奖励（大财主卡/校场教头/老军医材料卡/节日道具等）
            int[] row = rollDropForForce(fid);
            if (row != null) {
                int dropCount = 3 + RND.nextInt(3); // 每次活动副本掉落 3~5 张对应奖励卡/道具
                long[] extra = grantDropRow(st, row[0], row[1], u, hlsOut, eqsOut, tls, lv, dropCount);
                co += extra[0];
                exp += extra[1];
                gd += extra[2];
            }
            ft.put(String.valueOf(fid), used + 1);
            bumpTaskCounters(st, "stage", 1);
        }
        save();
        JSONObject dr = drop(co, exp, gd, tls);
        dr.put("hls", hlsOut);
        dr.put("eqs", eqsOut);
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
        refreshLight(c);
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

    /** Called from LocalServer$Client.run() catch block when any handler throws. */
    public static void sendErrorForFailedRequest(LocalServer.Client client, JSONObject req) {
        try {
            if (client == null || req == null) return;
            String act = req.optString("act", "");
            if (act == null || act.length() == 0) return;
            Object reqId = req.opt("reqId");
            if (reqId == JSONObject.NULL) reqId = null;
            client.sendRsp(act, 3000, reqId, new JSONObject());
        } catch (Throwable ignore) {
        }
    }

    // ---------------------------------------------------------------- tower / drop data

    private static JSONObject sTowerDataCache;
    private static JSONObject sDropsDataCache;
    private static Map<Integer, List<int[]>> sDropsByForce;

    private static String readExtAsset(String name) throws Exception {
        if (fAppCtx == null) {
            fAppCtx = LocalServer.class.getDeclaredField("appCtx");
            fAppCtx.setAccessible(true);
        }
        if (mReadAsset == null) {
            mReadAsset = LocalServer.class.getDeclaredMethod("readAsset", android.content.Context.class, String.class);
            mReadAsset.setAccessible(true);
        }
        Object ctx = fAppCtx.get(null);
        return (String) mReadAsset.invoke(null, ctx, name);
    }

    private static JSONObject towerData() throws Exception {
        if (sTowerDataCache == null) sTowerDataCache = new JSONObject(readExtAsset("ext_tower.json"));
        return sTowerDataCache;
    }

    private static JSONObject dropsData() throws Exception {
        if (sDropsDataCache == null) sDropsDataCache = new JSONObject(readExtAsset("ext_drops.json"));
        return sDropsDataCache;
    }

    private static List<int[]> dropsForForce(int fid) throws Exception {
        if (sDropsByForce == null) {
            sDropsByForce = new HashMap<Integer, List<int[]>>();
            JSONObject d = dropsData();
            JSONArray fids = d.optJSONArray("forcesId");
            JSONArray types = d.optJSONArray("toolType");
            JSONArray tids = d.optJSONArray("toolId");
            if (fids != null && types != null && tids != null) {
                int n = Math.min(fids.length(), Math.min(types.length(), tids.length()));
                for (int i = 0; i < n; i++) {
                    int ff = fids.optInt(i, 0);
                    Integer key = Integer.valueOf(ff);
                    List<int[]> list = sDropsByForce.get(key);
                    if (list == null) {
                        list = new ArrayList<int[]>();
                        sDropsByForce.put(key, list);
                    }
                    list.add(new int[]{types.optInt(i, 0), tids.optInt(i, 0)});
                }
            }
        }
        return sDropsByForce.get(Integer.valueOf(fid));
    }

    private static int[] rollDropForForce(int fid) throws Exception {
        List<int[]> list = dropsForForce(fid);
        if (list == null || list.isEmpty()) return null;
        return list.get(RND.nextInt(list.size()));
    }

    private static JSONObject towerStage(int floor) throws Exception {
        JSONArray stages = towerData().optJSONArray("stages");
        if (stages == null || stages.length() == 0) return null;
        int idx = Math.max(0, Math.min(stages.length() - 1, (floor - 1) / 5));
        return stages.optJSONObject(idx);
    }

    private static JSONObject towerMap(int mapId) throws Exception {
        JSONObject maps = towerData().optJSONObject("maps");
        return maps == null ? null : maps.optJSONObject(String.valueOf(mapId));
    }

    private static int[] towerCell(JSONObject map, int pos) {
        if (map == null) return null;
        JSONArray grid = map.optJSONArray("grid");
        if (grid == null) return null;
        for (int i = 0; i < grid.length(); i++) {
            JSONArray row = grid.optJSONArray(i);
            if (row != null && row.optInt(0, 0) == pos) {
                return new int[]{row.optInt(1, 0), row.optInt(2, 0)};
            }
        }
        return null;
    }

    private static JSONObject ensureTower(JSONObject st) throws Exception {
        JSONObject tw = st.optJSONObject("tw");
        if (tw == null) {
            tw = new JSONObject();
            tw.put("cur", 1);
            tw.put("passed", 0);
            st.put("tw", tw);
        }
        if (!tw.has("cur")) tw.put("cur", 1);
        if (!tw.has("passed")) tw.put("passed", 0);
        String td = today();
        if (!td.equals(tw.optString("day", ""))) {
            tw.put("day", td);
            tw.put("cleared", new JSONObject());
            tw.put("reset_used", 0);
            tw.put("floors", new JSONObject());
            tw.put("curfl", 0);
        }
        if (tw.optJSONObject("cleared") == null) tw.put("cleared", new JSONObject());
        if (tw.optJSONObject("floors") == null) tw.put("floors", new JSONObject());
        return tw;
    }

    private static JSONArray towerFloorList(JSONObject st) throws Exception {
        JSONObject tw = ensureTower(st);
        int passed = tw.optInt("passed", 0);
        int cur = Math.max(1, tw.optInt("cur", 1));
        JSONObject cleared = tw.optJSONObject("cleared");
        JSONArray out = new JSONArray();
        // 客户端转生塔列表每行代表一个 5 层关卡段（1-5、6-10…96-100），共 20 行；返回 100 行会导致每段重复显示 5 次
        for (int stage = 1; stage <= 20; stage++) {
            int first = (stage - 1) * 5 + 1;
            int last = stage * 5;
            int status, fl;
            if (passed >= last) {
                status = 1;
                fl = first;
            } else if (cur >= first && cur <= last) {
                status = 0;
                fl = cur;
            } else if (passed >= first) {
                status = 0;
                fl = Math.min(last, Math.max(first, passed + 1));
            } else {
                status = -1;
                fl = first;
            }
            JSONObject o = new JSONObject();
            o.put("fl", fl);
            o.put("sg", stage);
            o.put("st", status);
            o.put("ts", cleared != null && cleared.optInt(String.valueOf(last), 0) > 0 ? 1 : 0);
            out.put(o);
        }
        return out;
    }

    private static int towerForceId(int floor, int slot) {
        return 40000 + floor * 10 + slot;
    }

    private static boolean containsPos(JSONArray arr, int pos) {
        if (arr == null) return false;
        for (int i = 0; i < arr.length(); i++) if (arr.optInt(i, -1) == pos) return true;
        return false;
    }

    private static int towerBoxReward(JSONObject st, int floor) throws Exception {
        // 客户端道具表里 40012~40016 的出处为“宝塔箱子”（简陋/普通/精致/传奇/史诗的宝箱），开启后获得技能书
        int[] boxes = {40012, 40013, 40014, 40015, 40016};
        int tier = (Math.max(1, floor) - 1) / 20;
        int tid = boxes[Math.min(boxes.length - 1, Math.max(0, tier))];
        JSONObject tools = staticData().optJSONObject("tools");
        if (tools != null && tools.optJSONObject(String.valueOf(tid)) == null) tid = 40012;
        return tid;
    }

    private static JSONObject findTowerObject(JSONArray objects, int pos) {
        if (objects == null) return null;
        for (int i = 0; i < objects.length(); i++) {
            JSONObject o = objects.optJSONObject(i);
            if (o != null && o.optInt("pos", -1) == pos) return o;
        }
        return null;
    }

    private static JSONObject newTowerFloorState(JSONObject st, int floor) throws Exception {
        int mapId = ((floor - 1) % 200) + 1;
        JSONObject map = towerMap(mapId);
        if (map == null) return null;
        int start = map.optInt("start", 1);
        int end = map.optInt("end", 1);
        List<Integer> cells = new ArrayList<Integer>();
        JSONArray grid = map.optJSONArray("grid");
        if (grid != null) {
            for (int i = 0; i < grid.length(); i++) {
                JSONArray row = grid.optJSONArray(i);
                if (row == null) continue;
                int p = row.optInt(0, 0);
                int empty = row.optInt(1, 0);
                int deck = row.optInt(2, 0);
                if (empty == 1 && deck == 0 && p != start && p != end) cells.add(Integer.valueOf(p));
            }
        }
        Collections.shuffle(cells, RND);
        JSONArray objects = new JSONArray();
        JSONObject boss = new JSONObject();
        boss.put("mid", mapId);
        boss.put("fl", floor);
        boss.put("pos", end);
        boss.put("obt", 0);
        boss.put("psd", 0);
        boss.put("obid", towerForceId(floor, 1));
        objects.put(boss);
        int idx = 0;
        for (int slot = 2; slot <= 4 && idx < cells.size(); slot++) {
            JSONObject g = new JSONObject();
            g.put("mid", mapId);
            g.put("fl", floor);
            g.put("pos", cells.get(idx++).intValue());
            g.put("obt", 0);
            g.put("psd", 0);
            g.put("obid", towerForceId(floor, slot));
            objects.put(g);
        }
        for (int b = 0; b < 2 && idx < cells.size(); b++) {
            JSONObject o = new JSONObject();
            o.put("mid", mapId);
            o.put("fl", floor);
            o.put("pos", cells.get(idx++).intValue());
            o.put("obt", 1);
            o.put("psd", 0);
            o.put("obid", towerBoxReward(st, floor));
            objects.put(o);
        }
        JSONObject fs = new JSONObject();
        fs.put("mid", mapId);
        fs.put("start", start);
        fs.put("end", end);
        fs.put("objects", objects);
        fs.put("reached", new JSONArray());
        fs.put("pos", start);
        return fs;
    }

    private static JSONObject towerEnsureFloorState(JSONObject tw, JSONObject st, int floor) throws Exception {
        JSONObject floors = tw.getJSONObject("floors");
        JSONObject fs = floors.optJSONObject(String.valueOf(floor));
        if (fs != null) return fs;
        fs = newTowerFloorState(st, floor);
        if (fs != null) floors.put(String.valueOf(floor), fs);
        return fs;
    }

    private static JSONObject towerCurrentFloor(JSONObject tw, int floor, int mid) throws Exception {
        if (floor < 1 || floor > 100) return null;
        if (tw.optInt("curfl", 0) != floor) return null;
        JSONObject fs = tw.getJSONObject("floors").optJSONObject(String.valueOf(floor));
        if (fs == null) return null;
        if (mid > 0 && fs.optInt("mid", 0) != mid) return null;
        return fs;
    }

    private static long[] grantDropRow(JSONObject st, int toolType, int toolId, JSONObject u,
                                       JSONArray hls, JSONArray eqs, JSONArray tls, int lv) throws Exception {
        return grantDropRow(st, toolType, toolId, u, hls, eqs, tls, lv, 1);
    }

    private static long[] grantDropRow(JSONObject st, int toolType, int toolId, JSONObject u,
                                       JSONArray hls, JSONArray eqs, JSONArray tls, int lv, int count) throws Exception {
        int n = Math.max(1, count);
        long co = 0, exp = 0, gd = 0;
        if (toolType == 2) {
            co = (500L + Math.max(1, lv) * 60L) * n;
            if (u != null) addCopper(u, co);
        } else if (toolType == 5) {
            exp = (60L + Math.max(1, lv) * 12L) * n;
            if (u != null) gainUserExp(u, exp);
        } else if (toolType == 1) {
            gd = n;
            if (u != null) addGold(u, gd);
        } else if (toolType == 3001) {
            if (toolId > 0 && hls != null) {
                for (int i = 0; i < n; i++) hls.put(putHero(st, toolId));
            }
        } else if (toolId > 0) {
            addTool(st, toolId, n);
            if (tls != null) tls.put(toolDrop(toolId, n));
        }
        return new long[]{co, exp, gd};
    }

    private static List buildTowerDefenderUnits(int forceId, int floor, boolean isBoss, java.lang.reflect.Constructor unitCtor) throws Exception {
        JSONObject stage = towerStage(floor);
        int stageLv = stage == null ? Math.min(200, 20 + floor * 2) : Math.max(1, stage.optInt("level", 20));
        String bossName = stage == null ? "宝塔守卫" : stage.optString("bossName", "宝塔守卫");
        int color = Math.min(4, Math.max(0, (floor - 1) / 20));
        int count = isBoss ? 3 : 2;
        int[] iron = {943, 973, 981, 989, 997};
        List def = new ArrayList();
        for (int i = 0; i < count; i++) {
            boolean leader = i == 0 && isBoss;
            int shid;
            int lv;
            if (leader) {
                shid = heroVariant(bossName, color);
                if (shid <= 0) shid = pickPoolHero(color, forceId * 131 + floor * 17 + i * 37);
                lv = stageLv;
            } else {
                shid = iron[Math.abs(forceId + floor + i * 3) % iron.length];
                lv = Math.max(1, stageLv - 5);
            }
            JSONObject sh = staticHero(shid);
            String nm = sh == null ? (leader ? bossName : "塔内守卫") : sh.optString("heroName", leader ? bossName : "塔内守卫");
            int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
            int star = sh == null ? 1 : Math.max(1, sh.optInt("heroStar", 1));
            int hc = sh == null ? 0 : sh.optInt("color", 0);
            double hpMul = leader ? 2.1 : 1.0;
            double atkMul = leader ? 1.3 : 1.0;
            int hp = (int) ((900.0 + lv * 78.0 + star * 65.0 + hc * 75.0) * hpMul) + i * 35;
            int pha = (int) ((42.0 + lv * 3.7 + star * 2.5 + hc * 3.0) * atkMul) + i * 2;
            def.add(unitCtor.newInstance("d" + (i + 1), shid, nm, lv, Math.max(1, hp), Math.max(1, pha), skill));
        }
        return def;
    }

    private static boolean handleTowerExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        JSONObject tw = ensureTower(st);

        if (act.equals("Tower.usePower")) {
            if (u == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            u.put("fc", Math.max(0, u.optInt("fc", 0) - 10));
            save();
            JSONObject dt = new JSONObject();
            dt.put("fc", u.optInt("fc", 0));
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }

        if (act.equals("Tower.enter")) {
            String td = today();
            boolean fireGranted = false;
            int fireAmount = 0;
            JSONObject tu = st.optJSONObject("uinfo");
            int towerLv = tu == null ? 1 : tu.optInt("lv", 1);
            // 30 级开放转生塔，每日首次进入可领取 300 个引路幽火
            if (towerLv >= 30 && !td.equals(tw.optString("fire_day", ""))) {
                tw.put("fire_day", td);
                fireAmount = 300;
                addTool(st, 12002, fireAmount);
                fireGranted = true;
            }
            if (st.has("twmd")) st.remove("twmd");
            save();
            JSONObject dt = new JSONObject();
            dt.put("fls", towerFloorList(st));
            c.sendRsp(act, 1000, id, dt);
            if (fireGranted) {
                JSONArray fireTls = new JSONArray();
                fireTls.put(toolDrop(12002, fireAmount));
                JSONObject fd = new JSONObject();
                fd.put("tls", fireTls);
                c.push("Hero.pushTools", fd, 1000);
                refreshLight(c);
            }
            return true;
        }

        if (act.equals("Tower.enterFloor")) {
            int floor = req.optInt("fl", tw.optInt("cur", 1));
            int cur = Math.max(1, tw.optInt("cur", 1));
            if (floor < 1 || floor > 100) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (floor > cur) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            // 当天已通关的楼层仍允许进入（例如从上层走楼梯下来、回来开剩余宝箱），但怪物/宝箱状态沿用当日进度
            JSONObject fs = towerEnsureFloorState(tw, st, floor);
            if (fs == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            tw.put("curfl", floor);
            save();
            JSONObject dt = new JSONObject();
            dt.put("md", fs.optJSONArray("objects"));
            c.sendRsp(act, 1000, id, dt);
            return true;
        }

        if (act.equals("Tower.useTool")) {
            int floor = req.optInt("fl", 0);
            int mid = req.optInt("mid", 0);
            int pos = req.optInt("pos", 0);
            JSONObject fs = towerCurrentFloor(tw, floor, mid);
            if (fs == null || towerCell(towerMap(mid), pos) == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONArray reached = fs.optJSONArray("reached");
            if (reached == null) {
                reached = new JSONArray();
                fs.put("reached", reached);
            }
            if (!containsPos(reached, pos)) {
                if (findTowerObject(fs.optJSONArray("objects"), pos) != null || toolCount(st, 12002) < 1) {
                    c.sendRsp(act, 2001, id, new JSONObject());
                    return true;
                }
                addTool(st, 12002, -1);
                reached.put(pos);
                fs.put("pos", pos);
                save();
            }
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }

        if (act.equals("Tower.openBox")) {
            int floor = req.optInt("fl", 0);
            int mid = req.optInt("mid", 0);
            int pos = req.optInt("pos", 0);
            JSONObject fs = towerCurrentFloor(tw, floor, mid);
            if (fs == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONObject obj = findTowerObject(fs.optJSONArray("objects"), pos);
            if (obj == null || obj.optInt("obt", -1) != 1 || obj.optInt("psd", 0) == 1) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONArray reached = fs.optJSONArray("reached");
            if (reached == null) {
                reached = new JSONArray();
                fs.put("reached", reached);
            }
            boolean newly = !containsPos(reached, pos);
            if (newly && toolCount(st, 12002) < 1) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            int tid = obj.optInt("obid", 11001);
            JSONObject tools = staticData().optJSONObject("tools");
            if (tid <= 0 || (tools != null && tools.optJSONObject(String.valueOf(tid)) == null)) tid = 11001;
            obj.put("psd", 1);
            if (newly) {
                addTool(st, 12002, -1);
                reached.put(pos);
                fs.put("pos", pos);
            }
            addTool(st, tid, 1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("tid", tid);
            c.sendRsp(act, 1000, id, dt);
            JSONArray boxTools = new JSONArray();
            boxTools.put(toolDrop(tid, toolCount(st, tid)));
            JSONObject boxPush = new JSONObject();
            boxPush.put("tls", boxTools);
            c.push("Hero.pushTools", boxPush, 1000);
            return true;
        }

        if (act.equals("Tower.fight")) {
            int floor = req.optInt("fl", 0);
            int mid = req.optInt("mid", 0);
            int pos = req.optInt("pos", 0);
            JSONObject fs = towerCurrentFloor(tw, floor, mid);
            if (fs == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONObject obj = findTowerObject(fs.optJSONArray("objects"), pos);
            if (obj == null || obj.optInt("obt", -1) != 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (obj.optInt("psd", 0) == 1) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            int forceId = obj.optInt("obid", 0);
            if (forceId < 40000 || forceId >= 42000) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            boolean isBoss = pos == fs.optInt("end", -1);
            int clearedToday = tw.getJSONObject("cleared").optInt(String.valueOf(floor), 0);
            if (isBoss && clearedToday > 0) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            JSONArray reached = fs.optJSONArray("reached");
            if (reached == null) {
                reached = new JSONArray();
                fs.put("reached", reached);
            }
            boolean newly = !containsPos(reached, pos);
            if (newly && toolCount(st, 12002) < 1) {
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
                String p = "a" + i;
                atk.add(unitCtor.newInstance(p, shid, name, h.optInt("lv", 1),
                        Math.max(1, h.optInt("hp", 1000) + soulAttrBonus(st, uhid, 3)),
                        Math.max(1, h.optInt("pha", 100) + soulAttrBonus(st, uhid, 1)), skill));
                learned.put(p, learnedSkids(st, uhid));
            }
            if (atk.isEmpty()) {
                c.sendRsp(act, 2103, id, new JSONObject());
                return true;
            }
            List def = buildTowerDefenderUnits(forceId, floor, isBoss, unitCtor);
            battleLearned = learned;
            JSONObject sim;
            try {
                sim = simulateBattle(atk, def);
            } finally {
                battleLearned = null;
            }
            int rf = sim.optInt("rf", 3);
            String rp = sim.optJSONObject("rp") == null ? "{}" : sim.optJSONObject("rp").toString();
            JSONArray hlsOut = new JSONArray();
            JSONArray eqsOut = new JSONArray();
            JSONArray tlsOut = new JSONArray();
            long co = 0, exp = 0, gd = 0;
            JSONObject stage = towerStage(floor);
            String dun = isBoss ? (stage == null ? "宝塔守卫" : stage.optString("bossName", "宝塔守卫")) : "塔内守卫";
            // 走到新的怪物格无论胜负都消耗 1 个引路幽火并记录已到达（与客户端结算一致）
            if (newly) {
                addTool(st, 12002, -1);
                reached.put(pos);
            }
            fs.put("pos", pos);
            if (rf == 1) {
                co += 40L * floor + 400L;
                exp += 15L * floor + 60L;
                if (u != null) {
                    addCopper(u, co);
                    gainUserExp(u, exp);
                }
                int[] row = rollDropForForce(forceId);
                if (row != null) {
                    long[] extra = grantDropRow(st, row[0], row[1], u, hlsOut, eqsOut, tlsOut,
                            stage == null ? floor : stage.optInt("level", floor));
                    co += extra[0];
                    exp += extra[1];
                    gd += extra[2];
                }
                obj.put("psd", 1);
                if (isBoss) {
                    JSONObject cleared = tw.getJSONObject("cleared");
                    cleared.put(String.valueOf(floor), 1);
                    if (floor >= tw.optInt("passed", 0)) tw.put("passed", floor);
                    if (floor >= tw.optInt("cur", 1)) tw.put("cur", Math.min(100, floor + 1));
                }
                bumpTaskCounters(st, "tower", 1);
            }
            save();
            JSONObject dr = drop(co, exp, gd, tlsOut);
            dr.put("hls", hlsOut);
            dr.put("eqs", eqsOut);
            JSONObject dt = new JSONObject();
            dt.put("tp", 3);
            dt.put("rf", rf);
            dt.put("rp", rp);
            dt.put("fid", forceId);
            dt.put("mfid", 0);
            dt.put("mefid", 0);
            dt.put("adf", 0);
            dt.put("eadf", 0);
            dt.put("bgid", 2);
            dt.put("dun", dun);
            dt.put("pkt", 0);
            dt.put("cp", 1);
            dt.put("dr", dr);
            c.sendRsp(act, 1000, id, dt);
            if (rf == 1) refreshLight(c);
            return true;
        }

        if (act.equals("Tower.reset")) {
            int vl = u == null ? 0 : u.optInt("vl", 0);
            JSONObject vlc = staticData().optJSONObject("vipLevels");
            JSONObject vrow = vlc == null ? null : vlc.optJSONObject(String.valueOf(vl));
            int limit = vrow == null ? 0 : vrow.optInt("resetTowerTimesLimit", 0);
            int used = tw.optInt("reset_used", 0);
            if (used >= limit) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            if (u == null || u.optLong("gd", 0) < 200) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            addGold(u, -200);
            tw.put("reset_used", used + 1);
            tw.put("cur", 1);
            tw.put("passed", 0);
            tw.put("cleared", new JSONObject());
            tw.put("floors", new JSONObject());
            tw.put("curfl", 0);
            save();
            JSONObject dt = new JSONObject();
            dt.put("fls", towerFloorList(st));
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        return false;
    }

    // ---------------------------------------------------------------- dispatch

    private static boolean dispatch(LocalServer.Client c, String act, Object id, JSONObject req) throws Exception {
        JSONObject st = state();

        // ---- task center / devour tracking
        if (act.equals("Task.receive")) return handleTaskReceiveExt(c, act, id, req, st);
        if (act.equals("Hero.devourPre") || act.equals("Hero.devour")) {
            return handleDevourExt(c, act, id, req, st);
        }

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
        if (act.equals("Scene.loadForces")) return handleSceneLoadForcesExt(c, act, id, st);
        if (act.equals("Scene.eliteStatus")) return handleEliteStatusExt(c, act, id, req, st);
        if (act.equals("Scene.resetElite")) return handleEliteResetExt(c, act, id, req, st);
        if (act.equals("Boss.challengeElite")) return handleEliteBossExt(c, act, id, req, st);
        if (act.equals("Scene.sweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.getSweepStatus")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.finishSweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.stopSweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.receiveSweep")) return handleSweep(c, act, id, req, st);
        if (act.equals("Scene.resetForcesTimes")) {
            return handleResetForcesTimes(c, act, id, req, st);
        }
        if (act.equals("User.resumePower")) {
            return handleResumePower(c, act, id, st);
        }
        if (act.equals("Equipment.upgradePre") || act.equals("Equipment.upgrade") || act.equals("Equipment.autoUpgrade")) {
            return handleEquipUpgradeExt(c, act, id, req, st);
        }
        if (act.equals("Equipment.merge")) {
            return handleEquipMergeExt(c, act, id, req, st);
        }

        if (act.equals("Battle.pass")) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }

        if (act.equals("Rank.getRanks")) return handleRank(c, act, id, st);

        // ---- authentic economy: tavern, gift boxes, activity dungeons
        if (act.equals("Tavern.draw")) return handleTavernDraw(c, act, id, req, st);
        if (act.equals("Mall.getMallList")) return handleMallListExt(c, act, id, req, st);
        if (act.equals("Mall.buy")) return handleMallBuyExt(c, act, id, req, st);
        if (act.equals("Tool.openGiftBox")) return handleOpenGiftBoxExt(c, act, id, req, st);
        if (act.equals("Scene.getForcesTimes")) return handleGetForcesTimes(c, act, id);
        if (act.equals("Scene.assault")) return handleSceneAssaultExt(c, act, id, req, st);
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

        // ---- 武魂系统
        if (act.equals("Soul.enter") || act.equals("Soul.pickup") || act.equals("Soul.autoRefine")
                || act.equals("Soul.call") || act.equals("Soul.dress") || act.equals("Soul.unload")
                || act.equals("Soul.upgrad") || act.equals("Soul.sell")) {
            return handleSoulExt(c, act, id, req, st);
        }
        if (act.equals("User.getStarterGuide")) return handleStarterGuide(c, act, id, st);
        if (act.equals("System.getAnnouncement")) return handleAnnouncement(c, act, id, st);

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
        if (act.startsWith("Tower.")) {
            return handleTowerExt(c, act, id, req, st);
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

    // ---------------------------------------------------------------- elite reset / power / equip merge

    private static boolean handleResetForcesTimes(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONObject u = st.optJSONObject("uinfo");
        int used = st.optInt("rsft", 0);
        int limit = resetForcesLimit(st);
        if (limit <= 0 || used >= limit) {
            c.sendRsp(act, 2004, id, new JSONObject());
            return true;
        }
        if (u.optLong("gd", 0) < 200) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        JSONArray sids = req.optJSONArray("sids");
        if (sids == null || sids.length() == 0) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONObject forces = staticData().optJSONObject("forces");
        JSONObject ft = st.optJSONObject("force_times");
        if (ft == null) {
            ft = new JSONObject();
            st.put("force_times", ft);
        }
        int cleared = 0;
        if (forces != null) {
            for (int i = 0; i < sids.length(); i++) {
                int sid = sids.optInt(i, 0);
                Iterator<String> it = forces.keys();
                while (it.hasNext()) {
                    JSONObject f = forces.optJSONObject(it.next());
                    if (f == null) continue;
                    int fid = f.optInt("forcesId", 0);
                    if (sid > 0 && f.optInt("sceneId", 0) == sid && (fid >= 20000 && fid < 30000)) {
                        ft.remove(String.valueOf(fid));
                        cleared++;
                    }
                }
            }
        }
        if (cleared == 0) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        addGold(u, -200);
        int rsft = used + 1;
        st.put("rsft", rsft);
        save();
        JSONObject dt = new JSONObject();
        dt.put("rsft", rsft);
        dt.put("gd", u.optLong("gd", 0));
        c.sendRsp(act, 1000, id, dt);
        pushUinfo(c, u);
        return true;
    }

    private static boolean handleResumePower(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        tickPower(st);
        JSONObject u = st.optJSONObject("uinfo");
        int max = powerMax(st);
        if (u.optInt("fc", 0) >= max) {
            c.sendRsp(act, 2003, id, new JSONObject());
            return true;
        }
        int price = Math.max(1, st.optInt("nbpc", 10));
        if (u.optLong("gd", 0) < price) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        String td = today();
        if (!td.equals(st.optString("pbuy_date", ""))) {
            st.put("pbuy_date", td);
            st.put("pbuy_cnt", 0);
        }
        int bought = st.optInt("pbuy_cnt", 0);
        if (bought >= buyPowerLimit(st)) {
            c.sendRsp(act, 2004, id, new JSONObject());
            return true;
        }
        addGold(u, -price);
        u.put("fc", max);
        u.put("fat", now() + Math.max(1000L, u.optLong("fai", 300000L)));
        int nextPrice = price + 10;
        st.put("nbpc", nextPrice);
        st.put("pbuy_cnt", bought + 1);
        save();
        JSONObject dt = new JSONObject();
        dt.put("uinfo", u);
        dt.put("nbpc", nextPrice);
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    private static JSONObject makeGiftEquip(JSONObject st, int seid) throws Exception {
        JSONObject es = staticData().optJSONObject("equipments");
        JSONObject se = es == null ? null : es.optJSONObject(String.valueOf(seid));
        if (se == null) return null;
        long ueid = st.optLong("next_ueid", 50001L);
        st.put("next_ueid", ueid + 1L);
        int type = se.optInt("type", 1);
        int color = se.optInt("color", 0);
        JSONObject eq = new JSONObject();
        eq.put("uhid", "");
        eq.put("ueid", ueid);
        eq.put("seid", seid);
        eq.put("etype", type);
        eq.put("elv", 1);
        eq.put("pha", color * 1000 + 300);
        eq.put("phd", color * 60 + 150);
        eq.put("life", color * 500 + 1500);
        eq.put("pric", color * 1000 + 5000);
        JSONObject uep = new JSONObject();
        uep.put("pha", 0);
        uep.put("phd", 0);
        uep.put("life", 0);
        eq.put("uep", uep);
        eq.put("st", 1);
        JSONArray eqs = st.optJSONArray("eqs");
        if (eqs == null) {
            eqs = new JSONArray();
            st.put("eqs", eqs);
        }
        eqs.put(eq);
        return eq;
    }

    private static JSONObject equipViewExt(JSONObject eq) throws Exception {
        JSONObject o = new JSONObject();
        Object uhid = eq.opt("uhid");
        o.put("uhid", uhid == null || uhid == JSONObject.NULL ? "" : uhid);
        o.put("st", eq.optInt("st", 1));
        o.put("ueid", eq.opt("ueid"));
        o.put("seid", eq.opt("seid"));
        o.put("etype", eq.opt("etype"));
        o.put("elv", eq.opt("elv"));
        o.put("pha", eq.opt("pha"));
        o.put("phd", eq.opt("phd"));
        o.put("life", eq.opt("life"));
        o.put("ur", 80);
        o.put("pric", eq.opt("pric"));
        JSONObject uep = eq.optJSONObject("uep");
        if (uep == null) {
            uep = new JSONObject();
            uep.put("pha", 0);
            uep.put("phd", 0);
            uep.put("life", 0);
        }
        o.put("uep", uep);
        return o;
    }

    /** 装备进阶：严格校验等级/VIP/材料或元宝，不再材料不足仍扣 20 元宝或免费进阶。 */
    private static JSONObject findEquipObj(JSONObject st, long ueid) {
        JSONArray eqs = st.optJSONArray("eqs");
        if (eqs == null) return null;
        for (int i = 0; i < eqs.length(); i++) {
            JSONObject e = eqs.optJSONObject(i);
            if (e != null && e.optLong("ueid", 0) == ueid) return e;
        }
        return null;
    }

    private static JSONObject staticEquipDef(int seid) throws Exception {
        JSONObject es = staticData().optJSONObject("equipments");
        return es == null ? null : es.optJSONObject(String.valueOf(seid));
    }

    private static JSONObject heroOfEquip(JSONObject st, JSONObject eq) {
        if (eq == null) return null;
        String uhid = eq.opt("uhid") == null || eq.opt("uhid") == JSONObject.NULL ? "" : String.valueOf(eq.opt("uhid"));
        if (uhid.length() == 0) return null;
        return findHero(st, optLongSafe(uhid));
    }

    /** 装备强化：返回完整装备视图（含 uhid/st），成功后推送完整用户数据，保证等级与属性立即刷新。 */
    private static boolean handleEquipUpgradeExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        long ueid = req.optLong("ueid", 0);
        JSONObject eq = findEquipObj(st, ueid);
        if (eq == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONObject se = staticEquipDef(eq.optInt("seid", 0));
        int maxLevel = se == null ? 100 : se.optInt("maxLevel", 100);
        if (maxLevel <= 0) maxLevel = 100;
        int elv = Math.max(1, eq.optInt("elv", 1));
        JSONObject u = st.optJSONObject("uinfo");
        int playerLv = u == null ? 1 : Math.max(1, u.optInt("lv", 1));
        // 装备强化等级同时受品质上限与主公等级限制（如主公 9 级，装备最高强化到 9 级）
        int cap = Math.min(maxLevel, playerLv);
        long cost = (long) elv * 50L + 200L;

        if (act.equals("Equipment.upgradePre")) {
            JSONObject dt = new JSONObject();
            dt.put("st", elv >= cap ? -2 : 1);
            dt.put("co", cost);
            dt.put("eq", equipViewExt(eq));
            c.sendRsp(act, 1000, id, dt);
            return true;
        }

        if (act.equals("Equipment.autoUpgrade")) {
            if (elv >= maxLevel) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            if (elv >= playerLv) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            if (u == null || u.optLong("co", 0L) < cost) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int gained = 0;
            while (elv < cap && gained < 50) {
                long curCost = (long) elv * 50L + 200L;
                if (u.optLong("co", 0L) < curCost) break;
                addCopper(u, -curCost);
                elv++;
                eq.put("elv", elv);
                eq.put("pha", eq.optInt("pha", 0) + 30);
                eq.put("phd", eq.optInt("phd", 0) + 15);
                eq.put("life", eq.optInt("life", 0) + 120);
                gained++;
            }
            if (gained <= 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            save();
            JSONObject dt = new JSONObject();
            dt.put("st", elv >= cap ? -1 : 1);
            dt.put("co", (long) elv * 50L + 200L);
            dt.put("al", gained);
            dt.put("rt", "100%");
            dt.put("eq", equipViewExt(eq));
            dt.put("eqPre", equipViewExt(eq));
            JSONObject hero = heroOfEquip(st, eq);
            if (hero != null) dt.put("hero", hero);
            dt.put("uhid", eq.opt("uhid") == null || eq.opt("uhid") == JSONObject.NULL ? "" : String.valueOf(eq.opt("uhid")));
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }

        // Equipment.upgrade 单次强化
        if (u == null || u.optLong("co", 0L) < cost) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        if (elv >= maxLevel) {
            c.sendRsp(act, 2004, id, new JSONObject());
            return true;
        }
        if (elv >= playerLv) {
            c.sendRsp(act, 2003, id, new JSONObject());
            return true;
        }
        addCopper(u, -cost);
        elv++;
        eq.put("elv", elv);
        eq.put("pha", eq.optInt("pha", 0) + 30);
        eq.put("phd", eq.optInt("phd", 0) + 15);
        eq.put("life", eq.optInt("life", 0) + 120);
        save();
        JSONObject dt = new JSONObject();
        dt.put("st", 1);
        dt.put("co", (long) elv * 50L + 200L);
        dt.put("eq", equipViewExt(eq));
        dt.put("eqPre", equipViewExt(eq));
        JSONObject hero = heroOfEquip(st, eq);
        if (hero != null) dt.put("hero", hero);
        dt.put("uhid", eq.opt("uhid") == null || eq.opt("uhid") == JSONObject.NULL ? "" : String.valueOf(eq.opt("uhid")));
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    private static boolean handleEquipMergeExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        long ueid = req.optLong("ueid", 0);
        JSONArray eqs = st.optJSONArray("eqs");
        JSONObject eq = null;
        int eqIdx = -1;
        if (eqs != null) {
            for (int i = 0; i < eqs.length(); i++) {
                JSONObject e = eqs.optJSONObject(i);
                if (e != null && e.optLong("ueid", 0) == ueid) {
                    eq = e;
                    eqIdx = i;
                    break;
                }
            }
        }
        if (eq == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int seid = eq.optInt("seid", 0);
        JSONObject upgrades = staticData().optJSONObject("equipUpgrade");
        int nextSeid = upgrades == null ? 0 : upgrades.optInt(String.valueOf(seid), 0);
        JSONObject curStatic = staticData().optJSONObject("equipments") == null ? null : staticData().optJSONObject("equipments").optJSONObject(String.valueOf(seid));
        JSONObject nextStatic = (nextSeid <= 0 || staticData().optJSONObject("equipments") == null) ? null : staticData().optJSONObject("equipments").optJSONObject(String.valueOf(nextSeid));
        if (nextSeid <= 0 || nextStatic == null) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        int curMax = curStatic == null ? 100 : curStatic.optInt("maxLevel", 100);
        // 装备进阶需要先把当前品质强化到等级上限；未满级才返回 2001「装备等级不足」
        if (eq.optInt("elv", 1) < curMax) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int nextColor = nextStatic.optInt("color", 0);
        int nextMax = nextStatic.optInt("maxLevel", 140);
        int tp = req.optInt("tp", 0);
        JSONObject u = st.optJSONObject("uinfo");
        if (tp == 1) {
            int vip = u == null ? 0 : u.optInt("vl", 0);
            if (vip < 6) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            int cost = nextColor * 50;
            if (u.optLong("gd", 0) < cost) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            addGold(u, -cost);
        } else {
            JSONObject toolsMap = staticData().optJSONObject("equipUpgradeTool");
            JSONObject needTool = toolsMap == null ? null : toolsMap.optJSONObject(String.valueOf(seid));
            if (needTool == null) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            int needId = needTool.optInt("toolId", 0);
            int needNum = needTool.optInt("toolNum", 0);
            if (needId <= 0 || needNum <= 0 || toolCount(st, needId) < needNum) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            addTool(st, needId, -needNum);
        }
        long elv = Math.min(eq.optInt("elv", 1), nextMax);
        String uhid = eq.opt("uhid") == null ? "" : String.valueOf(eq.opt("uhid"));
        JSONObject ne = new JSONObject();
        ne.put("uhid", uhid);
        ne.put("ueid", ueid);
        ne.put("seid", nextSeid);
        ne.put("etype", nextStatic.optInt("type", eq.optInt("etype", 1)));
        ne.put("elv", elv);
        ne.put("pha", nextColor * 1000 + 300);
        ne.put("phd", nextColor * 60 + 150);
        ne.put("life", nextColor * 500 + 1500);
        ne.put("pric", nextColor * 1000 + 5000);
        JSONObject uep = eq.optJSONObject("uep");
        if (uep == null) {
            uep = new JSONObject();
            uep.put("pha", 0);
            uep.put("phd", 0);
            uep.put("life", 0);
        }
        ne.put("uep", uep);
        ne.put("st", 1);
        eqs.put(eqIdx, ne);
        bumpTaskCounters(st, "equip_merge", 1);
        save();
        JSONObject dt = new JSONObject();
        dt.put("eq", equipViewExt(ne));
        dt.put("eqPre", equipViewExt(ne));
        dt.put("st", 1);
        dt.put("tp", tp);
        JSONObject hero = null;
        if (uhid.length() > 0) hero = findHero(st, optLongSafe(uhid));
        if (hero != null) dt.put("hero", hero);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    private static long optLongSafe(String s) {
        try {
            return Long.parseLong(s.trim());
        } catch (Throwable ignore) {
            return 0L;
        }
    }

    // ---------------------------------------------------------------- sweep

    private static boolean forcePassed(JSONObject st, int fid) {
        if (fid >= 20000 && fid < 30000) {
            int efid = st.optInt("efid", 0);
            if (fid < efid) return true;
            if (fid == efid && st.optInt("eadf", 0) == 1
                    && (efid >= 28012 || efid == 27012)) return true;
            return false;
        }
        if (fid >= 100 && fid < 20000) {
            int mfid = st.optInt("fid", 0);
            if (fid < mfid) return true;
            if (fid == mfid && st.optInt("adf", 0) == 1
                    && (mfid >= 8012 || mfid == 7012)) return true;
            return false;
        }
        return false;
    }

    /** 当前已开放（可挑战）的剧情/精英关卡：允许挑战当前前沿关卡（即使尚未通关）。 */
    private static boolean forceOpen(JSONObject st, int fid) {
        if (fid >= 20000 && fid < 30000) return fid <= st.optInt("efid", 0);
        if (fid >= 100 && fid < 20000) return fid <= st.optInt("fid", 0);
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
            JSONObject curSwp = st.optJSONObject("swp");
            if (curSwp != null && curSwp.optInt("sta", 2) == 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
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
            swp.put("et", n + ts * 2L * 60L * 1000L);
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
            long remain = swp.optLong("et", 0) - now();
            int mins = (int) Math.max(1L, (remain + 59999L) / 60000L);
            int cost = mins * 10;
            JSONObject u = st.optJSONObject("uinfo");
            if (u.optLong("gd", 0) < cost) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            addGold(u, -cost);
            swp.put("et", now());
            swp.put("sta", 1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("st", 1);
            dt.put("gd", u.optLong("gd", 0));
            c.sendRsp(act, 1000, id, dt);
            pushUinfo(c, u);
            return true;
        }
        if (act.equals("Scene.stopSweep")) {
            JSONObject swp = st.optJSONObject("swp");
            if (swp == null || swp.optInt("sta", -2) != 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int fid = swp.optInt("fid", 0);
            int ts = swp.optInt("ts", 0);
            JSONObject ft = st.optJSONObject("force_times");
            if (ft != null && fid > 0 && ts > 0) {
                int used = ft.optInt(String.valueOf(fid), 0);
                ft.put(String.valueOf(fid), Math.max(0, used - ts));
            }
            swp.put("sta", -1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("fid", fid);
            dt.put("ts", ts);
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
            int lv = recommendedLevel(fid);
            JSONObject u = st.optJSONObject("uinfo");
            long co = ts * (500L + lv * 60L);
            long exp = ts * (60L + lv * 12L);
            addCopper(u, co);
            gainUserExp(u, exp);
            JSONArray tls = new JSONArray();
            int tid = soulToolForLevel(lv);
            addTool(st, tid, ts);
            tls.put(toolDrop(tid, ts));
            addTool(st, 40008, ts);
            tls.put(toolDrop(40008, ts));
            if (ts >= 5) {
                addTool(st, 40009, 2);
                tls.put(toolDrop(40009, 2));
            }
            if (RND.nextInt(100) < 15) {
                addTool(st, 40012, 1);
                tls.put(toolDrop(40012, 1));
            }
            if (RND.nextInt(100) < 12) {
                addTool(st, 11051, 2);
                tls.put(toolDrop(11051, 2));
            }
            swp.put("sta", 2);
            bumpTaskCounters(st, "sweep", 1);
            save();
            JSONObject dr = drop(co, exp, 0, tls);
            JSONObject dt = new JSONObject();
            dt.put("dr", dr);
            dt.put("fid", fid);
            dt.put("ts", ts);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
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
            tickPower(st);
            int fc = Math.min(powerMax(st), u.optInt("fc", 0) + 10);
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
            dt.put("date", today());
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Activity.getLoginReward")) {
            String wantDate = req.optString("date", "");
            if (wantDate.length() > 0 && !wantDate.equals(today())) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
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
            lor.put("st", 0);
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
            JSONArray hls = new JSONArray();
            JSONArray eqs = new JSONArray();
            long co = 0, gd = 0;
            JSONObject onlineGifts = staticData().optJSONObject("onlineGifts");
            JSONArray list = onlineGifts == null ? null : onlineGifts.optJSONArray(String.valueOf(stp));
            if (list != null) {
                for (int i = 0; i < list.length(); i++) {
                    JSONObject it = list.optJSONObject(i);
                    if (it == null) continue;
                    int tt = it.optInt("toolType", 0);
                    int tid = it.optInt("toolId", 0);
                    int num = it.optInt("toolNum", 0);
                    if (num <= 0) continue;
                    if (tt == 1) {
                        gd += num;
                    } else if (tt == 2) {
                        co += num;
                    } else if (tt == 6) {
                        u.put("hbl", u.optInt("hbl", BAG_DEFAULT) + num);
                    } else if (tt == 7) {
                        u.put("ebl", u.optInt("ebl", BAG_DEFAULT) + num);
                    } else if (tt == 2001) {
                        JSONObject eq = makeGiftEquip(st, tid);
                        if (eq != null) eqs.put(eq);
                    } else if (tt == 3001) {
                        for (int k = 0; k < num; k++) hls.put(putHero(st, tid));
                    } else if (tid > 0) {
                        addTool(st, tid, num);
                        tls.put(toolDrop(tid, num));
                    }
                }
            } else {
                // 兼容缺失静态表：按旧逻辑发放
                if (stp == 1) co = 5000;
                else if (stp == 2) { addTool(st, 11001, 2); tls.put(toolDrop(11001, 2)); }
                else if (stp == 3) co = 10000;
                else if (stp == 4) gd = 20;
                else if (stp == 5) { addTool(st, 11005, 2); tls.put(toolDrop(11005, 2)); }
                else if (stp == 6) gd = 50;
                else { addTool(st, 11068, 1); tls.put(toolDrop(11068, 1)); }
            }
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
            JSONObject dr = drop(co, 0, gd, tls);
            dr.put("hls", hls);
            dr.put("eqs", eqs);
            dt.put("dr", dr);
            c.sendRsp(act, 1000, id, dt);
            refresh(c);
            return true;
        }
        return false;
    }

    // ---------------------------------------------------------------- hero sell

    private static boolean heroSoldContains(JSONArray uhids, long uhid) {
        if (uhids == null) return false;
        for (int i = 0; i < uhids.length(); i++) {
            if (uhids.optLong(i, 0) == uhid) return true;
        }
        return false;
    }

    private static boolean handleHeroSell(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONArray uhids = req.optJSONArray("uhids");
        JSONArray hls = st.optJSONArray("hls");
        JSONObject u = st.optJSONObject("uinfo");
        if (uhids == null || uhids.length() == 0 || hls == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        // 先整体校验：不存在 / 上阵 / 锁定 / 已穿戴装备 都拒绝且不扣任何武将
        for (int k = 0; k < uhids.length(); k++) {
            long want = uhids.optLong(k, 0);
            JSONObject target = null;
            for (int i = 0; i < hls.length(); i++) {
                JSONObject h = hls.optJSONObject(i);
                if (h != null && h.optLong("uhid", 0) == want) {
                    target = h;
                    break;
                }
            }
            if (target == null) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            if (target.optInt("pos", 0) > 0) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            if (target.optInt("ls", 0) == 1) {
                c.sendRsp(act, 2007, id, new JSONObject());
                return true;
            }
            JSONArray eqs = st.optJSONArray("eqs");
            if (eqs != null) {
                for (int e = 0; e < eqs.length(); e++) {
                    JSONObject eq = eqs.optJSONObject(e);
                    if (eq == null) continue;
                    String uhidStr = eq.optString("uhid", "");
                    if (uhidStr.length() > 0 && optLongSafe(uhidStr) == want) {
                        c.sendRsp(act, 2003, id, new JSONObject());
                        return true;
                    }
                }
            }
        }
        long co = 0;
        JSONArray kept = new JSONArray();
        JSONArray soldIds = new JSONArray();
        for (int i = 0; i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h == null) continue;
            long uhid = h.optLong("uhid", 0);
            if (heroSoldContains(uhids, uhid)) {
                long price = h.optLong("price", 0L);
                if (price <= 0L) price = 1000L + h.optInt("lv", 1) * 100L;
                co += price;
                soldIds.put(String.valueOf(uhid));
            } else {
                kept.put(h);
            }
        }
        st.put("hls", kept);
        // 清理被卖武将的已学被动技能
        JSONArray hskls = st.optJSONArray("hskls");
        if (hskls != null) {
            JSONArray keptSkills = new JSONArray();
            for (int i = 0; i < hskls.length(); i++) {
                JSONObject sk = hskls.optJSONObject(i);
                if (sk == null) continue;
                if (!heroSoldContains(uhids, sk.optLong("uhid", 0))) keptSkills.put(sk);
            }
            st.put("hskls", keptSkills);
        }
        addCopper(u, co);
        save();
        JSONObject dt = new JSONObject();
        dt.put("co", u.optLong("co", 0));
        dt.put("uhids", soldIds);
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
        return true;
    }

    // ---------------------------------------------------------------- task center (任务中心)

    private static JSONObject taskReward(int tt, int tid, int cnt) throws Exception {
        JSONObject o = new JSONObject();
        o.put("tt", tt);
        o.put("tid", tid);
        o.put("cnt", cnt);
        return o;
    }

    private static JSONObject taskItem(int tid, int cnt) throws Exception {
        return taskReward(1001, tid, cnt);
    }

    private static JSONObject taskSilver(int cnt) throws Exception {
        return taskReward(2, 0, cnt);
    }

    private static JSONObject taskGold(int cnt) throws Exception {
        return taskReward(1, 0, cnt);
    }

    private static JSONArray taskRewards(JSONObject... items) {
        JSONArray arr = new JSONArray();
        for (int i = 0; i < items.length; i++) arr.put(items[i]);
        return arr;
    }

    private static JSONObject taskDef(int tid, String tn, String desc, int need, int img, int sort,
                                      int daily, String kind, JSONArray dr) throws Exception {
        JSONObject o = new JSONObject();
        o.put("tid", tid);
        o.put("tn", tn);
        o.put("desc", desc);
        o.put("need", need);
        o.put("img", img);
        o.put("sort", sort);
        o.put("daily", daily);
        o.put("kind", kind);
        o.put("dr", dr);
        return o;
    }

    private static JSONArray taskDefinitions() throws Exception {
        JSONArray arr = new JSONArray();
        // 初始任务（保留原版 1~3 号任务，奖励与界面展示一致）
        arr.put(taskDef(1, "初出茅庐", "开启主公之路，领取新手见面礼", 1, 1, 1, 0, "fixed",
                taskRewards(taskItem(11001, 10), taskSilver(10000))));
        arr.put(taskDef(2, "招兵买马", "招募武将于麾下，壮大阵容", 1, 2, 2, 0, "fixed",
                taskRewards(taskItem(11001, 8), taskItem(40008, 1), taskSilver(10000))));
        arr.put(taskDef(3, "富甲一方", "积累军资，为征战天下做好准备", 1, 3, 3, 0, "fixed",
                taskRewards(taskItem(11002, 3), taskSilver(30000))));
        // 成长任务（按剧情进度、武将数量/等级/品质、招募与培养次数推进）
        arr.put(taskDef(4, "初战告捷", "通关 1 个剧情关卡", 1, 4, 4, 0, "story",
                taskRewards(taskItem(11001, 10), taskItem(40008, 1), taskSilver(10000))));
        arr.put(taskDef(5, "小试牛刀", "通关 5 个剧情关卡", 5, 5, 5, 0, "story",
                taskRewards(taskItem(11002, 3), taskItem(40008, 2), taskSilver(30000))));
        arr.put(taskDef(6, "崭露头角", "通关 12 个剧情关卡（完成第一章）", 12, 6, 6, 0, "story",
                taskRewards(taskItem(11003, 3), taskItem(40009, 1), taskSilver(80000))));
        arr.put(taskDef(7, "百战之师", "通关 30 个剧情关卡", 30, 7, 7, 0, "story",
                taskRewards(taskItem(11004, 2), taskItem(40009, 3), taskSilver(150000))));
        arr.put(taskDef(8, "统御有方", "拥有 6 名武将", 6, 8, 8, 0, "heroes",
                taskRewards(taskItem(11001, 15), taskSilver(20000))));
        arr.put(taskDef(9, "广纳贤才", "拥有 12 名武将", 12, 9, 9, 0, "heroes",
                taskRewards(taskItem(11002, 5), taskItem(40002, 1), taskSilver(50000))));
        arr.put(taskDef(10, "精兵强将", "拥有 1 名 20 级武将", 20, 10, 10, 0, "herolv",
                taskRewards(taskItem(40008, 2), taskSilver(20000))));
        arr.put(taskDef(11, "独当一面", "拥有 1 名 40 级武将", 40, 11, 11, 0, "herolv",
                taskRewards(taskItem(40009, 2), taskSilver(40000))));
        arr.put(taskDef(12, "威震一方", "拥有 1 名 60 级武将", 60, 12, 12, 0, "herolv",
                taskRewards(taskItem(40009, 3), taskGold(50))));
        arr.put(taskDef(13, "虎将之姿", "拥有 1 名蓝色及以上品质武将", 2, 13, 13, 0, "herocolor",
                taskRewards(taskItem(11002, 5), taskSilver(30000))));
        arr.put(taskDef(14, "神将之姿", "拥有 1 名橙色及以上品质武将", 4, 14, 14, 0, "herocolor",
                taskRewards(taskItem(11003, 5), taskGold(100))));
        arr.put(taskDef(15, "招贤纳士", "在酒馆招募 1 次", 1, 15, 15, 0, "stat:recruit",
                taskRewards(taskItem(11001, 10), taskSilver(15000))));
        arr.put(taskDef(16, "广结豪杰", "在酒馆招募 5 次", 5, 16, 16, 0, "stat:recruit",
                taskRewards(taskItem(11002, 5), taskItem(40008, 2))));
        arr.put(taskDef(17, "吞噬成长", "进行 1 次武将吞噬升级或品质进阶", 1, 17, 17, 0, "stat:hero_upg",
                taskRewards(taskItem(40008, 2), taskItem(40007, 2))));
        arr.put(taskDef(18, "兵精粮足", "进行 5 次武将吞噬升级或品质进阶", 5, 18, 18, 0, "stat:hero_upg",
                taskRewards(taskItem(40009, 2), taskItem(30004, 2))));
        arr.put(taskDef(19, "装备精炼", "进行 1 次装备进阶", 1, 201, 19, 0, "stat:equip_merge",
                taskRewards(taskItem(30004, 2), taskSilver(30000))));
        arr.put(taskDef(20, "精英试炼", "通关 1 个精英关卡", 1, 401, 20, 0, "elite",
                taskRewards(taskItem(11003, 3), taskItem(40009, 1), taskSilver(50000))));
        // 每日任务（跨天自动重置）
        arr.put(taskDef(1001, "每日出征", "今日完成 3 次出征战斗", 3, 4, 101, 1, "daily:stage",
                taskRewards(taskItem(40008, 1), taskItem(12002, 5), taskSilver(30000))));
        arr.put(taskDef(1002, "每日招募", "今日在酒馆招募 1 次", 1, 15, 102, 1, "daily:recruit",
                taskRewards(taskItem(11001, 10), taskSilver(15000))));
        arr.put(taskDef(1003, "每日培养", "今日进行 1 次武将吞噬升级或品质进阶", 1, 17, 103, 1, "daily:hero_upg",
                taskRewards(taskItem(40008, 1), taskSilver(15000))));
        arr.put(taskDef(1004, "每日扫荡", "今日完成 1 次扫荡并领取奖励", 1, 18, 104, 1, "daily:sweep",
                taskRewards(taskItem(40007, 1), taskSilver(20000))));
        return arr;
    }

    private static void ensureTaskFields(JSONObject st) throws Exception {
        if (st.optInt("tk_ver", 0) < TASK_VER) st.put("tk_ver", TASK_VER);
        if (st.optJSONArray("tk_claimed") == null) st.put("tk_claimed", new JSONArray());
        if (st.optJSONArray("tk_daily_claimed") == null) st.put("tk_daily_claimed", new JSONArray());
        if (st.optJSONObject("tk_daily") == null) st.put("tk_daily", new JSONObject());
        if (st.optJSONObject("tk_stats") == null) st.put("tk_stats", new JSONObject());
    }

    private static JSONArray taskClaimed(JSONObject st) throws Exception {
        JSONArray a = st.optJSONArray("tk_claimed");
        if (a == null) { a = new JSONArray(); st.put("tk_claimed", a); }
        return a;
    }

    private static JSONArray taskDailyClaimed(JSONObject st) throws Exception {
        JSONArray a = st.optJSONArray("tk_daily_claimed");
        if (a == null) { a = new JSONArray(); st.put("tk_daily_claimed", a); }
        return a;
    }

    private static JSONObject taskStats(JSONObject st) throws Exception {
        JSONObject o = st.optJSONObject("tk_stats");
        if (o == null) { o = new JSONObject(); st.put("tk_stats", o); }
        return o;
    }

    private static JSONObject taskDaily(JSONObject st) throws Exception {
        JSONObject o = st.optJSONObject("tk_daily");
        if (o == null) { o = new JSONObject(); st.put("tk_daily", o); }
        return o;
    }

    /** 同时累计永久统计（成长任务）与当日统计（每日任务）。 */
    private static void bumpTaskCounters(JSONObject st, String key, int delta) throws Exception {
        if (delta <= 0) return;
        JSONObject s = taskStats(st);
        s.put(key, s.optInt(key, 0) + delta);
        JSONObject d = taskDaily(st);
        d.put(key, d.optInt(key, 0) + delta);
    }

    private static int storyClearedCount(JSONObject st) {
        int fid = st.optInt("fid", 0);
        if (fid < 101 || fid >= 20000) return 0;
        int ch = fid / 100;
        int idx = fid % 100;
        if (ch < 1) return 0;
        if (idx < 1) idx = 1;
        int total = (ch - 1) * 12 + (idx - 1);
        if (fid >= 8012 && st.optInt("adf", 0) == 1) total++;
        return Math.max(0, Math.min(960, total));
    }

    private static int eliteClearedCount(JSONObject st) {
        int efid = st.optInt("efid", 0);
        if (efid < 20101 || efid >= 30000) return 0;
        int v = efid - 20000;
        int ch = v / 100;
        int idx = v % 100;
        if (ch < 1) return 0;
        if (idx < 1) idx = 1;
        int total = (ch - 1) * 12 + (idx - 1);
        if (efid >= 28012 && st.optInt("eadf", 0) == 1) total++;
        return Math.max(0, Math.min(960, total));
    }

    private static int taskCurrent(JSONObject st, String kind) throws Exception {
        if (kind == null) return 0;
        if ("fixed".equals(kind)) return 1;
        if ("story".equals(kind)) return storyClearedCount(st);
        if ("elite".equals(kind)) return eliteClearedCount(st);
        if ("heroes".equals(kind)) {
            JSONArray hls = st.optJSONArray("hls");
            return hls == null ? 0 : hls.length();
        }
        if ("herolv".equals(kind)) {
            JSONArray hls = st.optJSONArray("hls");
            int max = 0;
            if (hls != null) {
                for (int i = 0; i < hls.length(); i++) {
                    JSONObject h = hls.optJSONObject(i);
                    if (h != null) max = Math.max(max, h.optInt("lv", 0));
                }
            }
            return max;
        }
        if ("herocolor".equals(kind)) {
            JSONArray hls = st.optJSONArray("hls");
            int max = 0;
            if (hls != null) {
                for (int i = 0; i < hls.length(); i++) {
                    JSONObject h = hls.optJSONObject(i);
                    if (h == null) continue;
                    JSONObject sh = staticHero(h.optInt("shid", 0));
                    int c = sh == null ? 0 : sh.optInt("color", 0);
                    if (c > max) max = Math.min(6, c);
                }
            }
            return max;
        }
        JSONObject u = st.optJSONObject("uinfo");
        if ("silver".equals(kind)) {
            long v = u == null ? 0L : u.optLong("co", 0L);
            return (int) Math.max(0L, Math.min((long) Integer.MAX_VALUE, v));
        }
        if ("gold".equals(kind)) {
            long v = u == null ? 0L : u.optLong("gd", 0L);
            return (int) Math.max(0L, Math.min((long) Integer.MAX_VALUE, v));
        }
        if (kind.startsWith("stat:")) return taskStats(st).optInt(kind.substring(5), 0);
        if (kind.startsWith("daily:")) return taskDaily(st).optInt(kind.substring(6), 0);
        return 0;
    }

    private static JSONObject buildTaskObject(JSONObject st, JSONObject d) throws Exception {
        int need = Math.max(1, d.optInt("need", 1));
        int cur = Math.max(0, taskCurrent(st, d.optString("kind", "")));
        int shown = Math.min(need, cur);
        JSONObject t = new JSONObject();
        t.put("tid", d.optInt("tid", 0));
        t.put("tn", d.optString("tn", ""));
        t.put("nct", need);
        t.put("ct", shown);
        t.put("desc", d.optString("desc", ""));
        t.put("img", d.optInt("img", 1));
        t.put("sort", d.optInt("sort", 0));
        t.put("st", cur >= need ? 1 : 0);
        t.put("tt", 1);
        JSONArray dr = d.optJSONArray("dr");
        t.put("dr", dr == null ? new JSONArray() : dr);
        return t;
    }

    private static JSONObject findTask(JSONArray tasks, int tid) {
        if (tasks == null) return null;
        for (int i = 0; i < tasks.length(); i++) {
            JSONObject t = tasks.optJSONObject(i);
            if (t != null && t.optInt("tid", 0) == tid) return t;
        }
        return null;
    }

    /**
     * 重建任务列表：最多展示 12 条未领取的成长任务（按顺序滚动补位）+ 当日未领取的每日任务。
     * 返回 true 表示任务列表发生变化。
     */
    private static boolean ensureTasks(JSONObject st) throws Exception {
        if (!st.optBoolean("created", false)) return false;
        ensureTaskFields(st);
        JSONArray defs = taskDefinitions();
        JSONArray claimed = taskClaimed(st);
        JSONArray dailyClaimed = taskDailyClaimed(st);
        JSONArray out = new JSONArray();
        JSONArray dailyOut = new JSONArray();
        int shown = 0;
        for (int i = 0; i < defs.length(); i++) {
            JSONObject d = defs.optJSONObject(i);
            if (d == null) continue;
            int tid = d.optInt("tid", 0);
            boolean daily = d.optInt("daily", 0) == 1;
            if (daily) {
                if (containsInt(dailyClaimed, tid)) continue;
                dailyOut.put(buildTaskObject(st, d));
            } else {
                if (containsInt(claimed, tid)) continue;
                if (shown >= TASK_WINDOW) continue;
                shown++;
                out.put(buildTaskObject(st, d));
            }
        }
        for (int i = 0; i < dailyOut.length(); i++) {
            JSONObject t = dailyOut.optJSONObject(i);
            if (t != null) out.put(t);
        }
        JSONArray old = st.optJSONArray("tks");
        String oldSig = old == null ? "" : old.toString();
        if (oldSig.equals(out.toString())) return false;
        st.put("tks", out);
        return true;
    }

    private static boolean handleTaskReceiveExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int tid = req.optInt("tid", 0);
        ensureTaskFields(st);
        ensureTasks(st);
        JSONArray tasks = st.optJSONArray("tks");
        JSONObject task = findTask(tasks, tid);
        if (task == null) {
            JSONObject dt = new JSONObject();
            dt.put("tid", tid);
            dt.put("tt", 0);
            c.sendRsp(act, 2002, id, dt);
            return true;
        }
        int tt = task.optInt("tt", 1);
        int status = task.optInt("st", 0);
        if (status == 0) {
            JSONObject dt = new JSONObject();
            dt.put("tid", tid);
            dt.put("tt", tt);
            c.sendRsp(act, 2001, id, dt);
            return true;
        }
        if (status != 1) {
            JSONObject dt = new JSONObject();
            dt.put("tid", tid);
            dt.put("tt", tt);
            c.sendRsp(act, 2002, id, dt);
            return true;
        }
        // 从任务列表移除该任务
        JSONArray kept = new JSONArray();
        for (int i = 0; i < tasks.length(); i++) {
            JSONObject t = tasks.optJSONObject(i);
            if (t != null && t.optInt("tid", 0) != tid) kept.put(t);
        }
        st.put("tks", kept);
        boolean daily = tid >= 1000;
        JSONArray claimed = daily ? taskDailyClaimed(st) : taskClaimed(st);
        if (!containsInt(claimed, tid)) claimed.put(tid);

        // 严格按任务 dr 发放奖励
        JSONObject u = st.optJSONObject("uinfo");
        JSONArray tlsOut = new JSONArray();
        JSONArray hlsOut = new JSONArray();
        JSONArray eqsOut = new JSONArray();
        long co = 0, gd = 0;
        JSONArray dr = task.optJSONArray("dr");
        if (dr != null) {
            for (int i = 0; i < dr.length(); i++) {
                JSONObject r = dr.optJSONObject(i);
                if (r == null) continue;
                int rtt = r.optInt("tt", 1001);
                int rtid = r.optInt("tid", 0);
                int cnt = r.optInt("cnt", r.optInt("tn", 0));
                if (cnt <= 0) continue;
                if (rtt == 2) {
                    co += cnt;
                    if (u != null) addCopper(u, cnt);
                } else if (rtt == 1) {
                    gd += cnt;
                    if (u != null) addGold(u, cnt);
                } else if (rtid > 0) {
                    addTool(st, rtid, cnt);
                    tlsOut.put(toolDrop(rtid, cnt));
                }
            }
        }
        ensureTasks(st);
        save();
        JSONObject dt = new JSONObject();
        dt.put("tid", tid);
        dt.put("tt", tt);
        dt.put("tls", tlsOut);
        dt.put("hls", hlsOut);
        dt.put("eqs", eqsOut);
        if (co > 0) dt.put("co", co);
        if (gd > 0) dt.put("gd", gd);
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    private static long jsonLong(Object v) {
        if (v instanceof Number) return ((Number) v).longValue();
        if (v == null || v == JSONObject.NULL) return 0L;
        return optLongSafe(String.valueOf(v));
    }

    private static long heroLevelExpExt(int lv) throws Exception {
        JSONObject table = staticData().optJSONObject("hero_level_exp");
        return table == null ? 0L : table.optLong(String.valueOf(lv), 0L);
    }

    /** 与原版 LocalServer.levelUpHero 一致的升级结算（按静态 hero_level_exp 表），并受主公等级上限约束。 */
    private static void levelUpHeroExt(JSONObject h, JSONObject st) throws Exception {
        int oldLv = h.optInt("lv", 1);
        int lv = Math.max(1, oldLv);
        long exp = Math.max(0L, h.optLong("exp", 0L));
        JSONObject sh = staticHero(h.optInt("shid", 0));
        int maxLevel = sh == null ? 160 : sh.optInt("maxLevel", 160);
        if (maxLevel <= 0) maxLevel = 160;
        JSONObject u = st == null ? null : st.optJSONObject("uinfo");
        int userLv = u == null ? 1 : Math.max(1, u.optInt("lv", 1));
        int cap = Math.min(maxLevel, userLv);
        while (lv < cap) {
            long need = heroLevelExpExt(lv + 1);
            if (need <= 0 || exp < need) break;
            lv++;
        }
        if (lv != oldLv) {
            h.put("hp", h.optInt("hp", 0) + 80);
            h.put("pha", h.optInt("pha", 0) + 12);
            h.put("phd", h.optInt("phd", 0) + 6);
        }
        if (lv >= cap) {
            long nextNeed = heroLevelExpExt(cap + 1);
            if (nextNeed > 0 && exp >= nextNeed) exp = nextNeed - 1L;
        }
        h.put("lv", lv);
        h.put("exp", exp);
    }

    private static boolean isFoodHero(List<JSONObject> foods, long uhid) {
        for (int i = 0; i < foods.size(); i++) {
            JSONObject f = foods.get(i);
            if (f != null && f.optLong("uhid", 0) == uhid) return true;
        }
        return false;
    }

    /**
     * 吞噬预览/吞噬结算：
     * 普通武将按 等级×60+120+品质×150，校场教头按原版专用经验值（白5000/绿10000/蓝20000/
     * 橙50000/红100000/黑200000），神级经验卡按 1 亿。预览与真实结算共用同一公式。
     */
    private static boolean handleDevourExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        long uhid = req.optLong("uhid", 0);
        JSONObject target = findHero(st, uhid);
        if (target == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        List<JSONObject> foods = new ArrayList<JSONObject>();
        JSONArray ids = req.optJSONArray("uhids");
        if (ids != null) {
            long targetId = target.optLong("uhid", 0);
            for (int i = 0; i < ids.length(); i++) {
                long fid = jsonLong(ids.opt(i));
                if (fid <= 0 || fid == targetId) continue;
                JSONObject fh = findHero(st, fid);
                if (fh != null && !isFoodHero(foods, fid)) foods.add(fh);
            }
        }

        long gainExp = 0L;
        int sameCount = 0;
        for (int i = 0; i < foods.size(); i++) {
            JSONObject f = foods.get(i);
            int de = devourExpForHero(f);
            if (de > 0) gainExp += de;
            if (f.optInt("shid", 0) == target.optInt("shid", 0)) sameCount++;
        }
        JSONObject preview = new JSONObject(target.toString());
        preview.put("exp", preview.optLong("exp", 0L) + gainExp);
        if (sameCount > 0) {
            preview.put("stage", Math.min(10, preview.optInt("stage", 0) + sameCount));
        }
        levelUpHeroExt(preview, st);

        if (act.equals("Hero.devourPre")) {
            JSONObject dt = new JSONObject();
            dt.put("hero", preview);
            dt.put("co", foods.size() * 200);
            c.sendRsp(act, 1000, id, dt);
            return true;
        }

        // Hero.devour 真实结算
        if (foods.isEmpty()) {
            c.sendRsp(act, 1000, id, new JSONObject());
            return true;
        }
        JSONObject u = st.optJSONObject("uinfo");
        if (u != null) addCopper(u, -(long) foods.size() * 200L);

        long targetId = target.optLong("uhid", 0);
        JSONArray hls = st.optJSONArray("hls");
        JSONArray kept = new JSONArray();
        JSONArray outIds = new JSONArray();
        if (hls != null) {
            for (int i = 0; i < hls.length(); i++) {
                JSONObject h = hls.optJSONObject(i);
                if (h == null) continue;
                long idv = h.optLong("uhid", 0);
                if (idv == targetId) {
                    kept.put(preview);
                } else if (isFoodHero(foods, idv)) {
                    outIds.put(String.valueOf(idv));
                } else {
                    kept.put(h);
                }
            }
        }
        st.put("hls", kept);
        JSONArray hskls = st.optJSONArray("hskls");
        if (hskls != null) {
            JSONArray keptSkills = new JSONArray();
            for (int i = 0; i < hskls.length(); i++) {
                JSONObject sk = hskls.optJSONObject(i);
                if (sk == null) continue;
                if (!isFoodHero(foods, sk.optLong("uhid", 0))) keptSkills.put(sk);
            }
            st.put("hskls", keptSkills);
        }
        bumpTaskCounters(st, "hero_upg", 1);
        save();
        JSONObject dt = new JSONObject();
        dt.put("hero", preview);
        dt.put("uhids", outIds);
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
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

    private static int activityTotalPoint() throws Exception {
        JSONArray tasks = staticData().optJSONArray("activityTasks");
        int pt = 0;
        if (tasks != null) {
            for (int i = 0; i < tasks.length(); i++) {
                JSONObject t = tasks.optJSONObject(i);
                if (t != null) pt += t.optInt("point", 0);
            }
        }
        if (pt <= 0) pt = 100;
        return pt;
    }

    private static JSONObject activityRewardConfig(int rid) throws Exception {
        JSONObject rw = staticData().optJSONObject("activityTaskRewards");
        JSONObject o = rw == null ? null : rw.optJSONObject(String.valueOf(rid));
        if (o != null) return o;
        // 与 activityTaskReward.json 一致的回退表
        int[] points = {0, 20, 40, 60, 80, 100};
        int[] types = {0, 2, 5001, 1, 3001, 1};
        int[] tids = {0, 0, 20000, 1, 895, 1};
        int[] nums = {0, 200000, 20, 50, 5, 100};
        if (rid < 1 || rid > 5) return null;
        o = new JSONObject();
        o.put("activityTaskRewardId", rid);
        o.put("point", points[rid]);
        o.put("toolType", types[rid]);
        o.put("toolId", tids[rid]);
        o.put("toolNum", nums[rid]);
        return o;
    }

    private static boolean activityTaskList(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        JSONArray tasks = staticData().optJSONArray("activityTasks");
        JSONArray atls = new JSONArray();
        if (tasks != null && tasks.length() > 0) {
            for (int i = 0; i < tasks.length(); i++) {
                JSONObject t = tasks.optJSONObject(i);
                if (t == null) continue;
                JSONObject o = new JSONObject();
                o.put("atid", t.optInt("activityTaskId", i + 1));
                o.put("ft", t.optInt("needFinishTimes", 1));
                atls.put(o);
            }
        } else {
            int[] need = {1, 1, 1, 2, 2, 1, 2, 5, 1, 1};
            for (int i = 0; i < 10; i++) {
                JSONObject o = new JSONObject();
                o.put("atid", i + 1);
                o.put("ft", need[i]);
                atls.put(o);
            }
        }
        int pt = activityTotalPoint();
        JSONArray claimed = claimedArray(st);
        JSONArray rwls = new JSONArray();
        for (int i = 1; i <= 5; i++) {
            JSONObject cfg = activityRewardConfig(i);
            if (cfg == null) continue;
            JSONObject o = new JSONObject();
            o.put("rid", i);
            int rst;
            if (containsInt(claimed, i)) rst = 2;
            else if (pt >= cfg.optInt("point", 0)) rst = 1;
            else rst = 0;
            o.put("st", rst);
            rwls.put(o);
        }
        JSONObject dt = new JSONObject();
        dt.put("atls", atls);
        dt.put("rwls", rwls);
        dt.put("pt", pt);
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    private static boolean receiveActivityReward(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int rid = req.optInt("arid", 0);
        JSONObject cfg = activityRewardConfig(rid);
        if (cfg == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONArray claimed = claimedArray(st);
        if (containsInt(claimed, rid)) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int pt = activityTotalPoint();
        if (pt < cfg.optInt("point", 0)) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int tt = cfg.optInt("toolType", 0);
        int tid = cfg.optInt("toolId", 0);
        int num = cfg.optInt("toolNum", 0);
        JSONObject u = st.optJSONObject("uinfo");
        JSONArray tls = new JSONArray();
        JSONArray hls = new JSONArray();
        long co = 0, gd = 0;
        if (tt == 2) {
            co = num;
            if (co > 0) addCopper(u, co);
        } else if (tt == 1) {
            gd = num;
            if (gd > 0) addGold(u, gd);
        } else if (tt == 3001) {
            for (int i = 0; i < num; i++) hls.put(putHero(st, tid));
        } else if (tid > 0 && num > 0) {
            addTool(st, tid, num);
            tls.put(toolDrop(tid, num));
        }
        claimed.put(rid);
        save();
        JSONObject dr = drop(co, 0, gd, tls);
        dr.put("hls", hls);
        JSONObject dt = new JSONObject();
        dt.put("dr", dr);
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
            o.put("tid", 20000);
            o.put("tn", 60 + i * 10);
            JSONObject preview = newHeroFromShid(shid, 1L, 0);
            o.put("life", preview.optInt("hp", 0));
            o.put("pa", preview.optInt("pha", 0));
            o.put("pd", preview.optInt("phd", 0));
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
        int tid = item.optInt("tid", 20000);
        int tn = item.optInt("tn", 60);
        if (toolCount(st, tid) < tn) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        addTool(st, tid, -tn);
        // create a new hero in player's list with full static-derived level-1 attributes (display preview is UI only)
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
        int shid = item.optInt("shid", 1387);
        JSONObject hero = newHeroFromShid(shid, maxUhid + 1, 0);
        hls.put(hero);
        save();
        JSONObject dt = new JSONObject();
        dt.put("hero", hero);
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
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
        if (target.optInt("pos", 0) > 0) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        int shid = target.optInt("shid", 0);
        JSONObject sh = staticHero(shid);
        int color = sh == null ? 0 : sh.optInt("color", 0);
        int star = sh == null ? 1 : sh.optInt("heroStar", 1);
        if (color >= 7 || star < 4) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        int shardNum = sh == null ? 0 : sh.optInt("shardNum", 0);
        if (shardNum <= 0) shardNum = 5 + target.optInt("lv", 1) / 10;
        int ratio = Math.max(1, target.optInt("stage", 0) + 1);
        int cnt = Math.max(1, shardNum * ratio);
        st.put("hls", kept);
        // 同时清理该武将的被动技能记录
        JSONArray hskls = st.optJSONArray("hskls");
        if (hskls != null) {
            JSONArray keptSkills = new JSONArray();
            for (int i = 0; i < hskls.length(); i++) {
                JSONObject sk = hskls.optJSONObject(i);
                if (sk != null && sk.optLong("uhid", 0) == uhid) continue;
                if (sk != null) keptSkills.put(sk);
            }
            st.put("hskls", keptSkills);
        }
        addTool(st, 20000, cnt);
        save();
        JSONObject dt = new JSONObject();
        dt.put("uhid", String.valueOf(uhid));
        dt.put("cnt", cnt);
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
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
            refreshLight(c);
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
            refreshLight(c);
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
            ne.put("uhid", String.valueOf(uhid));
            ne.put("sgid", gid);
            ne.put("skid", firstSkillOfGroup(gid));
            hskls.put(ne);
            addTool(st, tid, -1);
            save();
            JSONObject dt = new JSONObject();
            dt.put("hskls", heroSkills(st, uhid));
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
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
            refreshLight(c);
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
            refreshLight(c);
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
            refreshLight(c);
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
        return h == null ? 160 : h.optInt("maxLevel", 160);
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
        bumpTaskCounters(st, "hero_upg", 1);
        save();
        JSONArray outIds = new JSONArray();
        for (int i = 0; i < mids.size(); i++) outIds.put(mids.get(i).longValue());
        JSONObject dt = new JSONObject();
        dt.put("hero", hero);
        dt.put("uhids", outIds);
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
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
            refreshLight(c);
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
        refreshLight(c);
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

    // ---------------------------------------------------------------- base client merge: 80 chapters / elite extras

    private static JSONArray buildForcesState(JSONObject st) throws Exception {
        JSONArray out = new JSONArray();
        JSONObject ft = st.optJSONObject("force_times");
        int fidMax = st.optInt("fid", 0);
        for (int ch = 1; ch <= 80; ch++) {
            for (int i = 1; i <= 12; i++) {
                int fid = ch * 100 + i;
                if (fid > fidMax) continue;
                JSONObject o = new JSONObject();
                o.put("fid", fid);
                o.put("ts", ft == null ? 0 : ft.optInt(String.valueOf(fid), 0));
                out.put(o);
            }
        }
        int efidMax = st.optInt("efid", 0);
        for (int ch = 1; ch <= 80; ch++) {
            for (int i = 1; i <= 12; i++) {
                int fid = 20000 + ch * 100 + i;
                if (fid > efidMax) continue;
                JSONObject o = new JSONObject();
                o.put("fid", fid);
                o.put("ts", ft == null ? 0 : ft.optInt(String.valueOf(fid), 0));
                out.put(o);
            }
        }
        // 活动副本部队的次数也要随 fs 下发，否则重登/重建首页后客户端活动列表会显示成 0/上限
        JSONObject forces = staticData().optJSONObject("forces");
        if (forces != null) {
            List<Integer> actIds = new ArrayList<Integer>();
            Iterator<String> it = forces.keys();
            while (it.hasNext()) {
                JSONObject f = forces.optJSONObject(it.next());
                if (f == null) continue;
                int sid = f.optInt("sceneId", 0);
                int fid = f.optInt("forcesId", 0);
                if (fid > 0 && sid >= 30000 && sid < 40000) actIds.add(Integer.valueOf(fid));
            }
            Collections.sort(actIds);
            for (int i = 0; i < actIds.size(); i++) {
                int fid = actIds.get(i).intValue();
                JSONObject o = new JSONObject();
                o.put("fid", fid);
                o.put("ts", ft == null ? 0 : ft.optInt(String.valueOf(fid), 0));
                out.put(o);
            }
        }
        return out;
    }

    private static boolean handleSceneLoadForcesExt(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        JSONObject dt = new JSONObject();
        dt.put("fs", buildForcesState(st));
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    private static List<Integer> sceneForceIds(int sid) throws Exception {
        List<Integer> ids = new ArrayList<Integer>();
        JSONObject forces = staticData().optJSONObject("forces");
        if (forces != null) {
            Iterator<String> it = forces.keys();
            while (it.hasNext()) {
                JSONObject f = forces.optJSONObject(it.next());
                if (f != null && f.optInt("sceneId", 0) == sid) {
                    int fid = f.optInt("forcesId", 0);
                    if (fid > 0) ids.add(Integer.valueOf(fid));
                }
            }
        }
        Collections.sort(ids);
        return ids;
    }

    private static int eliteResetPrice(int sid) {
        int ch = sid >= 20000 ? sid - 20000 : sid;
        return Math.max(10000, 10000 + Math.max(1, ch) * 2000);
    }

    private static JSONObject eliteStatusExt(JSONObject st, int sid) throws Exception {
        JSONObject dt = new JSONObject();
        dt.put("sid", sid);
        dt.put("tkt", toolCount(st, 12001));
        List<Integer> ids = sceneForceIds(sid);
        JSONObject ft = st.optJSONObject("force_times");
        int last = ids.isEmpty() ? 0 : ids.get(ids.size() - 1).intValue();
        dt.put("last", last);
        boolean assaultReady = false;
        boolean resettable = false;
        for (int i = 0; i < ids.size(); i++) {
            int fid = ids.get(i).intValue();
            JSONObject f = force(fid);
            int lim = f == null ? 1 : Math.max(1, f.optInt("timesLimit", 1));
            int used = ft == null ? 0 : ft.optInt(String.valueOf(fid), 0);
            if (used > 0) resettable = true;
            if (forcePassed(st, fid) && used < lim) assaultReady = true;
        }
        int limit = resetForcesLimit(st);
        dt.put("assaultReady", assaultReady);
        dt.put("resettable", resettable);
        dt.put("resetUsed", limit <= 0 || st.optInt("elrst", 0) >= limit);
        dt.put("price", eliteResetPrice(sid));
        dt.put("bossOpen", last > 0 && forcePassed(st, last));
        boolean bossUsed = false;
        if (today().equals(st.optString("elboss_day", ""))) {
            JSONArray used = st.optJSONArray("elboss_used");
            if (used != null) {
                for (int i = 0; i < used.length(); i++) {
                    if (used.optInt(i, 0) == sid) { bossUsed = true; break; }
                }
            }
        }
        dt.put("bossUsed", bossUsed);
        return dt;
    }

    private static boolean handleEliteStatusExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int sid = req.optInt("sid", 0);
        JSONObject scenes = staticData().optJSONObject("scenes");
        JSONObject sc = scenes == null ? null : scenes.optJSONObject(String.valueOf(sid));
        if (sc == null || sc.optInt("sceneType", 0) != 2) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        c.sendRsp(act, 1000, id, eliteStatusExt(st, sid));
        return true;
    }

    private static boolean handleEliteResetExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int sid = req.optInt("sid", 0);
        JSONObject scenes = staticData().optJSONObject("scenes");
        JSONObject sc = scenes == null ? null : scenes.optJSONObject(String.valueOf(sid));
        if (sc == null || sc.optInt("sceneType", 0) != 2) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONObject es = eliteStatusExt(st, sid);
        if (!es.optBoolean("resettable", false)) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (es.optBoolean("resetUsed", false)) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        int price = es.optInt("price", 10000);
        JSONObject u = st.optJSONObject("uinfo");
        if (u == null || u.optLong("co", 0) < price) {
            c.sendRsp(act, 2003, id, new JSONObject());
            return true;
        }
        addCopper(u, -price);
        JSONObject ft = st.optJSONObject("force_times");
        if (ft == null) {
            ft = new JSONObject();
            st.put("force_times", ft);
        }
        List<Integer> ids = sceneForceIds(sid);
        for (int i = 0; i < ids.size(); i++) {
            ft.remove(String.valueOf(ids.get(i).intValue()));
        }
        st.put("elrst", st.optInt("elrst", 0) + 1);
        save();
        JSONObject dt = new JSONObject();
        dt.put("sid", sid);
        dt.put("elite", eliteStatusExt(st, sid));
        dt.put("fs", buildForcesState(st));
        dt.put("dr", drop(0, 0, 0, new JSONArray()));
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    private static List buildLineupAttackers(JSONObject st, java.lang.reflect.Constructor unitCtor, Map<String, List<Integer>> learned) throws Exception {
        List atk = new ArrayList();
        JSONObject lu = st.optJSONObject("lineup");
        for (int i = 1; i <= 6; i++) {
            long uhid = 0L;
            if (lu != null) {
                Object raw = lu.opt(String.valueOf(i));
                if (raw != null && raw != JSONObject.NULL) uhid = optLongSafe(String.valueOf(raw));
            }
            JSONObject h = uhid > 0 ? findHero(st, uhid) : null;
            if (h == null) {
                JSONArray hls = st.optJSONArray("hls");
                if (hls != null) {
                    for (int k = 0; k < hls.length(); k++) {
                        JSONObject hh = hls.optJSONObject(k);
                        if (hh != null && hh.optInt("pos", 0) == i) { h = hh; break; }
                    }
                }
            }
            if (h == null) continue;
            long realUhid = h.optLong("uhid", 0);
            int shid = h.optInt("shid", 1);
            JSONObject sh = staticHero(shid);
            String name = sh == null ? "武将" : sh.optString("heroName", "武将");
            int skill = sh == null ? 10000 : sh.optInt("plan", 10000);
            String pos = "a" + i;
            atk.add(unitCtor.newInstance(pos, shid, name, h.optInt("lv", 1),
                    Math.max(1, h.optInt("hp", 1000) + soulAttrBonus(st, realUhid, 3)),
                    Math.max(1, h.optInt("pha", 100) + soulAttrBonus(st, realUhid, 1)), skill));
            learned.put(pos, learnedSkids(st, realUhid));
        }
        return atk;
    }

    private static boolean handleEliteBossExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int sid = req.optInt("sid", 0);
        JSONObject scenes = staticData().optJSONObject("scenes");
        JSONObject sc = scenes == null ? null : scenes.optJSONObject(String.valueOf(sid));
        if (sc == null || sc.optInt("sceneType", 0) != 2) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        JSONObject es = eliteStatusExt(st, sid);
        if (!es.optBoolean("bossOpen", false)) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        if (es.optBoolean("bossUsed", false)) {
            c.sendRsp(act, 2002, id, new JSONObject());
            return true;
        }
        List<Integer> ids = sceneForceIds(sid);
        if (ids.isEmpty()) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int last = ids.get(ids.size() - 1).intValue();
        JSONObject f = force(last);
        if (f == null) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        java.lang.reflect.Constructor unitCtor = newUnitCtor();
        Map<String, List<Integer>> learned = new HashMap<String, List<Integer>>();
        List atk = buildLineupAttackers(st, unitCtor, learned);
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
        String rp = sim.optJSONObject("rp") == null ? "{}" : sim.optJSONObject("rp").toString();
        JSONObject u = st.optJSONObject("uinfo");
        JSONArray tls = new JSONArray();
        long co = 0, exp = 0;
        if (rf == 1) {
            JSONArray used = st.optJSONArray("elboss_used");
            if (used == null) {
                used = new JSONArray();
                st.put("elboss_used", used);
            }
            st.put("elboss_day", today());
            if (!containsInt(used, sid)) used.put(sid);
            int lv = recommendedLevel(last);
            co = 5000L + lv * 600L;
            exp = lv * 25L + 150L;
            if (u != null) {
                addCopper(u, co);
                gainUserExp(u, exp);
            }
            addTool(st, 12001, 1);
            tls.put(toolDrop(12001, 1));
            addTool(st, 40009, 1);
            tls.put(toolDrop(40009, 1));
            int soulTid = soulToolForLevel(lv);
            addTool(st, soulTid, 2);
            tls.put(toolDrop(soulTid, 2));
            bumpTaskCounters(st, "stage", 1);
        }
        save();
        JSONObject dr = drop(co, exp, 0, tls);
        JSONObject dt = new JSONObject();
        dt.put("tp", 1);
        dt.put("rf", rf);
        dt.put("rp", rp);
        dt.put("fid", last);
        dt.put("mfid", st.optInt("fid", 0));
        dt.put("mefid", st.optInt("efid", 0));
        dt.put("adf", st.optInt("adf", 0));
        dt.put("eadf", st.optInt("eadf", 0));
        dt.put("bgid", 1);
        dt.put("dun", f.optString("forcesName", "剧情首领"));
        dt.put("pkt", 0);
        dt.put("cp", 1);
        dt.put("dr", dr);
        dt.put("elite", eliteStatusExt(st, sid));
        c.sendRsp(act, 1000, id, dt);
        refresh(c);
        return true;
    }

    // ---------------------------------------------------------------- base client merge: mall catalog / VIP packs

    private static final int[][] MALL_EXT = {
            {1001, 11005, 1, 2, 20000, 2},
            {1002, 11006, 1, 2, 50000, 2},
            {1003, 11007, 1, 1, 50, 2},
            {1004, 11008, 1, 1, 120, 2},
            {1005, 11009, 1, 1, 300, 2},
            {1006, 11068, 10, 2, 30000, 2},
            {1007, 11001, 1, 2, 5000, 2},
            {1008, 11003, 1, 2, 15000, 2},
            {1009, 11004, 1, 1, 30, 2},
            {1010, 11014, 1, 1, 100, 2},
            {1011, 30001, 1, 1, 10, 2},
            {1012, 11015, 1, 1, 200, 1},
            {1017, 11016, 1, 1, 500, 1},
            {1018, 11017, 1, 1, 500, 1},
            {1019, 11018, 1, 1, 500, 1},
            {1020, 11019, 1, 1, 500, 1},
            // 集市-道具 第 2~4 页原目录展示项：补充可购买价格（单位：元宝）
            {1101, 30004, 1, 1, 50, 2},   // 蓝色素材卡包
            {1102, 30005, 1, 1, 120, 2},  // 紫色素材卡包
            {1103, 30006, 1, 1, 500, 2},  // 魏国武将包
            {1104, 30007, 1, 1, 500, 2},  // 蜀国武将包
            {1105, 30008, 1, 1, 500, 2},  // 吴国武将包
            {1106, 30009, 1, 1, 500, 2},  // 群英武将包
            {1107, 30012, 1, 1, 240, 2},  // 橙色素材卡包
            {1108, 40025, 1, 1, 30, 2},   // 初级经验卡包
            {1109, 40026, 1, 1, 60, 2},   // 高级经验卡包
            {1110, 40027, 1, 1, 120, 2},  // 超级经验卡包
            {1111, 40050, 1, 1, 200, 2},  // 新春红包
            {1112, 40051, 1, 1, 500, 2},  // 新春福袋
            {1113, 90005, 1, 1, 30, 2},   // 白银宝箱
            {1114, 90006, 1, 1, 100, 2},  // 黄金宝箱
            {1115, 11053, 1, 1, 50, 2},   // 幸运珠
            {1116, 11065, 1, 1, 10, 2},   // 青铜钥匙
            {1117, 11066, 1, 1, 30, 2},   // 白银钥匙
            {1118, 11067, 1, 1, 80, 2},   // 黄金钥匙
            {1119, 11069, 1, 1, 30, 2},   // 一星注灵石
            {1120, 11070, 1, 1, 100, 2},  // 二星注灵石
            {1121, 11071, 1, 1, 300, 2},  // 三星注灵石
            {1122, 11101, 1, 1, 200, 2},  // 建帮令
            {1123, 12000, 1, 1, 10, 2},   // 火急令
            {1124, 12001, 1, 1, 20, 2},   // 突击令
            {1125, 11050, 1, 1, 800, 2},  // 鬼之合约
            {1126, 11051, 1, 1, 20, 2},   // 转生丹
            {1127, 12002, 1, 1, 10, 2}    // 引路幽火（探索转生塔）
    };
    private static final int[] VIP_PACK_PRICES = {100, 200, 300, 400, 500, 600, 800, 1000, 1200, 1500, 2000};
    private static final int[] MALL_CATALOG_IDS = {
            30004, 30005, 30006, 30007, 30008, 30009, 30012, 40025, 40026, 40027, 40050, 40051,
            90005, 90006, 11053, 11065, 11066, 11067, 11069, 11070, 11071, 11101, 12000, 12001, 12002, 11050, 11051
    };

    private static JSONObject mallGoodJsonExt(int mid, int tid, int tn, int mt, int am, int tag, int rd, int trd, int nvl, int svl) throws Exception {
        JSONObject tools = staticData().optJSONObject("tools");
        JSONObject t = tools == null ? null : tools.optJSONObject(String.valueOf(tid));
        JSONObject o = new JSONObject();
        o.put("mid", mid);
        o.put("nm", t == null ? ("道具" + tid) : t.optString("name", "道具"));
        o.put("ds", t == null ? "" : t.optString("desc", ""));
        o.put("tp", t == null ? 1001 : t.optInt("type", 1001));
        o.put("tid", tid);
        o.put("tn", tn);
        o.put("mt", mt);
        o.put("am", am);
        o.put("tag", String.valueOf(tag));
        o.put("img", t == null ? "11001" : t.optString("imgId", "11001"));
        o.put("rd", rd);
        o.put("dc", 0);
        o.put("nvl", nvl);
        o.put("svl", svl);
        o.put("trd", trd);
        return o;
    }

    private static JSONObject mallCatalogRow(int tid) throws Exception {
        JSONObject tools = staticData().optJSONObject("tools");
        JSONObject t = tools == null ? null : tools.optJSONObject(String.valueOf(tid));
        if (t == null) return null;
        JSONObject o = new JSONObject();
        o.put("id", tid);
        o.put("name", t.optString("name", ""));
        o.put("description", t.optString("desc", ""));
        o.put("quantity", 1);
        o.put("dailyLimit", 99);
        return o;
    }

    private static boolean handleMallListExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int tp = req.optInt("tp", 1);
        JSONArray ml = new JSONArray();
        if (tp == 2) {
            JSONArray bought = st.optJSONArray("vip_packs");
            if (bought == null) {
                bought = new JSONArray();
                st.put("vip_packs", bought);
            }
            for (int lvl = 1; lvl <= 11; lvl++) {
                int mid = 40032 + lvl;
                boolean has = containsInt(bought, mid);
                ml.put(mallGoodJsonExt(mid, mid, 1, 1, VIP_PACK_PRICES[lvl - 1], 3,
                        has ? 0 : 1, has ? 0 : 1, lvl, lvl));
            }
        } else {
            for (int i = 0; i < MALL_EXT.length; i++) {
                int[] r = MALL_EXT[i];
                ml.put(mallGoodJsonExt(r[0], r[1], r[2], r[3], r[4], r[5], 99, 99, 0, 0));
            }
        }
        JSONArray catalog = new JSONArray();
        if (tp != 2) {
            for (int i = 0; i < MALL_CATALOG_IDS.length; i++) {
                JSONObject row = mallCatalogRow(MALL_CATALOG_IDS[i]);
                if (row != null) catalog.put(row);
            }
        }
        JSONObject dt = new JSONObject();
        dt.put("tp", tp);
        dt.put("ml", ml);
        dt.put("catalog", catalog);
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    private static boolean handleMallBuyExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        int mid = req.optInt("mid", 0);
        int nm = Math.max(1, req.optInt("nm", 1));
        int tid = 0, qty = 1, mt = 1, price = 0, tag = 0, nvl = 0, svl = 0;
        boolean isVip = mid >= 40033 && mid <= 40043;
        if (isVip) {
            int lvl = mid - 40032;
            tid = mid;
            qty = 1;
            mt = 1;
            price = VIP_PACK_PRICES[lvl - 1];
            tag = 3;
            nvl = lvl;
            svl = lvl;
            nm = 1;
        } else {
            boolean found = false;
            for (int i = 0; i < MALL_EXT.length; i++) {
                int[] r = MALL_EXT[i];
                if (r[0] == mid) {
                    tid = r[1]; qty = r[2]; mt = r[3]; price = r[4]; tag = r[5];
                    found = true;
                    break;
                }
            }
            if (!found) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
        }
        JSONObject u = st.optJSONObject("uinfo");
        int vl = u == null ? 0 : u.optInt("vl", 0);
        if (isVip) {
            if (vl < nvl) {
                c.sendRsp(act, 2005, id, new JSONObject());
                return true;
            }
            JSONArray bought = st.optJSONArray("vip_packs");
            if (bought == null) {
                bought = new JSONArray();
                st.put("vip_packs", bought);
            }
            if (containsInt(bought, mid)) {
                c.sendRsp(act, 2006, id, new JSONObject());
                return true;
            }
        }
        long cost = (long) price * nm;
        if (mt == 1) {
            if (u == null || u.optLong("gd", 0) < cost) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            addGold(u, -cost);
        } else if (mt == 2) {
            if (u == null || u.optLong("co", 0) < cost) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            addCopper(u, -cost);
        } else if (mt == 3) {
            if (toolCount(st, 20000) < cost) {
                c.sendRsp(act, 2006, id, new JSONObject());
                return true;
            }
            addTool(st, 20000, (int) -cost);
        } else {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int totalCnt = qty * nm;
        addTool(st, tid, totalCnt);
        JSONArray tlsOut = new JSONArray();
        tlsOut.put(toolDrop(tid, totalCnt));
        if (isVip) {
            JSONArray bought = st.optJSONArray("vip_packs");
            if (bought != null && !containsInt(bought, mid)) bought.put(mid);
        }
        save();
        JSONObject dt = new JSONObject();
        dt.put("dr", drop(0, 0, 0, tlsOut));
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
        return true;
    }

    private static void vipPackAdd(JSONObject st, JSONArray tls, int tid, int cnt) throws Exception {
        if (tid <= 0 || cnt <= 0) return;
        addTool(st, tid, cnt);
        tls.put(toolDrop(tid, cnt));
    }

    private static long[] addVipPackRewards(JSONObject st, int lvl, JSONArray tls) throws Exception {
        long co = 0;
        int gd = 0;
        if (lvl == 1) {
            vipPackAdd(st, tls, 12000, 10); vipPackAdd(st, tls, 12001, 5); vipPackAdd(st, tls, 40008, 2); co = 100000;
        } else if (lvl == 2) {
            vipPackAdd(st, tls, 12000, 20); vipPackAdd(st, tls, 12001, 10); vipPackAdd(st, tls, 40008, 3); vipPackAdd(st, tls, 40001, 1); co = 200000;
        } else if (lvl == 3) {
            vipPackAdd(st, tls, 12000, 30); vipPackAdd(st, tls, 12001, 15); vipPackAdd(st, tls, 40008, 5); vipPackAdd(st, tls, 20000, 100); co = 300000;
        } else if (lvl == 4) {
            vipPackAdd(st, tls, 12000, 40); vipPackAdd(st, tls, 12001, 20); vipPackAdd(st, tls, 40009, 2); vipPackAdd(st, tls, 40002, 1); co = 500000;
        } else if (lvl == 5) {
            vipPackAdd(st, tls, 12000, 50); vipPackAdd(st, tls, 12001, 25); vipPackAdd(st, tls, 40009, 3); vipPackAdd(st, tls, 40002, 2); vipPackAdd(st, tls, 40003, 1); co = 800000;
        } else if (lvl == 6) {
            vipPackAdd(st, tls, 12000, 80); vipPackAdd(st, tls, 12001, 30); vipPackAdd(st, tls, 40009, 5); vipPackAdd(st, tls, 40002, 2); vipPackAdd(st, tls, 30003, 2); co = 1000000;
        } else if (lvl == 7) {
            vipPackAdd(st, tls, 12000, 120); vipPackAdd(st, tls, 12001, 40); vipPackAdd(st, tls, 40009, 8); vipPackAdd(st, tls, 40002, 3); vipPackAdd(st, tls, 30012, 1); co = 1200000;
        } else if (lvl == 8) {
            vipPackAdd(st, tls, 12001, 60); vipPackAdd(st, tls, 40009, 10); vipPackAdd(st, tls, 40002, 4); vipPackAdd(st, tls, 30012, 2); vipPackAdd(st, tls, 40003, 1); co = 1500000;
        } else if (lvl == 9) {
            vipPackAdd(st, tls, 12001, 80); vipPackAdd(st, tls, 40009, 15); vipPackAdd(st, tls, 40003, 1); vipPackAdd(st, tls, 30012, 2); vipPackAdd(st, tls, 11051, 50); co = 1800000;
        } else if (lvl == 10) {
            vipPackAdd(st, tls, 12001, 100); vipPackAdd(st, tls, 40009, 20); vipPackAdd(st, tls, 40003, 2); vipPackAdd(st, tls, 30012, 3); vipPackAdd(st, tls, 11051, 100); co = 2000000;
        } else if (lvl == 11) {
            vipPackAdd(st, tls, 12001, 150); vipPackAdd(st, tls, 40009, 30); vipPackAdd(st, tls, 40003, 3); vipPackAdd(st, tls, 30012, 5); vipPackAdd(st, tls, 11051, 200); co = 3000000; gd = 1000;
        }
        JSONObject u = st.optJSONObject("uinfo");
        if (co > 0 && u != null) addCopper(u, co);
        if (gd > 0 && u != null) addGold(u, gd);
        return new long[]{co, gd};
    }

    private static boolean openVipPackExt(LocalServer.Client c, String act, Object id, JSONObject st, int lvl) throws Exception {
        if (lvl < 1 || lvl > 11) {
            c.sendRsp(act, 2001, id, new JSONObject());
            return true;
        }
        int tid = 40032 + lvl;
        JSONArray tls = new JSONArray();
        JSONArray hls = new JSONArray();
        JSONArray eqs = new JSONArray();
        long[] rewards = addVipPackRewards(st, lvl, tls);
        addTool(st, tid, -1);
        save();
        JSONObject dr = drop(rewards[0], 0, rewards[1], tls);
        dr.put("hls", hls);
        dr.put("eqs", eqs);
        JSONObject dt = new JSONObject();
        dt.put("tid", tid);
        dt.put("dr", dr);
        c.sendRsp(act, 1000, id, dt);
        refreshLight(c);
        return true;
    }

    // ---------------------------------------------------------------- base client merge: hero soul / starter / notice

    private static JSONObject staticSoul(int sid) throws Exception {
        JSONObject ss = staticData().optJSONObject("systemSoul");
        return ss == null ? null : ss.optJSONObject(String.valueOf(sid));
    }

    private static JSONObject findSoulRow(int color, int attrType, int lvl) throws Exception {
        JSONObject ss = staticData().optJSONObject("systemSoul");
        if (ss == null) return null;
        Iterator<String> it = ss.keys();
        while (it.hasNext()) {
            JSONObject r = ss.optJSONObject(it.next());
            if (r != null && r.optInt("color", -99) == color
                    && r.optInt("attrType", -99) == attrType
                    && r.optInt("soulLevel", 0) == lvl) return r;
        }
        return null;
    }

    private static JSONObject findSoul(JSONObject st, long usid) {
        JSONArray sls = st.optJSONArray("sls");
        if (sls == null) return null;
        for (int i = 0; i < sls.length(); i++) {
            JSONObject s = sls.optJSONObject(i);
            if (s != null && s.optLong("usid", 0) == usid) return s;
        }
        return null;
    }

    private static long soulCurExp(JSONObject soul) throws Exception {
        JSONObject row = staticSoul(soul.optInt("sid", 0));
        if (row == null) return 0L;
        return Math.max(0L, soul.optLong("exp", 0L) - row.optLong("soulLevelExp", 0L));
    }

    private static int soulAttrBonus(JSONObject st, long uhid, int attrType) throws Exception {
        if (uhid <= 0) return 0;
        JSONArray sls = st.optJSONArray("sls");
        if (sls == null) return 0;
        String want = String.valueOf(uhid);
        int sum = 0;
        for (int i = 0; i < sls.length(); i++) {
            JSONObject s = sls.optJSONObject(i);
            if (s == null || !want.equals(s.optString("uhid", ""))) continue;
            JSONObject row = staticSoul(s.optInt("sid", 0));
            if (row != null && row.optInt("attrType", 0) == attrType) sum += row.optInt("attrValue", 0);
        }
        return sum;
    }

    private static JSONObject newSoulFromRow(JSONObject st, JSONObject row, int tp) throws Exception {
        int usid = (int) st.optLong("next_usid", 1L);
        st.put("next_usid", usid + 1L);
        JSONObject s = new JSONObject();
        s.put("usid", usid);
        s.put("sid", row.optInt("soulId", 0));
        s.put("tp", tp);
        s.put("lv", 1);
        s.put("exp", row.optLong("soulLevelExp", 0L));
        s.put("uhid", "");
        s.put("pos", 0);
        return s;
    }

    private static boolean handleSoulExt(LocalServer.Client c, String act, Object id, JSONObject req, JSONObject st) throws Exception {
        JSONArray sls = st.optJSONArray("sls");
        if (sls == null) {
            sls = new JSONArray();
            st.put("sls", sls);
        }
        JSONObject u = st.optJSONObject("uinfo");
        if (act.equals("Soul.enter")) {
            JSONObject dt = new JSONObject();
            dt.put("sls", sls);
            dt.put("exp", st.optLong("se", 0L));
            dt.put("mid", st.optInt("smid", 1));
            c.sendRsp(act, 1000, id, dt);
            return true;
        }
        if (act.equals("Soul.call")) {
            if (u == null || u.optLong("gd", 0) < 100) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            addGold(u, -100);
            st.put("smid", 4);
            save();
            JSONObject dt = new JSONObject();
            dt.put("mid", 4);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
            return true;
        }
        if (act.equals("Soul.autoRefine")) {
            int tp = req.optInt("tp", 1);
            int mid = clampInt(st.optInt("smid", 1), 1, 5);
            final int[] costs = {10000, 30000, 60000, 100000, 150000};
            int cost = costs[mid - 1];
            int refining = 0;
            for (int i = 0; i < sls.length(); i++) {
                JSONObject s = sls.optJSONObject(i);
                if (s != null && s.optInt("tp", 0) == 1) refining++;
            }
            if (refining >= 20) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            if (u == null || u.optLong("co", 0) < cost) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            int maxCount = tp == 2 ? 10 : 1;
            JSONArray out = new JSONArray();
            JSONArray mids = new JSONArray();
            for (int n = 0; n < maxCount && refining < 20; n++) {
                if (u.optLong("co", 0) < cost) break;
                int r = RND.nextInt(100);
                int color = r < 60 ? 1 : (r < 85 ? 2 : (r < 97 ? 3 : 4));
                int attr = 1 + RND.nextInt(9);
                JSONObject row = findSoulRow(color, attr, 1);
                if (row == null) break;
                JSONObject s = newSoulFromRow(st, row, 1);
                sls.put(s);
                out.put(s);
                mids.put(mid);
                refining++;
                u.put("co", Math.max(0L, u.optLong("co", 0L) - cost));
            }
            if (out.length() == 0) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            save();
            JSONObject dt = new JSONObject();
            dt.put("sls", out);
            dt.put("mids", mids);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
            return true;
        }
        if (act.equals("Soul.pickup")) {
            int cl = Math.max(1, req.optInt("cl", 1));
            int bagCount = 0, movable = 0, refiningTotal = 0;
            for (int i = 0; i < sls.length(); i++) {
                JSONObject s = sls.optJSONObject(i);
                if (s == null) continue;
                if (s.optInt("tp", 0) == 2) bagCount++;
                else if (s.optInt("tp", 0) == 1) {
                    refiningTotal++;
                    JSONObject row = staticSoul(s.optInt("sid", 0));
                    if (row != null && row.optInt("color", -1) >= cl) movable++;
                }
            }
            if (refiningTotal == 0) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            if (bagCount + movable > 200) {
                c.sendRsp(act, 2001, id, new JSONObject());
                return true;
            }
            JSONArray kept = new JSONArray();
            JSONArray moved = new JSONArray();
            JSONArray removed = new JSONArray();
            long se = st.optLong("se", 0L);
            for (int i = 0; i < sls.length(); i++) {
                JSONObject s = sls.optJSONObject(i);
                if (s == null) continue;
                if (s.optInt("tp", 0) == 1) {
                    JSONObject row = staticSoul(s.optInt("sid", 0));
                    int col = row == null ? -1 : row.optInt("color", -1);
                    if (row != null && col >= cl) {
                        s.put("tp", 2);
                        kept.put(s);
                        moved.put(s.optLong("usid", 0));
                    } else {
                        removed.put(s.optLong("usid", 0));
                        if (row != null) se += Math.max(0, row.optInt("soulExp", 0)) + soulCurExp(s);
                    }
                } else {
                    kept.put(s);
                }
            }
            st.put("sls", kept);
            st.put("se", se);
            save();
            JSONObject dt = new JSONObject();
            dt.put("exp", se);
            dt.put("pls", removed);
            dt.put("sls", moved);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
            return true;
        }
        if (act.equals("Soul.sell")) {
            JSONArray ids = req.optJSONArray("usids");
            if (ids == null || ids.length() == 0) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            long gain = 0;
            for (int i = 0; i < ids.length(); i++) {
                long usid = ids.optLong(i, 0);
                JSONObject s = findSoul(st, usid);
                if (s == null) {
                    c.sendRsp(act, 2002, id, new JSONObject());
                    return true;
                }
                if (s.optString("uhid", "").length() > 0) {
                    c.sendRsp(act, 2003, id, new JSONObject());
                    return true;
                }
                JSONObject row = staticSoul(s.optInt("sid", 0));
                if (row != null) gain += Math.max(0, row.optInt("soulExp", 0)) + soulCurExp(s);
            }
            JSONArray kept = new JSONArray();
            for (int i = 0; i < sls.length(); i++) {
                JSONObject s = sls.optJSONObject(i);
                if (s == null) continue;
                boolean del = false;
                for (int k = 0; k < ids.length(); k++) {
                    if (s.optLong("usid", 0) == ids.optLong(k, 0)) { del = true; break; }
                }
                if (!del) kept.put(s);
            }
            long se = st.optLong("se", 0L) + gain;
            st.put("sls", kept);
            st.put("se", se);
            save();
            JSONObject dt = new JSONObject();
            dt.put("exp", se);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
            return true;
        }
        if (act.equals("Soul.dress")) {
            long usid = req.optLong("usid", 0);
            long uhid = req.optLong("uhid", 0);
            int pos = req.optInt("pos", 0);
            JSONObject soul = findSoul(st, usid);
            JSONObject hero = findHero(st, uhid);
            if (soul == null) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            if (hero == null || pos < 1 || pos > 9) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            JSONObject myRow = staticSoul(soul.optInt("sid", 0));
            int myAttr = myRow == null ? 0 : myRow.optInt("attrType", 0);
            String heroKey = String.valueOf(uhid);
            JSONObject oldAtPos = null;
            for (int i = 0; i < sls.length(); i++) {
                JSONObject s = sls.optJSONObject(i);
                if (s == null || s == soul) continue;
                if (!heroKey.equals(s.optString("uhid", ""))) continue;
                JSONObject r = staticSoul(s.optInt("sid", 0));
                int at = r == null ? 0 : r.optInt("attrType", 0);
                if (at == myAttr) {
                    c.sendRsp(act, 2002, id, new JSONObject());
                    return true;
                }
                if (s.optInt("pos", 0) == pos) oldAtPos = s;
            }
            long oldUsid = 0L;
            if (oldAtPos != null) {
                oldUsid = oldAtPos.optLong("usid", 0);
                oldAtPos.put("uhid", "");
                oldAtPos.put("pos", 0);
                oldAtPos.put("tp", 2);
            }
            soul.put("uhid", heroKey);
            soul.put("pos", pos);
            soul.put("tp", 2);
            save();
            JSONArray hl = new JSONArray();
            hl.put(hero);
            JSONObject dt = new JSONObject();
            dt.put("hl", hl);
            dt.put("usid", usid);
            dt.put("uhid", heroKey);
            dt.put("pos", pos);
            if (oldUsid > 0) dt.put("uusid", oldUsid);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
            return true;
        }
        if (act.equals("Soul.unload")) {
            long usid = req.optLong("usid", 0);
            JSONObject soul = findSoul(st, usid);
            if (soul == null) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            String oldHero = soul.optString("uhid", "");
            if (oldHero.length() == 0) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            soul.put("uhid", "");
            soul.put("pos", 0);
            soul.put("tp", 2);
            save();
            JSONObject dt = new JSONObject();
            JSONArray hl = new JSONArray();
            JSONObject hero = findHero(st, optLongSafe(oldHero));
            if (hero != null) hl.put(hero);
            dt.put("hl", hl);
            dt.put("usid", usid);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
            return true;
        }
        if (act.equals("Soul.upgrad")) {
            long usid = req.optLong("usid", 0);
            int tp = req.optInt("tp", 2);
            JSONObject soul = findSoul(st, usid);
            if (soul == null) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            JSONObject row = staticSoul(soul.optInt("sid", 0));
            if (row == null) {
                c.sendRsp(act, 2002, id, new JSONObject());
                return true;
            }
            int lvl = soul.optInt("lv", 1);
            if (lvl >= 10) {
                c.sendRsp(act, 2004, id, new JSONObject());
                return true;
            }
            int color = row.optInt("color", 0), attr = row.optInt("attrType", 0);
            long se = st.optLong("se", 0L);
            boolean changed = false;
            while (lvl < 10) {
                JSONObject cur = findSoulRow(color, attr, lvl);
                JSONObject next = findSoulRow(color, attr, lvl + 1);
                if (cur == null || next == null) break;
                long need = next.optLong("soulLevelExp", 0L);
                if (lvl + 1 >= 10 || need <= 0L) {
                    long prev = lvl > 1 ? (findSoulRow(color, attr, lvl - 1) == null ? 0L : findSoulRow(color, attr, lvl - 1).optLong("soulLevelExp", 0L)) : 0L;
                    need = cur.optLong("soulLevelExp", 0L) + (cur.optLong("soulLevelExp", 0L) - prev);
                }
                long have = soul.optLong("exp", 0L);
                long addNeed = Math.max(1L, need - have);
                if (se < addNeed) break;
                se -= addNeed;
                lvl++;
                soul.put("lv", lvl);
                soul.put("sid", next.optInt("soulId", soul.optInt("sid", 0)));
                soul.put("exp", lvl >= 10 ? 0L : next.optLong("soulLevelExp", 0L));
                changed = true;
                if (tp != 1) break;
            }
            if (!changed) {
                c.sendRsp(act, 2003, id, new JSONObject());
                return true;
            }
            st.put("se", se);
            save();
            JSONObject dt = new JSONObject();
            dt.put("exp", se);
            dt.put("sl", soul);
            JSONArray hl = new JSONArray();
            JSONObject hero = findHero(st, optLongSafe(soul.optString("uhid", "")));
            if (hero != null) hl.put(hero);
            dt.put("hl", hl);
            c.sendRsp(act, 1000, id, dt);
            refreshLight(c);
            return true;
        }
        c.sendRsp(act, 2001, id, new JSONObject());
        return true;
    }

    private static boolean handleStarterGuide(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        int step = 5;
        if (st.optBoolean("created", false)) {
            int fid = st.optInt("fid", 0);
            if (fid <= 101) step = 1;
            else if (fid <= 102) step = 2;
            else step = 5;
        }
        JSONObject dt = new JSONObject();
        dt.put("step", step);
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    private static boolean handleAnnouncement(LocalServer.Client c, String act, Object id, JSONObject st) throws Exception {
        JSONObject dt = new JSONObject();
        dt.put("enabled", true);
        dt.put("title", "神魔三国 · 单机增强版");
        dt.put("body", "欢迎游玩单机增强版。武魂、精英副本、商城尊享礼包与最新章节已开放，祝主公征战顺利。");
        c.sendRsp(act, 1000, id, dt);
        return true;
    }

    // ---- BASE-MERGE-NEXT ----
}
