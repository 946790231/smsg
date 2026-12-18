------------------------------------------
-- 文件名称:    Utils.lua
-- 文件标识:   
-- 内容摘要:    工具
-- 其它说明:
-- 当前版本:    0.1
-- 作    者:    AlohaWu
-- 完成日期:    16:13 2013/5/9
------------------------------------------
require "Scheduler"
require "Config"
require "UIUtils"
require "ConfigManager"

Utils = {}

--分割字符串
function Split(str, delim, maxNb)
    if string.find(str, delim) == nil then
        return { str }
    end
    if maxNb == nil or maxNb < 1 then
        maxNb = 0    -- No limit
    end
    local result = {}
    local pat = "(.-)" .. delim .. "()"
    local nb = 0
    local lastPos
    for part, pos in string.gfind(str, pat) do
        nb = nb + 1
        result[nb] = part
        lastPos = pos
        if nb == maxNb then break end
    end
    -- Handle the last field
    if nb ~= maxNb then
        result[nb + 1] = string.sub(str, lastPos)
    end
    return result
end

function strArrToIntArr(strArr)
	local intArr = {}
	for k,v in pairs(strArr) do
		intArr[k]= v+0
	end
	return initArr
end

function tableToStringForUIEditor(t,label)
	local str=''
	if type(label) == 'string' then
		str =label.."={"
	else
		str = "{"
	end
    for k,v in pairs(t) do
		if type(v) == 'table' then
			str = str..tableToStringForUIEditor(v,k)..","
		else
			if type(k) =='string' then
    			str = str..k.."="
			end
			if type(v)=='string' then
        		str = str.."'"..v.."',"
			elseif type(v)=='boolean' then
				str = str..(v and 'true' or 'false')..","
			else
				str = str..v..","
			end
		end
    end
	str= str.."}"
    return str
end

function tableToString(t,label)
	local str=''
	if type(label) == 'string' then
		str ="['"..label.."']".."={"
	else
		str = "{"
	end
    if t then
        for k,v in pairs(t) do
    		if type(v) == 'table' then
    			str = str..tableToString(v,k)..","
    		else
    			if type(k) =='string' then
        			str = str.."['"..k.."']".."="
    			end
    			if type(v)=='string' then
            		str = str.."'"..v.."',"
    			elseif type(v)=='boolean' then
    				str = str..(v and 'true' or 'false')..","
    			else
    				str = str..v..","
    			end
    		end
        end
     else
        str= str.."null,"
     end
	str= str.."}"
    return str
end

--从可写目录读取文件
function ReadFileContentFromWritablePath(filename)
	local fileUtils = CCFileUtils:sharedFileUtils()
	local dataPath =  fileUtils:getWritablePath() 
    local filepath = dataPath..filename
	local f = io.open(filepath,"r")
	if not f then
		return nil
	end
	local content = f:read("*a")
	f:close() 
	return content   
end

--读文件
-- filename 相对Resources目录的文件
function ReadFileContentTableFromWritablePath(filename)
    local content = ReadFileContentFromWritablePath(filename)
    if not content then return nil end
    require("Json")
    return Json.Decode(content)
end



--读文件
-- filename 相对Resources目录的文件
function ReadFileContentTable(filename)
    local content = ReadFileContent(filename)
    if not content then return nil end
    require("Json")
    return Json.Decode(content)
end

--读文件
-- filename 相对Resources目录的文件
function ReadFileContent(filename)
        if file_exists(filename) then
            local f = CCString:createWithContentsOfFile(filename)
            local content = f and f:getCString() 
            return content
        end
--    end 
end

--读取加密的文件为table
function ReadEncryptFileContentTable(filename)
    local content = ReadEncryptFileContent(filename)
    if not content then return nil end
    require("Json")
    return Json.Decode(content)
end

--读取加密的文件
function ReadEncryptFileContent(filename)
    if file_exists(filename) then
        local f = readEncryptTxt(filename)
        local content = f and f:getCString() 
        return content
    end
end



--写文件
function WriteFile(fileName,data_table,mode)
    local fileUtils = CCFileUtils:sharedFileUtils()
    local dataPath =  fileUtils:getWritablePath()
    local f = io.open(dataPath..fileName,mode or "w")
    if f then
        local json_data =Json.Encode(data_table) 
        f:write(json_data)
        f:flush()
        f:close()
        return true
    end
    return false
