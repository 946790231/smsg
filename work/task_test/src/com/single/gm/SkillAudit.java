package com.single.gm;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileInputStream;
import java.io.PrintWriter;
import java.lang.reflect.Constructor;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Set;

/** 技能数据 × 战斗结算 静态/动态审计工具（只读，不改引擎）。 */
public class SkillAudit {
    static JSONObject staticData, extSkills;
    static Class<?> buClass;
    static Constructor<?> buCtor;
    static Field[] buFields;
    static Method applyPassives, doTurn, buildCombos;
    static Object rng;

    static JSONObject load(String path) throws Exception {
        FileInputStream in = new FileInputStream(new File(path));
        java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
        byte[] buf = new byte[8192]; int n;
        while ((n = in.read(buf)) > 0) bos.write(buf, 0, n);
        in.close();
        return new JSONObject(new String(bos.toByteArray(), "UTF-8"));
    }
    static void set(Object o, String f, Object v) throws Exception { Field ff = buClass.getDeclaredField(f); ff.setAccessible(true); ff.set(o, v); }
    static Object get(Object o, String f) throws Exception { Field ff = buClass.getDeclaredField(f); ff.setAccessible(true); return ff.get(o); }
    static Object makeUnit(String pos, int shid, int lv, int maxhp, int atk, int skill, boolean isAtk, int career) throws Exception {
        Object u = buCtor.newInstance();
        set(u, "pos", pos); set(u, "name", "U" + pos); set(u, "shid", shid); set(u, "lv", lv);
        set(u, "maxhp", maxhp); set(u, "atk", atk); set(u, "skill", skill); set(u, "career", career);
        set(u, "hp", maxhp); set(u, "morale", 0); set(u, "isAtk", isAtk);
        return u;
    }
    static String esc(String s) { return s == null ? "" : s.replace("\t", " ").replace("\r", " ").replace("\n", " / "); }

    static String diff(Object u, String prefix) throws Exception {
        StringBuilder sb = new StringBuilder();
        for (Field f : buFields) {
            f.setAccessible(true);
            String n = f.getName();
            Object v = f.get(u);
            if (v == null) continue;
            if (n.equals("pos") || n.equals("name") || n.equals("shid") || n.equals("lv") || n.equals("atk") || n.equals("skill") || n.equals("isAtk") || n.equals("career")) continue;
            boolean changed;
            if (n.equals("maxhp") || n.equals("hp")) changed = ((Integer) v).intValue() != 10000;
            else if (n.equals("morale")) changed = ((Integer) v).intValue() != 0;
            else if (v instanceof Boolean) changed = ((Boolean) v).booleanValue();
            else if (v instanceof Integer) changed = ((Integer) v).intValue() != 0;
            else if (v instanceof Double) {
                double d = ((Double) v).doubleValue();
                double def = (n.equals("atkMul") || n.equals("dmgMul") || n.equals("dmgTakenMul") || n.equals("nextDmgMul") || n.equals("defBuffFactor")) ? 1.0 : (n.equals("doubleStrikeScale") ? 0.3 : 0.0);
                changed = Math.abs(d - def) > 1e-9;
            } else if (v instanceof List) changed = !((List) v).isEmpty();
            else changed = !"0".equals(String.valueOf(v));
            if (changed) sb.append(prefix).append(n).append("=").append(v).append(";");
        }
        return sb.toString();
    }

