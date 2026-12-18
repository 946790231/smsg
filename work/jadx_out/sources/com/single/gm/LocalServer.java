package com.single.gm;

import android.content.Context;
import android.support.v4.media.TransportMediator;
import android.support.v4.view.MotionEventCompat;
import android.util.Log;
import com.alipay.sdk.cons.b;
import com.alipay.sdk.cons.c;
import com.appsflyer.MonitorMessages;
import com.easou.game.sghhr.Activation;
import com.facebook.widget.ToolTipPopup;
import com.fighting.androidsdk.ali.AlixDefine;
import com.fighting.androidsdk.data.Constant;
import com.google.android.gms.cast.CastStatusCodes;
import com.google.android.gms.games.GamesActivityResultCodes;
import com.google.android.gms.games.GamesStatusCodes;
import com.google.android.gms.games.multiplayer.Multiplayer;
import com.payeco.android.plugin.PayecoConstant;
import com.umeng.common.a;
import com.ut.device.AidConstants;
import java.io.ByteArrayOutputStream;
import java.io.DataInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Random;
import org.apache.commons.lang.time.DateUtils;
import org.json.JSONArray;
import org.json.JSONObject;

/* loaded from: /Users/shuzhiqing/smsg/work/extract/classes.dex */
public class LocalServer {
    private static final int ELITE_LAST_FID = 27012;
    private static final int PORT = 10000;
    private static JSONObject STATIC = null;
    private static final String TAG = "SgGmServer";
    private static Context appCtx;
    private static File saveFile;
    private static ServerSocket serverSocket;
    private static JSONObject state;
    private static final int[] GOD_SHIDS = {1387, 1388, 1389, 1390, 1391, 1392, 1393, 1394, 1395, 1396, 1397, 1398, 1399, Multiplayer.MAX_RELIABLE_MESSAGE_LEN, 1401, 1402, 1403, 1404, 1405, 1406, 1407, 1408, 1409, 1410, 1411};
    private static final int[] EQUIP_IDS = {10411001, 10541002, 10631003, 10721004, 10841005, 10901006, 11231009, 11431011, 260001, 1270001, 360001, 1370001};
    private static final int[] EQUIP_TYPES = {1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 3, 3};
    private static final int[] EQUIP_COLORS = {7, 7, 7, 7, 7, 7, 7, 7, 6, 6, 6, 6};
    private static final int[] EQUIP_MAXLV = {7, 7, 7, 7, 7, 7, 7, 7, 140, 140, 140, 140};
    private static final int[] FUNC_TOOL_IDS = {12000, 12001, 12002};
    private static final int[] EQUIP_UP_FROM = {101001, 111001, 121001, 131001, 200001, 210001, 220001, 230001, 300001, 310001, 320001, 330001, 102001, 112001, 122001, 132001, 103001, 113001, 123001, 133001, 104001, 114001, 124001, 134001, 105001, 115001, 125001, 135001, 141001, 142001, 143001, 144001, 145001, 240001, 340001, 151001, 152001, 153001, 154001, 155001, 250001, 350001};
    private static final int[] EQUIP_UP_TO = {111001, 121001, 131001, 141001, 210001, 220001, 230001, 240001, 310001, 320001, 330001, 340001, 112001, 122001, 132001, 142001, 113001, 123001, 133001, 143001, 114001, 124001, 134001, 144001, 115001, 125001, 135001, 145001, 151001, 152001, 153001, 154001, 155001, 250001, 350001, 161001, 162001, 163001, 164001, 165001, 260001, 360001};
    private static final int[] EQUIP_TOOL_KEY = {100001, 100002, 100003, 100004, 100005, 110001, 110002, 110003, 110004, 110005, 120001, 120002, 120003, 120004, 120005, 130001, 130002, 130003, 130004, 130005, 140001, 140002, 140003, 140004, 200001, 200002, 200003, 200004, 200005, 210001, 210002, 210003, 210004, 210005, 220001, 220002, 220003, 220004, 220005, 230001, 230002, 230003, 230004, 230005, 240001, 240002, 240003, 240004, 300001, 300002, 300003, 300004, 300005, 310001, 310002, 310003, 310004, 310005, 320001, 320002, 320003, 320004, 320005, 330001, 330002, 330003, 330004, 330005, 340001, 340002, 340003, 340004, 101001, 111001, 121001, 131001, 102001, 112001, 122001, 132001, 103001, 113001, 123001, 133001, 104001, 114001, 124001, 134001, 105001, 115001, 125001, 135001, 141001, 142001, 143001, 144001, 145001, 151001, 152001, 153001, 154001, 155001, 250001, 350001};
    private static final int[] EQUIP_TOOL_ID = {11005, 11005, 11005, 11005, 11005, 11006, 11006, 11006, 11006, 11006, 11007, 11007, 11007, 11007, 11007, 11008, 11008, 11008, 11008, 11008, 11009, 11009, 11009, 11009, 11005, 11005, 11005, 11005, 11005, 11006, 11006, 11006, 11006, 11006, 11007, 11007, 11007, 11007, 11007, 11008, 11008, 11008, 11008, 11008, 11009, 11009, 11009, 11009, 11005, 11005, 11005, 11005, 11005, 11006, 11006, 11006, 11006, 11006, 11007, 11007, 11007, 11007, 11007, 11008, 11008, 11008, 11008, 11008, 11009, 11009, 11009, 11009, 11005, 11006, 11007, 11008, 11005, 11006, 11007, 11008, 11005, 11006, 11007, 11008, 11005, 11006, 11007, 11008, 11005, 11006, 11007, 11008, 11009, 11009, 11009, 11009, 11009, 11021, 11021, 11021, 11021, 11021, 11021, 11021};
    private static final int[] EQUIP_TOOL_NUM = {10, 4, 6, 8, 10, 20, 4, 6, 8, 10, 30, 4, 6, 8, 10, 40, 4, 6, 8, 10, 50, 4, 6, 8, 10, 4, 6, 8, 10, 20, 4, 6, 8, 10, 30, 4, 6, 8, 10, 40, 4, 6, 8, 10, 80, 4, 6, 8, 10, 4, 6, 8, 10, 20, 4, 6, 8, 10, 30, 4, 6, 8, 10, 40, 4, 6, 8, 10, 80, 4, 6, 8, 10, 10, 20, 30, 40, 10, 20, 30, 40, 10, 20, 30, 40, 10, 20, 30, 40, 10, 20, 30, 40, 80, 80, 80, 80, 80, 100, 100, 100, 100, 100, 100, 100};
    private static final String[] TOWER_BOSS_NAMES = {"许褚", "许褚", "孟获", "孟获", "张仲景", "张仲景", "貂蝉", "貂蝉", "马超", "马超", "赵云", "赵云", "吕蒙", "吕蒙", "关羽", "关羽", "周瑜", "周瑜", "诸葛亮", "诸葛亮"};
    private static final int[] TOWER_BOSS_LV = {20, 25, 30, 35, 40, 50, 60, 70, 80, 90, 100, Constant.HANDLER_CHECK_USERNAME_SUCCESS, Constant.HANDLER_FIND_PW_VAL_DO, TransportMediator.KEYCODE_MEDIA_RECORD, 140, 150, 160, 170, 180, 190};
    private static final String[] BOT_NAMES = {"夜雨闻铃", "一骑当千", "人中吕布", "锦马超", "卧龙先生", "常山赵子龙", "火凤燎原", "江东小霸王", "乱世枭雄", "鬼谋奉孝", "白毦统领", "虎痴许仲康"};
    private static final String[] COUNTRY_NAMES = {"中立", "魏国", "蜀国", "吴国", "群雄"};
    private static final String[] WAR_CITY_IDS = {"11", "12", "13", PayecoConstant.PAY_PANTYPE_DEBIT, "15", PayecoConstant.PAY_PANTYPE_CREDIT, "22", "23", "24", "25", "31", "32", "33", "34", "35", "41", "42", "43", "44", "45", "51", "52", "53", "54", "55"};
    private static volatile boolean started = false;
    private static final Object stateLock = new Object();
    private static final List<Client> clients = Collections.synchronizedList(new ArrayList());
    private static final Random RND = new Random();
    private static final int[][] MALL_GOODS = {new int[]{1001, 11005, 1, 2, 20000, 2}, new int[]{1002, 11006, 1, 2, 50000, 2}, new int[]{AidConstants.EVENT_NETWORK_ERROR, 11007, 1, 1, 50, 2}, new int[]{1004, 11008, 1, 1, Constant.HANDLER_FIND_PW_VAL_DO, 2}, new int[]{1005, 11009, 1, 1, 300, 2}, new int[]{1006, 11068, 10, 2, 30000, 2}, new int[]{1007, 11001, 1, 2, 5000, 2}, new int[]{1008, 11003, 1, 2, 15000, 2}, new int[]{1009, 11004, 1, 1, 30, 2}, new int[]{1010, 11014, 1, 1, 100, 2}, new int[]{1011, 30001, 1, 1, 10, 2}, new int[]{1012, 11015, 1, 1, Constant.HANDLER_PAY_ECORN, 1}, new int[]{1013, 30002, 1, 1, 90, 3}, new int[]{1014, 30003, 1, 1, 800, 3}, new int[]{1015, 30012, 1, 1, 500, 3}, new int[]{1016, 30011, 1, 1, 100, 3}};
    private static final String[][] FACTION_PRESETS = {new String[]{"901", "桃园结义", "刘备", "不求同年同月同日生，但求同年同月同日死！"}, new String[]{"902", "曹魏铁骑", "曹操", "宁教我负天下人，休教天下人负我。"}, new String[]{"903", "江东子弟", "孙权", "生子当如孙仲谋！"}, new String[]{"904", "五虎上将", "关羽", "过五关斩六将，忠义千秋。"}, new String[]{"905", "卧龙凤雏", "诸葛亮", "卧龙凤雏，得一可安天下。"}, new String[]{"906", "虎豹骑", "许褚", "虎痴领军，冲锋陷阵。"}, new String[]{"907", "白毦兵", "陈到", "名位亚赵云，以忠勇称。"}, new String[]{"908", "西凉铁骑", "马超", "西凉铁骑，纵横天下。"}};
    private static final Object[][] EXCHANGE_PRESETS = {new Object[]{1, 99, 11005, 10, 11006, 1}, new Object[]{2, 99, 11006, 10, 11007, 1}, new Object[]{3, 99, 11007, 10, 11008, 1}, new Object[]{4, 99, 11008, 10, 11009, 1}, new Object[]{5, 99, 11001, 30, 11068, 1}, new Object[]{6, 99, 11068, 5, 11015, 1}};

    private static long ritualCost(int i) {
        return (i + 1) * 20000;
    }

    public static synchronized void ensureStarted(Context context) {
        synchronized (LocalServer.class) {
            if (started) {
                return;
            }
            try {
                Context applicationContext = context.getApplicationContext();
                appCtx = applicationContext;
                STATIC = new JSONObject(readAsset(applicationContext, "gm_static.json"));
                saveFile = new File(appCtx.getFilesDir(), "gm_save.json");
                loadState();
                ServerSocket serverSocket2 = new ServerSocket();
                serverSocket = serverSocket2;
                serverSocket2.setReuseAddress(true);
                serverSocket.bind(new InetSocketAddress("127.0.0.1", PORT), 8);
                started = true;
                Thread thread = new Thread(new Runnable() { // from class: com.single.gm.LocalServer.1
                    @Override // java.lang.Runnable
                    public void run() {
                        LocalServer.acceptLoop();
                    }
                }, "SgGmAccept");
                thread.setDaemon(true);
                thread.start();
                Log.i(TAG, "local gm server started on 127.0.0.1:10000");
            } catch (Throwable th) {
                Log.e(TAG, "start local server failed", th);
            }
        }
    }

    private static String readAsset(Context context, String str) throws Exception {
        InputStream open = context.getAssets().open(str);
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        byte[] bArr = new byte[8192];
        while (true) {
            try {
                int read = open.read(bArr);
                if (read > 0) {
                    byteArrayOutputStream.write(bArr, 0, read);
                } else {
                    try {
                        break;
                    } catch (Exception unused) {
                    }
                }
            } finally {
                try {
                    open.close();
                } catch (Exception unused2) {
                }
            }
        }
        return new String(byteArrayOutputStream.toByteArray(), "UTF-8");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void acceptLoop() {
        while (true) {
            try {
                Socket accept = serverSocket.accept();
                accept.setTcpNoDelay(true);
                Client client = new Client(accept);
                clients.add(client);
                Thread thread = new Thread(client, "SgGmClient");
                thread.setDaemon(true);
                thread.start();
            } catch (Throwable th) {
                Log.w(TAG, "accept error: " + th);
                try {
                    Thread.sleep(300L);
                } catch (InterruptedException unused) {
                }
            }
        }
    }

    private static long now() {
        return System.currentTimeMillis();
    }

    private static void loadState() {
        try {
            if (saveFile.exists()) {
                String readFile = readFile(saveFile);
                if (readFile.trim().length() > 0) {
                    state = new JSONObject(readFile);
                    return;
                }
            }
        } catch (Throwable th) {
            Log.w(TAG, "load save failed: " + th);
        }
        state = initialState();
        saveState();
    }

    private static void saveState() {
        try {
            String jSONObject = state.toString();
            File file = new File(saveFile.getAbsolutePath() + ".tmp");
            FileOutputStream fileOutputStream = new FileOutputStream(file);
            try {
                fileOutputStream.write(jSONObject.getBytes("UTF-8"));
                fileOutputStream.flush();
                if (file.renameTo(saveFile)) {
                    return;
                }
                fileOutputStream = new FileOutputStream(saveFile);
                try {
                    fileOutputStream.write(jSONObject.getBytes("UTF-8"));
                    fileOutputStream.flush();
                    try {
                        fileOutputStream.close();
                    } catch (Exception unused) {
                    }
                    file.delete();
                } finally {
                }
            } finally {
                try {
                    fileOutputStream.close();
                } catch (Exception unused2) {
                }
            }
        } catch (Throwable th) {
            Log.e(TAG, "save state failed", th);
        }
    }

    private static String readFile(File file) throws Exception {
        FileInputStream fileInputStream = new FileInputStream(file);
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        byte[] bArr = new byte[8192];
        while (true) {
            try {
                int read = fileInputStream.read(bArr);
                if (read > 0) {
                    byteArrayOutputStream.write(bArr, 0, read);
                } else {
                    try {
                        break;
                    } catch (Exception unused) {
                    }
                }
            } finally {
                try {
                    fileInputStream.close();
                } catch (Exception unused2) {
                }
            }
        }
        return new String(byteArrayOutputStream.toByteArray(), "UTF-8");
    }

    private static int heroLevelExp(int i) {
        JSONObject optJSONObject = STATIC.optJSONObject("hero_level_exp");
        if (optJSONObject == null) {
            return 0;
        }
        return optJSONObject.optInt(String.valueOf(i), 0);
    }

    private static int userLevelExp(int i) {
        JSONObject optJSONObject = STATIC.optJSONObject("level_exp");
        if (optJSONObject == null) {
            return 0;
        }
        return optJSONObject.optInt(String.valueOf(i), 0);
    }

    private static JSONObject staticHero(long j) {
        JSONObject optJSONObject = STATIC.optJSONObject("heroes");
        if (optJSONObject == null) {
            return new JSONObject();
        }
        JSONObject optJSONObject2 = optJSONObject.optJSONObject(String.valueOf(j));
        return optJSONObject2 == null ? new JSONObject() : optJSONObject2;
    }

    private static JSONObject staticForce(int i) {
        JSONObject optJSONObject = STATIC.optJSONObject("forces");
        if (optJSONObject == null) {
            return null;
        }
        return optJSONObject.optJSONObject(String.valueOf(i));
    }

    private static JSONObject staticEquip(int i) {
        JSONObject optJSONObject = STATIC.optJSONObject("equipments");
        if (optJSONObject == null) {
            return null;
        }
        return optJSONObject.optJSONObject(String.valueOf(i));
    }

    private static JSONObject staticTool(int i) {
        JSONObject optJSONObject = STATIC.optJSONObject("tools");
        if (optJSONObject == null) {
            return null;
        }
        return optJSONObject.optJSONObject(String.valueOf(i));
    }

    private static JSONObject makeEquip(long j, int i) {
        int i2 = EQUIP_IDS[i];
        int i3 = EQUIP_TYPES[i];
        int i4 = EQUIP_COLORS[i];
        int i5 = EQUIP_MAXLV[i];
        JSONObject staticEquip = staticEquip(i2);
        if (staticEquip != null) {
            i3 = staticEquip.optInt(a.b, i3);
            i4 = staticEquip.optInt("color", i4);
            i5 = staticEquip.optInt("maxLevel", i5);
        }
        int i6 = i5;
        return buildEquip(j, i2, i3, i4, i6, i6);
    }

    private static JSONObject makeEquipBySeid(long j, int i) {
        JSONObject staticEquip = staticEquip(i);
        int optInt = staticEquip == null ? 1 : staticEquip.optInt(a.b, 1);
        int optInt2 = staticEquip == null ? 5 : staticEquip.optInt("color", 5);
        int optInt3 = staticEquip == null ? 140 : staticEquip.optInt("maxLevel", 140);
        return buildEquip(j, i, optInt, optInt2, optInt3, optInt3);
    }

    private static JSONObject buildEquip(long j, int i, int i2, int i3, int i4, int i5) {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("uhid", "");
            jSONObject.put("ueid", j);
            jSONObject.put("seid", i);
            jSONObject.put("etype", i2);
            jSONObject.put("elv", i5);
            jSONObject.put("pha", (i3 * Constant.HANDLER_FIND_PW_VAL_DO) + 300);
            jSONObject.put("phd", (i3 * 60) + 150);
            jSONObject.put("life", (i3 * 500) + 1500);
            jSONObject.put("pric", (i3 * 1000) + 5000);
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("pha", 0);
            jSONObject2.put("phd", 0);
            jSONObject2.put("life", 0);
            jSONObject.put("uep", jSONObject2);
            jSONObject.put("st", 1);
        } catch (Throwable unused) {
        }
        return jSONObject;
    }

