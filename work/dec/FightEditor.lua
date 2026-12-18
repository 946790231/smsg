-- main逻辑文件
--
collectgarbage("setpause", 100)
collectgarbage("setstepmul", 5000)

require("Constant")
require("Config")
require("log")
require("ConfigManager")
require("Director")
require("UIPanel")
require("Utils")
require("SoundEffect")
require("resourcesManager")
require("StaticDataManager")
require("DataManager")

RESPATH = ""

function __G__TRACKBACK__(msg)
    print("\n\n\n----------------------------------------")
    print("LUA ERROR: " .. tostring(msg) .. "\n")
    print(debug.traceback())
    print("----------------------------------------\n\n\n")
end

--BattleField_run
--LoadingScene
--以下是测试临时用
--require("BattleField")
--TestFight
require("FightLogic")
xpcall(TestFight,__G__TRACKBACK__) --TestFight LoadingScene