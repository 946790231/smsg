require("Config")
require("DataManager")
require("Json")
--用户配置信息
--通过本地文本文件，维护用户配置

ConfigManager = {}

local _config_cache

--用户个人设置中的key
ConfigManager.KEY_is_chapter_anim_showed = "is_chapter_anim_showed"
ConfigManager.KEY_is_dialog_to_elite_showed = "is_dialog_to_elite_showed"
ConfigManager.sound_effect = "sound_effect"
ConfigManager.cur_perform = "cur_perform"
ConfigManager.KEY_FIGHT_SPEED = "fight_speed"
ConfigManager.KEY_TOWER_ACTION = "tower_action"
ConfigManager.KEY_FIRST_ENTER_TOWER = "first_enter_tower"

ConfigManager.learn_skill_guide1 = "1"
ConfigManager.learn_skill_guide2 = "2"
ConfigManager.train_skill_guide1 = "3"
ConfigManager.train_skill_guide2 = "4"
ConfigManager.train_skill_guide3 = "5"
ConfigManager.KEY_EVENT_ACTION = "6"

ConfigManager.KEY_TAVERN_INNER = "7" --集市-酒馆
ConfigManager.KEY_TAVERN_HERO = "8" --集市-武将
ConfigManager.KEY_TAVERN_TOOL = "9" --集市-道具
ConfigManager.KEY_TAVERN_VIP = "10" --集市-VIP
ConfigManager.KEY_CAMPAIGN_ACTIVITY = "11" --活动副本
ConfigManager.KEY_TOP_RANK = "12" --排行榜
ConfigManager.KEY_HERO_GET_5 = "13" --5级得到的武将

ConfigManager.equiment_update_pre = "14"
ConfigManager.equiment_upgrade_btn = "15"
ConfigManager.equiment_upgrade_pre1 = "16"
ConfigManager.equiment_upgrade_pre2 = "17"
ConfigManager.equiment_upgrade_pre3 = "18"
ConfigManager.equiment_upgrade_pre4 = "19"
ConfigManager.compaign_elite = "20"
ConfigManager.newPerform_elite = "21"

ConfigManager.KEY_PK_GUIDE = "22"
ConfigManager.KEY_EXCHANGE_GUIDE = "23"
ConfigManager.KEY_BABEL_GUIDE = "24"
ConfigManager.KEY_BABEL_FIGHT_GUIDE = "25"
ConfigManager.KEY_TOWER_GUIDE = "26"
ConfigManager.KEY_TOWER_GUIDE_1 = "27"
ConfigManager.KEY_TOWER_GUIDE_2 = "28"
ConfigManager.fight_hero_uprade_0="29"
ConfigManager.fight_hero_uprade_1="30"
ConfigManager.fight_hero_uprade_2="31"
ConfigManager.fight_hero_uprade_3="32"
ConfigManager.KEY_FIGHT_RESULT = "33"
ConfigManager.KEY_FACTION_GUIDE = "34"

--保存配置key,value
function ConfigManager.saveLocal(key,value)
    _config_cache[key] = value
    local user_id = DataManager.getUserPlayerId()
    --写文件
    WriteFile(Config.UserSettingFile..(user_id and ("_"..user_id) or ""),Json.Encode(_config_cache))
end

--根据key读取配置value
function ConfigManager.getLocalValueByKey(key)
    if not _config_cache then 
		local user_id = DataManager.getUserPlayerId()
        local str = ReadFileContentTableFromWritablePath(Config.UserSettingFile..(user_id and ("_"..user_id) or ""))
        if str then 
            _config_cache = Json.Decode(str)
        else
            _config_cache = {}
        end
    end
    return _config_cache[key]
end

--保存配置key,value
function ConfigManager.save(key)
	NetReq.User_recordGuideStep(key)
    DataManager.setUserGuideKey(key,key)
end

--根据key读取配置value
function ConfigManager.getValueByKey(key)
    return DataManager.getUserGuideKey(key)
end

function ConfigManager.getGameResVersion()
    return 
end























local _loginInfo = {
    sid = "d1", uid = "single", pid = "1", puid = "1", tk = "tk_single",
    port = "10000", qn = "0", esqn = "0", gver = "1.1.1", gt = "android",
    imei = "0", mac = "0", idfa = "0", sessionId = "s1", ua = "PC",
    phone_model = "PC", serverName = "单机服", act = 8,
}

function ConfigManager.getLoginInfoItem(item)
    return _loginInfo and _loginInfo[item]
end

--登陆token，该token为登陆服务器返回的一个唯一字串，代表用户已经登陆成功，可进入游戏
function ConfigManager.getTk()
    return ConfigManager.getLoginInfoItem("tk")
end

--	服务器ID
function ConfigManager.getSid()
    return ConfigManager.getLoginInfoItem("sid") or "d1"
end

--	合作商ID
function ConfigManager.getPid()
    return ConfigManager.getLoginInfoItem("pid")
end

--	合作商用户ID
function ConfigManager.getUid()
    return ConfigManager.getLoginInfoItem("uid")
end

--	合作用户ID
function ConfigManager.getPuid()
    return ConfigManager.getLoginInfoItem("puid")
end


--	服务器端口
function ConfigManager.getPort()
    local port = ConfigManager.getLoginInfoItem("port")
    cclog("server port :", port )
    if port ~= 0 and port ~= "0" and port ~= nil then
        return port
    end
    return "10000"
end

--	手机机型
function ConfigManager.getPhoneModel()
    return ConfigManager.getLoginInfoItem("phone_model") or "unknow"
end

--获取宜搜二级渠道号
function ConfigManager.getEsqn()
    return ConfigManager.getLoginInfoItem("esqn") or "0"
end


--sessionID
function ConfigManager.getSessionId()
    return ConfigManager.getLoginInfoItem("sessionId") or ""
end

--设备号
function ConfigManager.getImei()
   return ConfigManager.getLoginInfoItem("imei") or ""
end

--ua 机型
function ConfigManager.getUa()
   return ConfigManager.getLoginInfoItem("ua") or ""
end

--游戏版本号   a.0.b.c四位的版本号，前2位为apk版本，后面为游戏版本
function ConfigManager.getGver()
    return ConfigManager.getLoginInfoItem("gver") or ""
end

--mac地址
function ConfigManager.getMac()
    return ConfigManager.getLoginInfoItem("mac") or ""
end

--系统类型及版本
function ConfigManager.getGt()
    return ConfigManager.getLoginInfoItem("gt") or ""
end

--ios标志
function ConfigManager.getIdfa()
    return ConfigManager.getLoginInfoItem("idfa") or ""
end

--ios标志
function ConfigManager.getServerName()
    local name = ConfigManager.getLoginInfoItem("serverName") or ""
    return string.gsub(name, "%d+-", "")
end

--{"port":"10000","uid":"be2ac0911baa467283d8a8b216a8063c","qn":"9000001","sid":"h4","esqn":"9000001","imei":"868033012839884","pid":"1004","mac":"38:BC:1A:00:8E:1A","tk":"01718ED7AF8CDE7D2FBB896FAFD16032","gver":"3.0.","sessionId":"ba698baeabee488b843a3d39ac98ca9a","ua":"M040","gt":"android|4.1.1","act":8,"puid":"23679943","idfa":"0","phone_model":"M040"}