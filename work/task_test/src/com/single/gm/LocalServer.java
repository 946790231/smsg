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

    public static void saveState() {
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
