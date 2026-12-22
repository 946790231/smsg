package com.single.gm;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileInputStream;
import java.io.ByteArrayOutputStream;

public class TaskTest {
    static int pass = 0, fail = 0;

    static void check(boolean ok, String msg) {
        if (ok) { pass++; System.out.println("PASS " + msg); }
        else { fail++; System.out.println("FAIL " + msg); }
    }

    static JSONObject req(Object... kv) throws Exception {
        JSONObject o = new JSONObject();
        for (int i = 0; i + 1 < kv.length; i += 2) o.put((String) kv[i], kv[i + 1]);
        return o;
    }

    static JSONObject battleRsp(LocalServer.Client c, int id, String pa, JSONArray hls) throws Exception {
        JSONObject r = req("tp", 1, "bc", 0, "pa", pa);
        for (int i = 0; i < 6 && hls != null && i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h != null) r.put("p" + (i + 1), String.valueOf(h.opt("uhid")));
        }
        c.payloads.clear();
        c.events.clear();
        LocalServerExt.handle(c, "Battle.fight", id, r);
        for (int i = 0; i < c.payloads.size(); i++) {
            JSONObject p = c.payloads.get(i);
            if (p != null && "Battle.fightRq".equals(p.optString("act"))) return p;
        }
        return null;
    }

    static JSONObject towerFightReq(String fl, String mid, String pos, String fid, JSONArray hls) throws Exception {
        JSONObject r = req("fl", fl, "pos", pos, "fid", fid, "mid", mid, "bc", 0, "ts", "1");
        for (int i = 0; i < 6 && hls != null && i < hls.length(); i++) {
            JSONObject h = hls.optJSONObject(i);
            if (h != null) r.put("p" + (i + 1), String.valueOf(h.opt("uhid")));
        }
        return r;
    }

    static JSONObject send(LocalServer.Client c, String act, JSONObject req) {
        c.events.clear();
        c.payloads.clear();
        LocalServerExt.handle(c, act, 1, req == null ? new JSONObject() : req);
        return c.payloads.isEmpty() ? null : c.payloads.get(0);
    }

    static JSONObject before(LocalServer.Client c, String act) {
        c.events.clear();
        c.payloads.clear();
        JSONObject msg = new JSONObject();
        try {
            msg.put("act", act);
            msg.put("reqId", 1);
            msg.put("dt", new JSONObject());
        } catch (Throwable ignore) {
        }
        LocalServerExt.beforeHandle(c, msg);
        return c.payloads.isEmpty() ? null : c.payloads.get(0);
    }

    static JSONObject findHeroInState(JSONObject st, String uhid) {
        JSONArray arr = st.optJSONArray("hls");
        if (arr == null) return null;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject h = arr.optJSONObject(i);
            if (h != null && uhid.equals(String.valueOf(h.opt("uhid")))) return h;
        }
        return null;
    }

    static JSONObject find(JSONArray arr, int tid) {
        if (arr == null) return null;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o != null && o.optInt("tid", 0) == tid) return o;
        }
        return null;
    }

    static boolean containsInt(JSONArray arr, int v) {
        if (arr == null) return false;
        for (int i = 0; i < arr.length(); i++) if (arr.optInt(i, -1) == v) return true;
        return false;
    }

    static int toolCount(JSONObject st, int tid) {
        JSONArray tls = st.optJSONArray("tls");
        if (tls == null) return 0;
        for (int i = 0; i < tls.length(); i++) {
            JSONObject t = tls.optJSONObject(i);
            if (t != null && t.optInt("tid", 0) == tid) return t.optInt("cnt", 0);
        }
        return 0;
    }

    static void addTestTool(JSONArray tls, int tid, int cnt) throws Exception {
        JSONObject row = find(tls, tid);
        if (row == null) {
            row = new JSONObject();
            row.put("tid", tid);
            row.put("cnt", 0);
            tls.put(row);
        }
        row.put("cnt", row.optInt("cnt", 0) + cnt);
    }

    static JSONObject loadStatic() throws Exception {
        File f = new File("work/apktool_test/assets/gm_static.json");
        FileInputStream in = new FileInputStream(f);
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) bos.write(buf, 0, n);
        in.close();
        return new JSONObject(new String(bos.toByteArray(), "UTF-8"));
    }

    public static void main(String[] args) throws Exception {
        LocalServer.STATIC = loadStatic();
        LocalServer.state = new JSONObject();
        LocalServer.Client c = new LocalServer.Client();

        // 1. create account -> task list built
        c.events.clear(); c.payloads.clear();
        JSONObject create = new JSONObject();
        create.put("act", "User.create");
        create.put("reqId", 1);
        create.put("dt", req("rn", "测试主公", "sh", 2));
        LocalServerExt.beforeHandle(c, create);
        JSONObject st = LocalServer.state;
        check(st.optBoolean("created", false), "account created");
        JSONArray tks = st.optJSONArray("tks");
        check(tks != null && tks.length() == 16, "task list has 16 tasks (12 growth + 4 daily), got " + (tks == null ? -1 : tks.length()));
        JSONObject t1 = find(tks, 1);
        check(t1 != null && t1.optInt("st", 0) == 1, "starter task 1 is claimable");
        check(t1 != null && t1.optJSONArray("dr").optJSONObject(0).optInt("cnt", 0) == 10, "task 1 dr uses cnt=10");
        check(find(tks, 1001) != null, "daily task 1001 visible");
        check(find(st.optJSONArray("tks"), 4) != null && find(st.optJSONArray("tks"), 4).optInt("st", -1) == 0, "growth task 4 starts unfinished 0/1");

        // 2. claim task 1 -> exact reward
        long co0 = st.optJSONObject("uinfo").optLong("co", 0);
        int wood0 = toolCount(st, 11001);
        JSONObject r1 = send(c, "Task.receive", req("tid", 1));
        check(r1 != null && r1.optInt("rc", -1) == 1000, "claim task 1 returns 1000");
        JSONObject d1 = r1 == null ? null : r1.optJSONObject("dt");
        check(d1 != null && d1.optJSONArray("tls") != null && d1.optJSONArray("tls").length() == 1
                && d1.optJSONArray("tls").optJSONObject(0).optInt("tid", 0) == 11001
                && d1.optJSONArray("tls").optJSONObject(0).optInt("cnt", 0) == 10, "claim task 1 gives 木令牌x10 in dt.tls");
        check(st.optJSONObject("uinfo").optLong("co", 0) == co0 + 10000, "claim task 1 adds 10000 silver");
        check(toolCount(st, 11001) == wood0 + 10, "server tool count increased by 10");
        check(find(st.optJSONArray("tks"), 1) == null, "claimed task removed");
        check(find(st.optJSONArray("tks"), 13) != null, "next growth task slides into window after claim");
        check(st.optJSONArray("tks").length() == 16, "task list still has 16 items after claim");
        boolean pushedState = false;
        for (int i = 0; i < c.payloads.size(); i++) {
            JSONObject p = c.payloads.get(i);
            if ("User.pushUserData".equals(p.optString("act")) && p.optJSONObject("dt") != null
                    && p.optJSONObject("dt").optJSONArray("tks") != null) pushedState = true;
        }
        check(pushedState, "claim pushes updated state with new task list");

        // 3. duplicate claim / incomplete claim
        JSONObject r1b = send(c, "Task.receive", req("tid", 1));
        check(r1b != null && r1b.optInt("rc", -1) == 2002, "duplicate claim returns 2002");
        JSONObject r4 = send(c, "Task.receive", req("tid", 4));
        check(r4 != null && r4.optInt("rc", -1) == 2001, "incomplete task returns 2001");
        check(find(st.optJSONArray("tks"), 4) != null, "incomplete task stays in list");

        // 4. claim task 2 (item + silver) and task 3 (iron token + silver)
        int exp0 = toolCount(st, 40008);
        long co1 = st.optJSONObject("uinfo").optLong("co", 0);
        JSONObject r2 = send(c, "Task.receive", req("tid", 2));
        check(r2 != null && r2.optInt("rc", -1) == 1000, "claim task 2 succeeds");
        check(toolCount(st, 40008) == exp0 + 1, "task 2 gives 高级经验卡包x1");
        check(toolCount(st, 11001) == wood0 + 18, "task 2 gives 木令牌x8");
        check(st.optJSONObject("uinfo").optLong("co", 0) == co1 + 10000, "task 2 gives 10000 silver");
        JSONObject r3 = send(c, "Task.receive", req("tid", 3));
        check(r3 != null && r3.optInt("rc", -1) == 1000, "claim task 3 succeeds");
        check(toolCount(st, 11002) == 3, "task 3 gives 铁令牌x3");
        check(st.optJSONObject("uinfo").optLong("co", 0) == co1 + 40000, "task 3 gives 30000 silver");

        // 5. progress updates: story 12 cleared, hero level 60, silver
        st.put("fid", 201);
        st.put("adf", 1);
        st.put("efid", 20102);
        st.put("eadf", 1);
        JSONArray hls = st.optJSONArray("hls");
        hls.optJSONObject(0).put("lv", 60);
        hls.optJSONObject(0).put("shid", 529);
        while (hls.length() < 6) {
            JSONObject copy = new JSONObject(hls.optJSONObject(0).toString());
            copy.put("uhid", String.valueOf(100000 + hls.length()));
            hls.put(copy);
        }
        st.optJSONObject("uinfo").put("co", 600000L);
        before(c, "System.getTime");
        tks = st.optJSONArray("tks");
        for (int tid : new int[]{5, 8, 10, 11, 12, 13}) {
            JSONObject t = find(tks, tid);
            check(t != null && t.optInt("st", -1) == 1, "task " + tid + " becomes claimable from progress");
        }
        JSONObject t6 = find(tks, 6);
        check(t6 != null && t6.optInt("ct", -1) == 12 && t6.optInt("st", -1) == 1, "task 6 shows 12/12 claimable");

        // 6. claim gold-reward task 12
        long gd0 = st.optJSONObject("uinfo").optLong("gd", 0);
        JSONObject r12 = send(c, "Task.receive", req("tid", 12));
        check(r12 != null && r12.optInt("rc", -1) == 1000, "claim task 12 succeeds");
        check(st.optJSONObject("uinfo").optLong("gd", 0) == gd0 + 50, "task 12 grants 50 gold");
        check(toolCount(st, 40009) >= 3, "task 12 grants 超级经验卡包x3");

        // 7. daily task progress + claim + daily reset
        JSONObject daily = st.getJSONObject("tk_daily");
        daily.put("stage", 3);
        before(c, "System.getTime");
        tks = st.optJSONArray("tks");
        JSONObject td = find(tks, 1001);
        check(td != null && td.optInt("ct", -1) == 3 && td.optInt("st", -1) == 1, "daily task 1001 completes at 3/3");
        long coBeforeDaily = st.optJSONObject("uinfo").optLong("co", 0);
        JSONObject rd = send(c, "Task.receive", req("tid", 1001));
        check(rd != null && rd.optInt("rc", -1) == 1000, "daily task 1001 claim succeeds");
        check(st.optJSONObject("uinfo").optLong("co", 0) == coBeforeDaily + 30000, "daily task 1001 gives 30000 silver");
        check(find(st.optJSONArray("tks"), 1001) == null, "claimed daily task hidden today");
        st.put("daily_date", "2000-01-01");
        before(c, "System.getTime");
        check(find(st.optJSONArray("tks"), 1001) != null, "daily task returns after day reset");

        // 8. exhaust every claimable task once and verify all rewards match displayed dr
        st.put("fid", 7012);
        st.put("adf", 1);
        st.put("efid", 27012);
        st.put("eadf", 1);
        st.optJSONObject("uinfo").put("co", 2000000L);
        JSONObject stats = st.getJSONObject("tk_stats");
        stats.put("recruit", 5);
        stats.put("hero_upg", 5);
        stats.put("equip_merge", 1);
        JSONObject dly = st.getJSONObject("tk_daily");
        dly.put("stage", 5);
        dly.put("recruit", 3);
        dly.put("hero_upg", 3);
        dly.put("sweep", 3);
        // ensure enough heroes = 12 and at least one orange-quality hero (shid 529 曹操 color 4)
        JSONArray heroList = st.getJSONArray("hls");
        heroList.optJSONObject(0).put("shid", 529);
        while (heroList.length() < 12) {
            JSONObject copy = new JSONObject(heroList.optJSONObject(0).toString());
            copy.put("uhid", String.valueOf(100000 + heroList.length()));
            heroList.put(copy);
        }
        before(c, "System.getTime");
        int claims = 0;
        for (int guard = 0; guard < 40; guard++) {
            tks = st.optJSONArray("tks");
            JSONObject target = null;
            for (int i = 0; i < tks.length(); i++) {
                JSONObject t = tks.optJSONObject(i);
                if (t != null && t.optInt("st", 0) == 1) { target = t; break; }
            }
            if (target == null) break;
            int tid = target.optInt("tid", 0);
            long coBefore = st.optJSONObject("uinfo").optLong("co", 0);
            long gdBefore = st.optJSONObject("uinfo").optLong("gd", 0);
            JSONArray dr = target.optJSONArray("dr");
            long expCo = 0, expGd = 0;
            int[] expTool = new int[dr.length()];
            for (int i = 0; i < dr.length(); i++) {
                JSONObject r = dr.optJSONObject(i);
                int rtt = r.optInt("tt", 0), rtid = r.optInt("tid", 0), cnt = r.optInt("cnt", 0);
                check(cnt > 0, "task " + tid + " reward " + i + " has positive cnt");
                if (rtt == 2) expCo += cnt;
                else if (rtt == 1) expGd += cnt;
                else { expTool[i] = rtid; }
            }
            int[] beforeCnt = new int[expTool.length];
            for (int i = 0; i < expTool.length; i++) if (expTool[i] > 0) beforeCnt[i] = toolCount(st, expTool[i]);
            JSONObject rr = send(c, "Task.receive", req("tid", tid));
            check(rr != null && rr.optInt("rc", -1) == 1000, "exhaust claim task " + tid + " rc=1000");
            check(st.optJSONObject("uinfo").optLong("co", 0) == coBefore + expCo, "task " + tid + " silver matches dr");
            check(st.optJSONObject("uinfo").optLong("gd", 0) == gdBefore + expGd, "task " + tid + " gold matches dr");
            for (int i = 0; i < expTool.length; i++) {
                if (expTool[i] > 0) {
                    int expCnt = dr.optJSONObject(i).optInt("cnt", 0);
                    check(toolCount(st, expTool[i]) == beforeCnt[i] + expCnt, "task " + tid + " item " + expTool[i] + " matches dr");
                }
            }
            claims++;
        }
        check(claims == 20, "all remaining 20 tasks claimed (total 24 tasks, 1001 reset), claimed=" + claims);
        check(find(st.optJSONArray("tks"), 1) == null, "no claimed tasks left in list");

        // 9. old-save migration: task 1 was claimed in old version, tasks 2/3 remain
        LocalServer.state = new JSONObject();
        LocalServer.Client c2 = new LocalServer.Client();
        JSONObject create2 = new JSONObject();
        create2.put("act", "User.create");
        create2.put("reqId", 2);
        create2.put("dt", req("rn", "老玩家", "sh", 1));
        LocalServerExt.beforeHandle(c2, create2);
        JSONObject oldSt = LocalServer.state;
        oldSt.remove("tk_ver");
        oldSt.remove("tk_claimed");
        oldSt.remove("tk_daily_claimed");
        oldSt.remove("tk_daily");
        oldSt.remove("tk_stats");
        JSONArray oldTks = new JSONArray();
        JSONObject ot2 = new JSONObject();
        ot2.put("tid", 2); ot2.put("tn", "招兵买马"); ot2.put("nct", 1); ot2.put("ct", 1); ot2.put("st", 1); ot2.put("tt", 1);
        JSONObject ot3 = new JSONObject();
        ot3.put("tid", 3); ot3.put("tn", "富甲一方"); ot3.put("nct", 1); ot3.put("ct", 1); ot3.put("st", 1); ot3.put("tt", 1);
        oldTks.put(ot2); oldTks.put(ot3);
        oldSt.put("tks", oldTks);
        before(c2, "System.getTime");
        check(oldSt.optInt("tk_ver", 0) == 2, "old save migrated to task v2");
        check(containsInt(oldSt.optJSONArray("tk_claimed"), 1), "old claimed task 1 kept claimed");
        check(find(oldSt.optJSONArray("tks"), 1) == null, "claimed old task 1 not resurrected");
        check(find(oldSt.optJSONArray("tks"), 2) != null && find(oldSt.optJSONArray("tks"), 2).optInt("st", 0) == 1, "old unclaimed task 2 preserved as claimable");
        check(find(oldSt.optJSONArray("tks"), 4) != null, "new growth task 4 added for old save");
        check(find(oldSt.optJSONArray("tks"), 1001) != null, "daily task added for old save");

        // 10. devour preview dexp on outgoing heroes
        boolean dexpOk = false;
        for (int i = 0; i < c.payloads.size(); i++) {
            JSONObject p = c.payloads.get(i);
            if (p.optString("act").startsWith("User.pushUserData")) {
                JSONArray hh = p.optJSONObject("dt") == null ? null : p.optJSONObject("dt").optJSONArray("hls");
                if (hh != null && hh.length() > 0) {
                    JSONObject h0 = hh.optJSONObject(0);
                    if (h0 != null && h0.optInt("dexp", 0) > 0) dexpOk = true;
                }
            }
        }
        check(dexpOk, "outgoing hero objects contain computed dexp (>0)");

        // 11. task reward is present in pushed full state (bag data source)
        LocalServer.state = new JSONObject();
        LocalServer.Client c3 = new LocalServer.Client();
        create2.put("dt", req("rn", "背包测试", "sh", 1));
        c3.payloads.clear();
        LocalServerExt.beforeHandle(c3, create2);
        JSONObject st3 = LocalServer.state;
        int beforeWood = toolCount(st3, 11001);
        long beforeCo = st3.optJSONObject("uinfo").optLong("co", 0);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Task.receive", 1, req("tid", 1));
        JSONObject pushData = null;
        for (int i = 0; i < c3.payloads.size(); i++) {
            JSONObject p = c3.payloads.get(i);
            if ("User.pushUserData".equals(p.optString("act"))) pushData = p.optJSONObject("dt");
        }
        check(pushData != null, "claim emits User.pushUserData");
        check(pushData != null && toolCount(pushData, 11001) == beforeWood + 10,
                "pushed full state contains claimed tools (木令牌 +10)");
        check(pushData != null && pushData.optJSONObject("uinfo") != null
                        && pushData.optJSONObject("uinfo").optLong("co", 0) == beforeCo + 10000,
                "pushed full state contains claimed silver (+10000)");
        check(pushData != null && find(pushData.optJSONArray("tks"), 1) == null
                        && find(pushData.optJSONArray("tks"), 13) != null,
                "pushed full state contains updated task window");

        // 12. equipment upgrade returns full eq view and pushes updated level
        st3.getJSONObject("uinfo").put("lv", 100);
        JSONObject eqsStatic = LocalServer.STATIC.optJSONObject("equipments");
        int seid = 0, etype = 1;
        JSONObject se = null;
        if (eqsStatic != null) {
            java.util.Iterator<String> itk = eqsStatic.keys();
            while (itk.hasNext()) {
                JSONObject cand = eqsStatic.optJSONObject(itk.next());
                if (cand != null && cand.optInt("maxLevel", 0) > 5) {
                    seid = cand.optInt("systemEquipId", cand.optInt("equipId", 0));
                    etype = cand.optInt("type", 1);
                    se = cand;
                    break;
                }
            }
        }
        check(seid > 0, "found equipment static def for upgrade test");
        JSONObject eq = new JSONObject();
        eq.put("uhid", "");
        eq.put("ueid", 90001L);
        eq.put("seid", seid);
        eq.put("etype", etype);
        eq.put("elv", 1);
        eq.put("pha", 300); eq.put("phd", 150); eq.put("life", 1500); eq.put("pric", 5000);
        JSONObject uep = new JSONObject(); uep.put("pha", 0); uep.put("phd", 0); uep.put("life", 0);
        eq.put("uep", uep);
        eq.put("st", 1);
        st3.put("eqs", new JSONArray().put(eq));
        st3.getJSONObject("uinfo").put("co", 1000000L);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Equipment.upgrade", 2, req("ueid", 90001L));
        JSONObject er = null;
        for (int i = 0; i < c3.payloads.size(); i++) {
            if (c3.payloads.get(i).optString("act").startsWith("Equipment.upgradeRq")) er = c3.payloads.get(i);
        }
        check(er != null && er.optInt("rc", -1) == 1000, "Equipment.upgrade succeeds");
        JSONObject edt = er == null ? null : er.optJSONObject("dt");
        check(edt != null && edt.optJSONObject("eq") != null && edt.optJSONObject("eq").optInt("elv", 0) == 2,
                "Equipment.upgrade response eq.elv updated to 2");
        check(edt != null && edt.optJSONObject("eqPre") != null && edt.optJSONObject("eqPre").optInt("elv", 0) == 2,
                "Equipment.upgrade response eqPre.elv updated to 2");
        check(edt != null && edt.optJSONObject("eq") != null && edt.optJSONObject("eq").has("uhid"),
                "Equipment.upgrade response eq includes uhid");
        check(st3.getJSONObject("uinfo").optLong("co", 0) == 1000000L - 250L, "Equipment.upgrade deducts 250 silver");
        JSONObject eqPush = null;
        for (int i = 0; i < c3.payloads.size(); i++) {
            JSONObject p = c3.payloads.get(i);
            if ("User.pushUserData".equals(p.optString("act")) && p.optJSONObject("dt") != null) eqPush = p.optJSONObject("dt");
        }
        check(eqPush != null && eqPush.optJSONArray("eqs") != null
                        && eqPush.optJSONArray("eqs").optJSONObject(0).optInt("elv", 0) == 2,
                "pushed full state contains upgraded equipment level 2");
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Equipment.autoUpgrade", 3, req("ueid", 90001L));
        JSONObject ar = null;
        for (int i = 0; i < c3.payloads.size(); i++) {
            if (c3.payloads.get(i).optString("act").startsWith("Equipment.autoUpgradeRq")) ar = c3.payloads.get(i);
        }
        JSONObject adt = ar == null ? null : ar.optJSONObject("dt");
        int gained = adt == null ? 0 : adt.optInt("al", 0);
        check(ar != null && ar.optInt("rc", -1) == 1000 && gained > 0, "Equipment.autoUpgrade succeeds and gains levels");
        check(adt != null && adt.optJSONObject("eq") != null
                        && adt.optJSONObject("eq").optInt("elv", 0) == 2 + gained,
                "Equipment.autoUpgrade response reflects final level");

        // 13. normal attack prioritizes directly opposite position (a2 -> d2, then same column d5, then nearest alive)
        Class<?> buCls = Class.forName("com.single.gm.LocalServerExt$BUnit");
        java.lang.reflect.Constructor<?> buCtor = buCls.getDeclaredConstructor();
        buCtor.setAccessible(true);
        java.lang.reflect.Field fPos = buCls.getDeclaredField("pos"); fPos.setAccessible(true);
        java.lang.reflect.Field fHp = buCls.getDeclaredField("hp"); fHp.setAccessible(true);
        java.lang.reflect.Method mPick = LocalServerExt.class.getDeclaredMethod("pickOppositeTarget", buCls, java.util.List.class);
        mPick.setAccessible(true);
        Object actor = buCtor.newInstance(); fPos.set(actor, "a2"); fHp.setInt(actor, 100);
        java.util.List<Object> enemies = new java.util.ArrayList<Object>();
        String[] epos = {"d1", "d2", "d3", "d4", "d5", "d6"};
        Object[] eu = new Object[epos.length];
        for (int i = 0; i < epos.length; i++) {
            eu[i] = buCtor.newInstance(); fPos.set(eu[i], epos[i]); fHp.setInt(eu[i], 100); enemies.add(eu[i]);
        }
        Object tgt = mPick.invoke(null, actor, enemies);
        check("d2".equals(fPos.get(tgt)), "a2 attacks directly opposite front-row d2");
        fHp.setInt(eu[1], 0); // d2 dead, front row still has d1/d3
        tgt = mPick.invoke(null, actor, enemies);
        check("d1".equals(fPos.get(tgt)), "a2 attacks another front-row unit while front row is alive (never back row)");
        fHp.setInt(eu[0], 0); fHp.setInt(eu[2], 0); // entire front row dead
        tgt = mPick.invoke(null, actor, enemies);
        check("d5".equals(fPos.get(tgt)), "a2 hits back-row d5 only after entire front row is dead");
        fHp.setInt(eu[4], 0); // d5 dead too
        tgt = mPick.invoke(null, actor, enemies);
        check("d4".equals(fPos.get(tgt)), "a2 falls back to another alive back-row unit");
        // restore and test back-row attacker a4 still targets front row first
        for (int i = 0; i < eu.length; i++) fHp.setInt(eu[i], 100);
        fPos.set(actor, "a4");
        tgt = mPick.invoke(null, actor, enemies);
        check("d1".equals(fPos.get(tgt)), "back-row a4 targets front-row d1 first while front row is alive");
        for (int i = 0; i < 3; i++) fHp.setInt(eu[i], 0);
        tgt = mPick.invoke(null, actor, enemies);
        check("d4".equals(fPos.get(tgt)), "a4 hits back-row d4 after front row is cleared");

        // 14. enemy back-row archer skill targeting + skill keyword rules
        java.lang.reflect.Method mSkill = LocalServerExt.class.getDeclaredMethod("skillTargets", buCls, java.util.List.class, String.class, int.class);
        mSkill.setAccessible(true);
        java.util.List<Object> ours = new java.util.ArrayList<Object>();
        String[] opos = {"a1", "a2", "a3", "a4", "a5", "a6"};
        Object[] ou = new Object[opos.length];
        for (int i = 0; i < opos.length; i++) {
            ou[i] = buCtor.newInstance(); fPos.set(ou[i], opos[i]); fHp.setInt(ou[i], 100); ours.add(ou[i]);
        }
        Object enemyArcher = buCtor.newInstance(); fPos.set(enemyArcher, "d5"); fHp.setInt(enemyArcher, 100);
        java.util.List<?> stg = (java.util.List<?>) mSkill.invoke(null, enemyArcher, ours, "对敌军后排单体造成伤害", 1);
        check(stg.size() == 1 && "a5".equals(fPos.get(stg.get(0))), "enemy back-row archer 穿云箭 hits our back-row a5");
        fPos.set(enemyArcher, "d1");
        stg = (java.util.List<?>) mSkill.invoke(null, enemyArcher, ours, "对敌人后方单体造成伤害", 1);
        check(stg.size() == 1 && "a4".equals(fPos.get(stg.get(0))), "enemy front-row archer back-row skill hits our back-row a4");
        fPos.set(enemyArcher, "d2");
        stg = (java.util.List<?>) mSkill.invoke(null, enemyArcher, ours, "对敌军后方横排造成伤害", 1);
        check(stg.size() == 3 && fPos.get(stg.get(0)).equals("a4") && fPos.get(stg.get(1)).equals("a5")
                && fPos.get(stg.get(2)).equals("a6"), "落英箭雨 hits our entire back row (a4/a5/a6)");
        stg = (java.util.List<?>) mSkill.invoke(null, enemyArcher, ours, "对敌军前排造成伤害", 2);
        check(stg.size() == 3 && fPos.get(stg.get(0)).equals("a1") && fPos.get(stg.get(2)).equals("a3"),
                "前排 skill hits our front row a1~a3");
        stg = (java.util.List<?>) mSkill.invoke(null, enemyArcher, ours, "对敌方一列造成伤害", 4);
        check(stg.size() == 2 && fPos.get(stg.get(0)).equals("a2") && fPos.get(stg.get(1)).equals("a5"),
                "column skill hits our same column a2/a5");
        stg = (java.util.List<?>) mSkill.invoke(null, enemyArcher, ours, "对敌方全军造成伤害", 1);
        check(stg.size() == 6, "全军 skill hits all 6 of our units");
        fHp.setInt(ou[3], 20); // a4 lowest hp
        stg = (java.util.List<?>) mSkill.invoke(null, enemyArcher, ours, "对敌军生命值最低目标造成伤害", 1);
        check(stg.size() == 1 && "a4".equals(fPos.get(stg.get(0))), "追魂箭 targets lowest-hp unit a4");

        // 15. equipment merge: elv < maxLevel -> 2001; at maxLevel -> success and new seid
        st3.put("eqs", new JSONArray());
        JSONObject meq = new JSONObject();
        meq.put("uhid", ""); meq.put("ueid", 90002L); meq.put("seid", 101001); meq.put("etype", 1);
        meq.put("elv", 19); meq.put("pha", 300); meq.put("phd", 150); meq.put("life", 1500); meq.put("pric", 5000);
        JSONObject muep = new JSONObject(); muep.put("pha", 0); muep.put("phd", 0); muep.put("life", 0);
        meq.put("uep", muep); meq.put("st", 1);
        st3.getJSONArray("eqs").put(meq);
        st3.put("tls", new JSONArray());
        JSONObject mt = new JSONObject(); mt.put("tid", 11005); mt.put("cnt", 10);
        st3.getJSONArray("tls").put(mt);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Equipment.merge", 4, req("ueid", 90002L, "tp", 0));
        JSONObject mr = c3.payloads.isEmpty() ? null : c3.payloads.get(0);
        check(mr != null && mr.optInt("rc", -1) == 2001, "Equipment.merge returns 2001 when level below current max");
        meq.put("elv", 20);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Equipment.merge", 5, req("ueid", 90002L, "tp", 0));
        JSONObject mr2 = c3.payloads.isEmpty() ? null : c3.payloads.get(0);
        check(mr2 != null && mr2.optInt("rc", -1) == 1000, "Equipment.merge succeeds at current max level 20");
        JSONObject mdt = mr2 == null ? null : mr2.optJSONObject("dt");
        check(mdt != null && mdt.optJSONObject("eq") != null && mdt.optJSONObject("eq").optInt("seid", 0) == 111001,
                "Equipment.merge upgrades seid 101001 -> 111001");
        check(mdt != null && mdt.optJSONObject("eq").optInt("elv", 0) == 20,
                "Equipment.merge keeps level 20 after advancement");
        check(toolCount(st3, 11005) == 0, "Equipment.merge consumes 10 绿色武魂");

        // 16. 校场教头/神级经验卡专用吞噬经验（预览与结算一致）
        st3.getJSONObject("uinfo").put("lv", 100);
        JSONObject target = new JSONObject();
        target.put("uhid", "800001"); target.put("shid", 1387); target.put("lv", 1); target.put("exp", 0);
        target.put("hp", 1000); target.put("pha", 100); target.put("phd", 50); target.put("pos", 0); target.put("stage", 0);
        int[] instructorShids = {681, 894, 895, 1447, 1448, 1450, 99999};
        int[] instructorExp = {5000, 10000, 20000, 50000, 100000, 200000, 100000000};
        JSONArray hls16 = new JSONArray();
        hls16.put(target);
        JSONArray foodObjs = new JSONArray();
        JSONArray foodIds = new JSONArray();
        for (int i = 0; i < instructorShids.length; i++) {
            JSONObject f = new JSONObject();
            f.put("uhid", String.valueOf(800002 + i));
            f.put("shid", instructorShids[i]); f.put("lv", 1); f.put("exp", 0);
            f.put("hp", 100); f.put("pha", 10); f.put("phd", 10); f.put("pos", 0); f.put("stage", 0);
            hls16.put(f); foodObjs.put(f); foodIds.put(String.valueOf(800002 + i));
        }
        JSONObject env = new JSONObject();
        env.put("dt", new JSONObject().put("hls", foodObjs));
        LocalServerExt.normalizeOutgoing(env);
        for (int i = 0; i < instructorShids.length; i++) {
            int got = env.optJSONObject("dt").optJSONArray("hls").optJSONObject(i).optInt("dexp", -1);
            check(got == instructorExp[i], "instructor shid " + instructorShids[i] + " dexp=" + instructorExp[i] + " got=" + got);
        }
        st3.put("hls", hls16);
        st3.getJSONObject("uinfo").put("co", 100000L);
        JSONObject preReq = new JSONObject();
        preReq.put("uhid", "800001");
        JSONArray twoFoods = new JSONArray(); twoFoods.put("800002"); twoFoods.put("800003");
        preReq.put("uhids", twoFoods);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Hero.devourPre", 6, preReq);
        JSONObject preRsp = c3.payloads.isEmpty() ? null : c3.payloads.get(0);
        JSONObject preHero = preRsp == null || preRsp.optJSONObject("dt") == null ? null : preRsp.optJSONObject("dt").optJSONObject("hero");
        check(preRsp != null && preRsp.optInt("rc", -1) == 1000 && preHero != null, "Hero.devourPre succeeds");
        check(preHero != null && preHero.optLong("exp", 0) == 15000L, "devour preview white+green = 5000+10000 = 15000 exp");
        check(preHero != null && preHero.optInt("lv", 0) > 1, "devour preview levels up target hero");
        check(preRsp != null && preRsp.optJSONObject("dt").optInt("co", -1) == 400, "devour preview silver cost = 2*200");
        JSONObject devReq = new JSONObject();
        devReq.put("uhid", "800001");
        devReq.put("uhids", twoFoods);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Hero.devour", 7, devReq);
        JSONObject devRsp = c3.payloads.isEmpty() ? null : c3.payloads.get(0);
        JSONObject devHero = devRsp == null || devRsp.optJSONObject("dt") == null ? null : devRsp.optJSONObject("dt").optJSONObject("hero");
        check(devRsp != null && devRsp.optInt("rc", -1) == 1000, "Hero.devour succeeds");
        check(devHero != null && devHero.optLong("exp", 0) == 15000L, "devour actual gives 15000 exp from white+green instructors");
        check(st3.getJSONObject("uinfo").optLong("co", 0) == 100000L - 400L, "devour deducts 400 silver");
        check(findHeroInState(st3, "800002") == null && findHeroInState(st3, "800003") == null,
                "devour removes consumed instructor cards");
        check(findHeroInState(st3, "800001") != null, "devour keeps target hero");

        // 17. 布阵位置保存并在后续请求/重登中保持
        JSONArray hls17 = st3.getJSONArray("hls");
        JSONObject ha = new JSONObject(); ha.put("uhid", "111"); ha.put("shid", 1); ha.put("lv", 1); ha.put("exp", 0); ha.put("hp", 1000); ha.put("pha", 100); ha.put("phd", 50); ha.put("pos", 0); hls17.put(ha);
        JSONObject hb = new JSONObject(); hb.put("uhid", "222"); hb.put("shid", 1); hb.put("lv", 1); hb.put("exp", 0); hb.put("hp", 1000); hb.put("pha", 100); hb.put("phd", 50); hb.put("pos", 0); hls17.put(hb);
        JSONObject hc = new JSONObject(); hc.put("uhid", "333"); hc.put("shid", 1); hc.put("lv", 1); hc.put("exp", 0); hc.put("hp", 1000); hc.put("pha", 100); hc.put("phd", 50); hc.put("pos", 0); hls17.put(hc);
        JSONObject amendMsg = new JSONObject();
        amendMsg.put("act", "Embattle.amend");
        amendMsg.put("reqId", 8);
        JSONObject amendDt = new JSONObject();
        amendDt.put("p1", "222"); amendDt.put("p2", "111"); amendDt.put("p3", "333");
        amendMsg.put("dt", amendDt);
        c3.payloads.clear();
        LocalServerExt.beforeHandle(c3, amendMsg);
        check(findHeroInState(st3, "222").optInt("pos", 0) == 1
                        && findHeroInState(st3, "111").optInt("pos", 0) == 2
                        && findHeroInState(st3, "333").optInt("pos", 0) == 3,
                "Embattle.amend saves hero positions (p1/p2/p3)");
        before(c3, "System.getTime");
        check(findHeroInState(st3, "222").optInt("pos", 0) == 1
                        && findHeroInState(st3, "111").optInt("pos", 0) == 2
                        && findHeroInState(st3, "333").optInt("pos", 0) == 3,
                "hero positions remain after normal migrate cycle (next stage)");
        // 旧存档：只有 lineup 没有写入 pos 时迁移一次
        st3.remove("embattle_ver");
        JSONObject oldLine = new JSONObject(); oldLine.put("1", "333"); oldLine.put("2", "222");
        st3.put("lineup", oldLine);
        findHeroInState(st3, "222").put("pos", 0);
        findHeroInState(st3, "111").put("pos", 0);
        findHeroInState(st3, "333").put("pos", 0);
        before(c3, "System.getTime");
        check(findHeroInState(st3, "333").optInt("pos", 0) == 1 && findHeroInState(st3, "222").optInt("pos", 0) == 2
                        && findHeroInState(st3, "111").optInt("pos", 0) == 0,
                "old save lineup is applied to hero positions on migration");

        // 18. 军医职业只治疗己方，普攻治疗血量最低己方，不对敌方造成伤害
        java.util.List<LocalServer.Unit> atkUnits = new java.util.ArrayList<LocalServer.Unit>();
        atkUnits.add(new LocalServer.Unit("a1", 125, "貂蝉", 60, 5000, 500, 510)); // 医者
        atkUnits.add(new LocalServer.Unit("a2", 1, "刘备", 60, 1000, 100, 10000));
        java.util.List<LocalServer.Unit> defUnits = new java.util.ArrayList<LocalServer.Unit>();
        defUnits.add(new LocalServer.Unit("d2", 923, "稻草人", 10, 200000, 160, 10000));
        JSONObject sim = LocalServerExt.simulateBattle(atkUnits, defUnits);
        JSONArray rpAtl = sim.optJSONObject("rp").optJSONArray("atl");
        int medicActions = 0, medicHealOnLowest = 0, medicDamage = 0, badAnim = 0, normalHealAnim = 0;
        for (int i = 0; i < rpAtl.length(); i++) {
            JSONArray act = rpAtl.optJSONArray(i);
            if (act == null) continue;
            JSONArray atkInfo = act.optJSONArray(0);
            if (atkInfo == null || !"a1".equals(atkInfo.optString(0, ""))) continue;
            medicActions++;
            int skillId = atkInfo.optInt(2, 0);
            if (skillId == 10002) normalHealAnim++;
            JSONArray defs = act.optJSONArray(1);
            // 不能是 "0" 哨兵（会跳过医者出手动画），且只能指向己方存活目标
            if (defs == null || defs.length() == 0 || "0".equals(defs.optJSONArray(0).optString(0, ""))
                    || !defs.optJSONArray(0).optString(0, "").startsWith("a")
                    || defs.optJSONArray(0).optInt(1, 0) != 1) badAnim++;
            JSONArray buffs = act.optJSONArray(2);
            if (buffs != null) {
                for (int b = 0; b < buffs.length(); b++) {
                    JSONArray bf = buffs.optJSONArray(b);
                    if (bf == null) continue;
                    String tpos = bf.optString(0, "");
                    int delta = bf.optInt(1, 0);
                    if (bf.optInt(2, 0) == 184 && delta < 0) medicDamage++;
                    if (tpos.startsWith("d") && delta != 0) medicDamage++;
                    if ("a2".equals(tpos) && delta > 0) medicHealOnLowest++;
                }
            }
        }
        check(medicActions > 0, "medic acted in simulated battle");
        check(badAnim == 0, "medic actions target allies (no sentinel) so attack animation plays");
        check(normalHealAnim > 0, "medic normal action uses skill 10002 (医者普通攻击 animation)");
        check(medicDamage == 0, "medic never deals damage to any unit");
        check(medicHealOnLowest > 0, "medic heal targets lowest-hp ally a2");

        // 19. 人物等级不能超过主公等级
        st3.getJSONObject("uinfo").put("lv", 5);
        JSONObject capTarget = new JSONObject();
        capTarget.put("uhid", "810001"); capTarget.put("shid", 1); capTarget.put("lv", 1); capTarget.put("exp", 0);
        capTarget.put("hp", 1000); capTarget.put("pha", 100); capTarget.put("phd", 50); capTarget.put("pos", 0); capTarget.put("stage", 0);
        st3.getJSONArray("hls").put(capTarget);
        JSONObject godFood = new JSONObject();
        godFood.put("uhid", "810002"); godFood.put("shid", 99999); godFood.put("lv", 1); godFood.put("exp", 0);
        godFood.put("hp", 100); godFood.put("pha", 10); godFood.put("phd", 10); godFood.put("pos", 0); godFood.put("stage", 0);
        st3.getJSONArray("hls").put(godFood);
        JSONObject capReq = new JSONObject();
        capReq.put("uhid", "810001");
        JSONArray capFoods = new JSONArray(); capFoods.put("810002");
        capReq.put("uhids", capFoods);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Hero.devourPre", 9, capReq);
        JSONObject capDt = c3.payloads.isEmpty() ? null : c3.payloads.get(0).optJSONObject("dt");
        JSONObject capHero = capDt == null ? null : capDt.optJSONObject("hero");
        check(capHero != null && capHero.optInt("lv", 0) == 5, "hero level capped by player level (5)");
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Hero.devour", 10, capReq);
        JSONObject capDevDt = c3.payloads.isEmpty() ? null : c3.payloads.get(0).optJSONObject("dt");
        check(capDevDt != null && capDevDt.optJSONObject("hero") != null
                        && capDevDt.optJSONObject("hero").optInt("lv", 0) == 5,
                "actual devour level also capped by player level (5)");

        // 20. 装备强化不能超过主公等级
        st3.getJSONObject("uinfo").put("lv", 9);
        st3.getJSONObject("uinfo").put("co", 1000000L);
        JSONObject ceq = new JSONObject();
        ceq.put("uhid", ""); ceq.put("ueid", 90003L); ceq.put("seid", 101001); ceq.put("etype", 1);
        ceq.put("elv", 8); ceq.put("pha", 300); ceq.put("phd", 150); ceq.put("life", 1500); ceq.put("pric", 5000);
        JSONObject cuep = new JSONObject(); cuep.put("pha", 0); cuep.put("phd", 0); cuep.put("life", 0);
        ceq.put("uep", cuep); ceq.put("st", 1);
        st3.getJSONArray("eqs").put(ceq);
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Equipment.autoUpgrade", 11, req("ueid", 90003L));
        JSONObject cr = c3.payloads.isEmpty() ? null : c3.payloads.get(0);
        JSONObject ceqAfter = null; for (int i = 0; i < st3.getJSONArray("eqs").length(); i++) {
            JSONObject e = st3.getJSONArray("eqs").optJSONObject(i);
            if (e != null && e.optLong("ueid", 0) == 90003L) ceqAfter = e;
        }
        check(cr != null && cr.optInt("rc", -1) == 1000 && ceqAfter != null && ceqAfter.optInt("elv", 0) == 9,
                "autoUpgrade stops at player level 9");
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Equipment.upgrade", 12, req("ueid", 90003L));
        JSONObject up9 = c3.payloads.isEmpty() ? null : c3.payloads.get(0);
        check(up9 != null && up9.optInt("rc", -1) == 2003, "single upgrade at player level cap returns 2003");
        c3.payloads.clear();
        LocalServerExt.handle(c3, "Equipment.upgradePre", 13, req("ueid", 90003L));
        JSONObject pre9 = c3.payloads.isEmpty() ? null : c3.payloads.get(0);
        check(pre9 != null && pre9.optJSONObject("dt") != null && pre9.optJSONObject("dt").optInt("st", 0) == -2,
                "upgradePre reports capped status at player level");

        // 21. 活动副本敌人按关卡等级与难度档位配置（劫富济贫 / 逐鹿群雄 / 百鬼夜行 / 鬼神乱斗）
        java.lang.reflect.Method mUnitCtor = LocalServerExt.class.getDeclaredMethod("newUnitCtor");
        mUnitCtor.setAccessible(true);
        java.lang.reflect.Constructor unitCtor = (java.lang.reflect.Constructor) mUnitCtor.invoke(null);
        java.lang.reflect.Method mBuildActivity = LocalServerExt.class.getDeclaredMethod(
                "buildActivityDefenderUnits", JSONObject.class, java.lang.reflect.Constructor.class);
        mBuildActivity.setAccessible(true);
        JSONObject forcesDic = LocalServer.STATIC.getJSONObject("forces");
        JSONObject heroesDic = LocalServer.STATIC.getJSONObject("heroes");

        int[] jfIds = {30101, 30102, 30103, 30104, 30105};
        int[] jfLv = {13, 23, 33, 43, 53};
        int[] jfCnt = {2, 3, 4, 5, 6};
        int[] jfColor = {-1, -1, -1, -1, -1};
        int prevHp = 0, prevAtk = 0, prevTotalHp = 0;
        boolean jfOk = true, jfNameOk = true, jfColorOk = true, jfStatOk = true;
        for (int i = 0; i < jfIds.length; i++) {
            JSONObject f = forcesDic.optJSONObject(String.valueOf(jfIds[i]));
            java.util.List<?> def = (java.util.List<?>) mBuildActivity.invoke(null, f, unitCtor);
            LocalServer.Unit u0 = (LocalServer.Unit) def.get(0);
            int totalHp = 0;
            for (int k = 0; k < def.size(); k++) totalHp += ((LocalServer.Unit) def.get(k)).maxhp;
            JSONObject sh = heroesDic.optJSONObject(String.valueOf(u0.shid));
            int color = sh == null ? -1 : sh.optInt("color", -1);
            jfColor[i] = color;
            if (def.size() != jfCnt[i]) jfOk = false;
            if (u0.lv != jfLv[i]) jfOk = false;
            if (!"大财主".equals(u0.name)) jfNameOk = false;
            if (i > 0 && color <= jfColor[i - 1]) jfColorOk = false;
            if (prevHp > 0 && (u0.maxhp <= prevHp || u0.atk <= prevAtk || totalHp <= prevTotalHp)) jfStatOk = false;
            prevHp = u0.maxhp; prevAtk = u0.atk; prevTotalHp = totalHp;
        }
        check(jfOk, "劫富济贫 5 档难度等级/数量递增 (13/23/33/43/53, 2~6 人)");
        check(jfNameOk, "劫富济贫敌人为对应主题卡（大财主）");
        check(jfColorOk, "劫富济贫敌人品质随难度递增");
        check(jfStatOk, "劫富济贫敌人血量/攻击/总血量随难度递增");

        int[] zlIds = {30301, 30302, 30303, 30304};
        int[] zlLv = {17, 27, 37, 47};
        boolean zlOk = true, zlStat = true;
        prevHp = 0; prevAtk = 0; prevTotalHp = 0;
        for (int i = 0; i < zlIds.length; i++) {
            JSONObject f = forcesDic.optJSONObject(String.valueOf(zlIds[i]));
            java.util.List<?> def = (java.util.List<?>) mBuildActivity.invoke(null, f, unitCtor);
            LocalServer.Unit u0 = (LocalServer.Unit) def.get(0);
            int totalHp = 0;
            for (int k = 0; k < def.size(); k++) totalHp += ((LocalServer.Unit) def.get(k)).maxhp;
            if (u0.lv != zlLv[i] || def.size() != 2 + i || u0.shid == 661) zlOk = false;
            if (prevHp > 0 && (u0.maxhp <= prevHp || u0.atk <= prevAtk || totalHp <= prevTotalHp)) zlStat = false;
            prevHp = u0.maxhp; prevAtk = u0.atk; prevTotalHp = totalHp;
        }
        check(zlOk, "逐鹿群雄 4 档难度使用匹配品质英雄且等级递增");
        check(zlStat, "逐鹿群雄敌人属性随难度递增");

        int[] bhIds = {310051, 310052, 310053};
        int[] bhLv = {31, 91, 150};
        int[] bhColor = {1, 3, 5};
        boolean bhOk = true;
        for (int i = 0; i < bhIds.length; i++) {
            JSONObject f = forcesDic.optJSONObject(String.valueOf(bhIds[i]));
            java.util.List<?> def = (java.util.List<?>) mBuildActivity.invoke(null, f, unitCtor);
            LocalServer.Unit u0 = (LocalServer.Unit) def.get(0);
            JSONObject sh = heroesDic.optJSONObject(String.valueOf(u0.shid));
            int color = sh == null ? -1 : sh.optInt("color", -1);
            if (u0.lv != bhLv[i] || def.size() != 2 + i || color != bhColor[i]) bhOk = false;
        }
        check(bhOk, "百鬼夜行 3 档按 1~180 级分区并匹配 1/3/5 品质");

        int[] gsIds = {310111, 310112, 310113, 310114};
        int[] gsLv = {93, 118, 143, 168};
        int[] gsColor = {5, 6, 7, 7};
        boolean gsOk = true;
        for (int i = 0; i < gsIds.length; i++) {
            JSONObject f = forcesDic.optJSONObject(String.valueOf(gsIds[i]));
            java.util.List<?> def = (java.util.List<?>) mBuildActivity.invoke(null, f, unitCtor);
            LocalServer.Unit u0 = (LocalServer.Unit) def.get(0);
            JSONObject sh = heroesDic.optJSONObject(String.valueOf(u0.shid));
            int color = sh == null ? -1 : sh.optInt("color", -1);
            if (u0.lv != gsLv[i] || def.size() != 2 + i || color != gsColor[i]) gsOk = false;
        }
        check(gsOk, "鬼神乱斗 4 档按 80~180 级分区并匹配 5/6/7/7 高品质卡");

        // 22. 新客户端基线：80 章 / 160 级 / 武魂 / 商城目录 / 精英增强 / 引导 / 公告 / 登录奖励
        JSONObject scenesDic = LocalServer.STATIC.getJSONObject("scenes");
        JSONObject forcesDic2 = LocalServer.STATIC.getJSONObject("forces");
        JSONObject heroesDic2 = LocalServer.STATIC.getJSONObject("heroes");
        check(scenesDic.optJSONObject("80") != null && scenesDic.optJSONObject("20080") != null,
                "new chapters 71~80 and elite 20071~20080 loaded");
        check(heroesDic2.optJSONObject("1451") != null && heroesDic2.length() == 1404,
                "base hero table loaded (1404 rows)");
        check(LocalServer.STATIC.optJSONObject("systemSoul").length() == 361, "systemSoul has 361 rows");
        check(LocalServer.STATIC.optJSONObject("level_exp").has("160")
                        && LocalServer.STATIC.optJSONObject("hero_level_exp").has("160"),
                "user/hero level tables extended to 160");
        java.lang.reflect.Method mNextNormal = LocalServerExt.class.getDeclaredMethod("nextNormalFid", int.class);
        mNextNormal.setAccessible(true);
        java.lang.reflect.Method mNextElite = LocalServerExt.class.getDeclaredMethod("nextEliteFid", int.class);
        mNextElite.setAccessible(true);
        check(((Integer) mNextNormal.invoke(null, 7012)).intValue() == 7101
                        && ((Integer) mNextNormal.invoke(null, 8012)).intValue() == 8012,
                "story progression reaches chapter 80 and stops at 8012");
        check(((Integer) mNextElite.invoke(null, 27012)).intValue() == 27101
                        && ((Integer) mNextElite.invoke(null, 28012)).intValue() == 28012,
                "elite progression reaches chapter 80 and stops at 28012");

        LocalServer.state = new JSONObject();
        LocalServer.Client c4 = new LocalServer.Client();
        JSONObject create4 = new JSONObject();
        create4.put("act", "User.create");
        create4.put("reqId", 1);
        create4.put("dt", req("rn", "基线测试", "sh", 2));
        LocalServerExt.beforeHandle(c4, create4);
        JSONObject st4 = LocalServer.state;
        JSONObject u4 = st4.getJSONObject("uinfo");

        // 23. 商城目录与 VIP 尊享礼包
        JSONObject ml2 = send(c4, "Mall.getMallList", req("tp", 2));
        JSONArray vipOffers = ml2 == null || ml2.optJSONObject("dt") == null ? null : ml2.optJSONObject("dt").optJSONArray("ml");
        boolean vip11 = vipOffers != null && vipOffers.length() == 11;
        if (vip11) {
            for (int i = 0; i < vipOffers.length(); i++) {
                JSONObject o = vipOffers.optJSONObject(i);
                if (o == null || o.optInt("tid", 0) != 40033 + i || o.optInt("nvl", 0) != i + 1
                        || o.optInt("svl", 0) != i + 1) { vip11 = false; break; }
            }
        }
        check(vip11, "VIP mall lists 11 VIP1~VIP11 packs with VIP level requirements");
        JSONObject ml1 = send(c4, "Mall.getMallList", req("tp", 1));
        JSONArray catalog1 = ml1 == null || ml1.optJSONObject("dt") == null ? null : ml1.optJSONObject("dt").optJSONArray("catalog");
        check(catalog1 != null && catalog1.length() > 0, "mall list returns catalog rows for base client");
        u4.put("gd", 100000L);
        long gdVip0 = u4.optLong("gd", 0);
        JSONObject buyVip = send(c4, "Mall.buy", req("mid", 40033, "nm", 1, "dc", 100));
        check(buyVip != null && buyVip.optInt("rc", -1) == 1000 && toolCount(st4, 40033) == 1,
                "buy VIP1 pack deducts gold and adds pack tool");
        check(u4.optLong("gd", 0) == gdVip0 - 100, "VIP1 pack costs 100 gold");
        JSONObject buyVipAgain = send(c4, "Mall.buy", req("mid", 40033, "nm", 1, "dc", 100));
        check(buyVipAgain != null && buyVipAgain.optInt("rc", -1) == 2006, "VIP pack total limit blocks repeat buy");
        JSONObject openVip = send(c4, "Tool.openGiftBox", req("tid", 40033));
        check(openVip != null && openVip.optInt("rc", -1) == 1000
                        && openVip.optJSONObject("dt").optJSONObject("dr").optJSONArray("tls").length() > 0
                        && toolCount(st4, 40033) == 0,
                "opening VIP1 pack grants configured rewards");
        u4.put("vl", 0);
        JSONObject buyVipLow = send(c4, "Mall.buy", req("mid", 40034, "nm", 1, "dc", 100));
        check(buyVipLow != null && buyVipLow.optInt("rc", -1) == 2005, "VIP level gate rejects lower VIP");
        u4.put("vl", 11);

        // 24. 武魂系统
        JSONObject soulEnter = send(c4, "Soul.enter", req());
        check(soulEnter != null && soulEnter.optInt("rc", -1) == 1000
                        && soulEnter.optJSONObject("dt").optJSONArray("sls") != null,
                "Soul.enter returns soul state");
        u4.put("co", 1000000L);
        JSONObject refine = send(c4, "Soul.autoRefine", req("tp", 1));
        JSONArray newSouls = refine == null || refine.optJSONObject("dt") == null ? null : refine.optJSONObject("dt").optJSONArray("sls");
        check(refine != null && refine.optInt("rc", -1) == 1000 && newSouls != null && newSouls.length() == 1,
                "Soul.autoRefine creates one soul for silver");
        long usid = newSouls == null || newSouls.length() == 0 ? 0 : newSouls.optJSONObject(0).optLong("usid", 0);
        JSONObject pickup = send(c4, "Soul.pickup", req("cl", 1));
        check(pickup != null && pickup.optInt("rc", -1) == 1000
                        && pickup.optJSONObject("dt").optJSONArray("sls").length() == 1,
                "Soul.pickup moves soul into bag");
        JSONObject dress = send(c4, "Soul.dress", req("usid", usid, "uhid", "100001", "pos", 1));
        check(dress != null && dress.optInt("rc", -1) == 1000
                        && st4.getJSONArray("sls").optJSONObject(0).optString("uhid", "").equals("100001"),
                "Soul.dress equips soul on hero");
        st4.put("se", 100000L);
        JSONObject upgrade = send(c4, "Soul.upgrad", req("usid", usid, "tp", 2));
        check(upgrade != null && upgrade.optInt("rc", -1) == 1000
                        && upgrade.optJSONObject("dt").optJSONObject("sl").optInt("lv", 0) == 2,
                "Soul.upgrad raises soul level using soul exp");
        JSONObject unload = send(c4, "Soul.unload", req("usid", usid));
        check(unload != null && unload.optInt("rc", -1) == 1000
                        && st4.getJSONArray("sls").optJSONObject(0).optString("uhid", "").equals(""),
                "Soul.unload removes equipped soul");
        JSONArray sellIds = new JSONArray(); sellIds.put(usid);
        JSONObject sell = send(c4, "Soul.sell", req("usids", sellIds));
        check(sell != null && sell.optInt("rc", -1) == 1000
                        && st4.getJSONArray("sls").length() == 0,
                "Soul.sell converts soul to soul exp");

        // 25. 精英副本增强：状态 / 突击 / 重置 / 剧情首领
        st4.put("efid", 27201);
        st4.put("eadf", 0);
        st4.getJSONObject("force_times").put("27101", 1);
        JSONObject ticket = new JSONObject(); ticket.put("tid", 12001); ticket.put("cnt", 2);
        st4.getJSONArray("tls").put(ticket);
        JSONObject eliteStatus = send(c4, "Scene.eliteStatus", req("sid", 20071));
        check(eliteStatus != null && eliteStatus.optInt("rc", -1) == 1000
                        && eliteStatus.optJSONObject("dt").optBoolean("bossOpen", false)
                        && eliteStatus.optJSONObject("dt").optInt("last", 0) == 27112,
                "Scene.eliteStatus reports boss open and last force");
        int tktBefore = toolCount(st4, 12001);
        JSONObject assault = send(c4, "Scene.assault", req("sid", 20071));
        int tktAfter = toolCount(st4, 12001);
        check(assault != null && assault.optInt("rc", -1) == 1000
                        && assault.optJSONObject("dt").optJSONObject("elite").optInt("sid", 0) == 20071
                        && assault.optJSONObject("dt").optJSONArray("fs") != null
                        && tktAfter == tktBefore - 1,
                "Scene.assault returns elite/fs and consumes ticket");
        long coBeforeReset = u4.optLong("co", 0);
        JSONObject resetElite = send(c4, "Scene.resetElite", req("sid", 20071));
        check(resetElite != null && resetElite.optInt("rc", -1) == 1000
                        && st4.optInt("elrst", 0) == 1
                        && st4.getJSONObject("force_times").optInt("27101", 0) == 0
                        && u4.optLong("co", 0) < coBeforeReset,
                "Scene.resetElite restores attempts and deducts silver");
        JSONObject bossHero = findHeroInState(st4, "100001");
        bossHero.put("lv", 160); bossHero.put("hp", 10000000); bossHero.put("pha", 10000000);
        JSONObject boss = send(c4, "Boss.challengeElite", req("sid", 20071));
        check(boss != null && boss.optInt("rc", -1) == 1000
                        && boss.optJSONObject("dt").optInt("rf", 0) == 1
                        && boss.optJSONObject("dt").optJSONObject("elite").optBoolean("bossUsed", false),
                "Boss.challengeElite fights elite boss and marks daily used");
        JSONObject bossAgain = send(c4, "Boss.challengeElite", req("sid", 20071));
        check(bossAgain != null && bossAgain.optInt("rc", -1) == 2002, "elite boss can only be fought once per day");

        // 26. 新版 StarterGuide / 公告 / 登录奖励
        st4.put("fid", 101); st4.put("adf", 0);
        JSONObject sg1 = send(c4, "User.getStarterGuide", req());
        check(sg1 != null && sg1.optJSONObject("dt").optInt("step", 0) == 1, "StarterGuide step 1 on fresh frontier 101");
        st4.put("fid", 103); st4.put("adf", 1);
        JSONObject sg2 = send(c4, "User.getStarterGuide", req());
        check(sg2 != null && sg2.optJSONObject("dt").optInt("step", 0) == 5, "StarterGuide completes after training 101/102");
        JSONObject notice = send(c4, "System.getAnnouncement", req());
        check(notice != null && notice.optInt("rc", -1) == 1000
                        && notice.optJSONObject("dt").optBoolean("enabled", false),
                "System.getAnnouncement returns announcement for base client");
        JSONObject lrList = send(c4, "Activity.getLoginRewardList", req("v", 2));
        String lrDate = lrList == null || lrList.optJSONObject("dt") == null ? "" : lrList.optJSONObject("dt").optString("date", "");
        check(lrDate.length() > 0, "login reward list returns claim date");
        JSONObject lrBad = send(c4, "Activity.getLoginReward", req("date", "1999-01-01"));
        check(lrBad != null && lrBad.optInt("rc", -1) == 2001, "login reward rejects stale date");
        JSONObject lrGood = send(c4, "Activity.getLoginReward", req("date", lrDate));
        check(lrGood != null && lrGood.optInt("rc", -1) == 1000, "login reward accepts current date");

        // 27. 国别武将彩蛋：只能是 4~5 星且国家一致
        JSONObject heroesStatic = LocalServer.STATIC.optJSONObject("heroes");
        int[] eggIds = {11016, 11017, 11018, 11019, 30006, 30007, 30008, 30009};
        int[] eggNations = {0, 1, 2, 3, 0, 1, 2, 3};
        boolean eggOk = true;
        boolean saw4 = false, saw5 = false;
        String eggBad = "";
        for (int e = 0; e < eggIds.length && eggOk; e++) {
            for (int k = 0; k < 30; k++) {
                JSONObject tl = find(st4.optJSONArray("tls"), eggIds[e]);
                if (tl == null) {
                    tl = new JSONObject();
                    tl.put("tid", eggIds[e]);
                    st4.optJSONArray("tls").put(tl);
                }
                tl.put("cnt", 1);
                JSONObject eggResp = send(c4, "Tool.openGiftBox", req("tid", eggIds[e]));
                JSONObject eggHero = eggResp != null && eggResp.optJSONObject("dt") != null && eggResp.optJSONObject("dt").optJSONObject("dr") != null
                        ? eggResp.optJSONObject("dt").optJSONObject("dr").optJSONArray("hls").optJSONObject(0) : null;
                JSONObject eggStat = eggHero == null ? null : heroesStatic.optJSONObject(String.valueOf(eggHero.optInt("shid", 0)));
                int est = eggStat == null ? 0 : eggStat.optInt("heroStar", 0);
                int nat = eggStat == null ? -1 : eggStat.optInt("nation", -1);
                if (eggStat == null || nat != eggNations[e] || (est != 4 && est != 5)) {
                    eggOk = false;
                    eggBad = eggIds[e] + ":" + (eggStat == null ? "?" : eggStat.optString("heroName", "?")) + ":" + nat + ":" + est;
                    break;
                }
                if (est == 4) saw4 = true;
                if (est == 5) saw5 = true;
            }
        }
        check(eggOk, "country eggs always give 4-5 star heroes of matching nation" + (eggOk ? "" : " (" + eggBad + ")"));
        check(saw4 && saw5, "country eggs can roll both 4-star and 5-star heroes");

        // 28. 本地服务端未处理异常兜底回包
        LocalServer.Client errClient = new LocalServer.Client();
        LocalServerExt.sendErrorForFailedRequest(errClient, req("act", "Demo.fail", "reqId", 7));
        JSONObject errRsp = errClient.payloads.isEmpty() ? null : errClient.payloads.get(0);
        check(errRsp != null && errRsp.optInt("rc", -1) == 3000
                        && "Demo.failRq".equals(errRsp.optString("act", ""))
                        && "7".equals(String.valueOf(errRsp.opt("reqId"))),
                "sendErrorForFailedRequest replies rc=3000 instead of dropping request");

        // 29. 集市-道具第2~4页目录项可购买，宝箱/福袋可正常打开
        int[] catalogIds = {30004, 30005, 30006, 30007, 30008, 30009, 30012, 40025, 40026, 40027, 40050, 40051,
                90005, 90006, 11053, 11065, 11066, 11067, 11069, 11070, 11071, 11101, 12000, 12001, 11050, 11051};
        JSONObject mallList = send(c4, "Mall.getMallList", req("tp", 1));
        JSONArray mallOffers = mallList == null || mallList.optJSONObject("dt") == null ? null : mallList.optJSONObject("dt").optJSONArray("ml");
        boolean pricedAll = mallOffers != null;
        for (int id : catalogIds) {
            boolean found = false;
            if (mallOffers != null) {
                for (int i = 0; i < mallOffers.length(); i++) {
                    JSONObject o = mallOffers.optJSONObject(i);
                    if (o != null && o.optInt("tid", 0) == id && o.optInt("am", 0) > 0
                            && o.optInt("mt", 0) == 1 && "2".equals(o.optString("tag", ""))) {
                        found = true;
                        break;
                    }
                }
            }
            if (!found) pricedAll = false;
        }
        check(pricedAll, "all 26 tavern tool catalog items are priced purchasable offers");
        u4.put("gd", 100000L);
        long gdBeforeBuy = u4.optLong("gd", 0);
        int blueBeforeBuy = toolCount(st4, 30004);
        JSONObject buyBluePack = send(c4, "Mall.buy", req("mid", 1101, "nm", 1, "dc", 100));
        check(buyBluePack != null && buyBluePack.optInt("rc", -1) == 1000
                        && u4.optLong("gd", 0) == gdBeforeBuy - 50 && toolCount(st4, 30004) == blueBeforeBuy + 1,
                "buy blue material pack for 50 gold");
        JSONObject openBluePack = send(c4, "Tool.openGiftBox", req("tid", 30004));
        JSONArray blueHeroes = openBluePack == null || openBluePack.optJSONObject("dt") == null ? null
                : openBluePack.optJSONObject("dt").optJSONObject("dr").optJSONArray("hls");
        check(openBluePack != null && openBluePack.optInt("rc", -1) == 1000
                        && blueHeroes != null && blueHeroes.length() == 4 && toolCount(st4, 30004) == blueBeforeBuy,
                "open blue material pack gives 4 blue trainers");
        JSONObject buySilverChest = send(c4, "Mall.buy", req("mid", 1113, "nm", 1, "dc", 100));
        check(buySilverChest != null && buySilverChest.optInt("rc", -1) == 1000 && toolCount(st4, 90005) == 1,
                "buy silver chest for 30 gold");
        JSONObject openChestNoKey = send(c4, "Tool.openGiftBox", req("tid", 90005));
        check(openChestNoKey != null && openChestNoKey.optInt("rc", -1) == 2002 && toolCount(st4, 90005) == 1,
                "silver chest requires silver key");
        JSONObject buySilverKey = send(c4, "Mall.buy", req("mid", 1117, "nm", 1, "dc", 100));
        check(buySilverKey != null && buySilverKey.optInt("rc", -1) == 1000 && toolCount(st4, 11066) == 1,
                "buy silver key for 30 gold");
        JSONObject openChestWithKey = send(c4, "Tool.openGiftBox", req("tid", 90005));
        check(openChestWithKey != null && openChestWithKey.optInt("rc", -1) == 1000
                        && toolCount(st4, 90005) == 0 && toolCount(st4, 11066) == 0,
                "silver chest opens and consumes silver key");
        JSONObject buyRedPack = send(c4, "Mall.buy", req("mid", 1111, "nm", 1, "dc", 100));
        JSONObject openRedPack = buyRedPack == null ? null : send(c4, "Tool.openGiftBox", req("tid", 40050));
        check(buyRedPack != null && buyRedPack.optInt("rc", -1) == 1000
                        && openRedPack != null && openRedPack.optInt("rc", -1) == 1000
                        && toolCount(st4, 40050) == 0
                        && openRedPack.optJSONObject("dt").optJSONObject("dr").optJSONArray("tls").length() > 0,
                "new year red pack opens into experience/contract/5-star rewards");

        // 30. 超时恢复：User.reLogin 返回完整状态；满体力时普通请求不重复整档写盘
        u4.put("fc", 999999);
        before(c4, "System.getTime");
        int saveBeforeFullPower = LocalServer.saveCount;
        before(c4, "System.getTime");
        check(LocalServer.saveCount == saveBeforeFullPower,
                "full stamina requests do not rewrite the whole save every time");
        JSONObject reLoginRsp = before(c4, "User.reLogin");
        JSONObject reLoginDt = reLoginRsp == null ? null : reLoginRsp.optJSONObject("dt");
        check(reLoginRsp != null && reLoginRsp.optInt("rc", -1) == 1000
                        && "User.reLoginRq".equals(reLoginRsp.optString("act", ""))
                        && reLoginDt != null && reLoginDt.optJSONObject("uinfo") != null
                        && reLoginDt.optJSONArray("hls") != null && reLoginDt.optJSONArray("tls") != null,
                "User.reLogin returns full state for timeout recovery");

        // 31. 活动副本按原版 forcesDropTool 掉落表发奖
        LocalServer.state = new JSONObject();
        LocalServer.Client c5 = new LocalServer.Client();
        JSONObject create5 = new JSONObject();
        create5.put("act", "User.create");
        create5.put("reqId", 1);
        create5.put("dt", req("rn", "活动奖励测试", "sh", 2));
        LocalServerExt.beforeHandle(c5, create5);
        JSONObject st5 = LocalServer.state;
        JSONObject u5 = st5.getJSONObject("uinfo");
        JSONArray hls5 = st5.getJSONArray("hls");
        JSONObject strong5 = hls5.getJSONObject(0);
        strong5.put("lv", 160);
        strong5.put("hp", 9999999);
        strong5.put("pha", 9999999);
        strong5.put("phd", 9999999);

        int hls5Before = hls5.length();
        JSONObject r301 = battleRsp(c5, 3101, "30101", hls5);
        JSONObject dt301 = r301 == null ? null : r301.optJSONObject("dt");
        JSONObject dr301 = dt301 == null ? null : dt301.optJSONObject("dr");
        JSONArray hls301 = dr301 == null ? null : dr301.optJSONArray("hls");
        JSONObject h301 = hls301 == null ? null : hls301.optJSONObject(0);
        check(r301 != null && r301.optInt("rc", -1) == 1000 && dt301 != null && dt301.optInt("rf", 0) == 1,
                "activity 30101 battle wins");
        boolean h301All873 = hls301 != null && hls301.length() >= 3 && hls301.length() <= 5;
        if (h301All873) {
            for (int i = 0; i < hls301.length(); i++) {
                if (hls301.optJSONObject(i).optInt("shid", 0) != 873) h301All873 = false;
            }
        }
        check(h301All873 && hls5.length() == hls5Before + hls301.length(),
                "activity 30101 drops 3-5 hero 873 cards and persists them");
        check(h301 != null && h301.optInt("shid", 0) == 873 && h301.optLong("price", 0L) == 10000L,
                "activity 大财主 card 873 carries 10000 silver sell price");
        long coSellBefore = u5.optLong("co", 0);
        JSONArray sellIds301 = new JSONArray();
        sellIds301.put(h301.optString("uhid", ""));
        JSONObject sell301 = send(c5, "Hero.sell", req("uhids", sellIds301));
        check(sell301 != null && sell301.optInt("rc", -1) == 1000 && u5.optLong("co", 0) == coSellBefore + 10000L
                        && sell301.optJSONObject("dt").optLong("co", 0) == u5.optLong("co", 0),
                "selling 大财主 card grants its displayed 10000 silver price");
        boolean taskDelta = false, fullPush = false;
        for (int i = 0; i < c5.payloads.size(); i++) {
            JSONObject p = c5.payloads.get(i);
            if (p == null) continue;
            if ("Task.pushTask".equals(p.optString("act")) && p.optJSONObject("dt") != null
                    && p.optJSONObject("dt").optJSONObject("tk") != null) taskDelta = true;
            if ("User.pushUserData".equals(p.optString("act"))) fullPush = true;
        }
        check(taskDelta, "activity battle pushes changed task via Task.pushTask");
        check(!fullPush, "activity battle does not push full save state");

        JSONObject r302 = battleRsp(c5, 3102, "30201", hls5);
        JSONObject dr302 = r302 == null || r302.optJSONObject("dt") == null ? null : r302.optJSONObject("dt").optJSONObject("dr");
        JSONArray hls302 = dr302 == null ? null : dr302.optJSONArray("hls");
        JSONObject h302 = hls302 == null ? null : hls302.optJSONObject(0);
        boolean h302Ok = hls302 != null && hls302.length() >= 3 && hls302.length() <= 5;
        if (h302Ok) for (int i = 0; i < hls302.length(); i++) if (hls302.optJSONObject(i).optInt("shid", 0) != 681) h302Ok = false;
        check(r302 != null && r302.optInt("rc", -1) == 1000 && r302.optJSONObject("dt").optInt("rf", 0) == 1
                        && h302 != null && h302.optInt("shid", 0) == 681 && h302Ok,
                "activity 30201 drops 3-5 校场教头 hero 681 cards");

        JSONObject r303 = battleRsp(c5, 3103, "30301", hls5);
        JSONObject dr303 = r303 == null || r303.optJSONObject("dt") == null ? null : r303.optJSONObject("dt").optJSONObject("dr");
        JSONArray hls303 = dr303 == null ? null : dr303.optJSONArray("hls");
        JSONObject h303 = hls303 == null ? null : hls303.optJSONObject(0);
        boolean h303Ok = hls303 != null && hls303.length() >= 3 && hls303.length() <= 5;
        if (h303Ok) for (int i = 0; i < hls303.length(); i++) if (hls303.optJSONObject(i).optInt("shid", 0) != 881) h303Ok = false;
        check(r303 != null && r303.optInt("rc", -1) == 1000 && r303.optJSONObject("dt").optInt("rf", 0) == 1
                        && h303 != null && h303.optInt("shid", 0) == 881 && h303Ok,
                "activity 30301 drops 3-5 老军医 hero 881 cards");

        JSONObject rBH = battleRsp(c5, 3104, "310051", hls5);
        JSONObject drBH = rBH == null || rBH.optJSONObject("dt") == null ? null : rBH.optJSONObject("dt").optJSONObject("dr");
        JSONArray tlsBH = drBH == null ? null : drBH.optJSONArray("tls");
        int bhTid = tlsBH != null && tlsBH.length() == 1 ? tlsBH.optJSONObject(0).optInt("tid", 0) : 0;
        int bhCnt = tlsBH != null && tlsBH.length() == 1 ? tlsBH.optJSONObject(0).optInt("cnt", 0) : 0;
        boolean bhTidOk = bhTid == 40022 || bhTid == 40023 || bhTid == 40024 || bhTid == 40028
                || bhTid == 20000 || bhTid == 30002;
        check(rBH != null && rBH.optInt("rc", -1) == 1000 && rBH.optJSONObject("dt").optInt("rf", 0) == 1
                        && bhTidOk && bhCnt >= 3 && bhCnt <= 5 && drBH.optJSONArray("hls").length() == 0,
                "activity 310051 rewards 3-5 configured festival items (got " + bhTid + " x" + bhCnt + ")");

        java.lang.reflect.Method mGrantDrop = LocalServerExt.class.getDeclaredMethod("grantDropRow",
                JSONObject.class, int.class, int.class, org.json.JSONObject.class,
                JSONArray.class, JSONArray.class, JSONArray.class, int.class);
        mGrantDrop.setAccessible(true);
        long co5Before = u5.optLong("co", 0), exp5Before = u5.optLong("exp", 0), gd5Before = u5.optLong("gd", 0);
        mGrantDrop.invoke(null, st5, 2, 0, u5, new JSONArray(), new JSONArray(), new JSONArray(), 10);
        mGrantDrop.invoke(null, st5, 5, 0, u5, new JSONArray(), new JSONArray(), new JSONArray(), 10);
        mGrantDrop.invoke(null, st5, 1, 0, u5, new JSONArray(), new JSONArray(), new JSONArray(), 10);
        check(u5.optLong("co", 0) == co5Before + 1100 && u5.optLong("exp", 0) == exp5Before + 180
                        && u5.optLong("gd", 0) == gd5Before + 1,
                "grantDropRow maps drop types 2/5/1 to silver/exp/gold rewards");

        JSONObject fsRsp = send(c5, "Scene.loadForces", req());
        JSONArray fsArr = fsRsp == null || fsRsp.optJSONObject("dt") == null ? null : fsRsp.optJSONObject("dt").optJSONArray("fs");
        boolean actFs = false, actFsTs = false;
        if (fsArr != null) {
            for (int i = 0; i < fsArr.length(); i++) {
                JSONObject o = fsArr.optJSONObject(i);
                if (o != null && o.optInt("fid", 0) == 30101) {
                    actFs = true;
                    if (o.optInt("ts", -1) == 1) actFsTs = true;
                }
            }
        }
        check(actFs && actFsTs, "Scene.loadForces fs includes activity force used times");
        for (int k = 0; k < 6; k++) battleRsp(c5, 3200 + k, "30101", hls5);
        JSONObject r301Limit = battleRsp(c5, 3210, "30101", hls5);
        check(r301Limit != null && r301Limit.optInt("rc", -1) == 2004,
                "activity 30101 daily limit enforced after 7 wins (2004)");

        // 32. 转生塔：列表/地图/幽火/宝箱/战斗/每日次数/重置
        LocalServer.state = new JSONObject();
        LocalServer.Client c6 = new LocalServer.Client();
        JSONObject create6 = new JSONObject();
        create6.put("act", "User.create");
        create6.put("reqId", 1);
        create6.put("dt", req("rn", "转生塔测试", "sh", 2));
        LocalServerExt.beforeHandle(c6, create6);
        JSONObject st6 = LocalServer.state;
        JSONObject u6 = st6.getJSONObject("uinfo");
        u6.put("lv", 30);
        JSONArray hls6 = st6.getJSONArray("hls");
        JSONObject strong6 = hls6.getJSONObject(0);
        strong6.put("lv", 160);
        strong6.put("hp", 9999999);
        strong6.put("pha", 9999999);
        strong6.put("phd", 9999999);

        JSONObject mall6 = send(c6, "Mall.getMallList", req("tp", 1));
        JSONArray ml6 = mall6 == null || mall6.optJSONObject("dt") == null ? null : mall6.optJSONObject("dt").optJSONArray("ml");
        boolean fireOffer = false;
        if (ml6 != null) {
            for (int i = 0; i < ml6.length(); i++) {
                JSONObject o = ml6.optJSONObject(i);
                if (o != null && o.optInt("mid", 0) == 1127 && o.optInt("tid", 0) == 12002 && o.optInt("am", 0) == 10) {
                    fireOffer = true;
                }
            }
        }
        long gd6Before = u6.optLong("gd", 0);
        JSONObject buyFire = send(c6, "Mall.buy", req("mid", 1127, "nm", 1, "dc", 100));
        check(fireOffer && buyFire != null && buyFire.optInt("rc", -1) == 1000
                        && u6.optLong("gd", 0) == gd6Before - 10 && toolCount(st6, 12002) == 1,
                "mall sells 引路幽火 (12002) for 10 gold");

        JSONObject tEnter = send(c6, "Tower.enter", req());
        JSONObject tEnterDt = tEnter == null ? null : tEnter.optJSONObject("dt");
        JSONArray tFls = tEnterDt == null ? null : tEnterDt.optJSONArray("fls");
        check(tEnter != null && tEnter.optInt("rc", -1) == 1000 && tFls != null && tFls.length() == 20
                        && tFls.optJSONObject(0).optInt("fl", 0) == 1 && tFls.optJSONObject(0).optInt("sg", 0) == 1
                        && tFls.optJSONObject(0).optInt("st", -1) == 0
                        && tFls.optJSONObject(1).optInt("st", 0) == -1
                        && tFls.optJSONObject(19).optInt("sg", 0) == 20,
                "Tower.enter returns 20 stage rows (no 5x duplicates) with stage 1 current");
        check(toolCount(st6, 12002) == 301, "level 30 first tower entry of day grants 300 引路幽火 (1+300)");
        boolean firePush = false, enterFullPush = false;
        for (int i = 0; i < c6.payloads.size(); i++) {
            JSONObject p = c6.payloads.get(i);
            if (p == null) continue;
            if ("Hero.pushTools".equals(p.optString("act")) && p.optJSONObject("dt") != null
                    && p.optJSONObject("dt").optJSONArray("tls") != null
                    && p.optJSONObject("dt").optJSONArray("tls").optJSONObject(0).optInt("tid", 0) == 12002) firePush = true;
            if ("User.pushUserData".equals(p.optString("act"))) enterFullPush = true;
        }
        check(firePush && !enterFullPush, "tower entry pushes fire delta without full state");
        JSONObject tEnter2 = send(c6, "Tower.enter", req());
        check(tEnter2 != null && tEnter2.optInt("rc", -1) == 1000 && toolCount(st6, 12002) == 301,
                "repeated Tower.enter same day does not grant fire again");
        check(send(c6, "Tower.enterFloor", req("fl", 2)).optInt("rc", -1) == 2002, "locked floor 2 rejected with 2002");

        JSONObject rFl1 = send(c6, "Tower.enterFloor", req("fl", 1));
        JSONObject fl1Dt = rFl1 == null ? null : rFl1.optJSONObject("dt");
        JSONArray md1 = fl1Dt == null ? null : fl1Dt.optJSONArray("md");
        check(rFl1 != null && rFl1.optInt("rc", -1) == 1000 && md1 != null && md1.length() == 6,
                "Tower.enterFloor 1 returns 6 objects (boss + 3 guards + 2 boxes)");
        JSONObject bossObj = null, guardObj = null, boxObj = null;
        int monsterCnt = 0, boxCnt = 0;
        boolean posOk = md1 != null;
        java.util.Set<Integer> usedPos = new java.util.HashSet<Integer>();
        if (md1 != null) {
            for (int i = 0; i < md1.length(); i++) {
                JSONObject o = md1.optJSONObject(i);
                if (o == null || o.optInt("mid", 0) != 1 || o.optInt("fl", 0) != 1) { posOk = false; continue; }
                if (o.optInt("pos", 0) < 1 || o.optInt("pos", 0) > 42 || !usedPos.add(Integer.valueOf(o.optInt("pos", 0)))) posOk = false;
                if (o.optInt("obt", -1) == 0) {
                    monsterCnt++;
                    int obid = o.optInt("obid", 0);
                    if (obid == 40011) bossObj = o;
                    else if (obid >= 40012 && obid <= 40014) {
                        if (guardObj == null) guardObj = o;
                    } else posOk = false;
                } else if (o.optInt("obt", -1) == 1) {
                    boxCnt++;
                    if (boxObj == null) boxObj = o;
                } else posOk = false;
            }
        }
        check(posOk && monsterCnt == 4 && boxCnt == 2, "tower floor objects use valid unique cells and force ids 40011~40014");
        check(bossObj != null && bossObj.optInt("pos", 0) == 23 && bossObj.optInt("obid", 0) == 40011,
                "tower boss is placed on map end cell 23 with force 40011");
        check(guardObj != null && boxObj != null, "tower guard and box objects present");

        int freePos = 0;
        for (int p = 1; p <= 42; p++) {
            if (p == 42 || p == 23 || usedPos.contains(Integer.valueOf(p))) continue;
            freePos = p;
            break;
        }
        int fireBeforeUse = toolCount(st6, 12002);
        JSONObject use1 = send(c6, "Tower.useTool", req("fl", 1, "mid", 1, "pos", freePos));
        check(use1 != null && use1.optInt("rc", -1) == 1000 && toolCount(st6, 12002) == fireBeforeUse - 1,
                "Tower.useTool on new cell consumes 1 fire");
        JSONObject use2 = send(c6, "Tower.useTool", req("fl", 1, "mid", 1, "pos", freePos));
        check(use2 != null && use2.optInt("rc", -1) == 1000 && toolCount(st6, 12002) == fireBeforeUse - 1,
                "revisiting same cell does not consume fire again");

        int boxPos = boxObj.optInt("pos", 0), boxTid = boxObj.optInt("obid", 0);
        check(boxTid >= 40012 && boxTid <= 40016, "tower floor 1 chest uses 宝塔箱子 40012 (got " + boxTid + ")");
        int boxTidBefore = toolCount(st6, boxTid);
        int fireBeforeBox = toolCount(st6, 12002);
        JSONObject open1 = send(c6, "Tower.openBox", req("fl", 1, "mid", 1, "pos", boxPos, "tid", boxTid));
        check(open1 != null && open1.optInt("rc", -1) == 1000 && open1.optJSONObject("dt").optInt("tid", 0) == boxTid
                        && toolCount(st6, boxTid) == boxTidBefore + 1 && toolCount(st6, 12002) == fireBeforeBox - 1,
                "Tower.openBox places 宝塔箱子 into bag and consumes fire");
        JSONObject open2 = send(c6, "Tower.openBox", req("fl", 1, "mid", 1, "pos", boxPos, "tid", boxTid));
        check(open2 != null && open2.optInt("rc", -1) == 2001 && toolCount(st6, boxTid) == boxTidBefore + 1,
                "reopening same box rejected with 2001");
        JSONObject unpackBox = send(c6, "Tool.openGiftBox", req("tid", boxTid));
        JSONArray unpackTls = unpackBox == null || unpackBox.optJSONObject("dt") == null
                ? null : unpackBox.optJSONObject("dt").optJSONObject("dr").optJSONArray("tls");
        int bookTid = unpackTls != null && unpackTls.length() > 0 ? unpackTls.optJSONObject(0).optInt("tid", 0) : 0;
        check(unpackBox != null && unpackBox.optInt("rc", -1) == 1000 && toolCount(st6, boxTid) == boxTidBefore
                        && bookTid >= 60001 && bookTid <= 60057,
                "宝塔箱子 opens from bag into a skill book (got " + bookTid + ")");

        JSONObject fireRow6 = find(st6.optJSONArray("tls"), 12002);
        if (fireRow6 != null) fireRow6.put("cnt", 0);
        int guardPos6 = guardObj.optInt("pos", 0), guardFid6 = guardObj.optInt("obid", 0);
        JSONObject noFireFight = send(c6, "Tower.fight",
                towerFightReq("1", "1", String.valueOf(guardPos6), String.valueOf(guardFid6), hls6));
        check(noFireFight != null && noFireFight.optInt("rc", -1) == 2004, "Tower.fight without fire rejected with 2004");
        if (fireRow6 == null) {
            fireRow6 = new JSONObject();
            fireRow6.put("tid", 12002);
            st6.optJSONArray("tls").put(fireRow6);
        }
        fireRow6.put("cnt", 5);
        JSONObject guardWin = send(c6, "Tower.fight",
                towerFightReq("1", "1", String.valueOf(guardPos6), String.valueOf(guardFid6), hls6));
        JSONObject guardWinDt = guardWin == null ? null : guardWin.optJSONObject("dt");
        check(guardWin != null && guardWin.optInt("rc", -1) == 1000 && guardWinDt != null
                        && guardWinDt.optInt("rf", 0) == 1 && guardWinDt.optInt("tp", 0) == 3
                        && guardWinDt.optInt("fid", 0) == guardFid6 && guardWinDt.optInt("bgid", 0) == 2
                        && guardWinDt.optJSONObject("dr") != null && toolCount(st6, 12002) == 4,
                "tower guard fight wins, returns tp=3 tower result with drops and consumes 1 fire");
        Object guardPsdObj = null;
        JSONObject tw6 = st6.optJSONObject("tw");
        JSONObject fl1State = tw6 == null || tw6.optJSONObject("floors") == null ? null
                : tw6.optJSONObject("floors").optJSONObject("1");
        if (fl1State != null && fl1State.optJSONArray("objects") != null) {
            for (int i = 0; i < fl1State.optJSONArray("objects").length(); i++) {
                JSONObject o = fl1State.optJSONArray("objects").optJSONObject(i);
                if (o != null && o.optInt("pos", -1) == guardPos6) guardPsdObj = o.opt("psd");
            }
        }
        check("1".equals(String.valueOf(guardPsdObj)), "defeated guard marked passed in floor state");
        JSONObject guardAgain = send(c6, "Tower.fight",
                towerFightReq("1", "1", String.valueOf(guardPos6), String.valueOf(guardFid6), hls6));
        check(guardAgain != null && guardAgain.optInt("rc", -1) == 2004 && toolCount(st6, 12002) == 4,
                "defeated guard cannot be farmed again (2004, no extra fire)");

        int fireBeforeBoss = toolCount(st6, 12002);
        JSONObject bossWin = send(c6, "Tower.fight", towerFightReq("1", "1", "23", "40011", hls6));
        JSONObject bossWinDt = bossWin == null ? null : bossWin.optJSONObject("dt");
        check(bossWin != null && bossWin.optInt("rc", -1) == 1000 && bossWinDt != null
                        && bossWinDt.optInt("rf", 0) == 1 && bossWinDt.optInt("fid", 0) == 40011
                        && bossWinDt.optJSONObject("dr").optLong("co", 0) > 0
                        && bossWinDt.optJSONObject("dr").optLong("exp", 0) > 0
                        && toolCount(st6, 12002) == fireBeforeBoss - 1,
                "tower boss win returns base rewards and consumes 1 fire");
        tw6 = st6.optJSONObject("tw");
        check(tw6 != null && tw6.optInt("passed", 0) == 1 && tw6.optInt("cur", 0) == 2
                        && tw6.optJSONObject("cleared").optInt("1", 0) == 1,
                "boss win advances tower passed=1 cur=2 cleared[1]=1");

        JSONObject tEnter3 = send(c6, "Tower.enter", req());
        JSONArray tFls3 = tEnter3 == null || tEnter3.optJSONObject("dt") == null ? null : tEnter3.optJSONObject("dt").optJSONArray("fls");
        check(tFls3 != null && tFls3.length() == 20
                        && tFls3.optJSONObject(0).optInt("st", -1) == 0 && tFls3.optJSONObject(0).optInt("fl", 0) == 2
                        && tFls3.optJSONObject(1).optInt("st", 0) == -1
                        && toolCount(st6, 12002) == fireBeforeBoss - 1,
                "stage list keeps stage 1 in progress pointing at current floor 2");
        tw6 = st6.optJSONObject("tw");
        tw6.put("passed", 5);
        tw6.put("cur", 6);
        tw6.optJSONObject("cleared").put("5", 1);
        JSONObject tEnterStage = send(c6, "Tower.enter", req());
        JSONArray tFlsStage = tEnterStage == null || tEnterStage.optJSONObject("dt") == null ? null : tEnterStage.optJSONObject("dt").optJSONArray("fls");
        check(tFlsStage != null && tFlsStage.length() == 20
                        && tFlsStage.optJSONObject(0).optInt("st", -1) == 1 && tFlsStage.optJSONObject(0).optInt("fl", 0) == 1
                        && tFlsStage.optJSONObject(0).optInt("ts", -1) == 1
                        && tFlsStage.optJSONObject(1).optInt("st", -1) == 0 && tFlsStage.optJSONObject(1).optInt("fl", 0) == 6
                        && tFlsStage.optJSONObject(1).optInt("ts", -1) == 0
                        && toolCount(st6, 12002) == fireBeforeBoss - 1,
                "completed stage 1 shows once as passed/ts=1; stage 2 current starts at floor 6");

        JSONObject reenter1 = send(c6, "Tower.enterFloor", req("fl", 1));
        JSONArray md1b = reenter1 == null || reenter1.optJSONObject("dt") == null ? null : reenter1.optJSONObject("dt").optJSONArray("md");
        boolean bossPassed = false;
        if (md1b != null) {
            for (int i = 0; i < md1b.length(); i++) {
                JSONObject o = md1b.optJSONObject(i);
                if (o != null && o.optInt("pos", 0) == 23 && o.optInt("psd", 0) == 1) bossPassed = true;
            }
        }
        check(reenter1 != null && reenter1.optInt("rc", -1) == 1000 && bossPassed,
                "cleared floor can be re-entered for leftover boxes with boss already passed");
        JSONObject towerBossAgain = send(c6, "Tower.fight", towerFightReq("1", "1", "23", "40011", hls6));
        check(towerBossAgain != null && towerBossAgain.optInt("rc", -1) == 2004,
                "cleared floor boss cannot be fought again today (2004)");

        JSONObject rFl2 = send(c6, "Tower.enterFloor", req("fl", 2));
        JSONArray md2 = rFl2 == null || rFl2.optJSONObject("dt") == null ? null : rFl2.optJSONObject("dt").optJSONArray("md");
        JSONObject guard2Obj = null;
        if (md2 != null) {
            for (int i = 0; i < md2.length(); i++) {
                JSONObject o = md2.optJSONObject(i);
                if (o != null && o.optInt("obt", -1) == 0 && o.optInt("obid", 0) >= 40022 && o.optInt("obid", 0) <= 40024) {
                    guard2Obj = o;
                    break;
                }
            }
        }
        check(rFl2 != null && rFl2.optInt("rc", -1) == 1000 && md2 != null && md2.length() == 6
                        && md2.optJSONObject(0).optInt("mid", 0) == 2 && guard2Obj != null,
                "floor 2 unlocked after boss win and uses map 2");

        int weakHp = strong6.optInt("hp", 0), weakPha = strong6.optInt("pha", 0), weakPhd = strong6.optInt("phd", 0);
        strong6.put("hp", 1);
        strong6.put("pha", 1);
        strong6.put("phd", 0);
        JSONArray solo6 = new JSONArray();
        solo6.put(strong6);
        int fireBeforeLoss = toolCount(st6, 12002);
        JSONObject lossFight = send(c6, "Tower.fight",
                towerFightReq("2", "2", String.valueOf(guard2Obj.optInt("pos", 0)), String.valueOf(guard2Obj.optInt("obid", 0)), solo6));
        JSONObject lossDt = lossFight == null ? null : lossFight.optJSONObject("dt");
        check(lossFight != null && lossFight.optInt("rc", -1) == 1000 && lossDt != null && lossDt.optInt("rf", 0) != 1
                        && toolCount(st6, 12002) == fireBeforeLoss - 1,
                "tower fight loss still consumes 1 fire");
        strong6.put("hp", weakHp);
        strong6.put("pha", weakPha);
        strong6.put("phd", weakPhd);
        JSONObject tw6b = st6.optJSONObject("tw");
        JSONObject fl2State = tw6b.optJSONObject("floors").optJSONObject("2");
        int guard2Psd = 0;
        if (fl2State != null && fl2State.optJSONArray("objects") != null) {
            for (int i = 0; i < fl2State.optJSONArray("objects").length(); i++) {
                JSONObject o = fl2State.optJSONArray("objects").optJSONObject(i);
                if (o != null && o.optInt("pos", -1) == guard2Obj.optInt("pos", 0)) guard2Psd = o.optInt("psd", 0);
            }
        }
        check(guard2Psd == 0 && tw6b.optInt("passed", 0) == 5 && tw6b.optInt("cur", 0) == 6,
                "lost fight leaves guard unpassed and tower progress unchanged");

        tw6b.put("day", "2000-01-01");
        tw6b.put("fire_day", "2000-01-01");
        int fireBeforeDay = toolCount(st6, 12002);
        JSONObject tEnterDay = send(c6, "Tower.enter", req());
        JSONArray tFlsDay = tEnterDay == null || tEnterDay.optJSONObject("dt") == null ? null : tEnterDay.optJSONObject("dt").optJSONArray("fls");
        check(toolCount(st6, 12002) == fireBeforeDay + 300, "daily reset grants 300 fire again at level 30");
        check(tw6b.optInt("passed", 0) == 5 && tw6b.optInt("cur", 0) == 6
                        && tw6b.optJSONObject("cleared").length() == 0 && tw6b.optJSONObject("floors").length() == 0,
                "daily reset clears cleared/floors but keeps passed/cur");
        check(tFlsDay != null && tFlsDay.length() == 20
                        && tFlsDay.optJSONObject(0).optInt("st", -1) == 1 && tFlsDay.optJSONObject(0).optInt("ts", -1) == 0
                        && tFlsDay.optJSONObject(1).optInt("st", -1) == 0 && tFlsDay.optJSONObject(1).optInt("fl", 0) == 6,
                "passed stage is replayable on a new day (ts=0)");
        JSONObject reenterDay = send(c6, "Tower.enterFloor", req("fl", 1));
        JSONArray mdDay = reenterDay == null || reenterDay.optJSONObject("dt") == null ? null : reenterDay.optJSONObject("dt").optJSONArray("md");
        boolean freshBoss = false;
        if (mdDay != null) {
            for (int i = 0; i < mdDay.length(); i++) {
                JSONObject o = mdDay.optJSONObject(i);
                if (o != null && o.optInt("pos", -1) == 23 && o.optInt("psd", -1) == 0) freshBoss = true;
            }
        }
        check(reenterDay != null && reenterDay.optInt("rc", -1) == 1000 && freshBoss,
                "new day regenerates floor with boss available again");

        u6.put("gd", 5000);
        boolean resetAllOk = true;
        for (int k = 0; k < 10; k++) {
            JSONObject rr = send(c6, "Tower.reset", req());
            if (rr == null || rr.optInt("rc", -1) != 1000) resetAllOk = false;
        }
        check(resetAllOk && u6.optLong("gd", 0) == 3000, "Tower.reset costs 200 gold per use and succeeds 10 times for VIP limit 10");
        tw6b = st6.optJSONObject("tw");
        check(tw6b.optInt("cur", 0) == 1 && tw6b.optInt("passed", -1) == 0
                        && tw6b.optJSONObject("cleared").length() == 0 && tw6b.optJSONObject("floors").length() == 0,
                "Tower.reset clears progress and floor states");
        JSONObject reset11 = send(c6, "Tower.reset", req());
        check(reset11 != null && reset11.optInt("rc", -1) == 2002 && u6.optLong("gd", 0) == 3000,
                "11th tower reset rejected with 2002 and no gold deducted");

        // 33. 酒馆冷却列表（广交豪杰 tp=1 / 大摆筵席 tp=2）与旧存档迁移
        LocalServer.state = new JSONObject();
        LocalServer.Client c7 = new LocalServer.Client();
        JSONObject create7 = new JSONObject();
        create7.put("act", "User.create");
        create7.put("reqId", 1);
        create7.put("dt", req("rn", "酒馆卡包测试", "sh", 2));
        LocalServerExt.beforeHandle(c7, create7);
        JSONObject st7 = LocalServer.state;
        JSONObject u7 = st7.getJSONObject("uinfo");
        JSONArray tis7 = st7.optJSONArray("tis");
        check(tis7 != null && tis7.length() == 2 && tis7.optJSONObject(0).optInt("tp", -1) == 1
                        && tis7.optJSONObject(1).optInt("tp", -1) == 2,
                "tavern cooldown list has exactly tp=1 (广交豪杰) and tp=2 (大摆筵席)");
        u7.put("gd", 100L);
        long gd7Before = u7.optLong("gd", 0);
        JSONObject tv1 = send(c7, "Tavern.draw", req("tp", 1, "ts", 1));
        JSONObject tvDt1 = tv1 == null ? null : tv1.optJSONObject("dt");
        long cd1 = tvDt1 == null || tvDt1.optJSONObject("ti") == null ? 0 : tvDt1.optJSONObject("ti").optLong("cd", 0);
        check(tv1 != null && tv1.optInt("rc", -1) == 1000 && cd1 > System.currentTimeMillis()
                        && u7.optLong("gd", 0) == gd7Before,
                "first 广交豪杰 draw of cooldown period is free and sets cooldown");
        JSONObject tv2 = send(c7, "Tavern.draw", req("tp", 1, "ts", 1));
        check(tv2 != null && tv2.optInt("rc", -1) == 1000 && u7.optLong("gd", 0) == gd7Before - 10,
                "second 广交豪杰 draw during cooldown costs 10 gold");
        JSONObject tv3 = send(c7, "Tavern.draw", req("tp", 0, "ts", 1));
        check(tv3 != null && tv3.optInt("rc", -1) == 1000 && st7.optJSONArray("tis").length() == 2,
                "tp=0 市井偶遇 draw does not add extra entry into tavern cooldown list");
        JSONObject oldTp0 = new JSONObject();
        oldTp0.put("tp", 0); oldTp0.put("cd", 0); oldTp0.put("ts", 99); oldTp0.put("ds", ""); oldTp0.put("gd", 0); oldTp0.put("tips", "");
        st7.optJSONArray("tis").put(oldTp0);
        before(c7, "System.getTime");
        JSONArray tis7b = st7.optJSONArray("tis");
        boolean noTp0 = tis7b != null && tis7b.length() == 2;
        if (noTp0) {
            for (int i = 0; i < tis7b.length(); i++) if (tis7b.optJSONObject(i).optInt("tp", 0) == 0) noTp0 = false;
        }
        check(noTp0, "migrate drops stale tp=0 entry and keeps 2 cooldown rows");

        // 34. 经验卡包 -> 校场教头，素材卡包 -> 老军医
        int[][] packExpect = {
                {40008, 1447, 1}, {40009, 1450, 1},
                {40025, 681, 10}, {40026, 894, 10}, {40027, 895, 10},
                {40020, 880, 4}, {40007, 881, 1}, {40010, 881, 4},
                {30004, 882, 4}, {40004, 882, 4}, {30005, 883, 4}, {40005, 883, 4}, {30012, 884, 4}
        };
        boolean packsOk = true;
        String packBad = "";
        JSONArray tls7 = st7.optJSONArray("tls");
        for (int k = 0; k < packExpect.length; k++) {
            int tid = packExpect[k][0];
            addTestTool(tls7, tid, 1);
            JSONObject pr = send(c7, "Tool.openGiftBox", req("tid", tid));
            JSONArray ph = pr == null || pr.optJSONObject("dt") == null || pr.optJSONObject("dt").optJSONObject("dr") == null
                    ? null : pr.optJSONObject("dt").optJSONObject("dr").optJSONArray("hls");
            boolean ok = pr != null && pr.optInt("rc", -1) == 1000 && ph != null && ph.length() == packExpect[k][2];
            if (ok) {
                for (int i = 0; i < ph.length(); i++) {
                    if (ph.optJSONObject(i).optInt("shid", 0) != packExpect[k][1]) ok = false;
                }
            }
            if (!ok) { packsOk = false; packBad += tid + ":" + (ph == null ? "null" : String.valueOf(ph.length())) + " "; }
        }
        check(packsOk, "exp packs give 校场教头 and material packs give 老军医" + (packsOk ? "" : " (" + packBad + ")"));

        // 35. 关卡布阵（前近卫/战士，后射手/谋士/军医）与关底 BOSS 增强
        JSONObject forcesDic7 = LocalServer.STATIC.getJSONObject("forces");
        JSONObject heroesDic7 = LocalServer.STATIC.getJSONObject("heroes");
        java.lang.reflect.Method mNewUnitCtor = LocalServerExt.class.getDeclaredMethod("newUnitCtor");
        mNewUnitCtor.setAccessible(true);
        java.lang.reflect.Constructor unitCtor35 = (java.lang.reflect.Constructor) mNewUnitCtor.invoke(null);
        java.lang.reflect.Method mBuildDef = LocalServerExt.class.getDeclaredMethod("buildDefenderUnits",
                JSONObject.class, java.lang.reflect.Constructor.class);
        mBuildDef.setAccessible(true);
        int[] formFids = {112, 212, 405, 412, 512, 1112, 2012, 4112, 8012, 28012};
        boolean formOk = true;
        String formBad = "";
        for (int fi = 0; fi < formFids.length; fi++) {
            JSONObject f = forcesDic7.optJSONObject(String.valueOf(formFids[fi]));
            java.util.List<?> units = (java.util.List<?>) mBuildDef.invoke(null, f, unitCtor35);
            int frontCnt = 0, backCnt = 0;
            for (int i = 0; i < units.size(); i++) {
                LocalServer.Unit u = (LocalServer.Unit) units.get(i);
                JSONObject sh = heroesDic7.optJSONObject(String.valueOf(u.shid));
                int career = sh == null ? -1 : sh.optInt("career", -1);
                int idx = u.pos.length() > 1 ? u.pos.charAt(1) - '0' : 0;
                if (idx <= 3) {
                    frontCnt++;
                    if (career != 0 && career != 1) { formOk = false; formBad += formFids[fi] + "@" + u.pos + " career=" + career + " "; }
                } else if (idx >= 4 && idx <= 6) {
                    backCnt++;
                    if (career != 2 && career != 3 && career != 4) { formOk = false; formBad += formFids[fi] + "@" + u.pos + " career=" + career + " "; }
                } else {
                    formOk = false;
                }
            }
            if (frontCnt < 1 || backCnt < 1) { formOk = false; formBad += formFids[fi] + " f=" + frontCnt + " b=" + backCnt + " "; }
        }
        check(formOk, "defender formation puts 近卫/战士 in front and 射手/谋士/军医 in back" + (formOk ? "" : " (" + formBad + ")"));
        JSONObject bossForce = forcesDic7.optJSONObject("412");
        java.util.List<?> bossUnits = (java.util.List<?>) mBuildDef.invoke(null, bossForce, unitCtor35);
        LocalServer.Unit bossUnit = null, maxOther = null;
        for (int i = 0; i < bossUnits.size(); i++) {
            LocalServer.Unit u = (LocalServer.Unit) bossUnits.get(i);
            if ((u.name != null && u.name.equals(bossForce.optString("forcesName", ""))) || (i == 0 && bossUnit == null && u.pos.equals("d4"))) {
                bossUnit = u;
            } else if (maxOther == null || u.maxhp > maxOther.maxhp) {
                maxOther = u;
            }
        }
        if (bossUnit == null) {
            for (int i = 0; i < bossUnits.size(); i++) {
                LocalServer.Unit u = (LocalServer.Unit) bossUnits.get(i);
                if (bossUnit == null || u.maxhp > bossUnit.maxhp) bossUnit = u;
            }
        }
        check(bossUnit != null && maxOther != null && bossUnit.maxhp > maxOther.maxhp && bossUnits.size() == 4,
                "chapter boss lineup has stronger boss and balanced 4-unit formation");

        // 36. 每回合被动在战斗报告中每回合都触发（古之恶来 404：每回合攻击+2.5%、防御+2.5%）
        java.util.List simAtk36 = new java.util.ArrayList();
        simAtk36.add(new LocalServer.Unit("a1", 6, "典韦", 60, 5000000, 100, 504));
        java.util.List simDef36 = new java.util.ArrayList();
        simDef36.add(new LocalServer.Unit("d1", 923, "稻草人", 30, 5000000, 10, 10000));
        JSONObject sim36 = LocalServerExt.simulateBattle(simAtk36, simDef36);
        JSONObject rp = sim36 == null ? null : sim36.optJSONObject("rp");
        JSONArray atl = rp == null ? null : rp.optJSONArray("atl");
        int roundStarts = 0, roundsWithPassive = 0;
        if (atl != null) {
            for (int i = 0; i < atl.length(); i++) {
                JSONArray proc = atl.optJSONArray(i);
                if (proc == null) continue;
                JSONArray p1 = proc.optJSONArray(0);
                if (p1 == null || p1.length() == 0 || !(p1.opt(0) instanceof Number)) continue;
                roundStarts++;
                JSONArray buffs = proc.optJSONArray(2);
                boolean sawAtk = false, sawDef = false;
                if (buffs != null) {
                    for (int j = 0; j < buffs.length(); j++) {
                        JSONArray b = buffs.optJSONArray(j);
                        if (b == null || !"a1".equals(b.optString(0))) continue;
                        int fx = b.optInt(2, 0);
                        if (fx == 9005) sawAtk = true;
                        if (fx == 9006) sawDef = true;
                    }
                }
                if (sawAtk && sawDef) roundsWithPassive++;
            }
        }
        check(roundStarts >= 2 && roundsWithPassive == roundStarts,
                "per-round passive (古之恶来) emits buff every round, not only round 1 (" + roundsWithPassive + "/" + roundStarts + ")");

        System.out.println("RESULT pass=" + pass + " fail=" + fail);
        if (fail > 0) System.exit(1);
    }
}
