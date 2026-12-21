package com.single.gm;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/** Minimal JVM test double for the embedded LocalServer (task-center tests only). */
public class LocalServer {
    public static JSONObject state = new JSONObject();
    public static JSONObject STATIC = new JSONObject();
    public static final Object stateLock = new Object();
    public static Object appCtx = null;

    public static String readAsset(android.content.Context ctx, String name) throws Exception {
        java.io.File f = new java.io.File("work/ext_assets/" + name);
        java.io.FileInputStream in = new java.io.FileInputStream(f);
        java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) bos.write(buf, 0, n);
        in.close();
        return new String(bos.toByteArray(), "UTF-8");
    }

    public static class Unit {
        public String pos;
        public int shid;
        public String name;
        public int lv;
        public int maxhp;
        public int atk;
        public int skill;

        public Unit(String pos, int shid, String name, int lv, int maxhp, int atk, int skill) {
            this.pos = pos;
            this.shid = shid;
            this.name = name;
            this.lv = lv;
            this.maxhp = maxhp;
            this.atk = atk;
            this.skill = skill;
        }
    }

    public static class Client {
        public List<String> events = new ArrayList<String>();
        public List<JSONObject> payloads = new ArrayList<JSONObject>();

        public void sendRsp(String act, int rc, Object reqId, JSONObject dt) {
            JSONObject o = new JSONObject();
            try {
                o.put("act", act + "Rq");
                o.put("rc", rc);
                o.put("reqId", reqId);
                o.put("dt", dt == null ? JSONObject.NULL : dt);
            } catch (Throwable ignore) {
            }
            LocalServerExt.normalizeOutgoing(o);
            events.add("rsp:" + act + ":" + rc);
            payloads.add(o);
        }

        public void push(String act, JSONObject dt, int rc) {
            JSONObject o = new JSONObject();
            try {
                o.put("act", act);
                o.put("rc", rc);
                o.put("dt", dt);
            } catch (Throwable ignore) {
            }
            LocalServerExt.normalizeOutgoing(o);
            events.add("push:" + act);
            payloads.add(o);
        }
    }

    public static int saveCount = 0;

    public static void saveState() {
        saveCount++;
    }

    public static void refresh(Client c) {
        if (c != null) {
            JSONObject p = new JSONObject();
            try {
                p.put("act", "User.pushUserData");
                p.put("rc", 1000);
                p.put("dt", fullStateCopy());
            } catch (Throwable ignore) {
            }
            LocalServerExt.normalizeOutgoing(p);
            c.events.add("refresh:pushUserData");
            c.payloads.add(p);
            JSONObject o = new JSONObject();
            try {
                o.put("act", "User.pushUser");
                o.put("dt", new JSONObject().put("uinfo", state.optJSONObject("uinfo")));
            } catch (Throwable ignore) {
            }
            LocalServerExt.normalizeOutgoing(o);
            c.events.add("refresh:pushUser");
            c.payloads.add(o);
        }
    }

    public static JSONObject fullStateCopy() {
        try {
            return new JSONObject(state.toString());
        } catch (Throwable t) {
            return state;
        }
    }

    public static JSONArray defaultTasks() {
        return new JSONArray();
    }
}
