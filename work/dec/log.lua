require("Json")
local debugtofile = false
function cclog(...)
    if not Config.debug then return end
    if debugtofile then
        local file_path = "debug.log"
        local os = CCApplication:sharedApplication():getTargetPlatform() 
        if os and os == kTargetAndroid then 
            file_path = "/sdcard/ldsg_debug.log"
        end
        local f = io.open(file_path,"a+")
        f:write(Json.Encode(...))
        f:write("\n")
        f:flush()
        f:close()
    else
       print(...)
       --CCLuaLog(Json.Encode(...))
    end
end

function cclogtab(tab)
    if not Config.debug then return end
    cclog(Json.Encode(tab or {}))
end

function Main_logToUi(msg)
   if not Config.debug then return end
   
   local scene = CurrentRunningScene()
   if not scene then return end
   
   if not scene.logLable then
		scene.logLable = CreateLabel("log",nil,13,ccc3(255,255,255),1) 
		scene:addChild(scene.logLable)
		scene.logLable:setDimensions(CCSize(300,300))
	end
	scene.logLable:setPosition(240,400)
	scene.logLable:setString(msg)	
    scene:reorderChild(scene.logLable,1024)
end

--潜在的错误
function ccloge(msg)
    if not Config.debug then return end
    
    cclog("\n[error] --> "..msg)
    cclog("---------------------------------------------------")
end