end

function setNotPlaySound(data)
	ConfigManager.saveLocal(ConfigManager.sound_effect,data)
	if data ==1 then
		StartSound() 
	else
		StopSound()
	end
end

function isNotPlaySound()
	local data = ConfigManager.getLocalValueByKey(ConfigManager.sound_effect)
	return  data and data == 0
end

function saveCurPerform(data)
	ConfigManager.saveLocal(ConfigManager.cur_perform,data)
end

function getCurPerform()
	local data = ConfigManager.getLocalValueByKey(ConfigManager.cur_perform)
	return  data or 0
end

--深度拷贝
function DeepCopy(object)
    local lookup_table = {}
    local function _copy(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = {}
        lookup_table[object] = new_table
        for index, value in pairs(object) do
            new_table[_copy(index)] = _copy(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return _copy(object)
end


function ToJsonStr(t)
    local str = Json.Encode(t)
    return str
end


--判断文件是否存在
function file_exists(filename)
	local fileUtils = CCFileUtils:sharedFileUtils()
	local dataPath =  fileUtils:getWritablePath() 
    local filepath = dataPath..filename
    local os = CCApplication:sharedApplication():getTargetPlatform() 
    if os == kTargetAndroid then
		return fileUtils:isFileExist(fileUtils:fullPathForFilename(filename))
		--[[
		filepath = dataPath..Config.root_folder_name_on_android.."/"..filename
        local f = io.open(filepath, "r")
        if f then f:close() end

        if f ~=nil then 
            return true 
        else
            --Main_logToUi(filepath)
            filepath = fileUtils:fullPathForFilename(filename)
            f = io.open(filepath, "r")
            if f then f:close() end
            if f ~=nil then 
                cclog("filepath not exist")
                return true 
            else
                --Main_logToUi(filepath)
                cclog("filepath not exist "..filepath)
                return false
            end
        end]]
    elseif os == kTargetIphone or os == kTargetIpad then
        --cclog(fileUtils:fullPathForFilename(filename))
        --local f = io.open(fileUtils:fullPathFromRelativeFile("default_hero_icon.png","common"), "r")
--        if f then f:close() end
--        cclog(fileUtils:fullPathForFilename(filename))
--        return f ~= nil
        --return true
		return fileUtils:isFileExist(fileUtils:fullPathForFilename(filename))
    else
        return CCFileUtils:sharedFileUtils():isFileExist(filename)
    end
end

--游戏主背景音乐
local mainBGMusicPath = CCFileUtils:sharedFileUtils():fullPathForFilename("sound/normal_bg.mp3")
function MainBGMusic()
	if not isNotPlaySound() then
        -- SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
        StopBGMusic()
		SimpleAudioEngine:sharedEngine():playBackgroundMusic(mainBGMusicPath, true)
	end
end

--关闭背景音乐
function StopBGMusic()
    SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
    DataManager.resetBgMusicPlayedStatus()  --重置背景音乐播放状态
end


--游戏战斗背景音乐
local fightBGMusicPath = CCFileUtils:sharedFileUtils():fullPathForFilename("sound/fight_bg.mp3")
function FightBGMusic()
	if not isNotPlaySound() then
		SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
		SimpleAudioEngine:sharedEngine():playBackgroundMusic(fightBGMusicPath, true)
	end
end

--游戏转生塔背景音乐
local towerBGMusicPath = CCFileUtils:sharedFileUtils():fullPathForFilename("sound/tower_bg.mp3")
function TowerBGMusic()
    if not isNotPlaySound() then
        --获取播放状态，并根据状态播放音乐
        local towerBgMusicStatus = DataManager.getBgMusicPlayedStatus("tower_bg")
        if towerBgMusicStatus == false then
            SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
            --添加i9100适配问题
            if PhoneAdapterUtil.isSoundEffectInvalid() then return end
            SimpleAudioEngine:sharedEngine():playBackgroundMusic(towerBGMusicPath, true)
            DataManager.updateBgMusicPlayedMap("tower_bg",true)
        end
    end
end

--游戏按键音效
function BtnSoundEffect()
	if not isNotPlaySound() then
		SoundEffect.playSoundEffect("btn")
	end
end

function StartSound()
	MainBGMusic()
end

function StopSound()
	SimpleAudioEngine:sharedEngine():stopBackgroundMusic()
end

--遮罩
function Cover(maskSprite,textureSprite)
    local maskSprite_c = maskSprite:getContentSize()
    local rt = CCRenderTexture:create(maskSprite_c.width,maskSprite_c.height)
    
    
    local textureSprite_c = textureSprite:getContentSize()
    maskSprite:setPosition(maskSprite_c.width/2,maskSprite_c.height/2);
    textureSprite:setPosition(textureSprite_c.width/2, textureSprite_c.height/2);
    
     
    local m_bfc = ccBlendFunc:new()
    m_bfc.src = GL_ONE
    m_bfc.dtc = GL_ZERO
    maskSprite:setBlendFunc(m_bfc)
    local t_bfc = ccBlendFunc:new()
    t_bfc.src = GL_DST_ALPHA
    t_bfc.dtc = GL_ZERO
    textureSprite:setBlendFunc(t_bfc)
    
    rt:begin()
    maskSprite:visit()
    textureSprite:visit()
    rt:endToLua()
    
    local tex = rt:getSprite():getTexture()
    local retval = rt:getSprite() --CCSprite:spriteWithTexture(tex)
    retval:setFlipY(true)
    return retval
end

--checkPerform
function checkCurPerform()
	local cur_Perform = getCurPerform()
	local user_level = DataManager.getUserLevel()
	local data_perform = nil
	local _type = 0
	local lock_data = DataManager.getBattleCardLevel(3)
	-- if user_level == Config.upgrade_min_level and cur_Perform ~= Config.upgrade_min_level then
		-- data_perform = Config.upgrade_min_level
		-- _type = 1
	-- else
	if user_level == Config.elite_min_level and cur_Perform ~= Config.elite_min_level then
		data_perform = Config.elite_min_level
		_type = 2
	elseif user_level == Config.activity_min_level and cur_Perform ~= Config.activity_min_level then
		data_perform = Config.activity_min_level
		_type = 3
	elseif user_level == Config.sweep_min_level and cur_Perform ~= Config.sweep_min_level then
		data_perform = Config.sweep_min_level
		_type = 4
	elseif user_level == Config.pk_min_level and cur_Perform ~= Config.pk_min_level then
		data_perform = Config.pk_min_level
		_type = 5
	elseif user_level == Config.freeHeroRec_level and cur_Perform ~= Config.freeHeroRec_level then
		data_perform = Config.freeHeroRec_level
		_type = 7
    elseif user_level == Config.openSkill_level and cur_Perform ~= Config.openSkill_level then
        data_perform = Config.openSkill_level
        _type = 8  
    -- elseif user_level >= lock_data.level and cur_Perform ~= lock_data.level then
    --     data_perform = lock_data.level
    --     _type = 6  
    elseif user_level == Config.Faction_level and cur_Perform ~= Config.Faction_level then
        data_perform = Config.Faction_level
        _type = 9  
	end
	if data_perform then
		saveCurPerform(data_perform)
		return _type
	else
		return 0
	end
end

--将时间格式化为hh:mm:ss,主要用于倒计时
function Utils.remainTimeToStringHHMMSS(remainTime)
    if not remainTime or remainTime <= 0 then
        return "00:00"
    end
    local h = math.floor(remainTime/1000/60/60)
    local m = math.floor(remainTime/1000/60) % 60
    local s = math.floor(remainTime/1000) % 60
    return string.format("%02d:%02d:%02d",h,m,s)
end

--将时间格式化为mm:ss,主要用于倒计时
function Utils.remainTimeToStringMMSS(remainTime)
    if not remainTime or remainTime <= 0 then
        return "00:00"
    end
    local h = math.floor(remainTime/1000/60/60)
    local m = math.floor(remainTime/1000/60) % 60
    local s = math.floor(remainTime/1000) % 60
    return string.format("%02d:%02d",m,s)
end

--将浮点数转化为整数
function Utils.toint(n)
    local s = tostring(n)
    local i, j = s:find('%.')
    if i then
        return tonumber(s:sub(1, i-1))
    else
        return n
    end
end

--保留小数点后几位
function Utils.formatFloat(n,num)
    -- n 为要精确的小数，num为要保留num位
    return tonumber(string.format("%." ..num.. "f",n))
end