    private static JSONObject makeHero(long j, int i, int i2, int i3, int i4, int i5, int i6) {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("shid", i);
            jSONObject.put("uhid", j);
            jSONObject.put("lv", i2);
            jSONObject.put("exp", heroLevelExp(i2));
            jSONObject.put("hp", i3);
            jSONObject.put("pha", i4);
            jSONObject.put("phd", i5);
            jSONObject.put("hit", Constant.HANDLER_FIND_PW_VAL_DO);
            jSONObject.put("dk", 80);
            jSONObject.put("cri", 60);
            jSONObject.put("pry", 40);
            jSONObject.put("price", 0);
            jSONObject.put("ol", 0);
            jSONObject.put("stage", 0);
            jSONObject.put("bssid", 0);
            jSONObject.put("sskid", 0);
            jSONObject.put("ls", 0);
            jSONObject.put("pos", i6);
            jSONObject.put("dexp", 0);
            jSONObject.put("sdfid", 0);
            jSONObject.put("iw", 0);
        } catch (Throwable unused) {
        }
        return jSONObject;
    }

    private static JSONArray defaultTasks() {
        JSONArray jSONArray = new JSONArray();
        String[] strArr = {"初出茅庐", "招兵买马", "富甲一方"};
        String[] strArr2 = {"完成一次出征战斗", "拥有5名武将", "拥有10万银币"};
        int[] iArr = {11001, 11002, 11003};
        int[] iArr2 = {10, 5, 3};
        for (int i = 0; i < 3; i++) {
            try {
                JSONObject jSONObject = new JSONObject();
                int i2 = i + 1;
                jSONObject.put(b.c, i2);
                jSONObject.put("tn", strArr[i]);
                jSONObject.put("nct", 1);
                jSONObject.put("ct", 1);
                jSONObject.put("desc", strArr2[i]);
                jSONObject.put("sort", i2);
                jSONObject.put("st", 1);
                jSONObject.put("tt", 1);
                JSONObject jSONObject2 = new JSONObject();
                jSONObject2.put("tt", 1001);
                jSONObject2.put(b.c, iArr[i]);
                jSONObject2.put("tn", iArr2[i]);
                jSONObject.put("dr", new JSONArray().put(jSONObject2));
                jSONArray.put(jSONObject);
            } catch (Throwable unused) {
            }
        }
        return jSONArray;
    }

    private static JSONObject initialState() {
        long now = now();
        JSONObject jSONObject = new JSONObject();
        try {
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("un", "单机GM");
            jSONObject2.put("lv", 80);
            jSONObject2.put("exp", userLevelExp(80));
            jSONObject2.put("gd", 5000000);
            jSONObject2.put("co", 50000000);
            jSONObject2.put("od", Activation.ACTIVATION_SUCC);
            jSONObject2.put("fc", 999);
            jSONObject2.put("fat", 300000 + now);
            jSONObject2.put("fai", 300000);
            jSONObject2.put("ebl", Constant.HANDLER_PAY_ECORN);
            jSONObject2.put("hbl", Constant.HANDLER_PAY_ECORN);
            jSONObject2.put(MonitorMessages.PROCESS_ID, GamesActivityResultCodes.RESULT_RECONNECT_REQUIRED);
            jSONObject2.put("vl", 10);
            jSONObject2.put("ve", 2592000000L + now);
            jSONObject2.put("gs", Activation.ACTIVATION_SUCC);
            jSONObject2.put("pm", 0);
            jSONObject2.put("re", 0);
            jSONObject2.put("md", 0);
            jSONObject2.put("fid", 0);
            jSONObject2.put("blt", 0);
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("ncm", 10);
            jSONObject3.put("nco", 50000);
            jSONObject2.put("bci", jSONObject3);
            jSONObject.put("uinfo", jSONObject2);
            JSONArray jSONArray = new JSONArray();
            int i = 0;
            while (true) {
                int[] iArr = GOD_SHIDS;
                if (i >= iArr.length) {
                    break;
                }
                jSONArray.put(makeHero(i + GamesActivityResultCodes.RESULT_RECONNECT_REQUIRED, iArr[i], 60, (i * 50) + GamesStatusCodes.STATUS_MULTIPLAYER_ERROR_CREATION_NOT_ALLOWED, (i * 10) + 900, (i * 5) + 500, i < 6 ? i + 1 : 0));
                i++;
            }
            jSONObject.put("hls", jSONArray);
            JSONArray jSONArray2 = new JSONArray();
            for (int i2 = 0; i2 < EQUIP_IDS.length; i2++) {
                jSONArray2.put(makeEquip(50001 + i2, i2));
            }
            jSONObject.put("eqs", jSONArray2);
            JSONArray jSONArray3 = new JSONArray();
            for (int i3 = 11001; i3 <= 11015; i3++) {
                JSONObject jSONObject4 = new JSONObject();
                jSONObject4.put(b.c, i3);
                jSONObject4.put("cnt", Activation.ACTIVATION_SUCC);
                jSONArray3.put(jSONObject4);
            }
            for (int i4 : FUNC_TOOL_IDS) {
                JSONObject jSONObject5 = new JSONObject();
                jSONObject5.put(b.c, i4);
                jSONObject5.put("cnt", Activation.ACTIVATION_SUCC);
                jSONArray3.put(jSONObject5);
            }
            jSONObject.put("tls", jSONArray3);
            jSONObject.put("fid", 101);
            jSONObject.put("drt", 1);
            jSONObject.put("adf", 0);
            jSONObject.put("efid", ELITE_LAST_FID);
            jSONObject.put("eadf", 1);
            jSONObject.put("tks", defaultTasks());
            jSONObject.put("gss", new JSONArray());
            jSONObject.put("st", now);
            JSONObject jSONObject6 = new JSONObject();
            jSONObject6.put(AlixDefine.SID, "d1");
            jSONObject6.put("puid", "1");
            jSONObject6.put("rpg", 50);
            jSONObject.put("uc", jSONObject6);
            jSONObject.put("nurl", "");
            jSONObject.put("awd", new JSONArray());
            jSONObject.put("ac", new JSONArray());
            jSONObject.put("acl", buildAcl());
            jSONObject.put("nbpc", 10);
            jSONObject.put("tis", new JSONArray());
            jSONObject.put("acs", new JSONArray());
            jSONObject.put("rpl", new JSONArray());
            JSONObject jSONObject7 = new JSONObject();
            jSONObject7.put("day", 1);
            jSONObject7.put("ci", 0);
            jSONObject7.put("fd", 30);
            jSONObject.put("ciif", jSONObject7);
            jSONObject.put("cidr", new JSONArray());
            JSONObject jSONObject8 = new JSONObject();
            jSONObject8.put("st", 0);
            jSONObject8.put("et", 0);
            jSONObject8.put("sta", 2);
            jSONObject8.put("pw", 0);
            jSONObject8.put("ts", 0);
            jSONObject8.put("fid", 0);
            jSONObject.put("swp", jSONObject8);
            JSONObject jSONObject9 = new JSONObject();
            jSONObject9.put("pkt", 10);
            jSONObject9.put("sc", 1000);
            jSONObject9.put("rk", GamesStatusCodes.STATUS_ACHIEVEMENT_UNLOCK_FAILURE);
            jSONObject9.put("grk", GamesStatusCodes.STATUS_ACHIEVEMENT_UNLOCK_FAILURE);
            jSONObject9.put("bpkt", 0);
            jSONObject.put("pkif", jSONObject9);
            jSONObject.put("rsft", 0);
            jSONObject.put("fps", 0);
            JSONObject jSONObject10 = new JSONObject();
            jSONObject10.put("stp", 0);
            jSONObject10.put("rt", 0);
            jSONObject10.put("min", 0);
            jSONObject.put("olgb", jSONObject10);
            jSONObject.put("hskls", new JSONArray());
            JSONObject jSONObject11 = new JSONObject();
            jSONObject11.put("st", now);
            jSONObject11.put("et", now + DateUtils.MILLIS_PER_DAY);
            jSONObject.put("arc", jSONObject11);
            JSONObject jSONObject12 = new JSONObject();
            jSONObject12.put("ack", 0);
            jSONObject12.put("rt", 0);
            jSONObject12.put("hbmx", Constant.HANDLER_PAY_ECORN);
            jSONObject.put("scfg", jSONObject12);
            jSONObject.put("rgs", "");
            jSONObject.put("dis", 0);
            jSONObject.put("emst", 0);
            jSONObject.put("gulri", 0);
            jSONObject.put("lri", 0);
            jSONObject.put("lor", new JSONObject());
            jSONObject.put("bsb", new JSONObject());
            jSONObject.put("mxp", new JSONObject());
            jSONObject.put("mc", new JSONObject());
            jSONObject.put("force_times", new JSONObject());
            jSONObject.put("next_ueid", 50013);
        } catch (Throwable th) {
            Log.e(TAG, "initial state error", th);
        }
        return jSONObject;
    }

    private static class Client implements Runnable {
        OutputStream out;
        final Socket sock;
        final Object sendLock = new Object();
        volatile boolean alive = true;
        boolean logged = false;

        Client(Socket socket) {
            this.sock = socket;
        }

        void send(JSONObject jSONObject) {
            try {
                byte[] bytes = jSONObject.toString().getBytes("UTF-8");
                byte[] bArr = {(byte) ((bytes.length >>> 24) & MotionEventCompat.ACTION_MASK), (byte) ((bytes.length >>> 16) & MotionEventCompat.ACTION_MASK), (byte) ((bytes.length >>> 8) & MotionEventCompat.ACTION_MASK), (byte) (bytes.length & MotionEventCompat.ACTION_MASK)};
                synchronized (this.sendLock) {
                    if (this.out == null) {
                        this.out = this.sock.getOutputStream();
                    }
                    this.out.write(bArr);
                    this.out.write(bytes);
                    this.out.flush();
                }
            } catch (Throwable unused) {
                this.alive = false;
                try {
                    this.sock.close();
                } catch (Exception unused2) {
                }
            }
        }

        void sendRsp(String str, int i, Object obj, JSONObject jSONObject) {
            try {
                JSONObject jSONObject2 = new JSONObject();
                jSONObject2.put("act", str + "Rq");
                jSONObject2.put("rc", i);
                if (obj != null && obj != JSONObject.NULL) {
                    jSONObject2.put("reqId", obj);
                }
                if (jSONObject != null) {
                    jSONObject2.put("dt", jSONObject);
                }
                send(jSONObject2);
            } catch (Throwable th) {
                Log.e(LocalServer.TAG, "sendRsp error", th);
            }
        }

        void push(String str, JSONObject jSONObject, int i) {
            try {
                JSONObject jSONObject2 = new JSONObject();
                jSONObject2.put("act", str);
                jSONObject2.put("rc", i);
                if (jSONObject != null) {
                    jSONObject2.put("dt", jSONObject);
                }
                send(jSONObject2);
            } catch (Throwable th) {
                Log.e(LocalServer.TAG, "push error", th);
            }
        }

        @Override // java.lang.Runnable
        public void run() {
            Socket socket;
            try {
                try {
                    DataInputStream dataInputStream = new DataInputStream(this.sock.getInputStream());
                    while (this.alive) {
                        int readInt = dataInputStream.readInt();
                        if (readInt != 0) {
                            if (readInt >= 0 && readInt <= 5242880) {
                                byte[] bArr = new byte[readInt];
                                dataInputStream.readFully(bArr);
                                try {
                                    try {
                                        LocalServer.handle(this, new JSONObject(new String(bArr, "UTF-8")));
                                    } catch (Throwable th) {
                                        Log.e(LocalServer.TAG, "handle error", th);
                                    }
                                } catch (Throwable th2) {
                                    Log.w(LocalServer.TAG, "bad json: " + th2);
                                }
                            }
                            Log.w(LocalServer.TAG, "bad frame len=" + readInt);
                            break;
                        }
                    }
                    this.alive = false;
                    LocalServer.clients.remove(this);
                    socket = this.sock;
                } catch (Throwable unused) {
                    this.alive = false;
                    LocalServer.clients.remove(this);
                    socket = this.sock;
                }
                socket.close();
            } catch (Exception unused2) {
            }
            Log.i(LocalServer.TAG, "client disconnected");
        }
    }

    private static JSONObject fullStateCopy() {
        try {
            migrateState();
            JSONObject jSONObject = new JSONObject(state.toString());
            jSONObject.put("acl", buildAcl());
            return jSONObject;
        } catch (Throwable unused) {
            return state;
        }
    }

    private static void migrateState() throws Exception {
        boolean z;
        if (state.optInt("efid", 0) <= 0) {
            state.put("efid", ELITE_LAST_FID);
            state.put("eadf", 1);
        }
        if (state.optInt("eadf", 0) == 0) {
            state.put("eadf", 1);
        }
        JSONArray optJSONArray = state.optJSONArray("tls");
        if (optJSONArray == null) {
            optJSONArray = new JSONArray();
            state.put("tls", optJSONArray);
        }
        for (int i : FUNC_TOOL_IDS) {
            int i2 = 0;
            while (true) {
                if (i2 >= optJSONArray.length()) {
                    z = false;
                    break;
                }
                JSONObject optJSONObject = optJSONArray.optJSONObject(i2);
                if (optJSONObject != null && optJSONObject.optInt(b.c) == i) {
                    z = true;
                    break;
                }
                i2++;
            }
            if (!z) {
                JSONObject jSONObject = new JSONObject();
                jSONObject.put(b.c, i);
                jSONObject.put("cnt", Activation.ACTIVATION_SUCC);
                optJSONArray.put(jSONObject);
            }
        }
    }

    private static void refresh(Client client) {
        try {
            state.put("st", now());
            JSONObject fullStateCopy = fullStateCopy();
            if (client == null || !client.alive) {
                return;
            }
            client.push("User.pushUserData", fullStateCopy, 1000);
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("uinfo", fullStateCopy.optJSONObject("uinfo"));
            client.push("User.pushUser", jSONObject, 1000);
        } catch (Throwable th) {
            Log.e(TAG, "refresh error", th);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void handle(Client client, JSONObject jSONObject) throws Exception {
        JSONObject gmCommand;
        String optString = jSONObject.optString("act", "");
        Object opt = jSONObject.opt("reqId");
        if (opt == JSONObject.NULL) {
            opt = null;
        }
        JSONObject optJSONObject = jSONObject.optJSONObject("dt");
        Log.i(TAG, "recv act=" + optString);
        if ("User.login".equals(optString)) {
            synchronized (stateLock) {
                client.logged = true;
                JSONObject optJSONObject2 = state.optJSONObject("uinfo");
                optJSONObject2.put("fat", Math.max(optJSONObject2.optLong("fat", 0L), now() + 300000));
                state.put("st", now());
                client.sendRsp(optString, 1000, opt, null);
                client.push("User.pushUserData", fullStateCopy(), 1000);
            }
            return;
        }
        if ("User.reLogin".equals(optString)) {
            synchronized (stateLock) {
                client.logged = true;
                client.sendRsp(optString, 1000, opt, fullStateCopy());
            }
            return;
        }
        if ("Gm.cmd".equals(optString)) {
            synchronized (stateLock) {
                gmCommand = gmCommand(client, optJSONObject == null ? "" : optJSONObject.optString(com.apserver.fox.data.Constant.KEY_CMD, ""), optJSONObject == null ? "" : optJSONObject.optString("val", ""));
            }
            client.sendRsp(optString, 1000, opt, gmCommand);
            return;
        }
        if ("User.recordGuideStep".equals(optString)) {
            client.sendRsp(optString, 1000, opt, new JSONObject());
            return;
        }
        if ("Embattle.amend".equals(optString)) {
            synchronized (stateLock) {
                if (optJSONObject != null) {
                    JSONObject jSONObject2 = new JSONObject();
                    for (int i = 1; i <= 6; i++) {
                        String str = "p" + i;
                        if (optJSONObject.has(str)) {
                            jSONObject2.put(String.valueOf(i), optJSONObject.opt(str));
                        }
                    }
                    state.put("lineup", jSONObject2);
                    saveState();
                }
                JSONObject jSONObject3 = new JSONObject();
                jSONObject3.put("ts", now() + "001");
                client.sendRsp(optString, 1000, opt, jSONObject3);
            }
            return;
        }
        synchronized (stateLock) {
            if (optJSONObject == null) {
                try {
                    optJSONObject = new JSONObject();
                } finally {
                }
            }
            handleStateful(client, optString, opt, optJSONObject);
        }
    }

    private static void handleStateful(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int optInt;
        int i;
        int i2;
        if ("Scene.loadForces".equals(str)) {
            JSONObject optJSONObject = state.optJSONObject("force_times");
            if (optJSONObject == null) {
                optJSONObject = new JSONObject();
                state.put("force_times", optJSONObject);
            }
            JSONArray jSONArray = new JSONArray();
            int optInt2 = state.optInt("fid", 0);
            for (int i3 = 1; i3 <= 70; i3++) {
                for (int i4 = 1; i4 <= 12 && (i2 = (i3 * 100) + i4) <= optInt2; i4++) {
                    JSONObject jSONObject2 = new JSONObject();
                    jSONObject2.put("fid", i2);
                    jSONObject2.put("ts", optJSONObject.optInt(String.valueOf(i2), 0));
                    jSONArray.put(jSONObject2);
                }
            }
            int optInt3 = state.optInt("efid", 0);
            for (int i5 = 1; i5 <= 70; i5++) {
                for (int i6 = 1; i6 <= 12 && (i = (i5 * 100) + 20000 + i6) <= optInt3; i6++) {
                    JSONObject jSONObject3 = new JSONObject();
                    jSONObject3.put("fid", i);
                    jSONObject3.put("ts", optJSONObject.optInt(String.valueOf(i), 0));
                    jSONArray.put(jSONObject3);
                }
            }
            JSONObject jSONObject4 = new JSONObject();
            jSONObject4.put("fs", jSONArray);
            client.sendRsp(str, 1000, obj, jSONObject4);
            return;
        }
        if ("Scene.getSweepStatus".equals(str)) {
            JSONObject jSONObject5 = new JSONObject();
            JSONObject optJSONObject2 = state.optJSONObject("swp");
            jSONObject5.put("st", optJSONObject2 == null ? 2 : optJSONObject2.optInt("sta", 2));
            client.sendRsp(str, 1000, obj, jSONObject5);
            return;
        }
        if ("Scene.getForcesTimes".equals(str)) {
            JSONObject jSONObject6 = new JSONObject();
            jSONObject6.put("fbm", new JSONObject());
            client.sendRsp(str, 1000, obj, jSONObject6);
            return;
        }
        if ("Scene.assault".equals(str)) {
            handleSceneAssault(client, str, obj, jSONObject);
            return;
        }
        if ("Battle.fight".equals(str)) {
            handleBattle(client, str, obj, jSONObject);
            return;
        }
        if ("Equipment.loadEquipments".equals(str)) {
            JSONObject jSONObject7 = new JSONObject();
            jSONObject7.put("eql", state.optJSONArray("eqs"));
            client.sendRsp(str, 1000, obj, jSONObject7);
            return;
        }
        if ("Equipment.sell".equals(str)) {
            JSONArray optJSONArray = jSONObject.optJSONArray("ueids");
            JSONArray optJSONArray2 = state.optJSONArray("eqs");
            JSONArray jSONArray2 = new JSONArray();
            ArrayList arrayList = new ArrayList();
            if (optJSONArray != null) {
                for (int i7 = 0; i7 < optJSONArray.length(); i7++) {
                    arrayList.add(Long.valueOf(optJSONArray.optLong(i7)));
                }
            }
            int i8 = 0;
            if (optJSONArray2 != null) {
                int i9 = 0;
                while (i8 < optJSONArray2.length()) {
                    JSONObject optJSONObject3 = optJSONArray2.optJSONObject(i8);
                    if (optJSONObject3 != null) {
                        if (arrayList.contains(Long.valueOf(optJSONObject3.optLong("ueid")))) {
                            i9++;
                        } else {
                            jSONArray2.put(optJSONObject3);
                        }
                    }
                    i8++;
                }
                i8 = i9;
            }
            state.put("eqs", jSONArray2);
            JSONObject optJSONObject4 = state.optJSONObject("uinfo");
            optJSONObject4.put("co", optJSONObject4.optLong("co", 0L) + (i8 * 3000));
            saveState();
            JSONObject jSONObject8 = new JSONObject();
            if (optJSONArray == null) {
                optJSONArray = new JSONArray();
            }
            jSONObject8.put("ueids", optJSONArray);
            client.sendRsp(str, 1000, obj, jSONObject8);
            pushUser(client);
            return;
        }
        if ("Equipment.upgradePre".equals(str)) {
            JSONObject findEquip = findEquip(jSONObject.optLong("ueid"));
            if (findEquip == null) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            long optInt4 = (findEquip.optInt("elv", 1) * 50) + 200;
            JSONObject staticEquip = staticEquip(findEquip.optInt("seid"));
            optInt = staticEquip != null ? staticEquip.optInt("maxLevel", 100) : 100;
            JSONObject jSONObject9 = new JSONObject();
            jSONObject9.put("st", findEquip.optInt("elv", 1) >= optInt ? -2 : 1);
            jSONObject9.put("co", optInt4);
            jSONObject9.put("eq", equipView(findEquip));
            client.sendRsp(str, 1000, obj, jSONObject9);
            return;
        }
        if ("Equipment.upgrade".equals(str)) {
            JSONObject findEquip2 = findEquip(jSONObject.optLong("ueid"));
            if (findEquip2 == null) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            JSONObject staticEquip2 = staticEquip(findEquip2.optInt("seid"));
            optInt = staticEquip2 != null ? staticEquip2.optInt("maxLevel", 100) : 100;
            long optInt5 = (findEquip2.optInt("elv", 1) * 50) + 200;
            JSONObject optJSONObject5 = state.optJSONObject("uinfo");
            if (optJSONObject5.optLong("co", 0L) < optInt5) {
                client.sendRsp(str, 2002, obj, new JSONObject());
                return;
            }
            if (findEquip2.optInt("elv", 1) >= optInt) {
                client.sendRsp(str, 2003, obj, new JSONObject());
                return;
            }
            optJSONObject5.put("co", optJSONObject5.optLong("co", 0L) - optInt5);
            findEquip2.put("elv", findEquip2.optInt("elv", 1) + 1);
            findEquip2.put("pha", findEquip2.optInt("pha", 0) + 30);
            findEquip2.put("phd", findEquip2.optInt("phd", 0) + 15);
            findEquip2.put("life", findEquip2.optInt("life", 0) + Constant.HANDLER_FIND_PW_VAL_DO);
            saveState();
            JSONObject jSONObject10 = new JSONObject();
            jSONObject10.put("st", 1);
            jSONObject10.put("co", optInt5);
            jSONObject10.put("eq", equipView(findEquip2));
            jSONObject10.put("eqPre", equipView(findEquip2));
            jSONObject10.put("uhid", findEquip2.optString("uhid", ""));
            client.sendRsp(str, 1000, obj, jSONObject10);
            pushUser(client);
            return;
        }
        if ("Equipment.dress".equals(str)) {
            handleEquipDress(client, str, obj, jSONObject);
            return;
        }
        if ("Equipment.mergePre".equals(str)) {
            handleEquipMergePre(client, str, obj, jSONObject);
            return;
        }
        if ("Equipment.merge".equals(str)) {
            handleEquipMerge(client, str, obj, jSONObject);
            return;
        }
        if ("Equipment.polish".equals(str)) {
            handleEquipPolish(client, str, obj, jSONObject);
            return;
        }
        if ("Equipment.savePolish".equals(str)) {
            handleEquipSavePolish(client, str, obj, jSONObject);
            return;
        }
        if ("Equipment.autoUpgrade".equals(str)) {
            handleEquipAutoUpgrade(client, str, obj, jSONObject);
            return;
        }
        if ("Embattle.change".equals(str)) {
            handleEmbattleChange(client, str, obj, jSONObject);
            return;
        }
        if ("Hero.lockHero".equals(str) || "Hero.unlockHero".equals(str)) {
            JSONObject heroByUhid = heroByUhid(jSONObject.optLong("uhid"));
            if (heroByUhid == null) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            heroByUhid.put("ls", "Hero.lockHero".equals(str) ? 1 : 0);
            saveState();
            JSONObject jSONObject11 = new JSONObject();
            jSONObject11.put("hero", heroByUhid);
            client.sendRsp(str, 1000, obj, jSONObject11);
            return;
        }
        if ("Hero.devourPre".equals(str) || "Hero.UpgradePre".equals(str)) {
            JSONObject heroByUhid2 = heroByUhid(jSONObject.optLong("uhid"));
            if (heroByUhid2 == null) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            Object devourPreview = devourPreview(heroByUhid2, foodsFrom(jSONObject, heroByUhid2));
            JSONObject jSONObject12 = new JSONObject();
            jSONObject12.put("hero", devourPreview);
            jSONObject12.put("co", r3.size() * 200);
            client.sendRsp(str, 1000, obj, jSONObject12);
            return;
        }
        if ("Hero.devour".equals(str) || "Hero.upgrade".equals(str)) {
            JSONObject heroByUhid3 = heroByUhid(jSONObject.optLong("uhid"));
            if (heroByUhid3 == null) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            List<JSONObject> foodsFrom = foodsFrom(jSONObject, heroByUhid3);
            if (foodsFrom.isEmpty()) {
                client.sendRsp(str, 1000, obj, new JSONObject());
                return;
            }
            Object devourPreview2 = devourPreview(heroByUhid3, foodsFrom);
            JSONObject optJSONObject6 = state.optJSONObject("uinfo");
            optJSONObject6.put("co", Math.max(0L, optJSONObject6.optLong("co", 0L) - (foodsFrom.size() * 200)));
            ArrayList arrayList2 = new ArrayList();
            for (int i10 = 0; i10 < foodsFrom.size(); i10++) {
                arrayList2.add(Long.valueOf(foodsFrom.get(i10).optLong("uhid")));
            }
            JSONArray optJSONArray3 = state.optJSONArray("hls");
            JSONArray jSONArray3 = new JSONArray();
            long optLong = heroByUhid3.optLong("uhid");
            for (int i11 = 0; i11 < optJSONArray3.length(); i11++) {
                JSONObject optJSONObject7 = optJSONArray3.optJSONObject(i11);
                if (optJSONObject7 != null) {
                    long optLong2 = optJSONObject7.optLong("uhid");
                    if (!arrayList2.contains(Long.valueOf(optLong2))) {
                        if (optLong2 == optLong) {
                            jSONArray3.put(devourPreview2);
                        } else {
                            jSONArray3.put(optJSONObject7);
                        }
                    }
                }
            }
            state.put("hls", jSONArray3);
            saveState();
            JSONObject jSONObject13 = new JSONObject();
            jSONObject13.put("hero", devourPreview2);
            JSONArray jSONArray4 = new JSONArray();
            for (int i12 = 0; i12 < arrayList2.size(); i12++) {
                jSONArray4.put(arrayList2.get(i12));
            }
            jSONObject13.put("uhids", jSONArray4);
            client.sendRsp(str, 1000, obj, jSONObject13);
            pushUser(client);
            return;
        }
        if ("Hero.bloodSacrificePre".equals(str)) {
            JSONObject heroByUhid4 = heroByUhid(jSONObject.optLong("uhid"));
            if (heroByUhid4 == null) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            JSONObject jSONObject14 = new JSONObject();
            jSONObject14.put("bs", ritualPreInfo(heroByUhid4));
            client.sendRsp(str, 1000, obj, jSONObject14);
            return;
        }
        if ("Hero.bloodSacrifice".equals(str)) {
            handleBloodSacrifice(client, str, obj, jSONObject);
            return;
        }
        if ("Hero.inheritPre".equals(str) || "Hero.inherit".equals(str)) {
            handleInherit(client, str, obj, jSONObject, "Hero.inherit".equals(str));
            return;
        }
        if ("Tavern.draw".equals(str)) {
            int optInt6 = jSONObject.optInt("tp", 0);
            int max = Math.max(1, Math.min(10, jSONObject.optInt("ts", 1)));
            JSONArray jSONArray5 = new JSONArray();
            JSONArray optJSONArray4 = state.optJSONArray("hls");
            for (int i13 = 0; i13 < max; i13++) {
                int[] iArr = GOD_SHIDS;
                JSONObject makeHero = makeHero(findFreeUhid(), iArr[RND.nextInt(iArr.length)], 1, 5000, 800, 450, 0);
                makeHero.put("exp", 0);
                optJSONArray4.put(makeHero);
                jSONArray5.put(makeHero);
            }
            saveState();
            JSONObject jSONObject15 = new JSONObject();
            jSONObject15.put("tp", optInt6);
            jSONObject15.put("cd", 0);
            jSONObject15.put("ts", 99);
            jSONObject15.put("tips", "");
            jSONObject15.put("ds", "");
            JSONObject jSONObject16 = new JSONObject();
            jSONObject16.put("hs", jSONArray5);
            jSONObject16.put("ti", jSONObject15);
            client.sendRsp(str, 1000, obj, jSONObject16);
            return;
        }
        if ("Mall.getMallList".equals(str)) {
            handleMallList(client, str, obj, jSONObject);
            return;
        }
        if ("Mall.buy".equals(str)) {
            handleMallBuy(client, str, obj, jSONObject);
            return;
        }
        if ("Tool.openGiftBox".equals(str)) {
            handleOpenGiftBox(client, str, obj, jSONObject);
            return;
        }
        if ("Email.getList".equals(str)) {
            JSONObject jSONObject17 = new JSONObject();
            jSONObject17.put("ems", new JSONArray());
            client.sendRsp(str, 1000, obj, jSONObject17);
            return;
        }
        if ("System.getTime".equals(str)) {
            JSONObject jSONObject18 = new JSONObject();
            jSONObject18.put("st", now());
            client.sendRsp(str, 1000, obj, jSONObject18);
            return;
        }
        if ("User.resumePower".equals(str)) {
            JSONObject optJSONObject8 = state.optJSONObject("uinfo");
            optJSONObject8.put("fc", optJSONObject8.optInt("fc", 0) + 100);
            optJSONObject8.put("fat", now() + optJSONObject8.optLong("fai", 300000L));
            int optInt7 = state.optInt("nbpc", 10) + 10;
            state.put("nbpc", optInt7);
            saveState();
            JSONObject jSONObject19 = new JSONObject();
            jSONObject19.put("uinfo", optJSONObject8);
            jSONObject19.put("nbpc", optInt7);
            client.sendRsp(str, 1000, obj, jSONObject19);
            return;
        }
        if ("Task.receive".equals(str)) {
            int optInt8 = jSONObject.optInt(b.c, 0);
            JSONArray optJSONArray5 = state.optJSONArray("tks");
            JSONObject jSONObject20 = null;
            JSONArray jSONArray6 = new JSONArray();
            if (optJSONArray5 != null) {
                for (int i14 = 0; i14 < optJSONArray5.length(); i14++) {
                    JSONObject optJSONObject9 = optJSONArray5.optJSONObject(i14);
                    if (optJSONObject9 != null && optJSONObject9.optInt(b.c) == optInt8 && jSONObject20 == null) {
                        jSONObject20 = optJSONObject9;
                    } else if (optJSONObject9 != null) {
                        jSONArray6.put(optJSONObject9);
                    }
                }
            }
            if (jSONObject20 == null) {
                JSONObject jSONObject21 = new JSONObject();
                jSONObject21.put(b.c, optInt8);
                jSONObject21.put("tt", 0);
                client.sendRsp(str, 2001, obj, jSONObject21);
                return;
            }
            state.put("tks", jSONArray6);
            addTool(11001, 5);
            saveState();
            JSONObject jSONObject22 = new JSONObject();
            jSONObject22.put(b.c, optInt8);
            jSONObject22.put("tt", jSONObject20.optInt("tt", 1));
            JSONObject jSONObject23 = new JSONObject();
            jSONObject23.put("tt", 1001);
            jSONObject23.put(b.c, 11001);
            jSONObject23.put("cnt", 5);
            jSONObject22.put("tls", new JSONArray().put(jSONObject23));
            client.sendRsp(str, 1000, obj, jSONObject22);
            return;
        }
        if (str.startsWith("Pk.")) {
            handlePk(client, str, obj, jSONObject);
            return;
        }
        if (str.startsWith("Tower.")) {
            handleTower(client, str, obj, jSONObject);
            return;
        }
        if (str.startsWith("Boss.")) {
            handleBoss(client, str, obj, jSONObject);
            return;
        }
        if (str.startsWith("War.")) {
            handleWar(client, str, obj, jSONObject);
            return;
        }
        if (str.startsWith("Faction.")) {
            handleFaction(client, str, obj, jSONObject);
        } else if (str.startsWith("Activity.")) {
            handleActivity(client, str, obj, jSONObject);
        } else {
            client.sendRsp(str, 1000, obj, new JSONObject());
        }
    }

    private static void pushUser(Client client) {
        if (client != null) {
            try {
                if (client.alive) {
                    JSONObject jSONObject = new JSONObject();
                    jSONObject.put("uinfo", state.optJSONObject("uinfo"));
                    client.push("User.pushUser", jSONObject, 1000);
                }
            } catch (Throwable unused) {
            }
        }
    }

    private static JSONObject equipView(JSONObject jSONObject) throws Exception {
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("ueid", jSONObject.opt("ueid"));
        jSONObject2.put("seid", jSONObject.opt("seid"));
        jSONObject2.put("etype", jSONObject.opt("etype"));
        jSONObject2.put("elv", jSONObject.opt("elv"));
        jSONObject2.put("pha", jSONObject.opt("pha"));
        jSONObject2.put("phd", jSONObject.opt("phd"));
        jSONObject2.put("life", jSONObject.opt("life"));
        jSONObject2.put("ur", 80);
        jSONObject2.put("pric", jSONObject.opt("pric"));
        JSONObject optJSONObject = jSONObject.optJSONObject("uep");
        if (optJSONObject == null) {
            optJSONObject = new JSONObject();
            optJSONObject.put("pha", 0);
            optJSONObject.put("phd", 0);
            optJSONObject.put("life", 0);
        }
        jSONObject2.put("uep", optJSONObject);
        return jSONObject2;
    }

    private static JSONObject findEquip(long j) {
        JSONArray optJSONArray = state.optJSONArray("eqs");
        if (optJSONArray == null) {
            return null;
        }
        for (int i = 0; i < optJSONArray.length(); i++) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i);
            if (optJSONObject != null && optJSONObject.optLong("ueid") == j) {
                return optJSONObject;
            }
        }
        return null;
    }

    private static JSONObject heroByUhid(long j) {
        JSONArray optJSONArray = state.optJSONArray("hls");
        if (optJSONArray == null) {
            return null;
        }
        for (int i = 0; i < optJSONArray.length(); i++) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i);
            if (optJSONObject != null && optJSONObject.optLong("uhid") == j) {
                return optJSONObject;
            }
        }
        return null;
    }

    private static List<JSONObject> foodsFrom(JSONObject jSONObject, JSONObject jSONObject2) {
        JSONObject heroByUhid;
        ArrayList arrayList = new ArrayList();
        JSONArray optJSONArray = jSONObject.optJSONArray("uhids");
        if (optJSONArray == null) {
            return arrayList;
        }
        for (int i = 0; i < optJSONArray.length(); i++) {
            long optLong = optJSONArray.optLong(i);
            if (optLong != jSONObject2.optLong("uhid") && (heroByUhid = heroByUhid(optLong)) != null) {
                arrayList.add(heroByUhid);
            }
        }
        return arrayList;
    }

    private static JSONObject devourPreview(JSONObject jSONObject, List<JSONObject> list) throws Exception {
        JSONObject jSONObject2 = new JSONObject(jSONObject.toString());
        int i = 0;
        int i2 = 0;
        for (int i3 = 0; i3 < list.size(); i3++) {
            JSONObject jSONObject3 = list.get(i3);
            i += (jSONObject3.optInt("lv", 1) * 60) + Constant.HANDLER_FIND_PW_VAL_DO + (staticHero(jSONObject3.optInt("shid")).optInt("color", 0) * 150);
            if (jSONObject3.optInt("shid") == jSONObject.optInt("shid")) {
                i2++;
            }
        }
        jSONObject2.put("exp", jSONObject2.optLong("exp", 0L) + i);
        levelUpHero(jSONObject2);
        if (i2 > 0) {
            jSONObject2.put("stage", Math.min(10, jSONObject2.optInt("stage", 0) + i2));
        }
        return jSONObject2;
    }

    private static JSONObject lowestSameHero(JSONObject jSONObject) {
        JSONArray optJSONArray = state.optJSONArray("hls");
        JSONObject jSONObject2 = null;
        if (optJSONArray == null) {
            return null;
        }
        int optInt = jSONObject.optInt("shid");
        for (int i = 0; i < optJSONArray.length(); i++) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i);
            if (optJSONObject != null && optJSONObject.optLong("uhid") != jSONObject.optLong("uhid") && optJSONObject.optInt("shid") == optInt && (jSONObject2 == null || optJSONObject.optInt("lv", 1) < jSONObject2.optInt("lv", 1))) {
                jSONObject2 = optJSONObject;
            }
        }
        return jSONObject2;
    }

    private static JSONObject ritualPreInfo(JSONObject jSONObject) {
        JSONObject lowestSameHero = lowestSameHero(jSONObject);
        int optInt = jSONObject.optInt("stage", 0);
        JSONObject jSONObject2 = new JSONObject();
        try {
            jSONObject2.put("al", 300);
            jSONObject2.put("apa", 80);
            jSONObject2.put("apd", 50);
            jSONObject2.put("bssid", jSONObject.optInt("bssid", 0));
            jSONObject2.put("ol", jSONObject.optInt("ol", 0));
            jSONObject2.put("tr", new JSONArray());
            jSONObject2.put("as", lowestSameHero == null ? 0 : 1);
            JSONArray jSONArray = new JSONArray();
            if (lowestSameHero != null) {
                JSONObject jSONObject3 = new JSONObject();
                jSONObject3.put("tt", GamesStatusCodes.STATUS_ACHIEVEMENT_UNKNOWN);
                jSONObject3.put(b.c, lowestSameHero.optInt("shid"));
                jSONObject3.put("cnt", 1);
                jSONArray.put(jSONObject3);
                JSONObject jSONObject4 = new JSONObject();
                jSONObject4.put("tt", 2);
                jSONObject4.put(b.c, 0);
                jSONObject4.put("cnt", ritualCost(optInt));
                jSONArray.put(jSONObject4);
            }
            jSONObject2.put("dr", jSONArray);
        } catch (Throwable unused) {
        }
        return jSONObject2;
    }

    private static void handleBloodSacrifice(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        JSONObject lowestSameHero;
        JSONObject heroByUhid = heroByUhid(jSONObject.optLong("uhid"));
        if (heroByUhid == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        ArrayList arrayList = new ArrayList();
        JSONArray optJSONArray = jSONObject.optJSONArray("hids");
        if (optJSONArray != null) {
            for (int i = 0; i < optJSONArray.length(); i++) {
                JSONObject heroByUhid2 = heroByUhid(optJSONArray.optLong(i));
                if (heroByUhid2 != null) {
                    arrayList.add(heroByUhid2);
                }
            }
        } else {
            try {
                JSONObject heroByUhid3 = heroByUhid(jSONObject.getLong("hids"));
                if (heroByUhid3 != null) {
                    arrayList.add(heroByUhid3);
                }
            } catch (Throwable unused) {
            }
        }
        if (arrayList.isEmpty() && (lowestSameHero = lowestSameHero(heroByUhid)) != null) {
            arrayList.add(lowestSameHero);
        }
        if (arrayList.isEmpty()) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        for (int i2 = 0; i2 < arrayList.size(); i2++) {
            JSONObject jSONObject2 = (JSONObject) arrayList.get(i2);
            if (jSONObject2.optLong("uhid") == heroByUhid.optLong("uhid")) {
                client.sendRsp(str, 2003, obj, new JSONObject());
                return;
            } else {
                if (jSONObject2.optInt("ls", 0) == 1) {
                    client.sendRsp(str, CastStatusCodes.MESSAGE_SEND_BUFFER_TOO_FULL, obj, new JSONObject());
                    return;
                }
            }
        }
        if (heroByUhid.optInt("stage", 0) >= 10) {
            client.sendRsp(str, 2002, obj, new JSONObject());
            return;
        }
        int size = arrayList.size();
        long ritualCost = ritualCost(heroByUhid.optInt("stage", 0)) * size;
        JSONObject optJSONObject = state.optJSONObject("uinfo");
        optJSONObject.put("co", Math.max(0L, optJSONObject.optLong("co", 0L) - ritualCost));
        heroByUhid.put("stage", heroByUhid.optInt("stage", 0) + size);
        heroByUhid.put("hp", heroByUhid.optInt("hp", 0) + (size * 300));
        heroByUhid.put("pha", heroByUhid.optInt("pha", 0) + (size * 80));
        heroByUhid.put("phd", heroByUhid.optInt("phd", 0) + (size * 50));
        HashSet hashSet = new HashSet();
        for (int i3 = 0; i3 < arrayList.size(); i3++) {
            hashSet.add(Long.valueOf(((JSONObject) arrayList.get(i3)).optLong("uhid")));
        }
        JSONArray optJSONArray2 = state.optJSONArray("hls");
        JSONArray jSONArray = new JSONArray();
        JSONArray jSONArray2 = new JSONArray();
        long j = 0;
        for (int i4 = 0; i4 < optJSONArray2.length(); i4++) {
            JSONObject optJSONObject2 = optJSONArray2.optJSONObject(i4);
            if (optJSONObject2 != null) {
                if (hashSet.contains(Long.valueOf(optJSONObject2.optLong("uhid")))) {
                    jSONArray2.put(optJSONObject2);
                    if (j == 0) {
                        j = optJSONObject2.optLong("uhid");
                    }
                } else {
                    jSONArray.put(optJSONObject2);
                }
            }
        }
        state.put("hls", jSONArray);
        saveState();
        JSONObject jSONObject3 = new JSONObject();
        jSONObject3.put("hero", heroByUhid);
        jSONObject3.put("uuhid", j);
        JSONObject jSONObject4 = new JSONObject();
        jSONObject4.put("hls", jSONArray2);
        jSONObject3.put("tel", jSONObject4);
        client.sendRsp(str, 1000, obj, jSONObject3);
        pushUser(client);
    }

    private static void handleInherit(Client client, String str, Object obj, JSONObject jSONObject, boolean z) throws Exception {
        JSONObject heroByUhid = heroByUhid(jSONObject.optLong("uhidGiving"));
        JSONObject heroByUhid2 = heroByUhid(jSONObject.optLong("uhidInherit"));
        if (heroByUhid == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        if (heroByUhid2 == null) {
            client.sendRsp(str, 2002, obj, new JSONObject());
            return;
        }
        if (z) {
            int optInt = heroByUhid.optInt("lv", 1);
            long optLong = heroByUhid.optLong("exp", 0L);
            int i = optInt - 1;
            if (i > 0) {
                heroByUhid2.put("lv", optInt);
                heroByUhid2.put("exp", optLong);
                int i2 = i * 80;
                heroByUhid2.put("hp", heroByUhid2.optInt("hp", 0) + i2);
                int i3 = i * 12;
                heroByUhid2.put("pha", heroByUhid2.optInt("pha", 0) + i3);
                int i4 = i * 6;
                heroByUhid2.put("phd", heroByUhid2.optInt("phd", 0) + i4);
                heroByUhid.put("lv", 1);
                heroByUhid.put("exp", 0);
                heroByUhid.put("hp", Math.max(1, heroByUhid.optInt("hp", 0) - i2));
                heroByUhid.put("pha", Math.max(0, heroByUhid.optInt("pha", 0) - i3));
                heroByUhid.put("phd", Math.max(0, heroByUhid.optInt("phd", 0) - i4));
            }
            saveState();
            pushUser(client);
        }
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("givingHero", heroByUhid);
        jSONObject2.put("inheritHero", heroByUhid2);
        jSONObject2.put("gold", 0);
        jSONObject2.put("tp", jSONObject.optInt(a.b, 0));
        jSONObject2.put("contract", 0);
        client.sendRsp(str, 1000, obj, jSONObject2);
    }

    private static void levelUpHero(JSONObject jSONObject) throws Exception {
        int optInt = jSONObject.optInt("lv", 1);
        long optLong = jSONObject.optLong("exp", 0L);
        int optInt2 = staticHero(jSONObject.optInt("shid")).optInt("maxLevel", 150);
        int i = optInt2 > 0 ? optInt2 : 150;
        while (optInt < i) {
            int i2 = optInt + 1;
            long heroLevelExp = heroLevelExp(i2);
            if (heroLevelExp <= 0 || optLong < heroLevelExp) {
                break;
            } else {
                optInt = i2;
            }
        }
        if (optInt != jSONObject.optInt("lv", 1)) {
            jSONObject.put("hp", jSONObject.optInt("hp", 0) + 80);
            jSONObject.put("pha", jSONObject.optInt("pha", 0) + 12);
            jSONObject.put("phd", jSONObject.optInt("phd", 0) + 6);
        }
        jSONObject.put("lv", optInt);
        jSONObject.put("exp", optLong);
    }

    private static long findFreeUhid() {
        JSONArray optJSONArray = state.optJSONArray("hls");
        long j = 10000;
        if (optJSONArray != null) {
            for (int i = 0; i < optJSONArray.length(); i++) {
                JSONObject optJSONObject = optJSONArray.optJSONObject(i);
                if (optJSONObject != null && optJSONObject.optLong("uhid") > j) {
                    j = optJSONObject.optLong("uhid");
                }
            }
        }
        return j + 1;
    }

    private static long findFreeUeid() throws Exception {
        long optLong = state.optLong("next_ueid", 50013L);
        state.put("next_ueid", 1 + optLong);
        return optLong;
    }

    private static void addTool(int i, int i2) throws Exception {
        JSONArray optJSONArray = state.optJSONArray("tls");
        if (optJSONArray == null) {
            optJSONArray = new JSONArray();
            state.put("tls", optJSONArray);
        }
        for (int i3 = 0; i3 < optJSONArray.length(); i3++) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i3);
            if (optJSONObject != null && optJSONObject.optInt(b.c) == i) {
                optJSONObject.put("cnt", optJSONObject.optInt("cnt", 0) + i2);
                return;
            }
        }
        JSONObject jSONObject = new JSONObject();
        jSONObject.put(b.c, i);
        jSONObject.put("cnt", i2);
        optJSONArray.put(jSONObject);
    }

    private static boolean removeTool(int i, int i2) {
        JSONArray optJSONArray;
        try {
            optJSONArray = state.optJSONArray("tls");
        } catch (Throwable unused) {
        }
        if (optJSONArray == null) {
            return false;
        }
        for (int i3 = 0; i3 < optJSONArray.length(); i3++) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i3);
            if (optJSONObject != null && optJSONObject.optInt(b.c) == i) {
                int optInt = optJSONObject.optInt("cnt", 0);
                if (optInt < i2) {
                    return false;
                }
                optJSONObject.put("cnt", optInt - i2);
                return true;
            }
        }
        return false;
    }

    private static int toolCount(int i) {
        JSONArray optJSONArray = state.optJSONArray("tls");
        if (optJSONArray == null) {
            return 0;
        }
        for (int i2 = 0; i2 < optJSONArray.length(); i2++) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i2);
            if (optJSONObject != null && optJSONObject.optInt(b.c) == i) {
                return optJSONObject.optInt("cnt", 0);
            }
        }
        return 0;
    }

    private static void handleEmbattleChange(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int i;
        long optLong = jSONObject.optLong("uhid", 0L);
        int optInt = jSONObject.optInt("pos", -1);
        Log.i(TAG, "embattle change uhid=" + optLong + " pos=" + optInt);
        JSONObject heroByUhid = heroByUhid(optLong);
        if (heroByUhid == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        JSONArray optJSONArray = state.optJSONArray("hls");
        JSONArray jSONArray = new JSONArray();
        if (optJSONArray != null) {
            i = 0;
            for (int i2 = 0; i2 < optJSONArray.length(); i2++) {
                JSONObject optJSONObject = optJSONArray.optJSONObject(i2);
                if (optJSONObject != null && optJSONObject.optInt("pos", 0) > 0) {
                    i++;
                }
            }
        } else {
            i = 0;
        }
        if (optInt == 0) {
            if (i <= 1) {
                client.sendRsp(str, 2002, obj, new JSONObject());
                return;
            } else {
                heroByUhid.put("pos", 0);
                jSONArray.put(heroByUhid);
            }
        } else if (optInt >= 1 && optInt <= 6) {
            if (optJSONArray != null) {
                for (int i3 = 0; i3 < optJSONArray.length(); i3++) {
                    JSONObject optJSONObject2 = optJSONArray.optJSONObject(i3);
                    if (optJSONObject2 != null && optJSONObject2 != heroByUhid && optJSONObject2.optLong("uhid") != optLong && optJSONObject2.optInt("pos", 0) > 0 && optJSONObject2.optInt("shid") == heroByUhid.optInt("shid")) {
                        client.sendRsp(str, 2003, obj, new JSONObject());
                        return;
                    }
                }
            }
            JSONObject jSONObject2 = null;
            if (optJSONArray != null) {
                int i4 = 0;
                while (true) {
                    if (i4 >= optJSONArray.length()) {
                        break;
                    }
                    JSONObject optJSONObject3 = optJSONArray.optJSONObject(i4);
                    if (optJSONObject3 != null && optJSONObject3.optLong("uhid") != optLong && optJSONObject3.optInt("pos", 0) == optInt) {
                        jSONObject2 = optJSONObject3;
                        break;
                    }
                    i4++;
                }
            }
            if (jSONObject2 != null) {
                jSONObject2.put("pos", 0);
                jSONArray.put(jSONObject2);
            }
            heroByUhid.put("pos", optInt);
            jSONArray.put(heroByUhid);
        } else {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        saveState();
        JSONObject jSONObject3 = new JSONObject();
        jSONObject3.put("hl", jSONArray);
        jSONObject3.put("ueids", new JSONArray());
        jSONObject3.put("st", 0);
        client.sendRsp(str, 1000, obj, jSONObject3);
    }

    private static void handleEquipDress(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        JSONArray jSONArray;
        long optLong;
        int optInt;
        long optLong2 = jSONObject.optLong("uhid", 0L);
        long optLong3 = jSONObject.optLong("ueid", 0L);
        JSONObject heroByUhid = heroByUhid(optLong2);
        JSONObject findEquip = findEquip(optLong3);
        if (heroByUhid == null || findEquip == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        JSONObject staticEquip = staticEquip(findEquip.optInt("seid"));
        JSONObject staticHero = staticHero(heroByUhid.optInt("shid"));
        if (staticEquip != null && staticHero != null && (optInt = staticEquip.optInt("career", 0)) > 0 && optInt < 100 && staticHero.optInt("career", 0) != optInt) {
            client.sendRsp(str, 2002, obj, new JSONObject());
            return;
        }
        int optInt2 = findEquip.optInt("etype", 1);
        JSONArray optJSONArray = state.optJSONArray("eqs");
        long j = 0;
        int i = 0;
        while (true) {
            long j2 = j;
            JSONObject jSONObject2 = findEquip;
            if (i < optJSONArray.length()) {
                JSONObject optJSONObject = optJSONArray.optJSONObject(i);
                if (optJSONObject == null) {
                    jSONArray = optJSONArray;
                } else {
                    jSONArray = optJSONArray;
                    if (optJSONObject.optLong("ueid") == optLong3 && optJSONObject.optLong("uhid", 0L) != optLong2) {
                        optJSONObject.put("uhid", "");
                    }
                    if (optJSONObject.optLong("uhid", 0L) == optLong2 && optJSONObject.optInt("etype", 0) == optInt2 && optJSONObject.optLong("ueid") != optLong3) {
                        optLong = optJSONObject.optLong("ueid");
                        optJSONObject.put("uhid", "");
                        heroByUhid.put("hp", Math.max(1, heroByUhid.optInt("hp", 0) - optJSONObject.optInt("life", 0)));
                        heroByUhid.put("pha", Math.max(0, heroByUhid.optInt("pha", 0) - optJSONObject.optInt("pha", 0)));
                        heroByUhid.put("phd", Math.max(0, heroByUhid.optInt("phd", 0) - optJSONObject.optInt("phd", 0)));
                        i++;
                        j = optLong;
                        findEquip = jSONObject2;
                        optJSONArray = jSONArray;
                    }
                }
                optLong = j2;
                i++;
                j = optLong;
                findEquip = jSONObject2;
                optJSONArray = jSONArray;
            } else {
                jSONObject2.put("uhid", optLong2);
                heroByUhid.put("hp", heroByUhid.optInt("hp", 0) + jSONObject2.optInt("life", 0));
                heroByUhid.put("pha", heroByUhid.optInt("pha", 0) + jSONObject2.optInt("pha", 0));
                heroByUhid.put("phd", heroByUhid.optInt("phd", 0) + jSONObject2.optInt("phd", 0));
                saveState();
                JSONObject jSONObject3 = new JSONObject();
                jSONObject3.put("ueid", optLong3);
                jSONObject3.put("uueid", j2);
                jSONObject3.put("uhid", optLong2);
                jSONObject3.put("eq", equipView(jSONObject2));
                JSONArray jSONArray2 = new JSONArray();
                jSONArray2.put(heroByUhid);
                jSONObject3.put("hls", jSONArray2);
                client.sendRsp(str, 1000, obj, jSONObject3);
                return;
            }
        }
    }

    private static int equipUpIndex(int i) {
        int i2 = 0;
        while (true) {
            int[] iArr = EQUIP_UP_FROM;
            if (i2 >= iArr.length) {
                return -1;
            }
            if (iArr[i2] == i) {
                return i2;
            }
            i2++;
        }
    }

    private static int equipToolIndex(int i) {
        int i2 = 0;
        while (true) {
            int[] iArr = EQUIP_TOOL_KEY;
            if (i2 >= iArr.length) {
                return -1;
            }
            if (iArr[i2] == i) {
                return i2;
            }
            i2++;
        }
    }

    private static void handleEquipMergePre(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        JSONObject findEquip = findEquip(jSONObject.optLong("ueid"));
        if (findEquip == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        int equipUpIndex = equipUpIndex(findEquip.optInt("seid"));
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("eq", equipView(findEquip));
        if (equipUpIndex < 0) {
            jSONObject2.put("st", -3);
            jSONObject2.put("ng", 0);
        } else {
            JSONObject staticEquip = staticEquip(EQUIP_UP_TO[equipUpIndex]);
            int optInt = staticEquip != null ? staticEquip.optInt("color", 7) : 7;
            jSONObject2.put("st", 1);
            jSONObject2.put("ng", optInt * 50);
        }
        client.sendRsp(str, 1000, obj, jSONObject2);
    }

    private static void handleEquipMerge(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int i;
        JSONObject heroByUhid;
        JSONObject findEquip = findEquip(jSONObject.optLong("ueid"));
        if (findEquip == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        int equipUpIndex = equipUpIndex(findEquip.optInt("seid"));
        if (equipUpIndex < 0) {
            client.sendRsp(str, CastStatusCodes.APPLICATION_NOT_FOUND, obj, new JSONObject());
            return;
        }
        int i2 = EQUIP_UP_TO[equipUpIndex];
        JSONObject staticEquip = staticEquip(i2);
        int optInt = staticEquip == null ? 7 : staticEquip.optInt("color", 7);
        int optInt2 = jSONObject.optInt("tp", 0);
        JSONObject optJSONObject = state.optJSONObject("uinfo");
        if (optInt2 == 1) {
            long j = optInt * 50;
            i = optInt;
            if (optJSONObject.optLong("gd", 0L) < j) {
                client.sendRsp(str, 2003, obj, new JSONObject());
                return;
            }
            optJSONObject.put("gd", optJSONObject.optLong("gd", 0L) - j);
        } else {
            i = optInt;
            int equipToolIndex = equipToolIndex(findEquip.optInt("seid"));
            if (equipToolIndex >= 0 && !removeTool(EQUIP_TOOL_ID[equipToolIndex], EQUIP_TOOL_NUM[equipToolIndex])) {
                optJSONObject.put("gd", Math.max(0L, optJSONObject.optLong("gd", 0L) - 20));
            }
        }
        int optInt3 = staticEquip == null ? 140 : staticEquip.optInt("maxLevel", 140);
        int optInt4 = findEquip.optInt("etype", 1);
        if (staticEquip != null) {
            optInt4 = staticEquip.optInt(a.b, optInt4);
        }
        int min = Math.min(findEquip.optInt("elv", 1), optInt3);
        long optLong = findEquip.optLong("ueid");
        long optLong2 = findEquip.optLong("uhid", 0L);
        JSONObject optJSONObject2 = findEquip.optJSONObject("uep");
        JSONObject buildEquip = buildEquip(optLong, i2, optInt4, i, optInt3, min);
        if (optLong2 > 0) {
            buildEquip.put("uhid", optLong2);
        }
        if (optJSONObject2 != null) {
            buildEquip.put("uep", optJSONObject2);
        }
        JSONArray optJSONArray = state.optJSONArray("eqs");
        int i3 = 0;
        while (true) {
            if (i3 < optJSONArray.length()) {
                JSONObject optJSONObject3 = optJSONArray.optJSONObject(i3);
                if (optJSONObject3 != null && optJSONObject3.optLong("ueid") == optLong) {
                    optJSONArray.put(i3, buildEquip);
                    break;
                }
                i3++;
            } else {
                break;
            }
        }
        saveState();
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("eq", equipView(buildEquip));
        jSONObject2.put("eqPre", equipView(buildEquip));
        jSONObject2.put("st", 1);
        jSONObject2.put("tp", optInt2);
        if (optLong2 > 0 && (heroByUhid = heroByUhid(optLong2)) != null) {
            jSONObject2.put("hero", heroByUhid);
        }
        client.sendRsp(str, 1000, obj, jSONObject2);
        pushUser(client);
    }

    private static void handleEquipPolish(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        JSONObject findEquip = findEquip(jSONObject.optLong("ueid"));
        if (findEquip == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        int optInt = jSONObject.optInt("tp", 1);
        JSONObject optJSONObject = state.optJSONObject("uinfo");
        int i = optInt == 1 ? 2 : 1;
        if (toolCount(11068) < i) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        if (optInt == 2 && optJSONObject.optLong("co", 0L) < 50000) {
            client.sendRsp(str, 2002, obj, new JSONObject());
            return;
        }
        if (optInt == 3 && optJSONObject.optLong("gd", 0L) < 10) {
            client.sendRsp(str, 2003, obj, new JSONObject());
            return;
        }
        removeTool(11068, i);
        if (optInt == 2) {
            optJSONObject.put("co", optJSONObject.optLong("co", 0L) - 50000);
        }
        if (optInt == 3) {
            optJSONObject.put("gd", optJSONObject.optLong("gd", 0L) - 10);
        }
        JSONObject staticEquip = staticEquip(findEquip.optInt("seid"));
        int optInt2 = staticEquip != null ? staticEquip.optInt("color", 5) : 5;
        JSONObject optJSONObject2 = findEquip.optJSONObject("uep");
        if (optJSONObject2 == null) {
            optJSONObject2 = new JSONObject();
            optJSONObject2.put("pha", 0);
            optJSONObject2.put("phd", 0);
            optJSONObject2.put("life", 0);
            findEquip.put("uep", optJSONObject2);
        }
        int i2 = (optInt2 * 20) + 30;
        JSONObject jSONObject2 = new JSONObject();
        Random random = RND;
        jSONObject2.put("pha", random.nextInt(i2));
        jSONObject2.put("phd", random.nextInt(i2));
        jSONObject2.put("life", random.nextInt(i2 * 6));
        findEquip.put("puep", jSONObject2);
        saveState();
        JSONObject jSONObject3 = new JSONObject();
        jSONObject3.put("tp", optInt);
        jSONObject3.put("at", jSONObject2.optInt("pha") - optJSONObject2.optInt("pha", 0));
        jSONObject3.put("de", jSONObject2.optInt("phd") - optJSONObject2.optInt("phd", 0));
        jSONObject3.put("li", jSONObject2.optInt("life") - optJSONObject2.optInt("life", 0));
        client.sendRsp(str, 1000, obj, jSONObject3);
        pushUser(client);
    }

    private static void handleEquipSavePolish(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        JSONObject heroByUhid;
        JSONObject findEquip = findEquip(jSONObject.optLong("ueid"));
        if (findEquip == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        JSONObject optJSONObject = findEquip.optJSONObject("puep");
        if (optJSONObject == null) {
            client.sendRsp(str, 2002, obj, new JSONObject());
            return;
        }
        findEquip.put("uep", optJSONObject);
        findEquip.remove("puep");
        saveState();
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("eq", equipView(findEquip));
        long optLong = findEquip.optLong("uhid", 0L);
        if (optLong > 0 && (heroByUhid = heroByUhid(optLong)) != null) {
            jSONObject2.put("hero", heroByUhid);
        }
        client.sendRsp(str, 1000, obj, jSONObject2);
    }

    private static void handleEquipAutoUpgrade(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int i;
        JSONObject heroByUhid;
        JSONObject findEquip = findEquip(jSONObject.optLong("ueid"));
        if (findEquip == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        JSONObject staticEquip = staticEquip(findEquip.optInt("seid"));
        int optInt = staticEquip != null ? staticEquip.optInt("maxLevel", 100) : 100;
        JSONObject optJSONObject = state.optJSONObject("uinfo");
        int i2 = 0;
        while (true) {
            if (findEquip.optInt("elv", 1) >= optInt || i2 >= 50) {
                break;
            }
            i = i2;
            long optInt2 = (findEquip.optInt("elv", 1) * 50) + 200;
            if (optJSONObject.optLong("co", 0L) < optInt2) {
                break;
            }
            optJSONObject.put("co", optJSONObject.optLong("co", 0L) - optInt2);
            findEquip.put("elv", findEquip.optInt("elv", 1) + 1);
            findEquip.put("pha", findEquip.optInt("pha", 0) + 30);
            findEquip.put("phd", findEquip.optInt("phd", 0) + 15);
            findEquip.put("life", findEquip.optInt("life", 0) + Constant.HANDLER_FIND_PW_VAL_DO);
            i2 = i + 1;
        }
        i = i2;
        long optInt3 = (findEquip.optInt("elv", 1) * 50) + 200;
        saveState();
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("st", findEquip.optInt("elv", 1) >= optInt ? -1 : 1);
        jSONObject2.put("co", optInt3);
        jSONObject2.put("al", i);
        jSONObject2.put("rt", "100%");
        jSONObject2.put("eq", equipView(findEquip));
        jSONObject2.put("eqPre", equipView(findEquip));
        long optLong = findEquip.optLong("uhid", 0L);
        if (optLong > 0 && (heroByUhid = heroByUhid(optLong)) != null) {
            jSONObject2.put("hero", heroByUhid);
        }
        client.sendRsp(str, 1000, obj, jSONObject2);
        pushUser(client);
    }

    private static JSONObject mallGoodJson(int[] iArr) throws Exception {
        int i = iArr[0];
        int i2 = iArr[1];
        int i3 = iArr[2];
        int i4 = iArr[3];
        int i5 = iArr[4];
        int i6 = iArr[5];
        JSONObject staticTool = staticTool(i2);
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("mid", i);
        jSONObject.put("nm", staticTool == null ? "道具" + i2 : staticTool.optString(c.e, "道具"));
        jSONObject.put("ds", staticTool != null ? staticTool.optString("desc", "") : "");
        jSONObject.put("tp", staticTool != null ? staticTool.optInt(a.b, 1001) : 1001);
        jSONObject.put(b.c, i2);
        jSONObject.put("tn", i3);
        jSONObject.put("mt", i4);
        jSONObject.put("am", i5);
        jSONObject.put("tag", String.valueOf(i6));
        jSONObject.put("img", staticTool != null ? staticTool.optString("imgId", "11001") : "11001");
        jSONObject.put("rd", 99);
        jSONObject.put("dc", 0);
        jSONObject.put("nvl", 0);
        jSONObject.put("svl", 0);
        jSONObject.put("trd", 99);
        return jSONObject;
    }

    private static void handleMallList(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int optInt = jSONObject.optInt("tp", 1);
        JSONArray jSONArray = new JSONArray();
        for (int[] iArr : MALL_GOODS) {
            boolean z = iArr[5] == 3;
            if (optInt == 2 && z) {
                jSONArray.put(mallGoodJson(iArr));
            } else if (optInt != 2 && !z) {
                jSONArray.put(mallGoodJson(iArr));
            }
        }
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("tp", optInt);
        jSONObject2.put("ml", jSONArray);
        client.sendRsp(str, 1000, obj, jSONObject2);
    }

    private static void handleMallBuy(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int[] iArr;
        int optInt = jSONObject.optInt("mid", 0);
        int max = Math.max(1, jSONObject.optInt("nm", 1));
        int[][] iArr2 = MALL_GOODS;
        int length = iArr2.length;
        int i = 0;
        while (true) {
            if (i >= length) {
                iArr = null;
                break;
            }
            iArr = iArr2[i];
            if (iArr[0] == optInt) {
                break;
            } else {
                i++;
            }
        }
        if (iArr == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        long j = iArr[4] * max;
        JSONObject optJSONObject = state.optJSONObject("uinfo");
        if (iArr[3] == 1) {
            if (optJSONObject.optLong("gd", 0L) < j) {
                client.sendRsp(str, 2002, obj, new JSONObject());
                return;
            }
            optJSONObject.put("gd", optJSONObject.optLong("gd", 0L) - j);
        } else {
            if (optJSONObject.optLong("co", 0L) < j) {
                client.sendRsp(str, 2003, obj, new JSONObject());
                return;
            }
            optJSONObject.put("co", optJSONObject.optLong("co", 0L) - j);
        }
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("hls", new JSONArray());
        jSONObject2.put("eqs", new JSONArray());
        JSONArray jSONArray = new JSONArray();
        JSONObject jSONObject3 = new JSONObject();
        jSONObject3.put("tt", 1001);
        jSONObject3.put(b.c, iArr[1]);
        jSONObject3.put("cnt", iArr[2] * max);
        jSONArray.put(jSONObject3);
        addTool(iArr[1], iArr[2] * max);
        jSONObject2.put("tls", jSONArray);
        saveState();
        JSONObject jSONObject4 = new JSONObject();
        jSONObject4.put("dr", jSONObject2);
        client.sendRsp(str, 1000, obj, jSONObject4);
        pushUser(client);
    }

    /* JADX WARN: Removed duplicated region for block: B:20:0x00a3  */
    /* JADX WARN: Removed duplicated region for block: B:21:0x00a8  */
    /* JADX WARN: Removed duplicated region for block: B:22:0x00ad  */
    /* JADX WARN: Removed duplicated region for block: B:23:0x00b2  */
    /* JADX WARN: Removed duplicated region for block: B:24:0x00b6  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static void handleOpenGiftBox(com.single.gm.LocalServer.Client r12, java.lang.String r13, java.lang.Object r14, org.json.JSONObject r15) throws java.lang.Exception {
        /*
            java.lang.String r0 = "tid"
            r1 = 0
            int r15 = r15.optInt(r0, r1)
            r2 = 1
            boolean r3 = removeTool(r15, r2)
            if (r3 != 0) goto L19
            r15 = 2001(0x7d1, float:2.804E-42)
            org.json.JSONObject r0 = new org.json.JSONObject
            r0.<init>()
            r12.sendRsp(r13, r15, r14, r0)
            return
        L19:
            org.json.JSONObject r3 = new org.json.JSONObject
            r3.<init>()
            org.json.JSONArray r4 = new org.json.JSONArray
            r4.<init>()
            org.json.JSONArray r5 = new org.json.JSONArray
            r5.<init>()
            org.json.JSONArray r6 = new org.json.JSONArray
            r6.<init>()
            org.json.JSONObject r7 = com.single.gm.LocalServer.state
            java.lang.String r8 = "uinfo"
            org.json.JSONObject r7 = r7.optJSONObject(r8)
            r8 = 30012(0x753c, float:4.2056E-41)
            r9 = 5
            if (r15 == r8) goto Lba
            switch(r15) {
                case 11015: goto Lb6;
                case 11016: goto Lb2;
                case 11017: goto Lad;
                case 11018: goto La8;
                case 11019: goto La3;
                default: goto L3d;
            }
        L3d:
            r10 = 0
            java.lang.String r8 = "co"
            switch(r15) {
                case 30001: goto L93;
                case 30002: goto L81;
                case 30003: goto L6f;
                case 30004: goto L62;
                case 30005: goto L55;
                case 30006: goto Lb2;
                case 30007: goto Lad;
                case 30008: goto La8;
                case 30009: goto La3;
                default: goto L44;
            }
        L44:
            switch(r15) {
                case 40001: goto Lb6;
                case 40002: goto Lb6;
                default: goto L47;
            }
        L47:
            r1 = 11001(0x2af9, float:1.5416E-41)
            addTool(r1, r2)
            org.json.JSONObject r1 = toolDrop(r1, r2)
            r5.put(r1)
            goto Lc6
        L55:
            r1 = 11007(0x2aff, float:1.5424E-41)
            addTool(r1, r9)
            org.json.JSONObject r1 = toolDrop(r1, r9)
            r5.put(r1)
            goto Lc6
        L62:
            r1 = 11006(0x2afe, float:1.5423E-41)
            addTool(r1, r9)
            org.json.JSONObject r1 = toolDrop(r1, r9)
            r5.put(r1)
            goto Lc6
        L6f:
            long r1 = r7.optLong(r8, r10)
            r9 = 1000000(0xf4240, double:4.940656E-318)
            long r1 = r1 + r9
            r7.put(r8, r1)
            r1 = 1000000(0xf4240, float:1.401298E-39)
            r3.put(r8, r1)
            goto Lc6
        L81:
            long r1 = r7.optLong(r8, r10)
            r9 = 100000(0x186a0, double:4.94066E-319)
            long r1 = r1 + r9
            r7.put(r8, r1)
            r1 = 100000(0x186a0, float:1.4013E-40)
            r3.put(r8, r1)
            goto Lc6
        L93:
            long r1 = r7.optLong(r8, r10)
            r9 = 10000(0x2710, double:4.9407E-320)
            long r1 = r1 + r9
            r7.put(r8, r1)
            r1 = 10000(0x2710, float:1.4013E-41)
            r3.put(r8, r1)
            goto Lc6
        La3:
            r1 = 4
            grantHero(r4, r1)
            goto Lc6
        La8:
            r1 = 3
            grantHero(r4, r1)
            goto Lc6
        Lad:
            r1 = 2
            grantHero(r4, r1)
            goto Lc6
        Lb2:
            grantHero(r4, r2)
            goto Lc6
        Lb6:
            grantHero(r4, r1)
            goto Lc6
        Lba:
            r1 = 11008(0x2b00, float:1.5425E-41)
            addTool(r1, r9)
            org.json.JSONObject r1 = toolDrop(r1, r9)
            r5.put(r1)
        Lc6:
            java.lang.String r1 = "hls"
            r3.put(r1, r4)
            java.lang.String r1 = "eqs"
            r3.put(r1, r6)
            java.lang.String r1 = "tls"
            r3.put(r1, r5)
            saveState()
            org.json.JSONObject r1 = new org.json.JSONObject
            r1.<init>()
            r1.put(r0, r15)
            java.lang.String r15 = "dr"
            r1.put(r15, r3)
            r15 = 1000(0x3e8, float:1.401E-42)
            r12.sendRsp(r13, r15, r14, r1)
            pushUser(r12)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.single.gm.LocalServer.handleOpenGiftBox(com.single.gm.LocalServer$Client, java.lang.String, java.lang.Object, org.json.JSONObject):void");
    }

    private static JSONObject toolDrop(int i, int i2) throws Exception {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("tt", 1001);
        jSONObject.put(b.c, i);
        jSONObject.put("cnt", i2);
        return jSONObject;
    }

    private static void grantHero(JSONArray jSONArray, int i) throws Exception {
        int intValue;
        if (i <= 0) {
            int[] iArr = GOD_SHIDS;
            intValue = iArr[RND.nextInt(iArr.length)];
        } else {
            ArrayList arrayList = new ArrayList();
            for (int i2 : GOD_SHIDS) {
                if (staticHero(i2).optInt("nation", 0) == i - 1) {
                    arrayList.add(Integer.valueOf(i2));
                }
            }
            if (arrayList.isEmpty()) {
                int[] iArr2 = GOD_SHIDS;
                intValue = iArr2[RND.nextInt(iArr2.length)];
            } else {
                intValue = ((Integer) arrayList.get(RND.nextInt(arrayList.size()))).intValue();
            }
        }
        JSONObject makeHero = makeHero(findFreeUhid(), intValue, 1, 5000, 800, 450, 0);
        makeHero.put("exp", 0);
        state.optJSONArray("hls").put(makeHero);
        jSONArray.put(makeHero);
    }

    private static JSONArray ensurePkBots() throws Exception {
        JSONArray optJSONArray = state.optJSONArray("pkbots");
        if (optJSONArray != null && optJSONArray.length() > 0) {
            return optJSONArray;
        }
        JSONArray jSONArray = new JSONArray();
        int optInt = state.optJSONObject("uinfo").optInt("lv", 80);
        int i = 0;
        while (true) {
            String[] strArr = BOT_NAMES;
            if (i < strArr.length) {
                JSONObject jSONObject = new JSONObject();
                jSONObject.put(MonitorMessages.PROCESS_ID, i + 20001);
                jSONObject.put("nn", strArr[i]);
                Random random = RND;
                int max = Math.max(40, (optInt - 8) + random.nextInt(17));
                jSONObject.put("lv", max);
                int i2 = 6;
                jSONObject.put("vl", random.nextInt(6));
                int nextInt = (3000 - (i * 35)) - random.nextInt(30);
                jSONObject.put("sc", Math.max(Constant.HANDLER_PAY_ECORN, nextInt));
                int i3 = 1;
                jSONObject.put("rk", Math.max(1, 5000 - nextInt));
                jSONObject.put("grk", Math.max(1, 2500 - (nextInt / 2)));
                JSONArray jSONArray2 = new JSONArray();
                int i4 = 0;
                while (i4 < i2) {
                    int[] iArr = GOD_SHIDS;
                    int i5 = i4 + 1;
                    jSONArray2.put(makeHero(-((i * 10) + i4 + i3), iArr[RND.nextInt(iArr.length)], max, (max * 90) + 3500, (max * 28) + 700, (max * 15) + 450, i5));
                    i4 = i5;
                    i2 = 6;
                    i3 = 1;
                }
                jSONObject.put("hs", jSONArray2);
                jSONArray.put(jSONObject);
                i++;
            } else {
                state.put("pkbots", jSONArray);
                saveState();
                return jSONArray;
            }
        }
    }

    private static JSONObject findPkBot(long j) throws Exception {
        JSONArray ensurePkBots = ensurePkBots();
        for (int i = 0; i < ensurePkBots.length(); i++) {
            JSONObject optJSONObject = ensurePkBots.optJSONObject(i);
            if (optJSONObject != null && optJSONObject.optLong(MonitorMessages.PROCESS_ID) == j) {
                return optJSONObject;
            }
        }
        return null;
    }

    private static void handlePk(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        if ("Pk.enterPk".equals(str) || "Pk.groupEnterPk".equals(str)) {
            ensurePkBots();
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("upi", new JSONObject(state.optJSONObject("pkif").toString()));
            jSONObject2.put("ps", ensurePkBots());
            JSONObject jSONObject3 = new JSONObject();
            state.optJSONObject("uinfo");
            jSONObject3.put("ie", 0);
            jSONObject3.put("gid", 1);
            JSONObject optJSONObject = state.optJSONObject("pkif");
            int i = GamesStatusCodes.STATUS_ACHIEVEMENT_UNLOCK_FAILURE;
            if (optJSONObject != null) {
                i = state.optJSONObject("pkif").optInt("grk", GamesStatusCodes.STATUS_ACHIEVEMENT_UNLOCK_FAILURE);
            }
            jSONObject3.put("grk", i);
            jSONObject2.put("ig", jSONObject3);
            client.sendRsp(str, 1000, obj, jSONObject2);
            return;
        }
        if ("Pk.loadPlayers".equals(str) || "Pk.loadRank".equals(str) || "Pk.attackAbleJump".equals(str)) {
            JSONObject jSONObject4 = new JSONObject();
            jSONObject4.put("ps", ensurePkBots());
            client.sendRsp(str, 1000, obj, jSONObject4);
            return;
        }
        if ("Pk.showGroup".equals(str)) {
            JSONObject jSONObject5 = new JSONObject();
            jSONObject5.put("pf", new JSONArray());
            client.sendRsp(str, 1000, obj, jSONObject5);
            return;
        }
        if ("Pk.showGroupTen".equals(str)) {
            JSONObject jSONObject6 = new JSONObject();
            jSONObject6.put("gr", jSONObject.optInt("gid", 1));
            jSONObject6.put("ps", ensurePkBots());
            client.sendRsp(str, 1000, obj, jSONObject6);
            return;
        }
        if ("Pk.showTotalTen".equals(str)) {
            JSONObject jSONObject7 = new JSONObject();
            jSONObject7.put("rn", 10);
            jSONObject7.put("ps", ensurePkBots());
            client.sendRsp(str, 1000, obj, jSONObject7);
            return;
        }
        if ("Pk.showGroupAwardLog".equals(str)) {
            JSONObject jSONObject8 = new JSONObject();
            jSONObject8.put("pg", new JSONArray());
            client.sendRsp(str, 1000, obj, jSONObject8);
            return;
        }
        if ("Pk.receiveAward".equals(str)) {
            addTool(11001, 20);
            saveState();
            JSONObject jSONObject9 = new JSONObject();
            jSONObject9.put("hls", new JSONArray());
            jSONObject9.put("eqs", new JSONArray());
            JSONArray jSONArray = new JSONArray();
            jSONArray.put(toolDrop(11001, 20));
            jSONObject9.put("tls", jSONArray);
            JSONObject jSONObject10 = new JSONObject();
            jSONObject10.put("dr", jSONObject9);
            client.sendRsp(str, 1000, obj, jSONObject10);
            return;
        }
        if ("Pk.buyPkTimes".equals(str)) {
            JSONObject optJSONObject2 = state.optJSONObject("uinfo");
            JSONObject optJSONObject3 = state.optJSONObject("pkif");
            if (optJSONObject2.optLong("gd", 0L) < 100) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            optJSONObject2.put("gd", optJSONObject2.optLong("gd", 0L) - 100);
            optJSONObject3.put("pkt", optJSONObject3.optInt("pkt", 0) + 5);
            optJSONObject3.put("bpkt", optJSONObject3.optInt("bpkt", 0) + 1);
            saveState();
            JSONObject jSONObject11 = new JSONObject();
            jSONObject11.put("upi", new JSONObject(optJSONObject3.toString()));
            client.sendRsp(str, 1000, obj, jSONObject11);
            pushUser(client);
            return;
        }
        if ("Pk.exchange".equals(str) || "Pk.batchExchange".equals(str)) {
            int max = "Pk.batchExchange".equals(str) ? Math.max(1, jSONObject.optInt("nm", 1)) : 1;
            JSONObject optJSONObject4 = state.optJSONObject("pkif");
            int i2 = max * 100;
            if (optJSONObject4.optInt("sc", 0) < i2) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            optJSONObject4.put("sc", optJSONObject4.optInt("sc", 0) - i2);
            int i3 = max * 5;
            addTool(11001, i3);
            saveState();
            JSONObject jSONObject12 = new JSONObject();
            jSONObject12.put("sc", optJSONObject4.opt("sc"));
            JSONArray jSONArray2 = new JSONArray();
            jSONArray2.put(toolDrop(11001, i3));
            jSONObject12.put("tls", jSONArray2);
            client.sendRsp(str, 1000, obj, jSONObject12);
            return;
        }
        "Pk.attackAbleJump".equals(str);
        client.sendRsp(str, 1000, obj, new JSONObject());
    }

    private static JSONObject ensureTower() throws Exception {
        JSONObject optJSONObject = state.optJSONObject("tw");
        if (optJSONObject != null) {
            return optJSONObject;
        }
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("cur", 1);
        jSONObject.put("passed", 0);
        jSONObject.put("ts", 0);
        state.put("tw", jSONObject);
        saveState();
        return jSONObject;
    }

    private static JSONArray towerFloorList() throws Exception {
        JSONObject ensureTower = ensureTower();
        int optInt = ensureTower.optInt("passed", 0);
        int optInt2 = ensureTower.optInt("cur", 1);
        JSONArray jSONArray = new JSONArray();
        int i = 1;
        while (i <= 100) {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("fl", i);
            jSONObject.put("sg", (i + 4) / 5);
            jSONObject.put("st", i <= optInt ? 1 : i == optInt2 ? 0 : -1);
            jSONObject.put("ts", 1);
            jSONArray.put(jSONObject);
            i++;
        }
        return jSONArray;
    }

    private static void handleTower(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        if ("Tower.enter".equals(str)) {
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("fls", towerFloorList());
            client.sendRsp(str, 1000, obj, jSONObject2);
            return;
        }
        if ("Tower.enterFloor".equals(str)) {
            JSONObject ensureTower = ensureTower();
            int optInt = jSONObject.optInt("fl", ensureTower.optInt("cur", 1));
            if (optInt < 1 || optInt > 100) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            if (optInt > ensureTower.optInt("cur", 1)) {
                client.sendRsp(str, 2002, obj, new JSONObject());
                return;
            }
            ensureTower.put("curfl", optInt);
            int i = ((optInt - 1) % Constant.HANDLER_PAY_ECORN) + 1;
            JSONArray jSONArray = new JSONArray();
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("mid", i);
            jSONObject3.put("fl", optInt);
            jSONObject3.put("pos", 1);
            jSONObject3.put("obt", 2);
            jSONObject3.put("psd", 1);
            jSONObject3.put("obid", 0);
            jSONArray.put(jSONObject3);
            JSONObject jSONObject4 = new JSONObject();
            jSONObject4.put("mid", i);
            jSONObject4.put("fl", optInt);
            jSONObject4.put("pos", 42);
            jSONObject4.put("obt", 3);
            jSONObject4.put("psd", 0);
            jSONObject4.put("obid", 0);
            jSONArray.put(jSONObject4);
            int[] iArr = {8, 17, 26};
            int[] iArr2 = {12, 31};
            int[] iArr3 = {11001, 11005, 11068, 30010};
            int i2 = 0;
            for (int i3 = 3; i2 < i3; i3 = 3) {
                JSONObject jSONObject5 = new JSONObject();
                jSONObject5.put("mid", i);
                jSONObject5.put("fl", optInt);
                jSONObject5.put("pos", iArr[i2] + RND.nextInt(3));
                jSONObject5.put("obt", 0);
                jSONObject5.put("psd", 0);
                jSONObject5.put("obid", (optInt * 10) + DateUtils.MILLIS_IN_MINUTE + i2);
                jSONArray.put(jSONObject5);
                i2++;
                iArr = iArr;
            }
            int i4 = 0;
            while (i4 < 2) {
                JSONObject jSONObject6 = new JSONObject();
                jSONObject6.put("mid", i);
                jSONObject6.put("fl", optInt);
                int i5 = iArr2[i4];
                Random random = RND;
                jSONObject6.put("pos", i5 + random.nextInt(3));
                jSONObject6.put("obt", 1);
                jSONObject6.put("psd", 0);
                jSONObject6.put("obid", iArr3[random.nextInt(4)]);
                jSONArray.put(jSONObject6);
                i4++;
                optInt = optInt;
            }
            state.put("twmd", jSONArray);
            saveState();
            JSONObject jSONObject7 = new JSONObject();
            jSONObject7.put("md", jSONArray);
            client.sendRsp(str, 1000, obj, jSONObject7);
            return;
        }
        if ("Tower.fight".equals(str)) {
            int optInt2 = jSONObject.optInt("fl", 1);
            if (optInt2 < 1) {
                optInt2 = 1;
            }
            int min = Math.min(20, Math.max(1, (optInt2 + 4) / 5)) - 1;
            String str2 = TOWER_BOSS_NAMES[min * 2];
            int max = Math.max(1, (TOWER_BOSS_LV[min] / 2) + optInt2);
            List<Unit> fightHeroesFrom = fightHeroesFrom(jSONObject);
            if (fightHeroesFrom.isEmpty()) {
                client.sendRsp(str, 2103, obj, new JSONObject());
                return;
            }
            ArrayList arrayList = new ArrayList();
            int i6 = (optInt2 % 2) + 2;
            int i7 = 0;
            while (i7 < i6) {
                int i8 = i7 + 1;
                arrayList.add(new Unit("d" + i8, 1, i7 == i6 + (-1) ? str2 : "塔内守卫", max + (i7 * 2), (max * TransportMediator.KEYCODE_MEDIA_RECORD) + 1200 + (i7 * 300), (max * 4) + 60, PORT));
                i7 = i8;
            }
            JSONObject simulate = simulate(fightHeroesFrom, arrayList);
            int optInt3 = simulate.optInt("rf");
            JSONObject optJSONObject = state.optJSONObject("uinfo");
            long j = optInt2;
            long j2 = (40 * j) + 400;
            long j3 = (j * 15) + 60;
            if (optInt3 == 1) {
                optJSONObject.put("co", optJSONObject.optLong("co", 0L) + j2);
                addTool(11001, (optInt2 / 10) + 1);
                int optInt4 = jSONObject.optInt("pos", 0);
                JSONArray optJSONArray = state.optJSONArray("twmd");
                if (optJSONArray != null) {
                    int i9 = 0;
                    while (i9 < optJSONArray.length()) {
                        JSONObject optJSONObject2 = optJSONArray.optJSONObject(i9);
                        JSONArray jSONArray2 = optJSONArray;
                        if (optJSONObject2 != null && optJSONObject2.optInt("pos") == optInt4) {
                            optJSONObject2.put("psd", 1);
                        }
                        i9++;
                        optJSONArray = jSONArray2;
                    }
                }
                JSONObject ensureTower2 = ensureTower();
                if (optInt2 >= ensureTower2.optInt("cur", 1) && optInt2 >= ensureTower2.optInt("passed", 0)) {
                    ensureTower2.put("passed", optInt2);
                    ensureTower2.put("cur", Math.min(100, optInt2 + 1));
                }
                saveState();
            }
            JSONObject jSONObject8 = new JSONObject();
            jSONObject8.put("hls", new JSONArray());
            jSONObject8.put("eqs", new JSONArray());
            JSONArray jSONArray3 = new JSONArray();
            jSONArray3.put(toolDrop(11001, (optInt2 / 10) + 1));
            jSONObject8.put("tls", jSONArray3);
            jSONObject8.put("co", j2);
            jSONObject8.put("exp", j3);
            jSONObject8.put("ulv", 0);
            jSONObject8.put("hp", 0);
            jSONObject8.put("pha", 0);
            jSONObject8.put("phd", 0);
            jSONObject8.put("gd", 0);
            jSONObject8.put("aco", 0);
            jSONObject8.put("aexp", 0);
            JSONObject jSONObject9 = new JSONObject();
            jSONObject9.put("tp", 3);
            jSONObject9.put("rf", optInt3);
            jSONObject9.put("rp", simulate.optJSONObject("rp").toString());
            jSONObject9.put("fid", jSONObject.optInt("fid", 0));
            jSONObject9.put("mfid", 0);
            jSONObject9.put("mefid", 0);
            jSONObject9.put("adf", 0);
            jSONObject9.put("eadf", 0);
            jSONObject9.put("bgid", 2);
            jSONObject9.put("dun", str2);
            jSONObject9.put("pkt", 0);
            jSONObject9.put("cp", 1);
            jSONObject9.put("dr", jSONObject8);
            client.sendRsp(str, 1000, obj, jSONObject9);
            pushUser(client);
            return;
        }
        if ("Tower.openBox".equals(str)) {
            int optInt5 = jSONObject.optInt(b.c, 11001);
            int optInt6 = jSONObject.optInt("pos", 0);
            int i10 = 1;
            addTool(optInt5, 1);
            JSONArray optJSONArray2 = state.optJSONArray("twmd");
            if (optJSONArray2 != null) {
                int i11 = 0;
                while (i11 < optJSONArray2.length()) {
                    JSONObject optJSONObject3 = optJSONArray2.optJSONObject(i11);
                    if (optJSONObject3 != null && optJSONObject3.optInt("pos") == optInt6) {
                        optJSONObject3.put("psd", i10);
                    }
                    i11++;
                    i10 = 1;
                }
            }
            saveState();
            JSONObject jSONObject10 = new JSONObject();
            jSONObject10.put(b.c, optInt5);
            client.sendRsp(str, 1000, obj, jSONObject10);
            return;
        }
        if ("Tower.reset".equals(str)) {
            JSONObject ensureTower3 = ensureTower();
            ensureTower3.put("cur", 1);
            ensureTower3.put("passed", 0);
            saveState();
            JSONObject jSONObject11 = new JSONObject();
            jSONObject11.put("fls", towerFloorList());
            client.sendRsp(str, 1000, obj, jSONObject11);
            return;
        }
        client.sendRsp(str, 1000, obj, new JSONObject());
    }

    private static JSONObject ensureBoss() throws Exception {
        JSONObject optJSONObject = state.optJSONObject("boss");
        if (optJSONObject != null) {
            return optJSONObject;
        }
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("fid", 50001);
        jSONObject.put("ts", 0);
        jSONObject.put("mt", 3);
        jSONObject.put("cd", 0);
        jSONObject.put("bdt", now() + DateUtils.MILLIS_PER_HOUR);
        state.put("boss", jSONObject);
        saveState();
        return jSONObject;
    }

    private static JSONArray bossBotHeroes(int i, int i2) throws Exception {
        JSONArray jSONArray = new JSONArray();
        int i3 = 0;
        while (i3 < i) {
            int[] iArr = GOD_SHIDS;
            i3++;
            jSONArray.put(makeHero(-(i3 + 300), iArr[RND.nextInt(iArr.length)], i2, (i2 * 90) + 3500, (i2 * 28) + 700, (i2 * 15) + 450, i3));
        }
        return jSONArray;
    }

    private static JSONObject teamMember(long j, String str, int i, JSONArray jSONArray, boolean z) throws Exception {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put(b.c, "team_" + j);
        jSONObject.put("ic", z ? 1 : 0);
        jSONObject.put(MonitorMessages.PROCESS_ID, j);
        jSONObject.put("un", str);
        jSONObject.put("ul", i);
        jSONObject.put("po", 0);
        jSONObject.put("hls", jSONArray);
        return jSONObject;
    }

    private static JSONArray myFightHeroes() throws Exception {
        JSONArray optJSONArray = state.optJSONArray("hls");
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < optJSONArray.length(); i++) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i);
            if (optJSONObject != null && optJSONObject.optInt("pos", 0) > 0) {
                jSONArray.put(optJSONObject);
            }
        }
        return jSONArray;
    }

    private static void handleBoss(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        JSONObject ensureBoss = ensureBoss();
        int optInt = state.optJSONObject("uinfo").optInt("lv", 80);
        if ("Boss.getUserBoss".equals(str)) {
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("ex", 2);
            JSONArray jSONArray = new JSONArray();
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("fid", ensureBoss.optInt("fid", 50001));
            jSONObject3.put("ts", ensureBoss.optInt("ts", 0));
            jSONObject3.put("mt", ensureBoss.optInt("mt", 3));
            jSONObject3.put("cd", 0);
            jSONObject3.put("bdt", ensureBoss.optLong("bdt", now() + DateUtils.MILLIS_PER_HOUR));
            jSONArray.put(jSONObject3);
            jSONObject2.put("ubis", jSONArray);
            client.sendRsp(str, 1000, obj, jSONObject2);
            return;
        }
        if ("Boss.getTeams".equals(str)) {
            JSONArray jSONArray2 = new JSONArray();
            for (int i = 0; i < 3; i++) {
                JSONObject jSONObject4 = new JSONObject();
                jSONObject4.put(b.c, "botteam_" + i);
                jSONObject4.put("cn", BOT_NAMES[i + 4]);
                int i2 = (optInt - 5) + i;
                jSONObject4.put("cl", i2);
                jSONObject4.put("cp", (i * 5000) + 30000);
                jSONObject4.put("mn", RND.nextInt(3) + 1);
                jSONObject4.put("mmn", 4);
                jSONObject4.put("cid", i + 20010);
                jSONObject4.put("hrl", bossBotHeroes(3, i2));
                jSONArray2.put(jSONObject4);
            }
            JSONObject jSONObject5 = new JSONObject();
            jSONObject5.put("bts", jSONArray2);
            client.sendRsp(str, 1000, obj, jSONObject5);
            return;
        }
        if ("Boss.createTeam".equals(str) || "Boss.quickStart".equals(str) || "Boss.joinTeam".equals(str)) {
            JSONArray jSONArray3 = new JSONArray();
            jSONArray3.put(teamMember(10001L, "单机GM", optInt, myFightHeroes(), true));
            if (!"Boss.createTeam".equals(str)) {
                String[] strArr = BOT_NAMES;
                int i3 = optInt - 3;
                jSONArray3.put(teamMember(20010L, strArr[4], i3, bossBotHeroes(6, i3), false));
                int i4 = optInt - 5;
                jSONArray3.put(teamMember(20011L, strArr[5], i4, bossBotHeroes(6, i4), false));
            }
            JSONObject jSONObject6 = new JSONObject();
            jSONObject6.put("bs", jSONArray3);
            client.sendRsp(str, 1000, obj, jSONObject6);
            return;
        }
        if ("Boss.challengeBoss".equals(str)) {
            client.sendRsp(str, 1000, obj, new JSONObject());
            pushBossFightResult(client, ensureBoss, optInt);
        } else {
            client.sendRsp(str, 1000, obj, new JSONObject());
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:18:0x0145 A[Catch: all -> 0x0286, TryCatch #0 {all -> 0x0286, blocks: (B:3:0x000c, B:4:0x003c, B:7:0x0050, B:9:0x00a7, B:12:0x00c3, B:14:0x0129, B:18:0x0145, B:19:0x0157, B:21:0x015d, B:23:0x01c1, B:27:0x0252, B:28:0x01dc, B:31:0x026b, B:33:0x027a, B:35:0x027e), top: B:2:0x000c }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static void pushBossFightResult(com.single.gm.LocalServer.Client r37, org.json.JSONObject r38, int r39) {
        /*
            Method dump skipped, instructions count: 655
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.single.gm.LocalServer.pushBossFightResult(com.single.gm.LocalServer$Client, org.json.JSONObject, int):void");
    }

    private static JSONObject bossDrop(int i) throws Exception {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("hls", new JSONArray());
        jSONObject.put("eqs", new JSONArray());
        jSONObject.put("tls", new JSONArray());
        jSONObject.put("co", i == 1 ? 13000 : GamesStatusCodes.STATUS_ACHIEVEMENT_UNLOCK_FAILURE);
        jSONObject.put("exp", 0);
        jSONObject.put("rk", 0);
        jSONObject.put("eb", 0);
        jSONObject.put("hb", 0);
        jSONObject.put("sc", 0);
        jSONObject.put("aco", i == 1 ? 3900 : 0);
        jSONObject.put("aexp", 0);
        jSONObject.put("ulv", 0);
        jSONObject.put("hp", 0);
        jSONObject.put("pha", 0);
        jSONObject.put("phd", 0);
        jSONObject.put("gd", 0);
        return jSONObject;
    }

    private static JSONObject ensureWar() throws Exception {
        JSONObject optJSONObject = state.optJSONObject("war");
        if (optJSONObject != null) {
            return optJSONObject;
        }
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("cid", 0);
        jSONObject.put("mdn", 0);
        jSONObject.put("man", 0);
        jSONObject.put("inm", 0);
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("11", 1);
        jSONObject2.put("15", 4);
        jSONObject2.put("33", 4);
        jSONObject2.put("51", 2);
        jSONObject2.put("55", 3);
        jSONObject.put("cities", jSONObject2);
        jSONObject.put("drew", new JSONObject());
        state.put("war", jSONObject);
        saveState();
        return jSONObject;
    }

    private static JSONArray warCityList() throws Exception {
        JSONObject optJSONObject = ensureWar().optJSONObject("cities");
        JSONArray jSONArray = new JSONArray();
        for (String str : WAR_CITY_IDS) {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("po", str);
            jSONObject.put("cid", optJSONObject.optInt(str, 0));
            jSONObject.put("pn", RND.nextInt(4) + 1);
            jSONArray.put(jSONObject);
        }
        return jSONArray;
    }

    private static JSONObject warUws() throws Exception {
        JSONObject ensureWar = ensureWar();
        int optInt = ensureWar.optInt("cid", 0);
        if (optInt <= 0) {
            return null;
        }
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("po", optInt == 1 ? "11" : optInt == 2 ? "51" : optInt == 3 ? "55" : "15");
        jSONObject.put("cid", optInt);
        jSONObject.put("mdn", ensureWar.optInt("mdn", 0));
        jSONObject.put("man", ensureWar.optInt("man", 0));
        jSONObject.put("icd", 0);
        jSONObject.put("acd", 0);
        jSONObject.put("lcd", 0);
        jSONObject.put("dcd", 0);
        jSONObject.put("inm", ensureWar.optInt("inm", 0));
        return jSONObject;
    }

    private static void handleWar(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int i;
        if ("War.enter".equals(str)) {
            long now = now();
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("stm", now - DateUtils.MILLIS_PER_HOUR);
            jSONObject2.put("etm", now + DateUtils.MILLIS_PER_HOUR);
            jSONObject2.put("hl", new JSONArray());
            JSONObject warUws = warUws();
            if (warUws != null) {
                jSONObject2.put("uws", warUws);
            }
            jSONObject2.put("cl", warCityList());
            jSONObject2.put("pcl", new JSONArray());
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("wb", jSONObject2);
            client.sendRsp(str, 1000, obj, jSONObject3);
            return;
        }
        int i2 = 1;
        if ("War.choose".equals(str)) {
            int optInt = jSONObject.optInt("cid", 1);
            if (optInt >= 1 && optInt <= 4) {
                i2 = optInt;
            }
            JSONObject ensureWar = ensureWar();
            ensureWar.put("cid", i2);
            ensureWar.put("mdn", 0);
            ensureWar.put("man", 0);
            ensureWar.put("inm", 0);
            saveState();
            JSONObject jSONObject4 = new JSONObject();
            jSONObject4.put("rf", 1000);
            jSONObject4.put("hl", new JSONArray());
            JSONObject jSONObject5 = new JSONObject();
            jSONObject5.put("crb", jSONObject4);
            client.sendRsp(str, 1000, obj, jSONObject5);
            return;
        }
        String str2 = "eqs";
        if ("War.attackCity".equals(str)) {
            String optString = jSONObject.optString("po", "12");
            JSONObject ensureWar2 = ensureWar();
            int optInt2 = ensureWar2.optInt("cid", 1);
            JSONObject optJSONObject = ensureWar2.optJSONObject("cities");
            int optInt3 = optJSONObject.optInt(optString, 0);
            if (optString != null && optString.length() != 0 && !"11".equals(optString) && !"15".equals(optString) && !"33".equals(optString) && !"51".equals(optString)) {
                "55".equals(optString);
            }
            int optInt4 = state.optJSONObject("uinfo").optInt("lv", 80);
            List<Unit> myLineupUnits = myLineupUnits();
            if (myLineupUnits.isEmpty()) {
                client.sendRsp(str, 2103, obj, new JSONObject());
                return;
            }
            ArrayList arrayList = new ArrayList();
            String str3 = (optInt3 > 0 ? COUNTRY_NAMES[optInt3] : "中立") + "守军";
            int i3 = 0;
            while (i3 < 2) {
                int i4 = optInt3;
                int i5 = i3 + 1;
                arrayList.add(new Unit("d" + i5, 1, str3, (optInt4 - 3) + i3, (optInt4 * 100) + 4000, (optInt4 * 20) + 500, PORT));
                i3 = i5;
                str2 = str2;
                optInt3 = i4;
            }
            String str4 = str2;
            int i6 = optInt3;
            JSONObject simulate = simulate(myLineupUnits, arrayList);
            int optInt5 = simulate.optInt("rf");
            long j = optInt5 == 1 ? ToolTipPopup.DEFAULT_POPUP_DISPLAY_TIME : 1500L;
            JSONObject optJSONObject2 = state.optJSONObject("uinfo");
            optJSONObject2.put("co", optJSONObject2.optLong("co", 0L) + j);
            if (optInt5 == 1) {
                optJSONObject.put(optString, optInt2);
                ensureWar2.put("man", ensureWar2.optInt("man", 0) + 1);
                i = 1;
            } else {
                i = 0;
            }
            saveState();
            JSONObject jSONObject6 = new JSONObject();
            jSONObject6.put("hls", new JSONArray());
            jSONObject6.put(str4, new JSONArray());
            jSONObject6.put("tls", new JSONArray());
            jSONObject6.put("co", j);
            jSONObject6.put("exp", 300);
            jSONObject6.put("ulv", 0);
            jSONObject6.put("hp", 0);
            jSONObject6.put("pha", 0);
            jSONObject6.put("phd", 0);
            jSONObject6.put("gd", 0);
            jSONObject6.put("aco", 0);
            jSONObject6.put("aexp", 0);
            JSONObject jSONObject7 = new JSONObject();
            jSONObject7.put("st", 2);
            jSONObject7.put("tp", 5);
            jSONObject7.put("rf", optInt5);
            jSONObject7.put("rp", simulate.optJSONObject("rp").toString());
            jSONObject7.put("fid", 0);
            jSONObject7.put("mfid", 0);
            jSONObject7.put("mefid", 0);
            jSONObject7.put("adf", 0);
            jSONObject7.put("eadf", 0);
            jSONObject7.put("bgid", 3);
            jSONObject7.put("dun", str3);
            jSONObject7.put("aun", "单机GM");
            jSONObject7.put("auid", GamesActivityResultCodes.RESULT_RECONNECT_REQUIRED);
            jSONObject7.put("duid", 0);
            jSONObject7.put("acid", optInt2);
            jSONObject7.put("dcid", i6);
            jSONObject7.put("occ", i);
            jSONObject7.put("dpo", 0);
            jSONObject7.put("isc", 1);
            jSONObject7.put("pkt", 0);
            jSONObject7.put("cp", 1);
            jSONObject7.put("dr", jSONObject6);
            Object warUws2 = warUws();
            if (warUws2 != null) {
                jSONObject7.put("uws", warUws2);
            }
            client.sendRsp(str, 1000, obj, jSONObject7);
            pushUser(client);
            return;
        }
        if ("War.look".equals(str)) {
            JSONObject jSONObject8 = new JSONObject();
            jSONObject8.put("cl", warCityList());
            client.sendRsp(str, 1000, obj, jSONObject8);
            return;
        }
        if ("War.getCDAndAttackNum".equals(str)) {
            Object warUws3 = warUws();
            JSONObject jSONObject9 = new JSONObject();
            if (warUws3 == null) {
                warUws3 = new JSONObject();
            }
            jSONObject9.put("wab", warUws3);
            client.sendRsp(str, 1000, obj, jSONObject9);
            return;
        }
        if ("War.drawStay".equals(str)) {
            JSONObject ensureWar3 = ensureWar();
            String optString2 = jSONObject.optString("po", "");
            JSONObject optJSONObject3 = ensureWar3.optJSONObject("drew");
            if (optJSONObject3.optInt(optString2, 0) == 1) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            optJSONObject3.put(optString2, 1);
            addTool(11001, 5);
            saveState();
            JSONObject jSONObject10 = new JSONObject();
            jSONObject10.put("hls", new JSONArray());
            jSONObject10.put("eqs", new JSONArray());
            JSONArray jSONArray = new JSONArray();
            jSONArray.put(toolDrop(11001, 5));
            jSONObject10.put("tls", jSONArray);
            JSONObject jSONObject11 = new JSONObject();
            jSONObject11.put("dr", jSONObject10);
            client.sendRsp(str, 1000, obj, jSONObject11);
            return;
        }
        if ("War.inspire".equals(str)) {
            JSONObject ensureWar4 = ensureWar();
            ensureWar4.put("inm", Math.min(10, ensureWar4.optInt("inm", 0) + 1));
            saveState();
            JSONObject jSONObject12 = new JSONObject();
            jSONObject12.put("inm", ensureWar4.opt("inm"));
            jSONObject12.put("icd", 0);
            client.sendRsp(str, 1000, obj, jSONObject12);
            return;
        }
        client.sendRsp(str, 1000, obj, new JSONObject());
    }

    private static List<Unit> myLineupUnits() throws Exception {
        ArrayList arrayList = new ArrayList();
        JSONArray myFightHeroes = myFightHeroes();
        int i = 0;
        while (i < myFightHeroes.length()) {
            JSONObject optJSONObject = myFightHeroes.optJSONObject(i);
            JSONObject staticHero = staticHero(optJSONObject.optInt("shid"));
            i++;
            arrayList.add(new Unit("a" + i, optJSONObject.optInt("shid"), staticHero.optString("heroName", "武将"), optJSONObject.optInt("lv", 1), optJSONObject.optInt("hp", GamesStatusCodes.STATUS_MULTIPLAYER_ERROR_CREATION_NOT_ALLOWED), optJSONObject.optInt("pha", 900), staticHero.optInt("plan", PORT)));
        }
        return arrayList;
    }

    private static JSONArray factionListJson() throws Exception {
        JSONArray jSONArray = new JSONArray();
        for (String[] strArr : FACTION_PRESETS) {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("fid", Integer.parseInt(strArr[0]));
            jSONObject.put("fn", strArr[1]);
            jSONObject.put("fm", strArr[2]);
            jSONObject.put("fnt", strArr[3]);
            jSONObject.put("mn", RND.nextInt(10) + 8);
            jSONObject.put("ml", 20);
            jSONObject.put("fids", "1");
            jSONObject.put("fmid", (Integer.parseInt(strArr[0]) * 100) + 1);
            jSONArray.put(jSONObject);
        }
        return jSONArray;
    }

    private static JSONArray factionBotMembers() throws Exception {
        JSONArray jSONArray = new JSONArray();
        int optInt = state.optJSONObject("uinfo").optInt("lv", 80);
        int i = 0;
        while (i < 5) {
            JSONObject jSONObject = new JSONObject();
            String[] strArr = BOT_NAMES;
            jSONObject.put("un", strArr[(i + 2) % strArr.length]);
            Random random = RND;
            jSONObject.put("lv", (optInt - 5) + random.nextInt(11));
            jSONObject.put(MonitorMessages.PROCESS_ID, i + 30001);
            jSONObject.put("rk", i == 0 ? 1 : 0);
            jSONObject.put("vl", random.nextInt(5));
            jSONArray.put(jSONObject);
            i++;
        }
        return jSONArray;
    }

    private static JSONArray exchangeListJson() throws Exception {
        JSONArray jSONArray = new JSONArray();
        for (Object[] objArr : EXCHANGE_PRESETS) {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put(com.apserver.fox.data.Constant.KEY_ID, (Integer) objArr[0]);
            jSONObject.put("ts", (Integer) objArr[1]);
            JSONArray jSONArray2 = new JSONArray();
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("tt", 1001);
            jSONObject2.put(b.c, (Integer) objArr[2]);
            jSONObject2.put("cnt", (Integer) objArr[3]);
            jSONArray2.put(jSONObject2);
            JSONArray jSONArray3 = new JSONArray();
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("tt", 1001);
            jSONObject3.put(b.c, (Integer) objArr[4]);
            jSONObject3.put("cnt", (Integer) objArr[5]);
            jSONArray3.put(jSONObject3);
            jSONObject.put("prit", jSONArray2);
            jSONObject.put("ptit", jSONArray3);
            jSONArray.put(jSONObject);
        }
        return jSONArray;
    }

    private static JSONArray buildAcl() {
        JSONArray jSONArray = new JSONArray();
        String[][] strArr = {new String[]{"1", "吃包子领体力", "每日可花费银币蒸包子，恢复大量体力"}, new String[]{"2", "每日签到", "每日签到领好礼，坚持签到奖励更丰厚"}, new String[]{"4", "超值礼包", "元宝礼包限时特价，助主公一臂之力"}, new String[]{"6", "活动关卡", "活跃度任务与进度奖励，材料武将两不误"}, new String[]{"7", "兑换商店", "用武魂材料兑换更高品质武魂与稀有道具"}};
        for (int i = 0; i < 5; i++) {
            try {
                String[] strArr2 = strArr[i];
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("tp", Integer.parseInt(strArr2[0]));
                jSONObject.put("tt", strArr2[1]);
                jSONObject.put("desc", strArr2[2]);
                jSONArray.put(jSONObject);
            } catch (Throwable unused) {
            }
        }
        return jSONArray;
    }

    private static void handleActivity(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        if ("Activity.getDisplayAcitvity".equals(str)) {
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("acl", buildAcl());
            client.sendRsp(str, 1000, obj, jSONObject2);
            return;
        }
        if ("Activity.getActivityTaskList".equals(str)) {
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("atls", new JSONArray());
            jSONObject3.put("rwls", new JSONArray());
            jSONObject3.put("pt", 0);
            client.sendRsp(str, 1000, obj, jSONObject3);
            return;
        }
        if ("Activity.getUserOncePayRewards".equals(str) || "Activity.getUserTotalPayRewards".equals(str)) {
            JSONObject jSONObject4 = new JSONObject();
            jSONObject4.put("uprl", new JSONArray());
            client.sendRsp(str, 1000, obj, jSONObject4);
            return;
        }
        if ("Activity.toolExchangeCount".equals(str)) {
            JSONObject jSONObject5 = new JSONObject();
            jSONObject5.put("ecl", exchangeListJson());
            JSONArray jSONArray = new JSONArray();
            JSONObject optJSONObject = state.optJSONObject("extc");
            if (optJSONObject != null) {
                Iterator<String> keys = optJSONObject.keys();
                while (keys.hasNext()) {
                    String next = keys.next();
                    JSONObject jSONObject6 = new JSONObject();
                    jSONObject6.put("uextId", Integer.parseInt(next));
                    jSONObject6.put("ut", optJSONObject.optInt(next, 0));
                    jSONObject6.put("st", 3);
                    jSONArray.put(jSONObject6);
                }
            }
            jSONObject5.put("extc", jSONArray);
            client.sendRsp(str, 1000, obj, jSONObject5);
            return;
        }
        if ("Activity.toolExchange".equals(str)) {
            int optInt = jSONObject.optInt("toolExchangeId", 0);
            Object[] objArr = null;
            Object[][] objArr2 = EXCHANGE_PRESETS;
            int length = objArr2.length;
            int i = 0;
            while (true) {
                if (i >= length) {
                    break;
                }
                Object[] objArr3 = objArr2[i];
                if (((Integer) objArr3[0]).intValue() == optInt) {
                    objArr = objArr3;
                    break;
                }
                i++;
            }
            if (objArr == null) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            int intValue = ((Integer) objArr[2]).intValue();
            int intValue2 = ((Integer) objArr[3]).intValue();
            int intValue3 = ((Integer) objArr[4]).intValue();
            int intValue4 = ((Integer) objArr[5]).intValue();
            JSONObject optJSONObject2 = state.optJSONObject("extc");
            if ((optJSONObject2 == null ? 0 : optJSONObject2.optInt(String.valueOf(optInt), 0)) >= ((Integer) objArr[1]).intValue()) {
                client.sendRsp(str, 2103, obj, new JSONObject());
                return;
            }
            if (toolCount(intValue) < intValue2) {
                client.sendRsp(str, 2002, obj, new JSONObject());
                return;
            }
            removeTool(intValue, intValue2);
            addTool(intValue3, intValue4);
            JSONObject optJSONObject3 = state.optJSONObject("extc");
            if (optJSONObject3 == null) {
                optJSONObject3 = new JSONObject();
                state.put("extc", optJSONObject3);
            }
            optJSONObject3.put(String.valueOf(optInt), optJSONObject3.optInt(String.valueOf(optInt), 0) + 1);
            saveState();
            JSONArray jSONArray2 = new JSONArray();
            jSONArray2.put(toolDrop(intValue3, intValue4));
            JSONObject jSONObject7 = new JSONObject();
            jSONObject7.put("hls", new JSONArray());
            jSONObject7.put("eqs", new JSONArray());
            jSONObject7.put("tls", jSONArray2);
            JSONArray jSONArray3 = new JSONArray();
            JSONObject jSONObject8 = toolDrop(intValue, intValue2);
            jSONObject8.put("num", intValue2);
            jSONArray3.put(jSONObject8);
            JSONObject jSONObject9 = new JSONObject();
            jSONObject9.put("hls", new JSONArray());
            jSONObject9.put("eqs", new JSONArray());
            jSONObject9.put("tls", jSONArray3);
            JSONObject jSONObject10 = new JSONObject();
            jSONObject10.put("tr", jSONObject7);
            jSONObject10.put("te", jSONObject9);
            client.sendRsp(str, 1000, obj, jSONObject10);
            pushUser(client);
            return;
        }
        if ("Activity.receiveActivityReward".equals(str)) {
            client.sendRsp(str, 1000, obj, new JSONObject());
        } else {
            client.sendRsp(str, 2001, obj, new JSONObject());
        }
    }

    private static void handleFaction(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        String str2;
        String str3;
        JSONObject optJSONObject = state.optJSONObject("faction");
        if ("Faction.enterFaction".equals(str)) {
            JSONObject jSONObject2 = new JSONObject();
            if (optJSONObject != null) {
                jSONObject2.put("fi", new JSONObject(optJSONObject.toString()));
                jSONObject2.put("mls", factionBotMembers());
                jSONObject2.put("als", new JSONArray());
            }
            client.sendRsp(str, 1000, obj, jSONObject2);
            return;
        }
        if ("Faction.getFactionListByPage".equals(str)) {
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("fls", factionListJson());
            client.sendRsp(str, 1000, obj, jSONObject3);
            return;
        }
        String str4 = "";
        if ("Faction.applyForFaction".equals(str)) {
            int optInt = jSONObject.optInt("fid", 0);
            String[][] strArr = FACTION_PRESETS;
            int length = strArr.length;
            int i = 0;
            while (true) {
                if (i >= length) {
                    str2 = "";
                    str3 = str2;
                    break;
                }
                String[] strArr2 = strArr[i];
                if (Integer.parseInt(strArr2[0]) == optInt) {
                    str4 = strArr2[1];
                    str2 = strArr2[2];
                    str3 = strArr2[3];
                    break;
                }
                i++;
            }
            if (str4.length() == 0) {
                client.sendRsp(str, 2001, obj, new JSONObject());
                return;
            }
            state.put("faction", makeMyFaction(optInt, str4, str2, str3));
            state.optJSONObject("uinfo").put("fid", optInt);
            saveState();
            client.sendRsp(str, 1000, obj, new JSONObject());
            pushUser(client);
            return;
        }
        if ("Faction.createFaction".equals(str)) {
            String optString = jSONObject.optString("fn", "我的帮派");
            state.put("faction", makeMyFaction(999, optString, "单机GM", "欢迎加入" + optString + "！"));
            state.optJSONObject("uinfo").put("fid", 999);
            saveState();
            client.sendRsp(str, 1000, obj, new JSONObject());
            pushUser(client);
            return;
        }
        if (optJSONObject == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        if ("Faction.quitFaction".equals(str)) {
            state.remove("faction");
            state.optJSONObject("uinfo").put("fid", 0);
            saveState();
            client.sendRsp(str, 1000, obj, new JSONObject());
            pushUser(client);
            return;
        }
        if ("Faction.saveFactionNotice".equals(str)) {
            optJSONObject.put("fnt", jSONObject.optString("fnt", optJSONObject.optString("fnt", "")));
            saveState();
            client.sendRsp(str, 1000, obj, new JSONObject());
        } else if ("Faction.kickFaction".equals(str)) {
            client.sendRsp(str, 1000, obj, new JSONObject());
        } else if ("Faction.approveAddFaction".equals(str)) {
            client.sendRsp(str, 1000, obj, new JSONObject());
        } else {
            client.sendRsp(str, 1000, obj, new JSONObject());
        }
    }

    private static JSONObject makeMyFaction(int i, String str, String str2, String str3) throws Exception {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("fid", i);
        jSONObject.put("fn", str);
        jSONObject.put("fm", str2);
        jSONObject.put("fnt", str3);
        jSONObject.put("mn", 6);
        jSONObject.put("ml", 20);
        jSONObject.put("fids", "1");
        jSONObject.put("fmid", GamesActivityResultCodes.RESULT_RECONNECT_REQUIRED);
        return jSONObject;
    }

    private static class Unit {
        int atk;
        int lv;
        int maxhp;
        String name;
        String pos;
        int shid;
        int skill;

        Unit(String str, int i, String str2, int i2, int i3, int i4, int i5) {
            this.pos = str;
            this.shid = i;
            this.name = str2;
            this.lv = i2;
            this.maxhp = i3;
            this.atk = i4;
            this.skill = i5;
        }
    }

    private static int nextNormalFid(int i) {
        int i2 = i / 100;
        if (i % 100 < 12) {
            return i + 1;
        }
        if (i2 < 70) {
            return ((i2 + 1) * 100) + 1;
        }
        return 7012;
    }

    private static int nextEliteFid(int i) {
        int i2 = i - 20000;
        int i3 = i2 / 100;
        return i2 % 100 < 12 ? i + 1 : i3 < 70 ? ((i3 + 1) * 100) + 20000 + 1 : ELITE_LAST_FID;
    }

    private static JSONObject dropRandomEquip() throws Exception {
        JSONObject makeEquip = makeEquip(findFreeUeid(), (int) (Math.random() * EQUIP_IDS.length));
        JSONArray optJSONArray = state.optJSONArray("eqs");
        if (optJSONArray == null) {
            optJSONArray = new JSONArray();
            state.put("eqs", optJSONArray);
        }
        optJSONArray.put(makeEquip);
        return makeEquip;
    }

    private static List<Integer> assaultableForces(int i) throws Exception {
        int optInt;
        ArrayList arrayList = new ArrayList();
        JSONObject optJSONObject = STATIC.optJSONObject("forces");
        if (optJSONObject == null) {
            return arrayList;
        }
        int optInt2 = state.optInt("efid", 0);
        JSONObject optJSONObject2 = state.optJSONObject("force_times");
        if (optJSONObject2 == null) {
            optJSONObject2 = new JSONObject();
            state.put("force_times", optJSONObject2);
        }
        Iterator<String> keys = optJSONObject.keys();
        while (keys.hasNext()) {
            JSONObject optJSONObject3 = optJSONObject.optJSONObject(keys.next());
            if (optJSONObject3 != null && optJSONObject3.optInt("sceneId", 0) == i && (optInt = optJSONObject3.optInt("forcesId", 0)) > 0 && optInt <= optInt2 && optJSONObject2.optInt(String.valueOf(optInt), 0) < optJSONObject3.optInt("timesLimit", 1)) {
                arrayList.add(Integer.valueOf(optInt));
            }
        }
        Collections.sort(arrayList);
        return arrayList;
    }

    private static void handleSceneAssault(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        int optInt = jSONObject.optInt(AlixDefine.SID, 0);
        JSONObject optJSONObject = STATIC.optJSONObject("scenes");
        JSONObject optJSONObject2 = optJSONObject == null ? null : optJSONObject.optJSONObject(String.valueOf(optInt));
        if (optJSONObject2 == null || optJSONObject2.optInt("sceneType", 0) != 2) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        List<Integer> assaultableForces = assaultableForces(optInt);
        if (assaultableForces.isEmpty()) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        JSONObject optJSONObject3 = state.optJSONObject("force_times");
        if (optJSONObject3 == null) {
            optJSONObject3 = new JSONObject();
            state.put("force_times", optJSONObject3);
        }
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < assaultableForces.size(); i++) {
            int intValue = assaultableForces.get(i).intValue();
            JSONObject staticForce = staticForce(intValue);
            optJSONObject3.put(String.valueOf(intValue), staticForce != null ? staticForce.optInt("timesLimit", 1) : 1);
            if (jSONArray.length() < 4 && Math.random() < 0.6d) {
                jSONArray.put(dropRandomEquip());
            }
        }
        JSONObject optJSONObject4 = state.optJSONObject("uinfo");
        long size = assaultableForces.size() * 200;
        optJSONObject4.put("co", optJSONObject4.optLong("co", 0L) + size);
        saveState();
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("hls", new JSONArray());
        jSONObject2.put("eqs", jSONArray);
        JSONArray jSONArray2 = new JSONArray();
        JSONObject jSONObject3 = new JSONObject();
        jSONObject3.put("tt", 1001);
        jSONObject3.put(b.c, 11001);
        jSONObject3.put("cnt", assaultableForces.size());
        jSONArray2.put(jSONObject3);
        jSONObject2.put("tls", jSONArray2);
        jSONObject2.put("co", size);
        jSONObject2.put("exp", assaultableForces.size() * 50);
        jSONObject2.put("ulv", 0);
        jSONObject2.put("hp", 0);
        jSONObject2.put("pha", 0);
        jSONObject2.put("phd", 0);
        jSONObject2.put("gd", 0);
        jSONObject2.put("aco", 0);
        jSONObject2.put("aexp", 0);
        JSONObject jSONObject4 = new JSONObject();
        jSONObject4.put("dr", jSONObject2);
        client.sendRsp(str, 1000, obj, jSONObject4);
        pushUser(client);
    }

    private static List<Unit> fightHeroesFrom(JSONObject jSONObject) throws Exception {
        JSONObject heroByUhid;
        ArrayList arrayList = new ArrayList();
        for (int i = 1; i <= 6; i++) {
            long optLong = jSONObject.optLong("p" + i, 0L);
            if (optLong > 0 && (heroByUhid = heroByUhid(optLong)) != null) {
                JSONObject staticHero = staticHero(heroByUhid.optInt("shid"));
                arrayList.add(new Unit("a" + i, heroByUhid.optInt("shid"), staticHero.optString("heroName", "武将"), heroByUhid.optInt("lv", 1), heroByUhid.optInt("hp", GamesStatusCodes.STATUS_MULTIPLAYER_ERROR_CREATION_NOT_ALLOWED), heroByUhid.optInt("pha", 900), staticHero.optInt("plan", PORT)));
            }
        }
        return arrayList;
    }

    private static JSONObject simulate(List<Unit> list, List<Unit> list2) throws Exception {
        JSONArray jSONArray;
        int i;
        JSONArray jSONArray2;
        int i2;
        JSONArray jSONArray3 = new JSONArray();
        int i3 = 0;
        for (int i4 = 0; i4 < list.size(); i4++) {
            Unit unit = list.get(i4);
            JSONArray jSONArray4 = new JSONArray();
            jSONArray4.put(unit.shid);
            jSONArray4.put(unit.name);
            jSONArray4.put(unit.lv);
            jSONArray4.put(0);
            jSONArray4.put(0);
            jSONArray4.put(unit.maxhp);
            jSONArray4.put(unit.maxhp);
            jSONArray4.put(0);
            jSONArray4.put(unit.skill);
            jSONArray4.put(unit.pos);
            jSONArray4.put(0);
            jSONArray4.put(1);
            jSONArray3.put(jSONArray4);
        }
        JSONArray jSONArray5 = new JSONArray();
        for (int i5 = 0; i5 < list2.size(); i5++) {
            Unit unit2 = list2.get(i5);
            JSONArray jSONArray6 = new JSONArray();
            jSONArray6.put(unit2.shid);
            jSONArray6.put(unit2.name);
            jSONArray6.put(unit2.lv);
            jSONArray6.put(0);
            jSONArray6.put(0);
            jSONArray6.put(unit2.maxhp);
            jSONArray6.put(unit2.maxhp);
            jSONArray6.put(0);
            jSONArray6.put(unit2.skill);
            jSONArray6.put(unit2.pos);
            jSONArray6.put(0);
            jSONArray6.put(5);
            jSONArray5.put(jSONArray6);
        }
        int size = list.size();
        int[] iArr = new int[size];
        int size2 = list2.size();
        int[] iArr2 = new int[size2];
        for (int i6 = 0; i6 < list.size(); i6++) {
            iArr[i6] = list.get(i6).maxhp;
        }
        for (int i7 = 0; i7 < list2.size(); i7++) {
            iArr2[i7] = list2.get(i7).maxhp;
        }
        int[] iArr3 = new int[list.size()];
        int[] iArr4 = new int[list2.size()];
        JSONArray jSONArray7 = new JSONArray();
        int i8 = 0;
        while (i8 < 30) {
            boolean z = false;
            for (int i9 = 0; i9 < size; i9++) {
                if (iArr[i9] > 0) {
                    z = true;
                }
            }
            boolean z2 = false;
            for (int i10 = 0; i10 < size2; i10++) {
                if (iArr2[i10] > 0) {
                    z2 = true;
                }
            }
            if (!z || !z2) {
                break;
            }
            int i11 = i8 + 1;
            JSONArray jSONArray8 = new JSONArray();
            jSONArray8.put(new JSONArray().put(i3).put(i3).put(i3));
            jSONArray8.put(new JSONArray().put(i3).put(i3).put(i3).put(i3));
            jSONArray8.put(new JSONArray());
            jSONArray8.put(new JSONObject());
            jSONArray7.put(jSONArray8);
            int i12 = 0;
            while (i12 < list.size()) {
                if (iArr[i12] <= 0) {
                    jSONArray2 = jSONArray3;
                    jSONArray = jSONArray5;
                    i2 = size2;
                    i = i11;
                } else {
                    int i13 = 0;
                    while (true) {
                        if (i13 >= size2) {
                            i13 = -1;
                            break;
                        }
                        if (iArr2[i13] > 0) {
                            break;
                        }
                        i13++;
                    }
                    if (i13 < 0) {
                        break;
                    }
                    Unit unit3 = list.get(i12);
                    jSONArray = jSONArray5;
                    int nextDouble = (int) ((unit3.atk * ((RND.nextDouble() * 0.6d) + 1.9d)) + 150.0d);
                    int i14 = iArr2[i13];
                    if (nextDouble >= i14) {
                        nextDouble = i14;
                    }
                    i = i11;
                    iArr2[i13] = Math.max(0, i14 - nextDouble);
                    iArr3[i12] = Math.min(100, iArr3[i12] + 25);
                    iArr4[i13] = Math.min(100, iArr4[i13] + 25);
                    JSONArray jSONArray9 = new JSONArray();
                    jSONArray2 = jSONArray3;
                    jSONArray9.put(new JSONArray().put(unit3.pos).put(iArr[i12]).put(PORT));
                    i2 = size2;
                    jSONArray9.put(new JSONArray().put(new JSONArray().put(list2.get(i13).pos).put(1).put(1).put(0)));
                    jSONArray9.put(new JSONArray().put(new JSONArray().put(list2.get(i13).pos).put(-nextDouble).put(1).put(-2).put(iArr2[i13])));
                    JSONObject jSONObject = new JSONObject();
                    jSONObject.put(unit3.pos, iArr3[i12]);
                    jSONObject.put(list2.get(i13).pos, iArr4[i13]);
                    jSONArray9.put(jSONObject);
                    jSONArray7.put(jSONArray9);
                }
                i12++;
                jSONArray5 = jSONArray;
                i11 = i;
                jSONArray3 = jSONArray2;
                size2 = i2;
            }
            JSONArray jSONArray10 = jSONArray3;
            JSONArray jSONArray11 = jSONArray5;
            int i15 = size2;
            int i16 = i11;
            for (int i17 = 0; i17 < list2.size(); i17++) {
                if (iArr2[i17] > 0) {
                    int i18 = 0;
                    while (true) {
                        if (i18 >= size) {
                            i18 = -1;
                            break;
                        }
                        if (iArr[i18] > 0) {
                            break;
                        }
                        i18++;
                    }
                    if (i18 < 0) {
                        break;
                    }
                    Unit unit4 = list2.get(i17);
                    int nextDouble2 = (int) ((unit4.atk * ((RND.nextDouble() * 0.5d) + 1.3d)) + 60.0d);
                    int i19 = iArr[i18];
                    if (nextDouble2 >= i19) {
                        nextDouble2 = i19;
                    }
                    iArr[i18] = Math.max(0, i19 - nextDouble2);
                    iArr4[i17] = Math.min(100, iArr4[i17] + 25);
                    iArr3[i18] = Math.min(100, iArr3[i18] + 25);
                    JSONArray jSONArray12 = new JSONArray();
                    jSONArray12.put(new JSONArray().put(unit4.pos).put(iArr2[i17]).put(PORT));
                    jSONArray12.put(new JSONArray().put(new JSONArray().put(list.get(i18).pos).put(1).put(1).put(0)));
                    jSONArray12.put(new JSONArray().put(new JSONArray().put(list.get(i18).pos).put(-nextDouble2).put(1).put(-2).put(iArr[i18])));
                    JSONObject jSONObject2 = new JSONObject();
                    jSONObject2.put(unit4.pos, iArr4[i17]);
                    jSONObject2.put(list.get(i18).pos, iArr3[i18]);
                    jSONArray12.put(jSONObject2);
                    jSONArray7.put(jSONArray12);
                }
            }
            jSONArray5 = jSONArray11;
            i8 = i16;
            jSONArray3 = jSONArray10;
            size2 = i15;
            i3 = 0;
        }
        Object obj = jSONArray3;
        Object obj2 = jSONArray5;
        int i20 = size2;
        boolean z3 = false;
        for (int i21 = 0; i21 < size; i21++) {
            if (iArr[i21] > 0) {
                z3 = true;
            }
        }
        boolean z4 = false;
        for (int i22 = 0; i22 < i20; i22++) {
            if (iArr2[i22] > 0) {
                z4 = true;
            }
        }
        int i23 = (!z4 || z3) ? !z4 ? 1 : 2 : 3;
        JSONObject jSONObject3 = new JSONObject();
        jSONObject3.put("ahl", obj);
        jSONObject3.put("dhl", obj2);
        jSONObject3.put("msl", new JSONArray());
        jSONObject3.put("atl", jSONArray7);
        JSONObject jSONObject4 = new JSONObject();
        jSONObject4.put("rp", jSONObject3);
        jSONObject4.put("rf", i23);
        return jSONObject4;
    }

    /* JADX WARN: Removed duplicated region for block: B:41:0x0167  */
    /* JADX WARN: Removed duplicated region for block: B:44:0x01a4  */
    /* JADX WARN: Removed duplicated region for block: B:63:0x01d8  */
    /* JADX WARN: Removed duplicated region for block: B:64:0x016e  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static void handleBattle(com.single.gm.LocalServer.Client r34, java.lang.String r35, java.lang.Object r36, org.json.JSONObject r37) throws java.lang.Exception {
        /*
            Method dump skipped, instructions count: 718
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.single.gm.LocalServer.handleBattle(com.single.gm.LocalServer$Client, java.lang.String, java.lang.Object, org.json.JSONObject):void");
    }

    /* JADX WARN: Unreachable blocks removed: 1, instructions: 1 */
    private static void handlePkFight(Client client, String str, Object obj, JSONObject jSONObject) throws Exception {
        long j;
        long j2;
        try {
            j = Long.parseLong(jSONObject.optString("pa", "0"));
        } catch (Throwable unused) {
            j = 0;
        }
        JSONObject findPkBot = findPkBot(j);
        if (findPkBot == null) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        List<Unit> fightHeroesFrom = fightHeroesFrom(jSONObject);
        if (fightHeroesFrom.isEmpty()) {
            client.sendRsp(str, 2103, obj, new JSONObject());
            return;
        }
        ArrayList arrayList = new ArrayList();
        int i = 0;
        for (JSONArray optJSONArray = findPkBot.optJSONArray("hs"); i < optJSONArray.length() && i < 6; optJSONArray = optJSONArray) {
            JSONObject optJSONObject = optJSONArray.optJSONObject(i);
            long j3 = j;
            JSONObject staticHero = staticHero(optJSONObject.optInt("shid"));
            i++;
            arrayList.add(new Unit("d" + i, optJSONObject.optInt("shid"), staticHero.optString("heroName", "武将"), optJSONObject.optInt("lv", 1), optJSONObject.optInt("hp", GamesStatusCodes.STATUS_MULTIPLAYER_ERROR_CREATION_NOT_ALLOWED), optJSONObject.optInt("pha", 900), staticHero.optInt("plan", PORT)));
            j = j3;
        }
        long j4 = j;
        if (arrayList.isEmpty()) {
            client.sendRsp(str, 2001, obj, new JSONObject());
            return;
        }
        JSONObject simulate = simulate(fightHeroesFrom, arrayList);
        int optInt = simulate.optInt("rf");
        JSONObject optJSONObject2 = state.optJSONObject("pkif");
        int max = Math.max(0, optJSONObject2.optInt("pkt", 0) - 1);
        optJSONObject2.put("pkt", max);
        if (optInt == 1) {
            optJSONObject2.put("sc", optJSONObject2.optInt("sc", 0) + 40);
            int optInt2 = optJSONObject2.optInt("sc");
            optJSONObject2.put("rk", Math.max(1, 5000 - optInt2));
            optJSONObject2.put("grk", Math.max(1, 2500 - (optInt2 / 2)));
            findPkBot.put("sc", Math.max(100, findPkBot.optInt("sc", 1000) - 30));
            findPkBot.put("rk", Math.max(1, 5000 - findPkBot.optInt("sc")));
            j2 = (findPkBot.optInt("lv", 50) * 20) + 1000;
        } else {
            j2 = 300;
        }
        saveState();
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("hls", new JSONArray());
        jSONObject2.put("eqs", new JSONArray());
        jSONObject2.put("tls", new JSONArray());
        jSONObject2.put("co", j2);
        jSONObject2.put("exp", Constant.HANDLER_PAY_ECORN);
        jSONObject2.put("ulv", 0);
        jSONObject2.put("hp", 0);
        jSONObject2.put("pha", 0);
        jSONObject2.put("phd", 0);
        jSONObject2.put("gd", 0);
        jSONObject2.put("aco", 0);
        jSONObject2.put("aexp", 0);
        JSONObject jSONObject3 = new JSONObject();
        jSONObject3.put("tp", 2);
        jSONObject3.put("rf", optInt);
        jSONObject3.put("rp", simulate.optJSONObject("rp").toString());
        jSONObject3.put("fid", j4);
        jSONObject3.put("mfid", state.optInt("fid", 0));
        jSONObject3.put("mefid", state.optInt("efid", 0));
        jSONObject3.put("adf", 0);
        jSONObject3.put("eadf", 0);
        jSONObject3.put("bgid", 4);
        jSONObject3.put("dun", findPkBot.optString("nn", "对手"));
        jSONObject3.put("pkt", max);
        jSONObject3.put("cp", 1);
        jSONObject3.put("dr", jSONObject2);
        client.sendRsp(str, 1000, obj, jSONObject3);
        pushUser(client);
    }

    private static int optInt(String str, int i) {
        try {
            return Integer.parseInt(str.trim());
        } catch (Throwable unused) {
            return i;
        }
    }

    private static JSONObject gmCommand(Client client, String str, String str2) {
        boolean z;
        try {
            JSONObject optJSONObject = state.optJSONObject("uinfo");
            JSONObject jSONObject = new JSONObject();
            if ("add_gold".equals(str)) {
                optJSONObject.put("gd", optJSONObject.optLong("gd", 0L) + optInt(str2, 0));
                jSONObject.put("ok", true);
                jSONObject.put("gd", optJSONObject.opt("gd"));
                saveState();
                refresh(client);
            } else if ("add_copper".equals(str)) {
                optJSONObject.put("co", optJSONObject.optLong("co", 0L) + optInt(str2, 0));
                jSONObject.put("ok", true);
                jSONObject.put("co", optJSONObject.opt("co"));
                saveState();
                refresh(client);
            } else if ("add_power".equals(str)) {
                optJSONObject.put("fc", optJSONObject.optInt("fc", 0) + optInt(str2, 0));
                optJSONObject.put("fat", now() + optJSONObject.optLong("fai", 300000L));
                jSONObject.put("ok", true);
                jSONObject.put("fc", optJSONObject.opt("fc"));
                saveState();
                refresh(client);
            } else if ("add_order".equals(str)) {
                optJSONObject.put("od", optJSONObject.optInt("od", 0) + optInt(str2, 0));
                jSONObject.put("ok", true);
                jSONObject.put("od", optJSONObject.opt("od"));
                saveState();
                refresh(client);
            } else if ("set_level".equals(str)) {
                int max = Math.max(1, Math.min(150, optInt(str2, 1)));
                optJSONObject.put("lv", max);
                optJSONObject.put("exp", userLevelExp(max));
                jSONObject.put("ok", true);
                jSONObject.put("lv", max);
                saveState();
                refresh(client);
            } else if ("set_vip".equals(str)) {
                int max2 = Math.max(0, Math.min(11, optInt(str2, 0)));
                optJSONObject.put("vl", max2);
                optJSONObject.put("ve", now() + 2592000000L);
                jSONObject.put("ok", true);
                jSONObject.put("vl", max2);
                saveState();
                refresh(client);
            } else if ("max_heroes".equals(str)) {
                JSONArray optJSONArray = state.optJSONArray("hls");
                if (optJSONArray != null) {
                    for (int i = 0; i < optJSONArray.length(); i++) {
                        JSONObject optJSONObject2 = optJSONArray.optJSONObject(i);
                        if (optJSONObject2 != null) {
                            optJSONObject2.put("lv", 149);
                            optJSONObject2.put("exp", heroLevelExp(149));
                            optJSONObject2.put("hp", Math.max(optJSONObject2.optInt("hp", 0), 15000));
                            optJSONObject2.put("pha", Math.max(optJSONObject2.optInt("pha", 0), 2500));
                            optJSONObject2.put("phd", Math.max(optJSONObject2.optInt("phd", 0), 1500));
                        }
                    }
                }
                jSONObject.put("ok", true);
                saveState();
                refresh(client);
            } else if ("grant_gods".equals(str)) {
                JSONArray optJSONArray2 = state.optJSONArray("hls");
                ArrayList arrayList = new ArrayList();
                for (int i2 = 0; i2 < optJSONArray2.length(); i2++) {
                    JSONObject optJSONObject3 = optJSONArray2.optJSONObject(i2);
                    if (optJSONObject3 != null) {
                        arrayList.add(Integer.valueOf(optJSONObject3.optInt("shid")));
                    }
                }
                int i3 = 0;
                int i4 = 0;
                while (true) {
                    int[] iArr = GOD_SHIDS;
                    if (i3 >= iArr.length) {
                        break;
                    }
                    int i5 = iArr[i3];
                    if (!arrayList.contains(Integer.valueOf(i5))) {
                        optJSONArray2.put(makeHero(findFreeUhid(), i5, 60, GamesStatusCodes.STATUS_REAL_TIME_CONNECTION_FAILED, 1000, 600, 0));
                        i4++;
                    }
                    i3++;
                }
                jSONObject.put("ok", true);
                jSONObject.put("added", i4);
                saveState();
                refresh(client);
            } else if ("unlock_all_scene".equals(str)) {
                state.put("fid", 7012);
                state.put("efid", 0);
                state.put("adf", 1);
                state.put("eadf", 0);
                jSONObject.put("ok", true);
                saveState();
                refresh(client);
            } else if ("grant_equips".equals(str)) {
                JSONArray optJSONArray3 = state.optJSONArray("eqs");
                HashSet hashSet = new HashSet();
                int i6 = 0;
                int i7 = 0;
                while (true) {
                    int[] iArr2 = EQUIP_IDS;
                    if (i6 >= iArr2.length) {
                        break;
                    }
                    hashSet.add(Integer.valueOf(iArr2[i6]));
                    optJSONArray3.put(makeEquip(findFreeUeid(), i6));
                    i7++;
                    i6++;
                }
                int i8 = 0;
                while (true) {
                    int[] iArr3 = EQUIP_UP_FROM;
                    if (i8 >= iArr3.length) {
                        break;
                    }
                    if (hashSet.add(Integer.valueOf(iArr3[i8]))) {
                        optJSONArray3.put(makeEquipBySeid(findFreeUeid(), iArr3[i8]));
                        i7++;
                    }
                    i8++;
                }
                int i9 = 0;
                while (true) {
                    int[] iArr4 = EQUIP_UP_TO;
                    if (i9 >= iArr4.length) {
                        break;
                    }
                    if (hashSet.add(Integer.valueOf(iArr4[i9]))) {
                        optJSONArray3.put(makeEquipBySeid(findFreeUeid(), iArr4[i9]));
                        i7++;
                    }
                    i9++;
                }
                jSONObject.put("ok", true);
                jSONObject.put("added", i7);
                saveState();
                refresh(client);
            } else {
                if ("grant_tools".equals(str)) {
                    for (int i10 = 11001; i10 <= 11015; i10++) {
                        JSONArray optJSONArray4 = state.optJSONArray("tls");
                        int i11 = 0;
                        while (true) {
                            if (i11 >= optJSONArray4.length()) {
                                z = false;
                                break;
                            }
                            JSONObject optJSONObject4 = optJSONArray4.optJSONObject(i11);
                            if (optJSONObject4 != null && optJSONObject4.optInt(b.c) == i10) {
                                optJSONObject4.put("cnt", Activation.ACTIVATION_SUCC);
                                z = true;
                                break;
                            }
                            i11++;
                        }
                        if (!z) {
                            JSONObject jSONObject2 = new JSONObject();
                            jSONObject2.put(b.c, i10);
                            jSONObject2.put("cnt", Activation.ACTIVATION_SUCC);
                            optJSONArray4.put(jSONObject2);
                        }
                    }
                    addTool(11068, 999);
                    jSONObject.put("ok", true);
                    saveState();
                    refresh(client);
                } else if ("grant_materials".equals(str)) {
                    HashSet hashSet2 = new HashSet();
                    int i12 = 0;
                    int i13 = 0;
                    while (true) {
                        int[] iArr5 = EQUIP_TOOL_ID;
                        if (i12 >= iArr5.length) {
                            break;
                        }
                        int i14 = iArr5[i12];
                        if (hashSet2.add(Integer.valueOf(i14))) {
                            addTool(i14, 999);
                            i13++;
                        }
                        i12++;
                    }
                    if (hashSet2.add(11068)) {
                        addTool(11068, 999);
                        i13++;
                    }
                    if (hashSet2.add(11001)) {
                        addTool(11001, Activation.ACTIVATION_SUCC);
                    }
                    jSONObject.put("ok", true);
                    jSONObject.put("added", i13);
                    saveState();
                    refresh(client);
                } else if ("refresh_task".equals(str)) {
                    state.put("tks", defaultTasks());
                    jSONObject.put("ok", true);
                    saveState();
                    refresh(client);
                } else if ("reset_save".equals(str)) {
                    state = initialState();
                    jSONObject.put("ok", true);
                    jSONObject.put("reset", true);
                    saveState();
                    refresh(client);
                } else if ("push_user".equals(str)) {
                    jSONObject.put("ok", true);
                    refresh(client);
                } else {
                    jSONObject.put("ok", false);
                    jSONObject.put("err", "unknown command " + str);
                }
            }
            return jSONObject;
        } catch (Throwable th) {
            try {
                JSONObject jSONObject3 = new JSONObject();
                jSONObject3.put("ok", false);
                jSONObject3.put("err", String.valueOf(th));
                return jSONObject3;
            } catch (Throwable unused) {
                return new JSONObject();
            }
        }
    }
}
