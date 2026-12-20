package com.single.gm;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileInputStream;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/** 对 gm_static 中全部武将卡牌逐一跑满 30 回合战斗，验证主动技能可释放、无异常。 */
public class CardBattleAudit {
    static JSONObject load(String path) throws Exception {
        FileInputStream in = new FileInputStream(new File(path));
        java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
        byte[] buf = new byte[8192]; int n;
        while ((n = in.read(buf)) > 0) bos.write(buf, 0, n);
        in.close();
        return new JSONObject(new String(bos.toByteArray(), "UTF-8"));
    }

    public static void main(String[] args) throws Exception {
        LocalServer.STATIC = load("work/apktool_test/assets/gm_static.json");
        LocalServer.state = new JSONObject();
        JSONObject heroes = LocalServer.STATIC.getJSONObject("heroes");
        PrintWriter pw = new PrintWriter(new File("work/task_test/audit/card_battles.tsv"), "UTF-8");
        pw.println("shid\tname\tcolor\theroStar\tcareer\tplan\tpassive\tpassive_id\tcast_count\trounds\trf\tsteps\tstatus");
        List<String> ids = new ArrayList<String>();
        for (Iterator it = heroes.keys(); it.hasNext(); ) ids.add(String.valueOf(it.next()));
        java.util.Collections.sort(ids, new java.util.Comparator<String>() {
            public int compare(String a, String b) { return Integer.parseInt(a) - Integer.parseInt(b); }
        });
        int ok = 0, bad = 0;
        for (String ks : ids) {
            JSONObject h = heroes.getJSONObject(ks);
            int shid = h.optInt("systemHeroId", Integer.parseInt(ks));
            int plan = h.optInt("plan", 0);
            int passive = h.optInt("skill1", 0);
            int career = h.optInt("career", 1);
            String status = "OK";
            int casts = 0, rounds = 0, rf = 0, steps = 0;
            try {
                List atk = new ArrayList();
                atk.add(new LocalServer.Unit("a1", shid, h.optString("heroName", "武将"), 60, 5000000, 1000, plan));
                atk.add(new LocalServer.Unit("a2", 1, "曹操", 60, 5000000, 500, 513));
                List def = new ArrayList();
                for (int i = 1; i <= 3; i++) {
                    def.add(new LocalServer.Unit("d" + i, 923, "稻草人", 30, 5000000, 200, 10000));
                }
                JSONObject sim = LocalServerExt.simulateBattle(atk, def);
                rf = sim.optInt("rf", 0);
                JSONArray atl = sim.getJSONObject("rp").getJSONArray("atl");
                steps = atl.length();
                for (int i = 0; i < atl.length(); i++) {
                    JSONArray a = atl.optJSONArray(i);
                    if (a == null) continue;
                    JSONArray who = a.optJSONArray(0);
                    if (who == null) { rounds++; continue; }
                    if ("a1".equals(who.optString(0, "")) && who.optInt(2, -100) == plan) casts++;
                }
                if (plan > 0 && casts == 0) status = "NO_CAST";
            } catch (Throwable t) {
                status = "EX:" + t.getClass().getSimpleName() + ":" + String.valueOf(t.getMessage()).replace('\t', ' ');
            }
            if ("OK".equals(status)) ok++; else bad++;
            pw.println(shid + "\t" + h.optString("heroName") + "\t" + h.optInt("color", 0) + "\t" + h.optInt("heroStar", 0)
                    + "\t" + career + "\t" + plan + "\t" + h.optString("heroName") + "\t" + passive
                    + "\t" + casts + "\t" + rounds + "\t" + rf + "\t" + steps + "\t" + status);
        }
        pw.close();
        System.out.println("CARD BATTLE AUDIT DONE cards=" + ids.size() + " ok=" + ok + " bad=" + bad);
    }
}