    public static void main(String[] args) throws Exception {
        staticData = load("work/apktool_test/assets/gm_static.json");
        LocalServer.STATIC = staticData;
        LocalServer.state = new JSONObject();
        extSkills = load("work/ext_assets/ext_skills.json");
        buClass = Class.forName("com.single.gm.LocalServerExt$BUnit");
        buCtor = buClass.getDeclaredConstructor(); buCtor.setAccessible(true);
        buFields = buClass.getDeclaredFields();
        applyPassives = LocalServerExt.class.getDeclaredMethod("applyUnitPassives", buClass); applyPassives.setAccessible(true);
        doTurn = LocalServerExt.class.getDeclaredMethod("doBattleTurn", buClass, List.class, List.class, JSONArray.class, List.class, List.class, int.class); doTurn.setAccessible(true);
        buildCombos = LocalServerExt.class.getDeclaredMethod("buildComboSkills", List.class); buildCombos.setAccessible(true);
        Field fr = LocalServerExt.class.getDeclaredField("RND"); fr.setAccessible(true); rng = fr.get(null);
        new File("work/task_test/audit").mkdirs();

        JSONObject heroes = staticData.getJSONObject("heroes");

        // ---------- 1. passives ----------
        PrintWriter pw = new PrintWriter(new File("work/task_test/audit/passives.tsv"), "UTF-8");
        pw.println("id\tname\tremark\tdiff\thas_fx_show");
        JSONObject passives = extSkills.getJSONObject("passiveSkills");
        List<String> pids = new ArrayList<String>();
        for (Iterator it = passives.keys(); it.hasNext(); ) pids.add(String.valueOf(it.next()));
        java.util.Collections.sort(pids, new java.util.Comparator<String>() { public int compare(String a, String b) { return Integer.parseInt(a) - Integer.parseInt(b); } });
        heroes.put("9900001", new JSONObject().put("systemHeroId", 9900001).put("skill1", 0).put("plan", 10000));
        for (String sid : pids) {
            JSONObject m = passives.getJSONObject(sid);
            JSONObject fakeHero = new JSONObject().put("systemHeroId", 9900001).put("skill1", Integer.parseInt(sid)).put("plan", 10000);
            heroes.put("9900001", fakeHero);
            Object u = makeUnit("a1", 9900001, 60, 10000, 1000, 0, true, 1);
            applyPassives.invoke(null, u);
            String d = diff(u, "");
            boolean show = false;
            JSONArray fx = m.optJSONArray("fx");
            if (fx != null) for (int i = 0; i < fx.length(); i++) { JSONObject e = fx.optJSONObject(i); if (e != null && (e.optInt("show", 0) == 1 || e.optInt("show", 0) == 3)) show = true; }
            pw.println(sid + "\t" + esc(m.optString("name")) + "\t" + esc(m.optString("remark")) + "\t" + esc(d) + "\t" + show);
        }
        pw.close();
        heroes.remove("9900001");

        // ---------- 2. active skills ----------
        PrintWriter aw = new PrintWriter(new File("work/task_test/audit/actives.tsv"), "UTF-8");
        aw.println("id\tname\tprop\tremark\tcareer\tcast_id\tdefs_n\tdefs\tbuffs\tmorale_after\ttarget_states\tactor_states");
        JSONObject actives = extSkills.getJSONObject("active");
        List<String> aids = new ArrayList<String>();
        for (Iterator it = actives.keys(); it.hasNext(); ) aids.add(String.valueOf(it.next()));
        java.util.Collections.sort(aids, new java.util.Comparator<String>() { public int compare(String a, String b) { return Integer.parseInt(a) - Integer.parseInt(b); } });
        // map first hero career per plan
        java.util.Map<Integer, Integer> careerByPlan = new java.util.HashMap<Integer, Integer>();
        for (Iterator it = heroes.keys(); it.hasNext(); ) {
            JSONObject h = heroes.getJSONObject(String.valueOf(it.next()));
            int p = h.optInt("plan", 0);
            if (p > 0 && !careerByPlan.containsKey(Integer.valueOf(p))) careerByPlan.put(Integer.valueOf(p), Integer.valueOf(h.optInt("career", 1)));
        }
        for (String aid : aids) {
            int id = Integer.parseInt(aid);
            JSONObject m = actives.getJSONObject(aid);
            int career = careerByPlan.containsKey(Integer.valueOf(id)) ? careerByPlan.get(Integer.valueOf(id)).intValue() : 1;
            ((java.util.Random) rng).setSeed(12345L + id);
            Object actor = makeUnit("a1", 923, 60, 100000, 1000, id, true, career);
            set(actor, "morale", 100);
            Object ally2 = makeUnit("a2", 1, 60, 10000, 500, 10000, true, 1);
            set(ally2, "hp", 6000);
            Object ally4 = makeUnit("a4", 2, 60, 12000, 500, 10000, true, 1);
            List allies = new ArrayList(); allies.add(actor); allies.add(ally2); allies.add(ally4);
            List enemies = new ArrayList();
            for (int i = 1; i <= 4; i++) {
                Object e = makeUnit("d" + i, 923, 30, 2000000, 100, 10000, false, 1);
                set(e, "morale", 25);
                enemies.add(e);
            }
            List atk = allies, def = enemies;
            JSONArray atl = new JSONArray();
            doTurn.invoke(null, actor, allies, enemies, atl, atk, def, 1);
            JSONArray act = atl.length() > 0 ? atl.optJSONArray(atl.length() - 1) : null;
            int castId = -1; StringBuilder defsSb = new StringBuilder(); StringBuilder buffSb = new StringBuilder();
            if (act != null && act.optJSONArray(0) != null) {
                castId = act.optJSONArray(0).optInt(2, -1);
                JSONArray defs = act.optJSONArray(1);
                if (defs != null) for (int i = 0; i < defs.length(); i++) { JSONArray dd = defs.optJSONArray(i); defsSb.append(i > 0 ? "," : "").append(dd.optString(0)).append(":").append(dd.optInt(1)).append(":").append(dd.optInt(2)); }
                JSONArray bf = act.optJSONArray(2);
                if (bf != null) for (int i = 0; i < bf.length(); i++) { JSONArray b = bf.optJSONArray(i); buffSb.append(i > 0 ? "|" : "").append(b.optString(0)).append(",").append(b.optInt(1)).append(",").append(b.optInt(2)).append(",").append(b.optInt(3)); }
            }
            StringBuilder ts = new StringBuilder();
            for (int i = 0; i < enemies.size(); i++) {
                Object e = enemies.get(i);
                ts.append(i > 0 ? "|" : "").append("d").append(i + 1).append(":hp=").append(get(e, "hp")).append(",mor=").append(get(e, "morale"))
                  .append(",stun=").append(get(e, "stunTurns")).append(",dot=").append(get(e, "dotPct")).append("/").append(get(e, "dotTurns"))
                  .append(",defDown=").append(get(e, "defDownPct")).append("/").append(get(e, "defDownTurns"));
            }
            String as = diff(actor, "") + "morale=" + get(actor, "morale") + ";";
            aw.println(id + "\t" + esc(m.optString("name")) + "\t" + m.optInt("prop") + "\t" + esc(m.optString("remark")) + "\t" + career + "\t" + castId + "\t" + (act != null && act.optJSONArray(1) != null ? act.optJSONArray(1).length() : -1) + "\t" + esc(defsSb.toString()) + "\t" + esc(buffSb.toString()) + "\t" + esc(String.valueOf(act != null ? act.optJSONObject(3) : null)) + "\t" + esc(ts.toString()) + "\t" + esc(as));
        }
        aw.close();

        // ---------- 3. combos ----------
        PrintWriter cw = new PrintWriter(new File("work/task_test/audit/combos.tsv"), "UTF-8");
        cw.println("index\theroId\tneed\tskillId\tname\tdesc\tmatched\tparticipants\tdiff");
        // base heroId -> shid (lowest color)
        java.util.Map<Integer, Integer> baseToShid = new java.util.HashMap<Integer, Integer>();
        for (Iterator it = heroes.keys(); it.hasNext(); ) {
            JSONObject h = heroes.getJSONObject(String.valueOf(it.next()));
            int bid = h.optInt("heroId", 0), shid = h.optInt("systemHeroId", 0);
            if (bid > 0 && (!baseToShid.containsKey(Integer.valueOf(bid)) || shid < baseToShid.get(Integer.valueOf(bid)).intValue())) baseToShid.put(Integer.valueOf(bid), Integer.valueOf(shid));
        }
        JSONArray combos = extSkills.getJSONArray("comboSkills");
        for (int ci = 0; ci < combos.length(); ci++) {
            JSONObject c = combos.getJSONObject(ci);
            List side = new ArrayList();
            int starterBase = c.optInt("heroId", 0);
            int starterShid = baseToShid.containsKey(Integer.valueOf(starterBase)) ? baseToShid.get(Integer.valueOf(starterBase)).intValue() : starterBase;
            side.add(makeUnit("a1", starterShid, 60, 10000, 1000, 10000, true, 1));
            JSONArray need = c.optJSONArray("need");
            StringBuilder needSb = new StringBuilder();
            int pos = 2;
            for (int j = 0; need != null && j < need.length(); j++) {
                int nb = need.optInt(j, 0);
                needSb.append(j > 0 ? "," : "").append(nb);
                int nshid = baseToShid.containsKey(Integer.valueOf(nb)) ? baseToShid.get(Integer.valueOf(nb)).intValue() : nb;
                side.add(makeUnit("a" + pos, nshid, 60, 10000, 1000, 10000, true, 1));
                pos++;
            }
            JSONArray msl = (JSONArray) buildCombos.invoke(null, side);
            StringBuilder pd = new StringBuilder();
            for (int k = 0; k < side.size(); k++) pd.append(k > 0 ? "|" : "").append(diff(side.get(k), "a" + (k + 1) + ":"));
            cw.println(ci + "\t" + starterBase + "\t[" + needSb + "]\t" + c.optInt("skillId") + "\t" + esc(c.optString("name")) + "\t" + esc(c.optString("desc")) + "\t" + msl.length() + "\t" + side.size() + "\t" + esc(pd.toString()));
        }
        cw.close();
        System.out.println("AUDIT DONE");
    }
}

