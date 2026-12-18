--数据管理
--looming

require("DataTranslater")
require("StaticDataManager")
require("ResourcesManager")

local _equipments = {}
local _equipments_sell = {}
local _equipments_upgrade = {}
local _taverndata = {}
local _task = {}
local _forcesIdMax = 0 
local _forcesLoad_succ = false 		-- 读取场景中的怪物列表 标识 false 失败 未读取，true 已读
local _forcesIdMax_succ =false      --当前开放的关卡最大部队id，是否已被打赢过
local _eliteForcesIdMax = 0
local _eliteForcesIdMax_succ = false--当前开放的精英关卡最大部队id，是否已被打赢过
local _isBabelYet = false --是否达到冲塔上限
local _drawReduceTool = 1 --抽奖消耗幸运珠数量

local _heros = {}
local _isHeroListLoadFinished = false
local _isEquipmentFinished = false
local _toolsLoad_succ = false  	-- 读取用户道具列表 标识 false 失败 未读取，true 已读
local _handbookdata = {}
local _equipment_dress = {}
local _server_system_time = 0	--服务器系统时间
local _client_system_time = 0   --服务器push到达客户端时间
local _user_info = {}           --用户信息
local _user_pk_info = {}        --用户争霸信息
local _tool_dic = {} 	        --材料列表字典，key为toolId
local _forces_user_dic = {}     --怪物部队已攻打次数列表
local _user_config = {}         --用户基础配置信息
local _top_rank_list = {}       --排行列表数据
local _tk --令牌
local _resetForcesTimes --重置副本次数

local _note_url     --公告图片URL
local _award_list   --争霸兑奖奖品列表

local _bg_copper_info ={}   --用户购买银币信息对象
local _activity_scene = {} --活动场景配置
local _nextBuyPowerCostMoney = 0 --下次购买体力需要的元宝
local _nextRefreshHeroCostMoney = 0 --下次刷新兑换武将需要的元宝

local _secretary = {}
local _events = {}
local _activityList = {}
local _systemactivityLists = {}
local _HeroExchangeListInfo={}
local _recivePowerList = {}
local _checkInDropList = {}
local _checkInInfo = {}
local _sweep_info={}
local _product_list= {}  --商城商品列表
local _hero_product_list = {}  --武将道具商品列表
local _vip_product_list = {}  --vip商城商品列表
local _event_tag={}
local _vip_gift = {}
local _giftbaglist = nil

local MAX_RANK = 3000
local _online_award_info = {}   --在线奖励信息 
--正在播放的背景音乐，eg：_bg_music_played_map["fight_bg"] = true ,表示正在播放该音乐，false为停止
local _bg_music_played_map = {} 

local _gameStartTime = nil      --游戏启动时间
local _gameRestTime = nil       --距离下次奖励领取的时间
local _max_buy_times = -1000        --为0时不能购买，其余均可
local _heroSkillList = {}
local _hasNewHero = false   -- 有免费招募武将

local _bossData        --Boss入口数据集
local _bossListData    --boss列表信息
local _teamData        --队伍数据
local _teamList = {}       --队伍列表

local _pvpUserInfo -- pvp用户信息
local _pvpRank --pvp用户排行信息
local _pvpReward --pvp奖励信息
local _pvpStartTime = 0	--pvp开始倒计时
local _pvpEndTime = 0	--pvp结束倒计时
local _pvpIsStart = false --pvp是否开启
local _pvpFightRecord = {} --pvp结果

local _activity_pt = nil -- 活跃度当前进度条
local _activity_activityTaskList = nil -- 活跃度活跃状态
local _activity_rewardIdList = nil -- 活跃度领取状态
local _systemConfig = nil --系统配置

local _activity_payRewardsList = nil  --单笔充值列表
local _activity_totalPayRewardsList = nil --累计充值列表
local _activity_totalDayPayRewardsList = nil --积天充值列表
local _userGuide = {}
local _toolDiscounts = false --是否有道具打折信息

local _isNeedShowEulitTips = true   --是否显示征讨提醒（默认是显示）

local _currentPanelName = ""

local _emailData --邮件数据

local _isNewEmail=false --是否有新邮件

local _heroGoodDiscount = false  --是否有武将打折
local _toolGoodDiscount = false  --是否有道具打折
local _vipGoodDiscount = false  --是否有vip商城道具打折

local _maxBagNum = 800           --背包的最大容量   
local _drawData --用户感恩节抽奖数据
local _drawRank --感恩节排行榜信息
local _apkUrl=nil -- apk分享地址
local _thirtyDaysData={} --30天登陆奖励的信息
local _loginRewardInfo  = 0 --七天奖励状态
local _getUserLoginRewardInfo = 0 --30天登陆奖励状态
local _limitedRewardList={}--时限奖励礼包列表
local _limOnlineReward--时限奖励状态以及时间对象
local _pkPage -- 1 组挑战 2总榜挑战
local _eventsPanelCurSlect = 0--保存活动界面面板ID

local _forces_limitTimes_list = {} --保存部队可攻打次数
local _warInfo = {} --保存国战信息
local _warAllFight = {}--保存国战战报列表
local _battleStartBOList = {}--战斗活动对象
local _lookCityList = {}--当前查看城池列表状态
local _maxPayment = {}--最高充值对象
local _repairInfo = {}--化神对象
local _repairRoomInfo = {}--当前修炼室数据
local _repairReportList = {}--战报信息
local _battleUhid = 0 --战斗选择的武将
local _factionInfo = {}--帮派对象
local _interface = ""--保存活动的界面，主要运用于帮派这边
local _lastChatForbidTime = 0 -- 上次聊天禁止时间
local _lastChatHighFpForbidTime = 0 --上次 高频聊天禁止时间 只保存在内存中
local _hasMsg = 0 --0表示没有新信息 1表示有新信息
local _functionTips = false--帮派提醒
DataManager = {}

function DataManager.init()
	--从本地取数据
	StaticDataManager.init()
end

--保存重置副本次数
function DataManager.saveResetForcesTimes(rsft)
    _resetForcesTimes = rsft and rsft or 0
end

--获取重置副本次数
function DataManager.getResetForcesTimes()
	local total_time = DataManager.getResetForcesTimesLimitByLevel(_user_info.vipLevel)
    local reset_ForcesTimes = total_time - _resetForcesTimes
	if reset_ForcesTimes < 0 then
		reset_ForcesTimes = 0
	end
    return reset_ForcesTimes
end

--更新重置副本次数
function DataManager.refreshResetForcesTimes()
	_resetForcesTimes = _resetForcesTimes + 1
end

--保存普通场景怪物部队已攻打次数列表
function DataManager.saveForcesList(fs)
    _forces_user_dic = DataTranslater.tranForcesList(fs)
end
 
--保存活动副本部队可攻打次数
function DataManager.saveForcesTimes(data)
    _forces_limitTimes_list = data
end  

-- 根据部队id获取可攻打次数
function DataManager.getFightTimesByForcesId(id)
    local limitTimes = _forces_limitTimes_list[""..id] or 0
    return limitTimes
end

function DataManager.saveSweepData(data)
    _sweep_info = DataTranslater.tranSweepData(data)
end

function DataManager.saveSweepStatus(sta)
    _sweep_info.status=sta
end

--存储用户礼包数据
function DataManager.saveVipData(data)
    DataTranslater.tranVIPGiftInfo(_vip_gift,data)
end

--存储用户首充礼包数据
function DataManager.saveVipFirstChargeData(_status)
	local data = {}
	data.type = 2
	data.status = _status --0 未充值 1 已经充值 2 已领取
	_vip_gift[data.type] = data
end

--是否首充数据
function DataManager.isVipFirstChargeData()
	if _vip_gift[2] then
		if _vip_gift[2].status == 0 then
			return true
		end

	end
	return false
end
-- 是否领取首次
function DataManager.isGetVipFirstCharge()
    if _vip_gift[2] then
        if _vip_gift[2].status ~= 2 then
            return true
        end

    end
    return false
end

--获取用户礼包数据
function DataManager.getVipData(_type)
    if not _vip_gift then return nil end
	return _vip_gift[_type] and _vip_gift[_type] or nil
end

--更新用户礼包数据
function DataManager.refreshVipData(_type)
    if not _vip_gift then return nil end
	if _vip_gift[_type] then
		_vip_gift[_type].status = 2
	end
end

--扫荡操作是否处于 扫荡完成，未领取 状态
function DataManager.isSweepFinishedButNotGetAward()
    return _sweep_info.status == 1 --2:没有扫荡，-1:扫荡停止, 0:扫荡中, 1:扫荡完成，未领取，2 :扫荡已领取
end

--得到1次扫荡次数
function DataManager.getSweepNumber()
    return  _sweep_info.times
end
--得到1次扫荡所需的体力
function DataManager.getSweepPower()
    return _sweep_info.power
end
--得到1次扫荡所需的时间
function DataManager.getSweepTime()
    local  time = math.floor((_sweep_info.endTime - _sweep_info.startTime)/60/1000) --单位为分
    return time
end

--已攻击次数+1
function DataManager.increaseFightTimes(forcesId,times)
    if not forcesId then return end
    if forcesId == _forcesIdMax then --如果当前攻打已开放的最后一个关卡得胜，则置标识位为，最大关卡已打赢了
    end
    _forces_user_dic[forcesId].times = _forces_user_dic[forcesId].times + (times or 1)
end

--是否是普通副本
function DataManager.isInNormalCampaignScene(forcesId)
    local sceneId = DataManager.getSceneId(forcesId)
    --数据约定
    --普通场景 sceneId < 10000
    --精英场景 sceneId >= 20000 sceneId <30000
    --活动场景 sceneId >= 30000 sceneId <40000
    --转生塔内 sceneId >= 40000 sceneId <50000
    return sceneId <10000
end

--是否是精英副本
function DataManager.isEliteCampaignScene(sceneId)
    --数据约定
    --普通场景 sceneId < 10000
    --精英场景 sceneId >= 20000 sceneId <30000
    --活动场景 sceneId >= 30000 sceneId <40000
    --转生塔内 sceneId >= 40000 sceneId <50000
    return sceneId >= 20000 and sceneId < 30000
end

--是否是精英副本
function DataManager.isInEliteCampaignScene(forcesId)
    local sceneId = DataManager.getSceneId(forcesId)
    --数据约定
    --普通场景 sceneId < 10000
    --精英场景 sceneId >= 20000 sceneId <30000
    --活动场景 sceneId >= 30000 sceneId <40000
    --转生塔内 sceneId >= 40000 sceneId <50000
    return sceneId >= 20000 and sceneId < 30000
end

--是否是活动副本
function DataManager.isInActivityCampaignScene(forcesId)
    local sceneId = DataManager.getSceneId(forcesId)
    --数据约定
    --普通场景 sceneId < 10000
    --精英场景 sceneId >= 20000 sceneId <30000
    --活动场景 sceneId >= 30000 sceneId <40000
    --转生塔内 sceneId >= 40000 sceneId <50000
    return sceneId >= 30000 and sceneId < 40000
end

--是否是转生塔
function DataManager.isInTowerMap(forcesId)
    local sceneId = DataManager.getSceneId(forcesId)
    --数据约定
    --普通场景 sceneId < 10000
    --精英场景 sceneId >= 20000 sceneId <30000
    --活动场景 sceneId >= 30000 sceneId <40000
    --转生塔内 sceneId >= 40000 sceneId <50000
    return sceneId >= 40000 and sceneId < 50000
end

--是否是Boss战
function DataManager.isInBossFight(forcesId)
    local sceneId = DataManager.getSceneId(forcesId)
    --数据约定
    --普通场景 sceneId < 10000
    --精英场景 sceneId >= 20000 sceneId <30000
    --活动场景 sceneId >= 30000 sceneId <40000
    --转生塔内 sceneId >= 40000 sceneId <50000
    return sceneId >= 50000 and sceneId < 60000
end

--是否是器灵之战
function DataManager.isGodFight(forcesId)
   local sceneId = DataManager.getSceneId(forcesId)


   return sceneId > 60000 and sceneId < 70000
end

--根据forcesId获取sceneId
function DataManager.getSceneId(forcesId)
    return StaticDataManager.getSceneId(forcesId) or 0
end

--根据最大Viplevel
function DataManager.getMaxVipLevel()
    return StaticDataManager.getVipMaxLevel()
end

--根据level获取VIP对象
function DataManager.getVipByLevel(level)
    return StaticDataManager.getVipByLevel(level)
end

function compareUserVipLevelWithMaxLevel(level)
	local user_vip_level = level
	local max_level = DataManager.getMaxVipLevel() or 12
	if user_vip_level > max_level then
		return max_level
	else 
		return user_vip_level
	end
end

--根据level获取体力上限
function DataManager.getPowerLimitByLevel(level)
    return StaticDataManager.getVipByLevel(compareUserVipLevelWithMaxLevel(level)).powerMax
end

--根据level获取购买体力上限
function DataManager.getBuyPowerLimitByLevel(level)
    return StaticDataManager.getVipByLevel(compareUserVipLevelWithMaxLevel(level)).buyPowerLimit
end

--根据level获取重置副本上限
function DataManager.getResetForcesTimesLimitByLevel(level)
    return StaticDataManager.getVipByLevel(compareUserVipLevelWithMaxLevel(level)).resetForcesTimesLimit
end

--根据level获取争霸次数上限
function DataManager.getPkLimitByLevel(level)
    return StaticDataManager.getVipByLevel(compareUserVipLevelWithMaxLevel(level)).pkLimit
end

--根据level获取VIP等级需要充值经验
function DataManager.getNeedMoneyByLevel(level)
    return StaticDataManager.getVipByLevel(compareUserVipLevelWithMaxLevel(level)).needMoney
end

--根据level获取VIP等级经验加成
function DataManager.getUserExpAddRatioByLevel(level)
    return StaticDataManager.getVipByLevel(compareUserVipLevelWithMaxLevel(level)).userExpAddRatio
end

--根据level获取VIP等级需要银币加成
function DataManager.getForcesCopperAddRatioByLevel(level)
    return StaticDataManager.getVipByLevel(compareUserVipLevelWithMaxLevel(level)).forcesCopperAddRatio
end

--根据sceneId获取scene
function DataManager.getSceneById(sceneId)
    return StaticDataManager.getSceneById(sceneId)
end

--根据判断，是否能继续打某张图的最后一个关卡
--注意：此处有前提，产品需保证，普通副本打赢后，不开放下一个怪的情况，只出现在某张地图的最后一个关卡，否则此函数相关逻辑，都可能会出错
function DataManager.canGoOnInNormalScene()
    return not _forcesIdMax_succ
end

function DataManager.canGoOnInEliteScene()
    return not _eliteForcesIdMax_succ
end

function DataManager.getAssaultEliteScene(sceneId)
    local data = DataManager.getOpenedForcesList(sceneId) or {}
    local assault_list = {}
    for i=1,#data do
        if data[i].times < data[i].timesLimit then
            if (DataManager.getEliteForcesIdMax() > data[i].forcesId) 
            or (DataManager.getEliteForcesIdMax() == data[i].forcesId and not DataManager.canGoOnInEliteScene()) then
                local item = {}
                item = data[i]
                item.scroll_index = i
                table.insert(assault_list,item)
            end
        end
    end
    return assault_list
end

--根据_forcesIdMax判断，普通副本是否开放了新地图
function DataManager.isOpenedNewMap()
    local sceneIdNow = DataManager.getSceneById(DataManager.getSceneId(_forcesIdMax))
    
    local sceneList = StaticDataManager.getSceneList(1)--普通副本列表
    local position = 0
    for i=1,#sceneList do
        if sceneIdNow.sceneId == sceneList[i].sceneId then
            position = i
            break
        end
    end

    if math.mod(position,10)==1 then --在某张图的第一个场景
        --在某个场景的第一个怪物部队
        local forcesLists = StaticDataManager.getForcesListBySceneId(sceneIdNow.sceneId)
        if _forcesIdMax == forcesLists[#forcesLists].forcesId then
            return true
        end        
    end
    return false
end


--保存当前开放的关卡最大部队id
function DataManager.saveForcesIdMax(forcesIdMax)
    if not forcesIdMax then cclog("DataManager.saveForcesIdMax( --> forcesIdMax is nil") return end
	_forcesIdMax = forcesIdMax
end

--保存当前开放的关卡最大部队id，是否已被打赢过
function DataManager.saveForcesIdMaxSucc(forcesIdMaxSucc)
	_forcesIdMax_succ = forcesIdMaxSucc
end

--保存场景中的怪物列表 标志位 
function DataManager.saveForcesLoadSucc(forcesLoad_succ)
	_forcesLoad_succ = forcesLoad_succ
end

--读取场景中的怪物列表 标志位 
function DataManager.isForcesLoadSucc()
    return _forcesLoad_succ
end

--保存用户道具列表 标志位 
function DataManager.saveToolsLoadSucc(toolsLoad_succ)
	_toolsLoad_succ = toolsLoad_succ
end

--读取用户道具列表表 标志位 
function DataManager.isToolsLoadSucc()
    return _toolsLoad_succ
end

--获取当前开放的精英关卡最大部队id，是否已被打赢过
function DataManager.saveEliteForcesIdMaxSucc(eliteForcesIdMaxSucc)
	_eliteForcesIdMax_succ = eliteForcesIdMaxSucc
end

--保存当前开放的精英关卡最大部队id
function DataManager.saveEliteForcesIdMax(eliteForcesIdMax)
    if not eliteForcesIdMax then cclog("DataManager.saveEliteForcesIdMax( --> eliteForcesIdMax is nil") return end
	_eliteForcesIdMax = eliteForcesIdMax
end

--读取当前开放的关卡最大部队id
function DataManager.getForcesIdMax()
    return _forcesIdMax
end

--获得当前抽奖消耗幸运珠数量
function DataManager.getDrawReduceTool()
    return _drawReduceTool
end

--设置当前抽奖消耗幸运珠数量
function DataManager.setDrawReduceTool(drawReduceTool)
    _drawReduceTool = drawReduceTool
end

--读取当前开放的精英关卡最大部队id
function DataManager.getEliteForcesIdMax()
    return _eliteForcesIdMax
end
 --根据部队ID 取相应的bean
function DataManager.getForcesById(forcesId)
    return StaticDataManager.getForcesById(forcesId)
end

--根据部队ID 获取相应的战斗次数
function DataManager.getForcesFightTimesById(forcesId)
    return _forces_user_dic[forcesId].times
end

--获取已向用户开放的场景列表
function DataManager.getOpenedSceneList()
    local maxSceneId = StaticDataManager.getSceneId(_forcesIdMax)
    local sceneType = 1 --普通副本
    return DeepCopy(StaticDataManager.getSceneList(sceneType,maxSceneId))
end

--获取已向用户开放的精英场景列表
function DataManager.getOpenedEliteSceneList()
    local maxSceneId = StaticDataManager.getSceneId(_eliteForcesIdMax) or 0
    local sceneType = 2 --精英副本
    return DeepCopy(StaticDataManager.getSceneList(sceneType,maxSceneId))
end

-- 获取活动列表
function DataManager.getSystemActivityList()
	if not _systemactivityLists then return nil end
	return _systemactivityLists
end

-- 获取排除指定idd的活动的列表
function DataManager.getSystemActivityListByFilter(id)
	local filter_list = {}
	for i=1,#_systemactivityLists do
		local item = {}
		item  = DeepCopy(_systemactivityLists[i])
		if item.eventsId ~= id then
			table.insert(filter_list,item)
		end
	end
	
    return filter_list
end

-- 根据id获取该活动的信息
function DataManager.getSystemActivityListItemById(id)
	for i=1,#_systemactivityLists do
		local item = {}
		item  = DeepCopy(_systemactivityLists[i])
		if item.eventsId == id then
			return item
		end
	end
    return nil
end




--获取已向用户开放的活动场景列表
function DataManager.getActivitySceneList(systemTimeNow)

    if not _activity_scene then return nil end
    local sceneType = 3 --活动副本
    
    local sceneList = DeepCopy(StaticDataManager.getSceneList(sceneType))
    if not sceneList then return nil end

    local ret= {}
    for i=1,#sceneList do
        local sceneConfig = _activity_scene[sceneList[i].sceneId]      
		--if sceneList[i].sceneId == 30001 or sceneList[i].sceneId == 30002 or sceneList[i].sceneId == 30004 then
		if sceneConfig then
        --判断活动是否已开放，或是否已结束
            local now = systemTimeNow
            --cclog(sceneConfig.openTime.."-----"..now.."-----"..sceneConfig.endTime)
			if sceneConfig.openTime < now and now < sceneConfig.endTime then
				local scene = sceneList[i]
                scene.isOpen = true
				scene.openTime = sceneConfig.openTime
				scene.endTime = sceneConfig.endTime
				scene.remainTime = (sceneConfig.endTime - now) /1000/60/60
				table.insert(ret,scene)
			else
				local scene = sceneList[i]
                scene.isOpen = false
				scene.openTime = sceneConfig.openTime
				scene.endTime = sceneConfig.endTime
				scene.remainTime = (sceneConfig.openTime - now) /1000/60/60
				if scene.remainTime >= 0 then
					table.insert(ret,scene)
				end	
			end
		else
			local scene = sceneList[i]
            scene.openTime = 0
            scene.endTime = 0
			scene.remainTime = 0
			scene.isOpen = false
			table.insert(ret,scene)
		end
		--end
    end
	-- logger("", ret)
    --cclog("117")
    --cclogtab(ret)
    --cclog("-----------")
    return ret
end

--根据sceneId获取该场景向用户开放的部队列表
function DataManager.getOpenedForcesList(sceneId)
    local scene = DataManager.getSceneById(sceneId)
    local forcesList = StaticDataManager.getForcesListBySceneId(sceneId)
    if not forcesList then return end
    local t = {}
    
    if scene.sceneType == 1 then--普通副本的筛选方法
        for i=1,#forcesList do
            local force = forcesList[i]
            if force.forcesId <= _forcesIdMax then
                if not _forces_user_dic[force.forcesId] then
                    _forces_user_dic[force.forcesId] = {forcesId=force.forcesId,times=0}
                end
                force.times = _forces_user_dic[force.forcesId].times
                table.insert(t,force)
            end
        end
    elseif scene.sceneType == 2 then--精英副本的筛选方法
        for i=1,#forcesList do
            local force = forcesList[i]
            if force.forcesId <= _eliteForcesIdMax then
                if not _forces_user_dic[force.forcesId] then
                    _forces_user_dic[force.forcesId] = {forcesId=force.forcesId,times=0}
                end
                force.times = _forces_user_dic[force.forcesId].times
                table.insert(t,force)
            end
        end
    elseif scene.sceneType == 3 then--活动副本的筛选方法
        for i=1,#forcesList do
            local force = forcesList[i]
            if not _forces_user_dic[force.forcesId] then
                _forces_user_dic[force.forcesId] = {forcesId=force.forcesId,times=0}
            end
            force.times = _forces_user_dic[force.forcesId].times
            force.timesLimit = tonumber(DataManager.getFightTimesByForcesId(force.forcesId))
            table.insert(t,force)
        end
    elseif scene.sceneType == 6 then --怪物类型
        for i=1,#forcesList do
            local force = forcesList[i]
            if not _forces_user_dic[force.forcesId] then
                _forces_user_dic[force.forcesId] = {forcesId=force.forcesId,times=0}
            end
            force.times = _forces_user_dic[force.forcesId].times
            force.timesLimit = force.timesLimit
            table.insert(t,force)
        end
    end
	return DeepCopy(t)
end

--保存材料列表
function DataManager.saveToolList(tool_list)
	if _tool_dic then
		_tool_dic = {}
	end
	for i=1,#tool_list do
		
		local tool = {}
		tool.toolId = tool_list[i].tid
		tool.toolNum = tool_list[i].cnt
		local staticTool =  DeepCopy(StaticDataManager.getToolById(tool.toolId))
		if staticTool then
			--动态数据
			staticTool.toolNum = tool.toolNum
    		if staticTool.toolNum > 0 then
    			_tool_dic[tool_list[i].tid] = staticTool
    		end
        else
            ccloge("cannot find the tool: toolId="..tool.toolId)
		end
	end
end	

--获取材料列表
function DataManager.getToolList()
	if not _tool_dic then return nil end 
	local arr = {}
	for k,v in pairs(_tool_dic) do
		table.insert(arr,v)
	end
    -- 按照sort字段排序
	table.sort(arr,function(a,b) 
		if a.type == b.type then
			-- return a.toolId > b.toolId
            return a.sort < b.sort
		else
			return a.type > b.type
		end
	end)
	
	-- table.sort(arr,function(a,b) 
	-- 	return a.sort < b.sort
	-- end)
	
    return DeepCopy(arr)
end

--增加材料列表
function DataManager.insertToolsWithoutTranslate(tool_list)
	if not _tool_dic then
		_tool_dic = {}
	end
	if _tool_dic then
    	for i=1,#tool_list do
			local addTool = tool_list[i]
			local staticTool =  DeepCopy(StaticDataManager.getToolById(addTool.tid))
			if staticTool then
				--动态数据
				staticTool.toolNum = addTool.cnt
			end
    		local tool = _tool_dic[staticTool.toolId]
            if tool then
				tool.toolNum = tool.toolNum + staticTool.toolNum
			else
        		_tool_dic[staticTool.toolId] = staticTool
            end
    	end
    end
end	

--增加材料列表,如果存在则更新
function DataManager.insertToolsWithoutTranslateAndUpdateNum(tool_list)
	if not _tool_dic then
		_tool_dic = {}
	end
	if _tool_dic then
    	for i=1,#tool_list do
			local addTool = tool_list[i]
			local staticTool =  DeepCopy(StaticDataManager.getToolById(addTool.tid))
			if staticTool then
				--动态数据
				staticTool.toolNum = addTool.cnt
			end
    		local tool = _tool_dic[staticTool.toolId]
            if tool then
				tool.toolNum = staticTool.toolNum
			else
        		_tool_dic[staticTool.toolId] = staticTool
            end
    	end
    end
end	

--增加材料列表
function DataManager.insertToolById(toolId,increaseToolNum)
	local tool = _tool_dic[toolId]
	if tool then
		tool.toolNum = tool.toolNum +increaseToolNum
	else
		local staticTool =  DeepCopy(StaticDataManager.getToolById(toolId))
		if staticTool then
			staticTool.toolNum = increaseToolNum
			_tool_dic[toolId] = staticTool
		end
	end
end

--获取材料信息
function DataManager.getToolById(toolId)
	--静态字段
	local tool = _tool_dic[toolId]
	if tool then
		return DeepCopy(tool)
	else
		local staticTool =  DeepCopy(StaticDataManager.getToolById(toolId))
		if staticTool then
			return staticTool
		end
	end
	return nil
end

--获取指定类型材料列表
function DataManager.getToolByType(_type)
	local toolist = {}
	--静态字段
	for k,v in pairs(_tool_dic) do
		if v.type == _type then
			local tool_item = {}
			tool_item = DeepCopy(v)
			table.insert(toolist,tool_item)
		end
	end
	return toolist
end


--获取材料信息
function DataManager.getToolByEquId(equId)
	local equ_tool_static = StaticDataManager.getSystemEquipUpgradeToolBy(equId)
	if not equ_tool_static then return nil end
	local toolId = equ_tool_static.toolId
	--静态字段
	local static_tool = DeepCopy(StaticDataManager.getToolById(toolId))
	
	if static_tool then
		static_tool.needtoolNum = equ_tool_static.needtoolNum
		local tool = _tool_dic[toolId] 
		if tool then
			static_tool.toolNum = tool.toolNum
		else
			static_tool.toolNum = 0
		end
		return DeepCopy(static_tool)
	end
	return nil
end

--删除材料列表
function DataManager.removeToolListAfterMerge(toolId,num)
	local tool = _tool_dic[toolId]
	if tool then
		tool.toolNum = tool.toolNum - num
		if tool.toolNum <= 0 then
			_tool_dic[toolId] = nil
		end
	end	
end

--删除碎片材料列表
function DataManager.removeCusToolAfterMerge(num)
	DataManager.removeToolListAfterMerge(Constant.tool_id_fragment,num)
end

--获取碎片材料数目
function DataManager.getCusToolNum()
	if not _tool_dic then return nil end 
	local tool = _tool_dic[Constant.tool_id_fragment]
	local num = 0
	if tool then
		num = tool.toolNum
	end	
	return num
end

--添加碎片材料数目
function DataManager.addCusToolNum(n)
	if not _tool_dic then return nil end 
	local tool = _tool_dic[Constant.tool_id_fragment]
	tool.toolNum=tool.toolNum+n
	-- local num = 0
	-- if tool then
		-- num = tool.toolNum
	-- end	
	-- return num
end

--充值套餐
function DataManager.saveGoldSetList(gss)
    _goldset_list = DataTranslater.tranGoldSetList(gss)
end

--获取充值套餐
function DataManager.getGoldSetList()
    return _goldset_list
end

--保存公告URL
function DataManager.saveNoteUrl(noteUrl)
    _note_url = noteUrl
end

--下次购买体力需要的元宝
function DataManager.saveNextBuyPowerCostMoney(nbpc)
    _nextBuyPowerCostMoney = nbpc
end

--下次购买体力需要的元宝
function DataManager.getNextBuyPowerCostMoney()
    return _nextBuyPowerCostMoney
end

function DataManager.saveNextRefreshHeroCostMoney(rh)
    _nextRefreshHeroCostMoney = rh
end

function DataManager.getNextRefreshHeroCostMoney()
    return _nextRefreshHeroCostMoney
end

--保存兑奖奖品列表
function DataManager.saveAwardList(awardList)
    _award_list = DataTranslater.tranAwardList(awardList) 
end

--活动配置
function DataManager.saveActivityConfigs(ac)
    _activity_scene = DataTranslater.tranActivityConfigs(ac) 
end

--活动配置
function DataManager.saveSystemActivityList(acl)
    _systemactivityLists = DataTranslater.tranSystemActivityList(acl) 
end

-- 武将兑换列表保存
function DataManager.saveHeroExchangeList(hels)
   local  list = DataTranslater.tranHeroExchangeList(hels)
   local  now  = DataManager.getServerSystemTimeNow()
   local  timeTag= os.date("%d", now/1000)
   --只取日期做为比对
   _HeroExchangeListInfo[timeTag] = list

end

--获取兑换列表
function DataManager.getHeroExchangeList()
   local  now  = DataManager.getServerSystemTimeNow()
   --只取日期做为比对
   local  timeTag= os.date("%d", now/1000)
   return  _HeroExchangeListInfo[timeTag] 
end


--用户购买银币信息对象
function DataManager.saveBgCopperInfo(bci)
    DataTranslater.tranBgCopperInfo(_bg_copper_info,bci) 
end

--获取购买银币信息对象
function DataManager.getBgCopperInfo()
    return DeepCopy(_bg_copper_info)
end

--获取活动配置对象列表
function DataManager.getActivityConfigs()
    return DeepCopy(_activity_scene)
end

--读取兑奖奖品列表
function DataManager.getAwardList()
    return DeepCopy(_award_list)
end

--保存用户配置信息
function DataManager.saveUserConfig(uc)
    DataTranslater.tranUserConfig(_user_config,uc)
end

--读取用户等级
function DataManager.getUserLevel()
    return _user_info.level
end

--读取用户唯一id
function DataManager.getUserPlayerId()
    return _user_info and _user_info.playerId
end

--读取装备背包上限
function DataManager.getEquipBagLimit()
    return _user_info.equipBagLimit
end

--保存装备背包上限
function DataManager.saveEquipBagLimit(equipBagLimit)
    _user_info.equipBagLimit = equipBagLimit
end

--读取用户角色名称
function DataManager.getNickName()
    return _user_info.username
end

--读取新手引导步骤
function DataManager.getGuideStep()
    return _user_info.guideStep or 99999999
end

--读取用户VIP等级
function DataManager.getVipLevel()
    
    return _user_info.vipLevel
end

--更新用户VIP等级
function DataManager.saveVipLevel(vipLevel)
    _user_info.vipLevel = vipLevel
end

--读取用户VIP到期时间
function DataManager.getVipExpire()
    return _user_info.vipExpire
end

--保存用户VIP到期时间
function DataManager.saveVipExpire(vipExpire)
    _user_info.vipExpire = vipExpire
end

--获取用户元宝数量
function DataManager.getUserInfoGold()
    return _user_info.gold
end

--获取用户银币数量
function DataManager.getUserInfoSilver()
    return _user_info.copper
end

--获取声望
function DataManager.getPop()
    return _user_info.pop
end

--获取神魂
function DataManager.getMind()
    return _user_info.mind
end

--读取争霸排名
function DataManager.getRank()
    return _user_pk_info.totalRank
end


--获取组排名
function DataManager.getGroupRank()

    return _user_pk_info.groupRank
end


--读取争霸积分
function DataManager.getScore()
    return _user_pk_info.score
end

--保存争霸积分
function DataManager.saveScore(score)
    _user_pk_info.score = score
end

--读取争霸已挑战次数
function DataManager.savePkTimes(pktimes)
    _user_pk_info.pktimes = pktimes
end


--读取争霸可挑战次数
function DataManager.getPkTimeLimit()
  
    return DataManager.getPkLimitByLevel(_user_info.vipLevel) - _user_pk_info.pktimes
end

-- 保存购买
function DataManager.saveBuyPkTimes(buytimes)
    _user_pk_info.buyTimes = buytimes
end 

function DataManager.getBuyPkTimes()
    return  _user_pk_info.buyTimes
end

--读取装备数量
function DataManager.getEquipBagNum()
    if _equipments then 
		return #_equipments 
	else
		return 0
	end
end

--读取武将背包上限
function DataManager.getHeroBagLimit()
    return _user_info.heroBagLimit
end

--读取已充值金额
function DataManager.getPayAmount()
    return _user_info.payAmount
end

--保存武将背包上限
function DataManager.saveHeroBagLimit(heroBagLimit)
    _user_info.heroBagLimit = heroBagLimit
end

--读取武将背包数量
function DataManager.getHeroBagNum()
    if _heros then 
		return #_heros 
	else
		return 0
	end
end

--是否装备背包已满
function DataManager.isReachEquipBagLimit()
    if not _equipments then return false end
    cclog("_user_info.equipBagLimit=".._user_info.equipBagLimit.."---".."#_equipments="..#_equipments)
    return _user_info.equipBagLimit <= #_equipments
end

--是否武将背包已满
function DataManager.isReachHeroBagLimit()
    if not _heros then return false end
    cclog("_user_info.heroBagLimit=".._user_info.heroBagLimit.."---".."#_heros="..#_heros)

    return _user_info.heroBagLimit <= #_heros
end

--获取用户配置信息
function DataManager.getUserConfig()
    return _user_config
end

--保存用户基本信息
function DataManager.saveUserInfo(uinfo)
   -- 保存 上次被禁时间
    DataManager.saveLastForbidTime((uinfo.blt or 0)/1000)
   
	DataTranslater.tranUserInfo(_user_info,uinfo)
    DataManager.saveBgCopperInfo(uinfo and uinfo.bci)--用户购买银币信息对象
end

--保存用户争霸信息
function DataManager.saveUserPkInfo(upkinfo)
    DataTranslater.tranUserPkInfo(_user_pk_info,upkinfo)
end

-- 保存争霸奖励信息
function DataManager.saveUserPkAwardInfo(ig)
    _user_pk_info.ig = ig
end

--保存排行信息
function DataManager.saveTopRankInfo(rankinfo)
    _top_rank_list = DataTranslater.tranTopRankInfo(rankinfo)
end


-- 根据等级获取用户的 groupId
function DataManager.getGroupRankId()
      local level = DataManager.getUserLevel()
      local groupId = 0
   
      if level >= 20 and level <= 39 then
         groupId = 1
      elseif level >= 150 then
         groupId = 13
      else
         groupId = math.floor(level/10) - 2
      end 
      
      return groupId

end


-- 根groupID 获取 组名
function DataManager.getGroupName(groupId)
     -- 没有静态数据  暂时模拟了

     local list = {'新兵组','精锐组','禁军组','校尉组','都尉组','将军Ⅴ','将军Ⅳ','将军Ⅲ','将军Ⅱ','将军Ⅰ','提督组','元帅组','诸侯组'}

     return list[groupId]

end




--判断是否能够领取奖励
function DataManager.getPKAward()
    return _user_pk_info.ig
end


--获取排行信息
-- pr: PowerRanks,
-- wr: WealthRanks,
-- fr: ForcesRanks,
-- ar: AttackRanks,
-- dr: DefenceRanks,
-- hr: HpRanks,
-- hcr: HeroColorRanks
function DataManager.getTopRankInfo(rankinfo_id)
	if _top_rank_list then 
		if rankinfo_id == 1 then
			return _top_rank_list.powerRanks and _top_rank_list.powerRanks or {}
		elseif rankinfo_id == 2 then
			return _top_rank_list.wealthRanks and _top_rank_list.wealthRanks or {}
		elseif rankinfo_id == 3 then
			return _top_rank_list.forcesRanks and _top_rank_list.forcesRanks or {}
		elseif rankinfo_id == 4 then
			return _top_rank_list.attackRanks and _top_rank_list.attackRanks or {}
		elseif rankinfo_id == 5 then
			return _top_rank_list.defenceRanks and _top_rank_list.defenceRanks or {}
		elseif rankinfo_id == 6 then
			return _top_rank_list.hpRanks and _top_rank_list.hpRanks or {}
		elseif rankinfo_id == 7 then
			return _top_rank_list.heroColorRanks and _top_rank_list.heroColorRanks or {}
		end
	else
	 return nil
	end
end

--读取用户基本信息
function DataManager.getUserInfo()
	return _user_info
end



--保存服务器系统时间
function DataManager.saveServerSystemTimeAtStart(server_system_time)
	_server_system_time = server_system_time
    _client_system_time  = os.time()*1000 
end

--读取服务器系统时间
function DataManager.getServerSystemTimeAtStart()
	return _server_system_time
end

--获取当前系统时间
function DataManager.getServerSystemTimeNow()
    if _server_system_time==0 then return 0 end
    
	local now = _server_system_time - (_client_system_time-os.time()*1000)
	return now
end

--读取服务器系统时间
function DataManager.getClientSystemTimeAtStart()
	return _client_system_time
end

function isDataLoadFinished()
	return _isHeroListLoadFinished and _isEquipmentFinished
end

--获取武将等级对应的初始经验值
function DataManager.getExpByHeroLevel(heroLevel)
    return StaticDataManager.getExpByHeroLevel(heroLevel)
end

--获取技能数据
function DataManager.getSkillData(skill_id)
	return StaticDataManager.getSkill(skill_id)
end

--获取用户等级所能开放的卡槽数
function  DataManager.getBattleNumByUserLevel(userLevel)
    return StaticDataManager.getBattleNumByUserLevel(userLevel)
end

--获取卡槽等级开放
function DataManager.getBattleCardLevel(pos)
	return StaticDataManager.getBattleCardLevel(pos)
end

--获取武将组合技数组
function DataManager.getHeroCombinationSkillList(heroId)
    return StaticDataManager.getHeroCombinationSkillList(heroId)
end

--获取武将某个组合技数组
function DataManager.getOneHeroCombinationSkill(systemHeroId,skillId)
    local heroId = DataManager.getHeroBySystemHeroId(systemHeroId).heroId
    return StaticDataManager.getOneHeroCombinationSkill(heroId,skillId)
end



--保存武将数据
function DataManager.saveHeroList(heros)
    _heros = DataTranslater.tranHeroList(heros)

    
end

--删除武将
function DataManager.RemoveHeroById(heroId)
	for i=#_heros,1,-1 do
		if _heros[i].userHeroId == heroId then
			table.remove(_heros, i)
			return nil
		end
	end	
end


--增加武将数据
function DataManager.insertHero(hero)
	local hero_temp = DataTranslater.tranHero(hero)
	table.insert(_heros, hero_temp)
end

--增加武将数据
function DataManager.insertHerosWithoutTranslate(heroList) 
    if not heroList then cclog("DataManager.insertHeros --> heroList is nil") return end
    for i=1,#heroList do
        DataManager.insertHero(heroList[i])
    end
end

--更新武将
function DataManager.UpdateHeroInfo(hero)
    local hero_temp = DataTranslater.tranHero(hero)

	for i=1,#_heros do
		if _heros[i].userHeroId == hero_temp.userHeroId then
            _heros[i] = hero_temp
			return nil
		end
	end	

    return hero_temp
end

--更换武将时候更新装备
function DataManager.UpdateHeroInfoAndEquipment(info)
   for i=1,#_equipments do
		for j=1,#info do
			if _equipments[i].userEquipID == info[j].userEquipId then
				if info[j].userHeroId then
					_equipments[i].userHeroId = info[j].userHeroId or ""
					_equipments[i].in_value = "已装备"
					--根据id获取名字
					local hero_info = {}
					hero_info = DataManager.getHeroById(_equipments[i].userHeroId)
					_equipments[i].heroName = hero_info.heroName
				else
					_equipments[i].in_value = "未装备"
					_equipments[i].heroName = ""
					_equipments[i].userHeroId = ""
				end
			end
		end
		-- if _equipments[i].userEquipID == info.userEquipID then
            -- _equipments[i] = equ_temp
			-- return nil
		-- end
	end	
end

--更新装备
function DataManager.UpdateEquipmentUpgradeInfo(equ)
    local equ_temp = DataTranslater.tranEquipment(equ)
	for i=1,#_equipments do
		if _equipments[i].userEquipID == equ_temp.userEquipID then
            _equipments[i] = equ_temp
			break
		end
	end	
end

--穿戴更新装备
function DataManager.UpdateEquipmentInfoAfterDress(info)
	--更新武将信息
	 if info.hls then
		for i=1,#info.hls do
			 DataManager.UpdateHeroInfo(info.hls[i])
		end	 
    end
    
	for i=1,#_equipments do
		if _equipments[i].userEquipID == info.ueid then
			if  info.hls then
				_equipments[i].userHeroId = info.uhid or ""
				_equipments[i].in_value = "已装备"
				--根据id获取名字
				local hero_info = {}
				hero_info = DataManager.getHeroById(_equipments[i].userHeroId)
				_equipments[i].heroName = hero_info.heroName
			end
		end
		if info.uueid then
			if _equipments[i].userEquipID == info.uueid then
				_equipments[i].userHeroId = ""
				_equipments[i].in_value = "未装备"
				_equipments[i].heroName = ""
			end
		end
	end
end

--强化更新装备
function DataManager.UpdateEquipmentAndHeroInfoAfterUpgrade(info)
	if info.eq then
		DataManager.UpdateEquipmentUpgradeInfo(info.eq)
    end
    
    if info.hero then
        --更新武将信息
        DataManager.UpdateHeroInfo(info.hero)
    end
end

--保存网络返回的装备
function DataManager.insertEquipmentsWithoutTranslate(equipList)
    if not equipList then cclog("DataManager.insertEquipments --> equipList is nil") return end
    for i=1,#equipList do
        local eq = DataTranslater.tranEquipment(equipList[i]) 
	    table.insert(_equipments, eq)
    end
end

--增加单独装备
function DataManager.insertEquipment(equipment)
	local temp_eq = DataTranslater.tranEquipment(equipment)
    table.insert(_equipments, temp_eq)
end

--删除单独装备
function DataManager.RemoveEquipmentById(equipmentId)
	for i=#_equipments,1,-1 do
		if _equipments[i].userEquipID == equipmentId then
			table.remove(_equipments, i)
			return nil
		end
	end	
end

--插更新单独装备
function DataManager.UpdateEquipment(equipment)
	for i=1,#_equipments do
		if _equipments[i].userEquipID == equipment.ueid then
			_equipments[i].equipLevel = equipment.elv      --装备等级
			_equipments[i].physicalAttack = equipment.pha      --物理攻击
			_equipments[i].physicalDefense = equipment.phd      --物理防御
			_equipments[i].life=equipment.life      --生命值
			_equipments[i].recyclePrice = equipment.pric
		end
	end
end

--根据用户武将ID取武将
function DataManager.getHeroById(userHeroId)
	for i=1,#_heros do
		if _heros[i].userHeroId == userHeroId then
			return DeepCopy(_heros[i])
		end
	end
	return nil
end

--根据系统武将id获取武将对象
function DataManager.getHeroBySystemHeroId(systemHeroId)
    return StaticDataManager.getHeroBySystemHeroId(systemHeroId)
end

--根据系统武将id获取武将对象,bean中包含技能信息
function DataManager.getHeroWithSkillBySystemHeroId(systemHeroId)
    return DataTranslater.getStaticHero(systemHeroId)
end



--取可进阶武将
function DataManager.getUpgradeHeros(uhid)
	local tmpFightHeros = {}
	for i=1,#_heros do
		if _heros[i].uhid ~= "873" and _heros[i].uhid ~= "892" and _heros[i].uhid ~= "893" and _heros[i].uhid ~= "681"
				and _heros[i].uhid ~= "894" and _heros[i].uhid ~= "895"  and  _heros[i].color < 5 then--排除特殊武将
				if _heros[i].canUpgrade then
                    if not uhid then
					   table.insert(tmpFightHeros,_heros[i])
                    else
                        if _heros[i].userHeroId == uhid then
                            table.insert(tmpFightHeros,_heros[i])
                        end
                    end
				end
		end	
	end
	
	return DeepCopy(tmpFightHeros)
end


--获取上阵武将数量
function DataManager.getFightHerosCount(uhid)
	local count = 0
	for i=1,#_heros do
		if _heros[i].pos > 0 then
			count = count + 1
		end
	end
    if uhid then
        return 0
    end
    return count
end

--上阵卡位是否已满
function DataManager.isFightHerosFull()
    local userLevel = DataManager.getUserInfo().level
    return DataManager.getFightHerosCount() >= StaticDataManager.getBattleNumByUserLevel(userLevel)
end

--下一个卡槽开放的最低等级
function DataManager.getNextLevelForOpenBattleNum()
    local userLevel = DataManager.getUserInfo().level
    local nowCount = StaticDataManager.getBattleNumByUserLevel(userLevel)
    for i=userLevel+1,1000 do
        local nextCount = StaticDataManager.getBattleNumByUserLevel(i)
        if not nextCount then return nil end
        if nextCount > nowCount then
            return i
        end
    end
end

--获取上阵武将
function DataManager.getFightHeros()
    local tmpFightHeros = {}
    local j=1
    for i=1,#_heros do
        if _heros[i].pos > 0 then
            tmpFightHeros[j] = _heros[i]
            j = j+1
        end
    end
    --按上阵位置升序
    table.sort(tmpFightHeros,function(v1,v2) return v1.pos<v2.pos end)
    return DeepCopy(tmpFightHeros)
end

--获取上阵武将(如果修改此函数返回的table，会修改datamanager中的原始数据)
function DataManager.getFightHerosWithoutDeepCopy()
    local tmpFightHeros = {}
    local j=1
    for i=1,#_heros do
        if _heros[i].pos > 0 then
            tmpFightHeros[j] = _heros[i]
            j = j+1
        end
    end
    --按上阵位置升序
    table.sort(tmpFightHeros,function(v1,v2) return v1.pos<v2.pos end)
    return tmpFightHeros
end

--获取未上阵武将
function DataManager.getUnFightHeros()
	local tmpFightHeros = {}
	local j=1
	for i=1,#_heros do
		if _heros[i].pos == 0 then
			tmpFightHeros[j] = _heros[i]
			j = j+1
		end
	end
	
	return DeepCopy(tmpFightHeros)
end
-- 获取传承武将（未上阵，大于1级、大于2星、不是魔将、不是被传承武将,未被锁定）
function DataManager.getExtendsHeros(inheritHeroId)
    local tmpFightHeros = {}
    if inheritHeroId then  
        for i=1,#_heros do
            if _heros[i].pos == 0 and _heros[i].level > 1 and _heros[i].heroStar > 2 and  _heros[i].color < 7 and _heros[i].userHeroId ~= inheritHeroId and _heros[i].lockStatus ~= 1 then
            table.insert(tmpFightHeros,_heros[i])
            end
        end
    else
        for i=1,#_heros do
            if _heros[i].pos == 0 and _heros[i].level > 1 and _heros[i].heroStar > 2 and  _heros[i].color < 7 and _heros[i].lockStatus ~= 1 then
            table.insert(tmpFightHeros,_heros[i])
            end
        end
    end   
    return DeepCopy(tmpFightHeros)
end

--获取血祭武将武将为三星或以上武将
-- 武将血祭等级未到达上限
-- （3星+5 为上限、4星 +9为上限 、5星 +14为上限）
function DataManager.getRitualHeros()
    local tempHeros ={}
    for i,v in ipairs(_heros) do
        if DataManager.isCanRitual(v)  then
           table.insert(tempHeros,v)
        end
    end
    return tempHeros

end



function DataManager.isCanRitual(hero)
    if hero.heroStar < 3 then
       return false
    end


    if hero.heroStar == 3 and hero.stage >=5 then
       return false
    end

    if hero.heroStar == 4 and hero.stage >=9 then
       return false
    end

    if hero.heroStar == 5 and hero.stage >= 14 then
       return false
    end
    local sameHeros = DataManager.getCanRitualMaterialSameHero(hero)
    if #sameHeros <= 0 then
       return false
    end
    return true
end

function DataManager.getCanRitualMaterialSameHero(hero)
    local tmpHeros = {}
    -- cclog("systemId:"..hero.systemHeroId.." userHeroId:"..hero.userHeroId)
    for i=1,#_heros do
        --排除上阵武将
        if  _heros[i].pos == 0 and _heros[i].heroId==hero.heroId and _heros[i].userHeroId~=hero.userHeroId and _heros[i].color < 6 and _heros[i].lockStatus ~= 1 then
            table.insert(tmpHeros,_heros[i])
        end
    end
    return DeepCopy(tmpHeros)
end

function DataManager.getSortGhostSameHero(hero)
    local heros = DataManager.getCanRitualMaterialSameHero(hero)
    table.sort(heros,function(a,b) 
        if a.color == b.color then
           if a.level == b.level then
              return a.stage < b.stage
           else
              return a.level < b.level
           end
        else
           return a.color < b.color
        end
    end)
    return heros
end

function DataManager.getLowestSameHero(hero)
   local heros = DataManager.getSortGhostSameHero(hero)
   return heros[1] or nil
end

-- 获取被传承武将（不是传承武将）
function DataManager.getInheritHeros(givingHeroId)
    local tmpFightHeros = {}
    local user_info = DataManager.getUserInfo()
    local canInsert = false
    for i=1,#_heros do
        if _heros[i].heroStar <=2 or _heros[i].level >= user_info.level or _heros[i].color >= 7 or _heros[i].maxLevel == _heros[i].level then
            canInsert = true
        else
            canInsert = false
        end
        if not canInsert then
            if givingHeroId then
                if _heros[i].userHeroId ~= givingHeroId  then
                    table.insert(tmpFightHeros,_heros[i])
                end
            else
                table.insert(tmpFightHeros,_heros[i])
            end
        end
    end
    return DeepCopy(tmpFightHeros)
end

--获取吞噬武将
function DataManager.getEngulfHeros(updateUserHeroId,star)
	local tmpFightHeros = {}
	for i=1,#_heros do
        --排除上阵武将、被锁定武将(=1)
		if _heros[i].pos == 0 and _heros[i].userHeroId ~= updateUserHeroId and star==_heros[i].heroStar and _heros[i].lockStatus ~= 1 then
            table.insert(tmpFightHeros,_heros[i])
		end
	end
    --按被吞噬时，为升级武将贡献的经验降序
	HeroListSorter.LevelStarColorAsc(tmpFightHeros)
	return DeepCopy(tmpFightHeros)
end

--获取能够转生武将的数量
function DataManager.getCanGhostHerosNum(uhid)
  local heros = DataManager.getFightHeros() --获取上阵武将
  local index = 0
  for i,v in ipairs(heros) do
      if  v.level == 100 and v.heroStar == 5 and v.color == 5  then
        if not uhid then
           index = index + 1
        else 
            if uhid == v.userHeroId then
                index = index + 1
            end
        end
      end
  end
  return index
end

--获取能够升级武将数量
function DataManager.getCanLevelUpHerosNum(uhid)
  local heros = DataManager.getFightHeros() --获取上阵武将
  local index = 0
  for i,v in ipairs(heros) do
      if v.level < v.maxLevel and v.level <= DataManager.getUserLevel() then
           if not uhid then
              index = index + 1
           else
              if v.userHeroId == uhid then
                 index = index + 1
              end
          end
      end
  end
  return index
end

--获取 能够上阵人数
function DataManager.getCanFightHeroNum()
  local  level = DataManager.getUserLevel()
 
    if level<20 then 
       return 3
    elseif  level>=20 and level<40 then 
       return 4
    elseif level>=40 and level<60 then
       return 5
    else 
       return 6
    end
end

-- 上阵武将都是满星
function DataManager.isFightHeroFullStar()
    local is = true
    local _heros = DataManager.getFightHeros() --获取上阵武将
    for i,v in ipairs(_heros) do
        if v.heroStar ~= 5 then 
           is = false 
           break
        end
    end
end

--取可进阶并且上阵的武将
function DataManager.getUpgradeHeros()
  local _heros = DataManager.getFightHeros() --获取上阵武将
  local tmpFightHeros = {}
  for i=1,#_heros do
    if _heros[i].userHeroId ~= "873" and _heros[i].userHeroId ~= "892" and _heros[i].userHeroId ~= "893" and _heros[i].userHeroId ~= "681"
        and _heros[i].userHeroId ~= "894" and _heros[i].userHeroId ~= "895"  and  _heros[i].color < 5 and _heros[i].level ==_heros[i].maxLevel then--排除特殊武将
        if _heros[i].canUpgrade  then
          table.insert(tmpFightHeros,_heros[i])
        end
    end 
  end
  
  return DeepCopy(tmpFightHeros)
end

-- 获取没有穿戴完整装备武将的数目
function DataManager.getNotFullEquipHeroNum(uhid)
   local _heros = DataManager.getFightHeros()

   local t = {}
   for i,v in ipairs(_heros) do
       if not uhid then
          t[v.userHeroId] = 0 
      else 
         if uhid==v.userHeroId then
            t[v.userHeroId] = 0 
         end
      end
   end
   
   for i,v in ipairs(_equipments) do

       if v.userHeroId and v.userHeroId ~='' and v.userHeroId ~= 0 then
          local count = t[v.userHeroId]
          if count then 
             t[v.userHeroId] = count + 1
           
          end
       end
   end
   local index = 0
   
   for k,v in pairs(t) do
       if v <3 then
          index = index + 1
       end
   end

   return index
end

-- 获取能够 提升等级的装备
function DataManager.getCanUpdateEquipNum(uhid)
    local index = 0
     for i,v in ipairs(_equipments) do
        if v.userHeroId and v.userHeroId ~='' and v.equipLevel < v.maxLevel and v.equipLevel <= DataManager.getUserLevel() then
           if not uhid then
              index = index +1
           else
               if uhid == v.userHeroId then
                  index = index +1
               end
           end
        end 
   end
   return index
end

--获取能够 进阶的武将装备 数量
function DataManager.getCanUpgradeEquipNum(uhid)
     local index = 0
     for i,v in ipairs(_equipments) do
        if v.userHeroId and v.userHeroId ~='' and v.userHeroId ~= 0 then
            if v.equipColor < 5 and v.equipLevel == v.maxLevel  and v.equipLevel < DataManager.getUserLevel() then  
                if not uhid then
                    index = index + 1
                else
                    if uhid == v.userHeroId then
                        index = index + 1
                    end
                end
            end
        end 
   end
   return index
end

--获取能够 进阶的武将装备
function DataManager.getCanUpgradeEquip()
     local index = 0
     for i,v in ipairs(_equipments) do
        if v.userHeroId and v.userHeroId ~='' and v.userHeroId ~= 0 then
            if v.equipColor < 5 and v.equipLevel == v.maxLevel  and v.equipLevel < DataManager.getUserLevel() then  
                return v
            end
        end 
   end
end

--获取魔化武将
function DataManager.getGhostHeros()
	local tmpHeros = {}
	for i=1,#_heros do
		if _heros[i].color == 5 and _heros[i].heroStar >=5 and _heros[i].level >=100  then
            table.insert(tmpHeros,_heros[i])
		end
	end
	return DeepCopy(tmpHeros)
end

--获取不包含自身的相同武将
function DataManager.getGhostSameHeros(hero)
	local tmpHeros = {}
	-- cclog("systemId:"..hero.systemHeroId.." userHeroId:"..hero.userHeroId)
	for i=1,#_heros do
        --排除上阵武将、锁定武将
		if  _heros[i].pos == 0 and _heros[i].heroId==hero.heroId and _heros[i].userHeroId~=hero.userHeroId and _heros[i].lockStatus ~= 1 then
            table.insert(tmpHeros,_heros[i])
		end
	end
	return DeepCopy(tmpHeros)
end

--获取合并武将
function DataManager.getMergeHeros(updateUserHeroId,heroColor)
	local tmpFightHeros = {}
	for i=1,#_heros do
		if _heros[i].uhid ~= "873" and _heros[i].uhid ~= "892" and _heros[i].uhid ~= "893" and _heros[i].uhid ~= "681"
					and _heros[i].uhid ~= "894" and _heros[i].uhid ~= "895" then
			if _heros[i].pos == 0                       --未上阵
				and _heros[i].heroStar >=2              --二星
				and _heros[i].color == heroColor        --同品质
				and _heros[i].userHeroId ~= updateUserHeroId
                and _heros[i].lockStatus ~= 1   --未锁定
				then
				table.insert(tmpFightHeros,_heros[i])
			end
		end
	end
	
	return DeepCopy(tmpFightHeros)
end

--获取可出售武将列表
function DataManager.getSellHeroList()
	local ret = {}
	for i=1,#_heros do
		if _heros[i].pos == 0 then
		    table.insert(ret,_heros[i])
		end
	end
	
	--按出售价格升序
	HeroListSorter.PriceAsc(ret)
	return DeepCopy(ret)
end

--获取可出售武将列表通过星级
function DataManager.getSellHeroListByStar(Star)
	local ret = {}
	for i=1,#_heros do
		if _heros[i].pos == 0 and _heros[i].heroStar == Star and _heros[i].lockStatus == 0 then --未锁定
		    table.insert(ret,_heros[i])
		end
	end
	
	--按出售价格升序
	HeroListSorter.PriceAsc(ret)
	return DeepCopy(ret)
end

--根据国别取武将
function DataManager.getHerosByNation(nation)
	local tmpFightHeros = {}
	local j=1
	for i=1,#_heros do
		if _heros[i].nation == nation then
			tmpFightHeros[j] = _heros[i]
			j = j+1
		end
	end
	
	return DeepCopy(tmpFightHeros)
end

--根据星级获取武将
function DataManager.getHerosByStar(Star)
	local tmpHeros = {}
	local j=1
	for i=1,#_heros do
		if _heros[i].heroStar == Star then
			tmpHeros[j] = _heros[i]
			j = j+1
		end
	end
	
	return DeepCopy(tmpHeros)
end

--获取神将
function DataManager.getAllGodHero()
    local list =  DataManager.getHeroList()
    local t = {}
    for i,v in ipairs(list) do
        if v.color == 7 and v.pos > 0 then 
            table.insert(t,v)
        end
    end
    table.sort(t,function(v1,v2) return v1.systemDeifyid>v2.systemDeifyid end)
    return t
end

--取所有武将数据
function DataManager.getHeroList()
	return DeepCopy(_heros)
end

--获取可兑换碎片武将列表
function DataManager.getExchangeHeroFragmentsList()
	local ret = {}
	for i=1,#_heros do
		if _heros[i].heroStar >=4 and _heros[i].color < 7 and _heros[i].pos == 0 and _heros[i].lockStatus == 0 then
		    table.insert(ret,_heros[i])
		end
	end
	
	return DeepCopy(ret)
end


--取升级、吞噬武将数据
-- 大财主：873、892、893
-- 沙场兵：681、894、895
function DataManager.getHeroListByExclude()
	local hero_list = {}
		for i=1,#_heros do
			if _heros[i].uhid ~= "873" and _heros[i].uhid ~= "892" and _heros[i].uhid ~= "893" and _heros[i].uhid ~= "681"
				and _heros[i].uhid ~= "894" and _heros[i].uhid ~= "895" then
				table.insert(hero_list,_heros[i])
			end
		end
	return DeepCopy(hero_list)
end

function DataManager.addEquipmentList(equipments)
	for i=1,#equipments do
        DataManager.addEquipment(equipments[i])
	end
end


function DataManager.addEquipment(eq)
    local e = DataTranslater.tranEquipment(eq)
    if e then
        table.insert(_equipments,e)
    end
end

--保存装备列表
function DataManager.saveEquipmentList(equipments)
    _equipments = {}
	for i=1,#equipments do
        DataManager.addEquipment(equipments[i])
	end
end

--获取静态装备列表数据
function DataManager.getStaticEquipmentList()
	local equipments_dic = DeepCopy(StaticDataManager.getEquipmentDic())
	local static_equipments = {}
	for k,v in pairs(equipments_dic) do
		local equipment = {}
		equipment.life=v.life              --生命值
		equipment.equipLevel = v and v.equipLevel      --装备等级
		equipment.recyclePrice = v and v.recyclePrice
		equipment.equipName = v and v.equipName
		equipment.equipDesc = v and v.equipDesc
		equipment.imgId = v and v.imgId
		equipment.physicalAttack = v and v.physicalAttack    --物理攻击
		equipment.physicalDefense = v and v.physicalDefense    --攻击
		equipment.equipId=v and v.equipId          --系统装备ID
		equipment.type = 2001            --装备道具类型
		equipment.equType = v and v.equType            --装备类型，1:武器，2:防具, 3:坐骑
		equipment.equipStar = v and v.equipStar
		equipment.icon = ResourcesManager.getToolIcon(v.imgId)
		equipment.equipColor = v and v.equipColor
		
		table.insert(static_equipments,equipment)
	end
	
	return static_equipments
end

--根据ID获取装备
function DataManager.getEquipmentById(userEquipID)
	for i=1,#_equipments do
		if _equipments[i].userEquipID == userEquipID then
			return DeepCopy(_equipments[i])
		end
	end
end

--根据系统ID获取装备
function DataManager.getEquipmentBySystemId(sysEquipID)
	for i=1,#_equipments do
		if _equipments[i].equipId == sysEquipID then
			return DeepCopy(_equipments[i])
		end
	end
end

--根据系统装备ID获取装备
function DataManager.getEquipmentBySystemEquipId(systemEquipId)
    return StaticDataManager.getEquipmentBySystemEquipId(systemEquipId)
end


--根据IDList卸下装备
function DataManager.dressDownEquipmentByIdList(userEquipList)
	for i=1,#_equipments do
		for j=1,#userEquipList do
			cclog("ueid:"..userEquipList[j].userEquipId)
			if _equipments[i].userEquipID == userEquipList[j].userEquipId then
				_equipments[i].in_value = "未装备"
				_equipments[i].heroName = ""
				_equipments[i].userHeroId = ""
			end
		end
		
	end
end

function DataManager.getEquipmentByTypeAndHero(_type,heroInfo)
    for i,v in ipairs(_equipments) do
        if v.userHeroId == heroInfo.userHeroId and v.equType == _type then
            return v
        end
    end
    return nil
end

--通过type获取装备列表
-- 0 全部 1 武器 2 防具 3 马匹
function DataManager.getEquipmentListByType(_type,heroInfo)
	local ret = {}
	if _type < 4 then
		for i=1,#_equipments do
			if _equipments[i].equType == _type then	
				if not heroInfo then
					table.insert(ret,_equipments[i])
				else
					local heroId = heroInfo.userHeroId
					if heroId ~= _equipments[i].userHeroId and (_equipments[i].career == 100 or _equipments[i].career == heroInfo.career)then
						table.insert(ret,_equipments[i])
					end
				end
			end
		end
	else
		local tools = DataManager.getToolList()
		for i=1,#tools do
			if (tools[i].type == 4001 or tools[i].type == 7001 or tools[i].type == 9001 or tools[i].type == 10001) and _type == 4 then	
				table.insert(ret,tools[i])
			elseif (tools[i].type == 5001 or tools[i].type == 1001 or tools[i].type == 11001 or tools[i].type == 12001)  and _type == 5 then
				table.insert(ret,tools[i])
			elseif tools[i].type == 6001 and _type == 6 then	
				table.insert(ret,tools[i])
			end
		end
	end
	
	--[[
	if _type == 0 then
		ret = DataManager.getEquipmentList()
	elseif _type == 4 then
		ret = DataManager.getToolList()
	else
		for i=1,#_equipments do
			if _equipments[i].equType == _type then	
				if not heroInfo then
					table.insert(ret,_equipments[i])
				else
					local heroId = heroInfo.userHeroId
					if heroId ~= _equipments[i].userHeroId and (_equipments[i].career == 100 or _equipments[i].career == heroInfo.career)then
						table.insert(ret,_equipments[i])
					end
				end
			end
		end
	end
	]]
	return ret
end

--通过type获取 未被穿戴的装备 列表
-- 0 全部 1 武器 2 防具 3 马匹
function DataManager.getSellEquipmentListByType(_type)
	local ret = {}
	if _type == 0 then
		for i=1,#_equipments do
			if #_equipments[i].userHeroId==0 then
				table.insert(ret,DeepCopy(_equipments[i]))
			end
		end
	else
		for i=1,#_equipments do
			if _equipments[i].equType == _type and #_equipments[i].userHeroId==0 then
				table.insert(ret,DeepCopy(_equipments[i]))
			end
		end
	end
	
	return ret
end

--获取装备列表
function DataManager.getEquipmentList()
	return DeepCopy(_equipments)
end

--根据英雄ID获取装备列表
function DataManager.getEquipmentListById(userHeroId)
	local equipments = {}
	for i=1,#_equipments do
		if _equipments[i].userHeroId == userHeroId then
			table.insert(equipments,DeepCopy(_equipments[i]))
		end
	end
	return equipments
end

--根据英雄ID获取装备字典，以装备类型为key，装备对象为value
function DataManager.getEquipmentDicById(userHeroId)
	local dic = {}
	for i=1,#_equipments do
		if _equipments[i].userHeroId == userHeroId then
			dic[_equipments[i].equType] = _equipments[i]
		end
	end
	return DeepCopy(dic)
end



--保存出售装备列表
function DataManager.removeEquipmentSellListAfterSell(equipments_sell)
	local temp_equipments = DataManager.getEquipmentList()
	for i=#temp_equipments,1,-1 do
		for j=1,#equipments_sell.ueids do
			if temp_equipments[i].userEquipID == equipments_sell.ueids[j] then
				table.remove(_equipments, i)
			end
		end
	end
end

--获取出售装备列表
function DataManager.getEquipmentSellList()
	return _equipments_sell
end

--获取强化装备列表
function DataManager.getEquipmentUpgradeList()
	return _equipments_upgrade
end


--获取穿戴装备
function DataManager.getEquipmentDress()
	return _equipment_dress
end

--获取tips，根据类型
function DataManager.getTavernTips(tp)
    local tips
    for i=1,#_taverndata do
        if tp == _taverndata[i].type then 
            tips = _taverndata[i].tips
            break
        end
    end
    return tips or ""
end

--保存酒馆数据
function DataManager.saveTavernData(tis)
	for i=1,#tis do
		local t = tis[i]
		local tavern = {}
		tavern.type = t.tp		--抽奖类型，0:广交豪杰，1:大摆筵席，2:千金一掷
		tavern.coolTime = t.cd	--冷却结束时间，为0则无CD时间
		tavern.times = t.ts		--当日剩余次数
		tavern.desc = t.ds		--抽奖描述，用于运营支持
		tavern.gold  = t.gd
        tavern.tips = t.tips    --显示的tips
		_taverndata[i] = tavern	
	end
    table.sort(_taverndata,function(v1,v2) return v1.type<v2.type end)
end

--更新酒馆数据
function DataManager.updateTavernData(tif)
	for i=1,#_taverndata do
		for j=1,#tif do
			if tif[j].tp == _taverndata[i].type then
				_taverndata[i].coolTime = tif[j].cd  --冷却结束时间，为0则无CD时间
				_taverndata[i].times = tif[j].ts   --当日剩余次数
				_taverndata[i].desc = tif[j].ds  --抽奖描述，用于运营支持
                _taverndata[i].tips = tif[j].tips    --显示的tips		
			end
		end
	end
end

--更新抽奖数据
function DataManager.updateTavernDrawData(ti)
	for i=1,#_taverndata do
		if ti.tp == _taverndata[i].type then 
			_taverndata[i].coolTime = ti.cd		--冷却结束时间，为0则无CD时间
			_taverndata[i].times = ti.ts		--当日剩余次数
            _taverndata[i].tips = ti.tips       --显示的tips
			if ti.ds then
				_taverndata[i].desc = ti.ds		--抽奖描述，用于运营支持
			end
		end
	end
end

--获取酒馆数据
function DataManager.getTavernData()
	return DeepCopy(_taverndata)
end

--保存抽奖数据
function DataManager.saveLotteryData(lotdata)
	DataManager.InsertHero(lotdata.hero)
	
end

--保存图鉴数据
function DataManager.saveHandBookData(handbookdata)
	--静态数据
	_handbookdata = handbookdata
end

--获取图鉴数据
function DataManager.getHandBookData()
	return _handbookdata
end

--保存任务数据
function DataManager.saveTaskData(tasks)
    _task = DataTranslater.getTaskDic(tasks) 
end


--更新任务对象
function DataManager.updateTask(task)
	for i=1,#_task do
		if task.taskid == _task[i].taskid then 
			_task[i] = task
			return
		end
	end
end

--新增任务对象
function DataManager.insertTask(task)
	table.insert(_task,task)
end


--根据Id查找任务
function DataManager.getTaskById(tid)
    local tasks = DataManager.getTaskData()
    for i=1,#tasks do
        if tid == tasks[i].taskid then
            return tasks[i]
        end
    end
    return nil
end

--删除任务
function DataManager.removeTask(taskId)
	for i=#_task,1,-1 do
		if taskId== _task[i].taskid then 
			table.remove(_task, i)
			return
		end
	end
end

--获取任务数据
function DataManager.isHaveNewTask()
	for i=1,#_task do
		if _task[i].status  == 1 then 
			return true
		end
	end
	return false
end

--获取任务数据
function DataManager.getTaskData()
	return DeepCopy(_task)
end

--获取图鉴列表数据
function DataManager.getHandBookListData(type)
	local dataLists = DeepCopy(StaticDataManager.getDiagram(type))
    if not dataLists then return nil end
    
	local new_list = {}
	for i=1,#dataLists do
		local data_item = {}
		if type == 4 then
			data_item = DeepCopy(StaticDataManager.getEquipmentBySystemEquipId(dataLists[i].diagramAssId))
			data_item.icon = ResourcesManager.getToolIcon(data_item.imgId) 
		else 
			data_item = DeepCopy(StaticDataManager.getHeroBySystemHeroId(dataLists[i].diagramAssId))
			data_item.icon = ResourcesManager.getHeroIcon(data_item.imgId)
		end
		table.insert(new_list,data_item)
	end
	return new_list
end

--活动数据 activityList
function DataManager.saveActivityList(acs)
	_activityList =	DataTranslater.tranEvents(acs)
end

--获取活动数据 activityList
function DataManager.getActivityList()
	return _activityList
end

--吃包子时间段数据 recivePowerList
function DataManager.saveRecivePowerList(rpl)
	_recivePowerList =	DataTranslater.tranRecivePowerList(rpl)
	local data = {}
	for i=1,#_recivePowerList do
		data[i] = {}
		data[i].startTime = _recivePowerList[i].startTime
		data[i].endTime = _recivePowerList[i].endTime
		if _recivePowerList[i].times < 5 then
			data[i].isShow = true
		else
			data[i].isShow = false
		end
	end
	data.eventId = 1
	DataManager.addToEventTag(data)
end

--吃包子时间段数据 recivePowerList
function DataManager.getRecivePowerList()
	return _recivePowerList
end

--签到奖励信息 checkInDropList
function DataManager.saveCheckInDropList(cidr)
	_checkInDropList =	DataTranslater.tranCheckInDropList(cidr)
	if not _checkInDropList then return end
	for i=1,#_checkInDropList do
		if _checkInDropList[i].day < _checkInInfo.day then
			_checkInDropList[i].isChechIn = true	
		end
	end
end

--更新奖励信息 checkInDropList
function DataManager.updateUserCheckInDropList(id)
	_checkInInfo.day = id
	_checkInInfo.checkIn = 1
	for i=1,#_checkInDropList do
		if _checkInDropList[i].day < _checkInInfo.day then
			_checkInDropList[i].isChechIn = true	
		end
	end
end

--签到奖励信息 checkInDropList
function DataManager.getCheckInDropList()
	return _checkInDropList
end

--签到奖励信息 checkInDropList
function DataManager.getCheckInDropList(id)
	return _checkInDropList
end

--用户签到信息 checkInInfo
function DataManager.saveCheckInInfo(ciif)
	_checkInInfo =	DataTranslater.tranCheckInInfo(ciif)
end

--用户签到信息 checkInInfo
function DataManager.getCheckInInfo()
	return _checkInInfo
end

--获取用户等级对应的初始经验值
function DataManager.getExpByUserLevel(userLevel)
    return StaticDataManager.getExpByUserLevel(userLevel)
end

--获取最新公告数据
function DataManager.getLatestNews()
    return StaticDataManager.getLatestNews()
end

--获得攻略条目数据
function DataManager.getRaidersItemById(Id)
    return StaticDataManager.getRaidersItemById(Id)
end

--获取攻略数据
function DataManager.getRaiders()
    return StaticDataManager.getRaiders()
end

--随机取名称
function DataManager.getRandomName()
    return StaticDataManager.getRandomName()
end


--返回最大排名
function DataManager.getRankMax()
    return MAX_RANK
end

--获取排行积分
function DataManager.getRankSocre(rank)
    if not rank then return nil end
    if rank > MAX_RANK then rank=MAX_RANK end--大于最大排名的用户，显示最大排名的积分
    return StaticDataManager.getRankSocre(rank)
end

--读取活动数据
function DataManager.loadEvents()
    local eventslist = StaticDataManager.getEvents()
	if not eventslist then return nil end
	_events = eventslist
	for i=1,#_events do
		_events[i].icon = ResourcesManager.getEventImg(_events[i].imgId)
	end
end

--读取活动数据
function DataManager.getEvents()
    if not _events then return nil end
    return _events
end

--读取活动数据
function DataManager.getEventsByFilter(Id)
    if not _events then return nil end
	local event_list = {}
	local filter_list = {}
	for i=1,#_events do
		local item = {}
		item  = DeepCopy(_events[i])
		if item.eventsId == Id or item.imgId == 0 then
			-- item.imgId = 0
			-- item.icon = ResourcesManager.getEventImg(item.imgId)
			-- item.panel_name = ""
			-- table.insert(filter_list,item)
		else
			table.insert(event_list,item)
		end
		
	end
	
	for j=1,#filter_list do
		local filter_item = {}
		filter_item  = DeepCopy(filter_list[j])
		table.insert(event_list,filter_item)
	end
	
    return event_list
end

--添加活动提示数据
function DataManager.addToEventTag(data)
	if _event_tag then
		_event_tag[data.eventId] = data
	end
end

--获取活动提醒标志位
function DataManager.isShowEventTag()
	local current_time = DataManager.getServerSystemTimeNow()
	for k,v in pairs(_event_tag) do
		for i=1,#v do
			if current_time > v[i].startTime and current_time < v[i].endTime then
				if v[i].isShow then
					return true
				end
			end 
		end
	end
	return false
end

--设置活动提醒标志位
function DataManager.setEventTagToDone(eventId)
	local current_time = os.time()*1000
	local event = _event_tag[eventId]
	if event then
		for i=1,#event do
			if current_time > event[i].startTime and current_time < event[i].endTime then
				event[i].isShow = false
				_event_tag[eventId] = event
			end 
		end
	end
end


--获取小秘书数据
function DataManager.loadSecretary(secretaryId)
    local secretarylist = StaticDataManager.getSecretary()
    _secretary = secretarylist[secretaryId]

end

--获取小秘书头像
function DataManager.getSecretaryImg(secretaryId)
	if not _secretary then return end
    return ResourcesManager.getNpcImg(_secretary.imgId)
end

--获取小秘书名字
function DataManager.getSecretaryName()
	if not _secretary then return end
    return _secretary.name
end

--获取小秘书随机提示语
function DataManager.getSecretaryRandomContent(msgId)
    local len = #_secretary.randomContent
    return _secretary.randomContent[(msgId + 1) % len + 1].content
end

--获取小秘书指定条件提示语
function DataManager.getSecretaryConditionContent(key)
	if not _secretary then return end
	local key_value = {}
	for k,v in pairs(_secretary.conditionContent) do
		if k == key then
			key_value = v
		end
	end
    return _secretary.conditionContent[key]
end

--获取精英副本出征地图列表
function DataManager.getEliteMapList()
    local maxSceneId = StaticDataManager.getSceneId(_eliteForcesIdMax)
    local maxMapId = math.ceil((maxSceneId%10000)/10)
    if maxMapId<=0 then maxMapId = 1 end
    
    local mapList = {}
    for i=1,maxMapId do
        table.insert(mapList,DataManager.getEliteMap(i))
    end
    return mapList
end

--根据场景id，即所在普通地图的id
function DataManager.getNormalMapIdFromSceneId(sceneId)
    local mapId = 1
    if not sceneId then 
        local maxSceneId = StaticDataManager.getSceneId(_forcesIdMax)
        mapId = math.ceil(maxSceneId/10)
    else
        mapId = math.ceil(sceneId/10)
    end
    if mapId<1 then mapId = 1 end
    return mapId
end

--根据场景id，即所在精英地图的id
function DataManager.getEliteMapIdFromSceneId(sceneId)
    local mapId = 1
    if not sceneId then 
        local maxSceneId = StaticDataManager.getSceneId(_eliteForcesIdMax)
        mapId = math.ceil((maxSceneId%10000)/10)
    else
        mapId = math.ceil((sceneId%10000)/10)
    end
    if mapId<1 then mapId = 1 end
    return mapId
end

--获取普通副本出征地图列表
function DataManager.getNormalMapList()
    local maxSceneId = StaticDataManager.getSceneId(_forcesIdMax)
    local maxMapId = math.ceil(maxSceneId/10)
    if maxMapId<=0 then maxMapId = 1 end

    local mapList = {}
    for i=1,maxMapId do
        table.insert(mapList,DataManager.getNormalMap(i))
    end
    return mapList
end

--获取普通副本出征地图
function DataManager.getNormalMap(mapId)
    local START_OF_NORMAL = 0--精英副本编号以1开始,场景id编码偏移为0
    local map = {}
    local sceneList = {}
    local posList = {}
    map.sceneList = sceneList
    map.posList = posList
    map.id = mapId
    
    local maxSceneId = StaticDataManager.getSceneId(_forcesIdMax)
    for i=1,10 do
        local sceneId = START_OF_NORMAL + (mapId-1)*10 + i  --每张地图上有10个场景
        local scene = DeepCopy(StaticDataManager.getSceneById(sceneId))
        scene.isOpen = false 
        scene.isTop = false
        scene.isClose = false
        if sceneId <= maxSceneId then
            scene.isOpen = true 
        else
            scene.isClose = true
        end
        
        if sceneId == maxSceneId then
            scene.isTop = true
        end 
        scene.sceneId = sceneId
        table.insert(sceneList,scene)
        
        local p = StaticDataManager.getScenePosition(sceneId)
        if not p then p = {x=0,y=0} end
        
        table.insert(posList,{x=p.x,y=p.y})
    end
    return map
end


--获取精英副本出征地图
function DataManager.getEliteMap(mapId)
    local START_OF_ELITE = 20000--精英副本编号以20001开始,场景id编码偏移为20000
    local map = {}
    local sceneList = {}
    local posList = {}
    map.sceneList = sceneList
    map.posList = posList
    map.id = mapId
    
    local maxSceneId = StaticDataManager.getSceneId(_eliteForcesIdMax)
    for i=1,10 do
        local sceneId = START_OF_ELITE+(mapId-1)*10 + i  --每张地图上有10个场景
        local scene = DeepCopy(StaticDataManager.getSceneById(sceneId))
        scene.isOpen = false 
        scene.isTop = false
        scene.isClose = false
        if sceneId <= maxSceneId then
            scene.isOpen = true 
        else
            scene.isClose = true
        end
        
        if sceneId == maxSceneId then
            scene.isTop = true
        end 
        scene.sceneId = sceneId
        scene.is_kill_all_forces_in_secen = DataManager.isKillAllForcesInScene(sceneId)
        table.insert(sceneList,scene)
        
        local p = StaticDataManager.getScenePosition(sceneId)
        if not p then p = {x=0,y=0} end
        
        table.insert(posList,{x=p.x,y=p.y})
    end
    return map

end

--判断某个场景是否所有怪物部队都已被打
function DataManager.isKillAllForcesInScene(sceneId)
    local forcesList = StaticDataManager.getForcesListBySceneId(sceneId)
    for k,v in pairs(forcesList) do
        local times = _forces_user_dic[v.forcesId] and _forces_user_dic[v.forcesId].times or 0
        if times < v.timesLimit then
            return false
        end
    end
    return true
end

--重置副本
function DataManager.ResetCurrentEliteMap(mapId)
	local map_Data = DataManager.getEliteMap(mapId)
	local sceneList = map_Data.sceneList
	for i=1, #sceneList do
		local scene = sceneList[i]
		local forcesList = StaticDataManager.getForcesListBySceneId(scene.sceneId)
		if not forcesList then return end
		
		for i=1,#forcesList do
			local force = _forces_user_dic[forcesList[i].forcesId]
            if force then
			    force.times = 0	
            end
		end
	end

end

--获取剧情副本某个senceId下的最后一个force是否被打过
function DataManager.isFinishLastEliteForce(sceneId)
    local forcesList = DataManager.getAssaultEliteScene(sceneId)
    local length = #forcesList
    local force = forcesList[length]
    if force ~= nil then 
        if force.forcesId >= 1 then 
            return true
        end
    end
    return false
end

--获取训练副本某个senceId下的最后一个force是否被打过
function DataManager.isFinishLastForce()
    local lastForcesId = DataManager.getNormalMapListLastForcesId()
    local force = DataManager.getForcesById(lastForcesId)
    if force ~= nil and force.times ~= nil then 
        if force.times >= 1 then 
            return true
        end
    end
    return false
end

--突击扫荡剧情副本
function DataManager.ResetAssaultEliteScene(sceneId)
	local forcesList = DataManager.getAssaultEliteScene(sceneId)
	if not forcesList then return end
	
	for i=1,#forcesList do
		local force = forcesList[i]
		DataManager.ResetAssaultEliteSceneItemByForcesId(force)
	end

end

--突击扫荡剧情副本
function DataManager.ResetAssaultEliteSceneItemByForcesId(force)
	if not force then return end
	_forces_user_dic[force.forcesId] = {forcesId=force.forcesId,times=force.timesLimit}	
end

--获取剧情副本出征地图列表最后一关最后一个副本
function DataManager.getEliteMapListLastForcesId()
    local mapList_temp = DataManager.getEliteMapList()
	local last_mapitem
	local LastForcesId
	if mapList_temp and #mapList_temp > 0 then
		local last_mapList = mapList_temp[#mapList_temp].sceneList
		last_mapitem = last_mapList[#last_mapList].sceneId
	end
	if last_mapitem then
		local last_ForcesList = DataManager.getOpenedForcesList(last_mapitem)
		if last_ForcesList and #last_ForcesList > 0 then
			LastForcesId = last_ForcesList[1].forcesId
		end
	end
    return LastForcesId
end

--获取普通副本出征地图列表最后一小旗子的最后一个部队Id
function DataManager.getNormalMapListLastForcesId()
    local mapList_temp = DataManager.getNormalMapList()
	local last_mapitem
	
	if mapList_temp and #mapList_temp > 0 then
		local last_mapList = mapList_temp[#mapList_temp].sceneList
		last_mapitem = last_mapList[#last_mapList].sceneId
	end

    local LastForcesId
	if last_mapitem then
		local last_ForcesList = StaticDataManager.getForcesListBySceneId(last_mapitem)
		LastForcesId = last_ForcesList[1].forcesId
	end
    return LastForcesId
end

--战斗潜在掉落表
function DataManager.getForcesDrop(forcesId)
    local dropList  = StaticDataManager.getForcesDrop(forcesId)
    local ret = {}
    if dropList then
        for i=1,#dropList do
            -- --只显示2001:装备,3001:卡牌
            -- if dropList[i].toolType == 2001 or dropList[i].toolType == 3001 or dropList[i].toolType == 1001 then     --toolType 2:银币,5:经验,2001:装备,3001:卡牌 1001 材料
			table.insert(ret,DeepCopy(dropList[i]))

        end
    end
    return ret
end

--获取扫荡信息
function DataManager.getSweepInfo()
  return _sweep_info
end

--获取战斗特效描述信息
function DataManager.getFightEffect(effect_id)
    return StaticDataManager.getFightEffectRes(effect_id)
end

--保存商城商品列表数据
function DataManager.saveGoodList( productList )
    --使用DataTranslater进行翻译后保存
    _product_list = DataTranslater.tranProductList(productList)
end
--获取商城商品列表数据
function DataManager.getGoodList()
    return _product_list 
end

--保存武将商品列表数据
function DataManager.saveHeroGoodList( _productList )
    --使用DataTranslater进行翻译后保存
    _hero_product_list = DataTranslater.tranHeroProductList(_productList)
end
--获取武将商品列表数据
function DataManager.getHeroGoodList()
    return _hero_product_list 
end

--保存VIP商城商品列表数据
function DataManager.saveVipGoodList( productList )
    --使用DataTranslater进行翻译后保存
    _vip_product_list = DataTranslater.tranVIPProductList(productList)
end
--获取VIP商城商品列表数据
function DataManager.getVipGoodList()
    return  DeepCopy(_vip_product_list)
end
--根据玩家vip等级获取vip商城列表
function DataManager.getVipGoodListByLv()
    local GoodListByLv = {}
    for i=1,#_vip_product_list do
        if _vip_product_list[i].see_VipLevel <= _user_info.vipLevel then
            table.insert(GoodListByLv,_vip_product_list[i])
        end
    end
    return  GoodListByLv   
end 

--是否已获取武将商品列表数据
function DataManager.isCacheHeroGoodList()
    return _hero_product_list and #_hero_product_list > 0
end

--是否已获取商品列表数据
function DataManager.isCacheGoodList()
    return _product_list and #_product_list > 0 
end

--获取武将打折状态
function DataManager.getHeroGoodDiscountStatus()
    return _heroGoodDiscount
end

--获取道具打折状态
function DataManager.getToolGoodDiscountStatus()
    return _toolGoodDiscount
end

--获取vip商城打折状态
function DataManager.getVipGoodDiscountStatus()
    return _vipGoodDiscount
end

--保存武将打折状态
function DataManager.saveHeroGoodDiscountStatus(status)
    _heroGoodDiscount = status
end

--保存道具打折状态
function DataManager.saveToolGoodDiscountStatus(status)
    _toolGoodDiscount = status
end

--保存vip商城打折状态
function DataManager.saveVipGoodDiscountStatus(status)
    _vipGoodDiscount = status
end 

--获取战报样例
function DataManager.getTestFightReport()
    return StaticDataManager.getTestFightReport()
end

--获取演示战报
function DataManager.getDemoFightReport()
    return StaticDataManager.getDemoFightReport()
end

--保存游戏启动时间
function DataManager.saveGameStartTime( startTime )
    --只保存第一次的启动时间
    if _gameStartTime == nil then
        _gameStartTime = startTime
    end
end
--获取游戏启动时间
function DataManager.getGameStartTime(  )
    return _gameStartTime
end

--获取距离下次领取奖励的时间
function DataManager.getGameResetTime( )
    return _gameRestTime
end
--保存距离下次领取奖励的时间
function DataManager.saveGameResetTime( restTime ,current_time)
    --restTime 为服务器端绝对时间，需要转化为剩余的秒数
    --current_time 为启动计时器时的系统时间
    _gameRestTime = (restTime - DataManager.getServerSystemTimeNow())/1000
    _gameRestTime = current_time + _gameRestTime 
end

--保存在线礼包信息
function DataManager.saveOnlineAwardInfo( olgb )
    _online_award_info = DataTranslater.tranOnlineAwardInfo(olgb)
    -- _online_award_info.subType
    -- _online_award_info.reciveTime
    -- _online_award_info.time
end 

--获取在线礼包信息
function DataManager.getOnlineAwardInfo()
    return _online_award_info
end

--获取在线礼包静态数据
function DataManager.getStaticAwardInfo()
    return StaticDataManager.getGetOnlineAwardInfo()
end

function DataManager.getGiftInfoById(giftBagId)
	if not _giftbaglist then _giftbaglist = StaticDataManager.getGiftbagDropTool() end
	local result = {}
    for i=1,#_giftbaglist do
		local _giftItem = _giftbaglist[i]
        if _giftItem.giftBagId == giftBagId then
            --toolType 1代表金币，2代表银币，只有这两个是需要特殊处理
            if _giftItem.toolType == 1 or _giftItem.toolType == 2 
                or _giftItem.toolType == 6 or _giftItem.toolType == 7 then
                if _giftItem.toolType == 1 then --金币
                    _giftItem.icon = "events/online_gifits_gold.png"
                elseif _giftItem.toolType == 2 then --银币
                    _giftItem.icon = "events/online_gifts_silver.png"
                elseif _giftItem.toolType == 6 then --武将背包
                    _giftItem.icon = "res/tool/400016.png"
                elseif _giftItem.toolType == 7 then --装备背包
                    _giftItem.icon = "res/tool/400018.png"
                end
            else
                --获取Icon图片
                _giftItem.icon = ResourcesManager.getHeadPathByIdType(_giftItem.toolId,_giftItem.toolType)
            end
            table.insert(result,_giftItem)
        end
    end
    return result
end

--获取礼包详细信息
function DataManager.getGiftInfo(subType)
    local data = StaticDataManager.getGetOnlineAwardInfo()
    --获取对应的礼包ID
    local giftBagId
    for i=1,#data do
        if data[i].subType == subType then
            giftBagId = data[i].giftBagId
            break
        end
    end

    --获取礼包详细信息
    local result = DataManager.getGiftInfoById(giftBagId)
    return result
end

--获取活动活跃度
function DataManager.getEventsActLevel()
    return StaticDataManager.getEventsActLevel()
end

--获取活动活跃度奖励
function DataManager.getEventsTaskReward()
    return StaticDataManager.getEventsTaskReward()
end

--更新可购买次数
function DataManager.updateDailyRemainder(product,buyTimes)
    --buyTimes 已购买的数量， product 购买的物品
    for i=1,#_product_list do   --更新普通道具可购买次数
        if product.good_Id == _product_list[i].good_Id then
            if _product_list[i].dailyRemainder > 0 then
                _product_list[i].dailyRemainder = _product_list[i].dailyRemainder - buyTimes
            end
        end
    end
    
    for i=1,#_hero_product_list do  --更新武将道具可购买次数
        if product.good_Id == _hero_product_list[i].good_Id then
            if _hero_product_list[i].dailyRemainder > 0 then
                _hero_product_list[i].dailyRemainder = _hero_product_list[i].dailyRemainder - buyTimes
            end
        end
    end

    for i=1,#_vip_product_list do  --更新vip道具可购买次数
        if product.good_Id == _vip_product_list[i].good_Id then
            if _vip_product_list[i].dailyRemainder > 0 then
                _vip_product_list[i].dailyRemainder = _vip_product_list[i].dailyRemainder - buyTimes
            end
        end
    end
end
--更新总购买次数
function DataManager.updateTotalRemainder(product,buyTimes)
    for i=1,#_product_list do   --更新普通道具可购买次数
        if product.good_Id == _product_list[i].good_Id then
            if _product_list[i].totalRemainder > 0 then
                _product_list[i].totalRemainder = _product_list[i].totalRemainder - buyTimes
            end
        end
    end
    
    for i=1,#_hero_product_list do  --更新武将道具可购买次数
        if product.good_Id == _hero_product_list[i].good_Id then
            if _hero_product_list[i].totalRemainder > 0 then
                _hero_product_list[i].totalRemainder = _hero_product_list[i].totalRemainder - buyTimes
            end
        end
    end

    for i=1,#_vip_product_list do  --更新vip道具可购买次数
        if product.good_Id == _vip_product_list[i].good_Id then
            if _vip_product_list[i].totalRemainder > 0 then
                _vip_product_list[i].totalRemainder = _vip_product_list[i].totalRemainder - buyTimes
            end
        end
    end
end 

--武将技能
function DataManager.saveHeroSkillLists(heroSkillList)
	_heroSkillList = DataTranslater.tranHeroSkillList(heroSkillList)
	if _heroSkillList == nil then
		_heroSkillList = {}
	end
end

--学习武将技能
--FIXME 此方法为添加动作，里面不能包含删除动作
--FIXME 此接口返回的数据，应该为增量而不是全量，考虑修改接口，但此问题不是最急
function DataManager.AddHeroSkill(hero)
	for k,v in pairs(hero) do
		local h = DataTranslater.tranHeroSkill(v) --添加新技能
		table.insert(_heroSkillList,h)
	end
end

function DataManager.ReplaceHeroSkill(userHeroId,hero)
	DataManager.removeHeroSkill(userHeroId)
	DataManager.AddHeroSkill(hero)
end

function DataManager.UpdteHeroSkillList(hero)
	for m,n in pairs(hero) do
		for k,v in pairs(_heroSkillList) do
			if n.sgid == v.skillGroupId then
				v.skillId = n.skid
				break
			end
		end
	end
end

function DataManager.getHeroSkill(userHeroId)
	local list = {}
	for k,v in pairs(_heroSkillList) do
		if userHeroId == v.userHeroId then
			list[#list+1] = v
		end
	end
	
	table.sort(list,function(a,b) 
		return a.skillGroupId > b.skillGroupId
	end)
	return list
end

--删除武将计谋
function DataManager.removeHeroSkill(userHeroId)
	for i=#_heroSkillList,1,-1 do
		if userHeroId == _heroSkillList[i].userHeroId then
			table.remove(_heroSkillList,i)
		end
	end
end

function DataManager.getHeroSkillLists()
	return _heroSkillList 
end

--武将被动技能
function DataManager.getSystemPassiveSkill()
	return StaticDataManager.getSystemPassiveSkill()
end

function DataManager.getSystemPassiveSkillGroundId(skillId,skillGroupId)
	local sp = {}
	local passive = StaticDataManager.getSystemPassiveSkill()
	for k,v in pairs(passive) do
		if v.skillId == skillId and v.skillGroupId == skillGroupId then
			sp = v
			break
		end
	end
	return sp
end

function DataManager.getSystemPassiveSkillMaxValue(skillGroupId)
	local value = 0
	local valArray  = {}
	local passive = StaticDataManager.getSystemPassiveSkill()
	for k,v in pairs(passive) do
		if v.skillGroupId == skillGroupId then
			valArray[#valArray+1] = v
		end
	end
	
	for k,v in pairs(valArray) do
		if value < v.value then
			value = v.value
		end
	end
	return value
end


--获取技能升阶所需技能书的道具id
function DataManager.getToolIdForUpgradeBook(skillGroupId)
	local upgrade = StaticDataManager.getSystemSkillUpgrade(skillGroupId)
    return upgrade and upgrade.needToolId
end

--判断升阶的技能是否存在
function DataManager.getUpgradeBookExist(skillGroupId)
	local needToolId
	local upgrade = StaticDataManager.getSystemSkillUpgrade(skillGroupId)
	if upgrade then
        needToolId = upgrade.needToolId
    end
	
	local flag = false
	if needToolId then
		local bookSkill = DataManager.getToolBySkill()
		for k,v in pairs(bookSkill) do
			if v.toolId == needToolId then
				flag  = true
				break
			end
		end
	end
	
	return flag,needToolId
end

--武将技能组
function DataManager.getSystemSkillGroup()
	return StaticDataManager.getSystemSkillGroup()
end

--计算训练的银币
function DataManager.getSystemSkillTrainPrice(groundList)
	local trainPrice = {}
	local lockPrice = {}
	local grounp = StaticDataManager.getSystemSkillGroup()
	for m,n in pairs(groundList)do
		for k,v in pairs(grounp) do
			if v.skillGroupId == n then
				trainPrice[#trainPrice+1] = -v.trainPrice
				lockPrice[#lockPrice+1] = -v.lockPrice
			end
		end
	end
	return trainPrice,lockPrice
end

function DataManager.getToolBySkill()
	local SKILL_TYPE = 6001--技能的类型
	return DataManager.getToolByType(SKILL_TYPE)
end

--获取低等级的技能书
function DataManager.getToolBySkillColor()
	local temp = {}
	local data = DataManager.getToolBySkill()
	for k,v in pairs(data) do
		if v.color == 1 then
			temp[#temp+1] = v
		end
	end
	return temp
end


--获取转生塔静态数据
function DataManager.getSystemTowerStageByIndex(_index)
	return DeepCopy(StaticDataManager.getSystemTowerStageByIndex(_index))
end

--根据id,获取转生塔地图数据
function DataManager.getSystemTowerMap(towerMapId)
    return StaticDataManager.getSystemTowerMap(towerMapId)
end

--保存播放状态  key 为音乐的名称，value为true或false
function DataManager.updateBgMusicPlayedMap(key,value)
    _bg_music_played_map[key] = value
end

--返回指定名称的音乐文件的播放状态
function DataManager.getBgMusicPlayedStatus(key)
    if _bg_music_played_map then
        if _bg_music_played_map[key] == nil then
            return false
        end
        return _bg_music_played_map[key]
    end
    return false
end

--重置背景音乐播放状态
function DataManager.resetBgMusicPlayedStatus()
    if _bg_music_played_map == nil then return end
    for k,v in pairs(_bg_music_played_map) do
        _bg_music_played_map[k] = false
    end
end

--获取Boss数据
function DataManager.getBossData() return _bossData end 

--保存Boss数据
function DataManager.saveBossData(bossData) _bossData = bossData end

--清理旧的boss信息，以便进入地图进，重新摘取新的boss信息
function DataManager.cleanBossData() _bossData = nil end

--根据地图ID去获取当前地图信息
function DataManager.getBossListDataByMapID(mapId)
    if not _bossListData then
        return nil
    end
    for i,v in ipairs(_bossListData) do
        if  mapId == v.mapId then
            return v
        end
    end
    return nil
end

--保存boss列表对象
function DataManager.saveBossListData(bossListData) _bossListData = bossListData end

--清理bossList信息，以便后续重新加入数据
function DataManager.cleanBossListData() _bossListData = nil end

--返回bossList列表
function DataManager.getBossListData() return _bossListData end

--更新bossList

--保存队伍成员列表
function DataManager.saveBossTeamData(teamData) _teamData = teamData end

--从队伍中删除成员，并设置新的队长
--captainId可能为nil
function DataManager.removeBossTeamMember(playerId,captainId)
    if not _teamData then return end
    for i=#_teamData.members,1,-1 do
        local member = _teamData.members[i]
        cclog("member.playerId="..member.playerId)
        if member.playerId == playerId then 
            cclog("remove playerId="..playerId)
            table.remove(_teamData.members,i)
        end
        if captainId and member.playerId == captainId then
            member.isCaptain = true
        end
    end
    
    if captainId then
        _teamData.captainIsMe = captainId == DataManager.getUserPlayerId() --更新，我是否是队长
    end
end

--向队伍中添加单个成员
function DataManager.addBossTeamMember(teamMember) table.insert(_teamData.members,teamMember) end

--获取队伍列表
function DataManager.getBossTeamData() return _teamData end

--清空队伍列表
function DataManager.cleanBossTeamData() _teamData = nil end

-- 保存挑战boss的队伍列表
function DataManager.saveBossTeamList(teamData) 
    _teamList = teamData  
end

--获取挑战boss队伍列表
function DataManager.getBossTeamList() return _teamList end

--向队伍列表中添加单个队伍
function DataManager.addBossTeam(team) 
    local  t = DataTranslater.tranBossTeamData(team)
    table.insert(_teamList,1,t)
end

-- 更改队伍列表中的单个队伍
function DataManager.updateBossTeam(team)
    if not _teamList then return end
    local  t = DataTranslater.tranBossTeamData(team)
    for i=1,#_teamList do
        if _teamList[i].teamId == t.teamId then
            _teamList[i] = t
            break
        end
    end

end

-- 删除队伍列表单个队伍
function DataManager.removeBossTeam(tid)
    if not _teamList then return end
    for i=1,#_teamList do
        if _teamList[i].teamId == tid then
            table.remove(_teamList,i)
            break
        end
    end
end

--清空挑战boss队伍列表
function DataManager.cleanBossTeamList() _teamList = nil end

--获取转生数据
function DataManager.getRegenerateFilterByUserHeroId(systmeId)
	local regenerateFilter=StaticDataManager.getSystemRegenerateFilter()
	if regenerateFilter then
		for i=1,#regenerateFilter do
			-- cclog("regenerateFilter[i].preHeroId:"..regenerateFilter[i].preHeroId.." "..systmeId)
			if regenerateFilter[i].preHeroId==systmeId then
				return regenerateFilter[i]
			end
		end
	end
    return nil
end

--设置是否有新的免费招募的武将
function DataManager.setHaveNewHero(isT)
    _hasNewHero = isT
end

--判断是否有新的免费招募的武将
function DataManager.isHaveNewHero()
    return _hasNewHero
end

-- pvp用户信息
function DataManager.setPvpUserInfo(info)
	_pvpUserInfo = info
end

function DataManager.getPvpUserInfo()
	return _pvpUserInfo
end

--pvp用户排行信息
function DataManager.setPvpRank(rank)
	_pvpRank = rank
end

function DataManager.getPvpRank()
	return _pvpRank
end

--pvp奖励信息
function DataManager.setPvpReward(reward)
	_pvpReward = reward
end

function DataManager.getPvpReward()
	return _pvpReward
end

function DataManager.clearPvpData()
	_pvpRank = nil
	_pvpReward = nil
	_pvpUserInfo = nil
	_pvpFightRecord = nil
end

--百人斩配置
function DataManager.savePvpArenaConfig(pvparenaConfig)
	if pvparenaConfig == nil then
		pvparenaConfig = {}
		pvparenaConfig.st = os.time()
		pvparenaConfig.et = os.time()
	end
	_pvpStartTime = (pvparenaConfig.st - DataManager.getServerSystemTimeNow())/1000 --pvp开始倒计时
	_pvpEndTime = (pvparenaConfig.et - DataManager.getServerSystemTimeNow())/1000 --pvp结束倒计时
	_pvpStartTime = os.time() + _pvpStartTime 
    _pvpEndTime = os.time() + _pvpEndTime
end

--系统配置
function DataManager.saveSystemConfig(scfg)
    if not _systemConfig then _systemConfig = {} end
	if not scfg then scfg={} scfg.ack=0 scfg.rt=0 end
    _systemConfig.is_open_ack = scfg.ack==1 --是否开启ack, 0不开启，1开启
    _systemConfig.request_time = scfg.rt==1 --是否开启request time, 0不开启，1开启
end

--是否开启调试，服务器的每个响应都返回ack
function DataManager.isOpenAck()
    return _systemConfig and _systemConfig.is_open_ack
end


--pvp开始时间
function DataManager.getPvpStartTime()
	return _pvpStartTime
end
--pvp结束时间
function DataManager.getPvpEndTime()
	return _pvpEndTime
end

--兑换
function DataManager.getToolExchange()
	return StaticDataManager.getToolExchange()
end

--根据道具类型和ID获取道具信息
function DataManager.getToolsInfoByToolTypeAndId(item)
    local info
    if tonumber(item.type) or tonumber(item.toolType)  == 1001 then--材料
        info = DataManager.getToolById(item.toolId)
    elseif tonumber(item.type) or tonumber(item.toolType) == 2001 then --装备
        info = DataManager.getEquipmentBySystemEquipId(item.toolId)
    elseif tonumber(item.type) or tonumber(item.toolType) == 3001 then --武将
        info = DataManager.getHeroBySystemHeroId(item.toolId)
    elseif tonumber(item.type) or tonumber(item.toolType) == 4001 then --宝箱
        info = DataManager.getToolById(item.toolId)
    elseif tonumber(item.type) or tonumber(item.toolType) == 5001 then --卡牌碎片
        info = DataManager.getToolById(item.toolId)
    elseif tonumber(item.type) or tonumber(item.toolType) == 6001 then --技能书
        info = DataManager.getToolById(item.toolId)
    elseif tonumber(item.type) or tonumber(item.toolType) == 1 then --元宝
        info = {}
        info.icon = "events/online_gifits_gold.png"
        info.name = "元宝"
        info.color = 3
    elseif tonumber(item.type) or tonumber(item.toolType) == 2 then --银币
        info = {}
        info.icon = "events/online_gifts_silver.png"
        info.name = "银币"
        info.color = 0
    elseif tonumber(item.type) or tonumber(item.toolType) == 9 then --神魂
        info = {}
        info.icon = "res/tool_icon/9.png"
        info.name = "神魂"
        info.color = 0
    else--实在是没有的，就去道具表上进行查找
        info = DataManager.getToolById(item.toolId)
    end
    return info
end
--
function DataManager.getToolExchangeInfo(items)
	local imgId
	local toolName
	if tostring(items.toolType) == "1" then
		imgId = "events/online_gifits_gold.png"
		toolName = "元宝"
	elseif tostring(items.toolType) == "2" then
		imgId = "events/online_gifts_silver.png"
		toolName = "银币"
	elseif tostring(items.toolType) == "3" then
		imgId = ""
		toolName = "军令"
	elseif tostring(items.toolType) == "4" then
		imgId = ""
		toolName = "休力"
	elseif tostring(items.toolType) == "5" then
		imgId = ""
		toolName = "经验值"
	elseif tostring(items.toolType) == "6" then
		imgId = "res/tool_io/400016.png"
		toolName = "武将背包"
	elseif tostring(items.toolType) == "7" then
		imgId = "res/tool_io/400018.png"
		toolName = "装备背包"
    elseif tonumber(items.type) or tonumber(items.toolType) == 9 then --神魂
        imgId = "res/tool_icon/9.png"
        toolName = "神魂"
	elseif tostring(items.toolType) == "1001" then --材料
		local tools = DataManager.getToolById(items.toolId)
		imgId = string.format("res/tool/%d.png",tools.imgId)
		toolName = tools.name
	elseif tostring(items.toolType) == "2001" then --装备
		local equip = DataManager.getEquipmentBySystemEquipId(items.toolId)
		imgId = string.format("res/tool/%d.png",equip.imgId)
		toolName = equip.equipName
	elseif tostring(items.toolType) == "3001" then --武将
		local hero = DataManager.getHeroBySystemHeroId(items.toolId)
		imgId = string.format("res/hero_icon/%d.png",hero.imgId)
		toolName = hero.heroName
	elseif tostring(items.toolType) == "4001" then --宝箱
		local tools = DataManager.getToolById(items.toolId)
		imgId = string.format("res/tool/%d.png",tools.imgId)
		toolName = tools.name
	elseif tostring(items.toolType) == "5001" then --卡牌碎片
		local tools = DataManager.getToolById(items.toolId)
		imgId = string.format("res/tool/%d.png",tools.imgId)
		toolName = tools.name
	elseif tostring(items.toolType) == "6001" then --技能书
		local skill = DataManager.getToolById(items.toolId)
		imgId = string.format("res/tool/%d.png",skill.imgId)
		toolName = skill.name
    else
        local tools = DataManager.getToolById(items.toolId)
        imgId = string.format("res/tool/%d.png",tools.imgId)
        toolName = tools.name
	end
	return imgId,toolName
end


--活跃度数据保存
function DataManager.saveActivityLevelList(pt,activityTaskList,rewardIdList)
    _activity_pt = pt
    _activity_activityTaskList = activityTaskList
    _activity_rewardIdList = rewardIdList
end


--获取活跃度数据
function DataManager.getActivityLevelList()
    return _activity_pt,_activity_activityTaskList,_activity_rewardIdList
end

--单笔充值列表保存
function DataManager.saveUserOncePayRewards(payRewardsList)
    _activity_payRewardsList = payRewardsList
end

--单笔充值更新列表
function DataManager.setUserOncePayRewards(msgObj)
    --_activity_payRewardsList = payRewardsList
     for k,v in pairs(_activity_payRewardsList) do
        local rewardId = v.rewardId
        if msgObj.rid == rewardId then
             v.times = msgObj.ts
             v.status = msgObj.st
        end
    end
end

--获取单笔充值列表
function DataManager.getUserOncePayRewards()
    return _activity_payRewardsList
end

--累计充值列表保存
function DataManager.saveUserTotalPayRewards(payRewardsList)
    _activity_totalPayRewardsList = payRewardsList
end


--累计充值更新列表
function DataManager.setUserTotalPayRewards(msgObj)
    --_activity_payRewardsList = payRewardsList
     for k,v in pairs(_activity_totalPayRewardsList) do
        local rewardId = v.rewardId
        if msgObj.rid == rewardId then
             v.times = msgObj.ts
             v.status = msgObj.st
        end
    end
end


--获取累计充值列表
function DataManager.getUserTotalPayRewards()
    return _activity_totalPayRewardsList
end




--积天充值列表保存
function DataManager.saveUserTotalDayPayRewards(payRewardsList)
    _activity_totalDayPayRewardsList = payRewardsList
end

--积天充值更新列表
function DataManager.setUserTotalDayPayRewards(msgObj)
     for k,v in pairs(_activity_totalDayPayRewardsList) do
        local rewardId = v.rewardId

        if msgObj.rid == rewardId then
             v.st = msgObj.st
        end
    end
end

--获取积天充值列表
function DataManager.getUserTotalDayPayRewards()
    return _activity_totalDayPayRewardsList
end

--获取pvp比赛结果记录
function DataManager.getPvpFightRecord()
	return _pvpFightRecord
end

function DataManager.setPvpFightRecord(record)
	if _pvpFightRecord == nil then
		_pvpFightRecord = {}
	end
	
	if #_pvpFightRecord >= 100 then
		table.remove(_pvpFightRecord,100)
	end
	table.insert(_pvpFightRecord,1,record)
end

--对于的新手引导
function DataManager.saveUserGuideKey(rgs)
	if rgs then
		local data = Split(rgs,",")
		for k,v in pairs(data)do
			_userGuide[v] = 1
		end
	end
end

function DataManager.getUserGuideKey(key)
	return _userGuide[key]
end

function DataManager.setUserGuideKey(key)
	_userGuide[key] = 1
end

--保存用户是否有打折信息
function DataManager.saveUserToolDiscounts(dis)
    _toolDiscounts = dis
    --_toolDiscounts = 0
end

--保存用户是否有打折信息
function DataManager.getUserToolDiscounts()
   return _toolDiscounts
end

--获取征讨提醒状态
function DataManager.getEliteTipsStatus()
    return _isNeedShowEulitTips
end

--保存征讨提醒状态
function DataManager.saveEliteTipsStatus( status )
    _isNeedShowEulitTips = status
end

--获取该Scene的最后一个怪物部队的Id
function DataManager.getMaxForcesIdBySence(sceneId)
    local forcesList = StaticDataManager.getForcesListBySceneId(sceneId)
    -- local size = #forcesList
    return forcesList[1].forcesId
end

--保存邮件列表
function DataManager.saveEmail(data)
	cclogtab(data)
	_emailData=data
end

--添加新邮件
function DataManager.insertEmail(data)
	if data then
		for i=1,#data do
			if data[i] then
				if not _emailData then
					_emailData={}
				end
				table.insert(_emailData,data[i])
			end
		end
	end
end

--获取邮件列表 类型：1 私人 2系统
function DataManager.getEmailByType(t)
	local emails={}
	if _emailData then
	for i=1,#_emailData do
		if _emailData[i] and _emailData[i].tp==t and _emailData[i].et >= DataManager.getServerSystemTimeNow() then
			table.insert(emails,_emailData[i])
		end
	end
	end
	return emails
end

function DataManager.getEmailMaxMid()
	if _emailData and #_emailData>0 then
		local maxMid=0
		for i=#_emailData,1,-1 do
			if _emailData[i]  then
			-- cclog("_emailData[i]:".._emailData[i].mid)
			if _emailData[i].mid>maxMid then
				maxMid=_emailData[i].mid
			end
			end
		end
		cclog("maxMid:"..maxMid)
		return maxMid
	
	end
	return 0
end

--领取邮件附件
function DataManager.receiveEmailByMid(mid)
	if _emailData then
	for i=1,#_emailData do
		if _emailData[i] and _emailData[i].mid==mid then
			_emailData[i].rst=1
			_emailData[i].tls={}
			-- table.remove(_emailData,i)
		end
	end
	end
end

--更新邮件状态
function DataManager.updateEmailByMid(email)
	if _emailData then
	for i=1,#_emailData do
		if _emailData[i] and _emailData[i].mid==email.mid then
			_emailData[i]=email
		end
	end
	end
end

-- 设置新邮件提示
function DataManager.setNewEmail(bool)
	_isNewEmail=bool
end

-- 是否有新邮件
function DataManager.isNewEmail()
	return _isNewEmail
end

--删除邮件
function DataManager.deleteEmailByMid(mid)
	if _emailData then
	for i=#_emailData,1,-1 do
		if _emailData[i] and _emailData[i].mid==mid then
			table.remove(_emailData,i)
		end
	end
	end
end

--是否是出征活动
function DataManager.isCampaignActivity(forcesId)
    local sceneId = DataManager.getSceneId(forcesId)
    --数据约定
    --普通场景 sceneId < 10000
    --精英场景 sceneId >= 20000 sceneId <30000
    --活动场景 sceneId >= 30000 sceneId <40000
    --转生塔内 sceneId >= 40000 sceneId <50000
    return sceneId >= 30000 and sceneId < 40000
end

--保存背包最大容量
function DataManager.saveMaxBagNum(max)
    if max == nil then
        max = 800
    end
    _maxBagNum = max
end 

--获取背包最大容量
function DataManager.getMaxBagNum()
    return _maxBagNum
end 

--获取用户感恩节抽奖数据
function DataManager.getDrawData()
   return _drawData
end

--设置用户感恩节抽奖数据
function DataManager.setDrawData(value)
    _drawData = value
end

--获取感恩节积分排行榜数据
function DataManager.getDrawRank()
    return DeepCopy(_drawRank)
end

--设置感恩节积分排行榜数据
function DataManager.setDrawRank(value)
    _drawRank = value
end

--保存当前Panel名称
function DataManager.savePanelName(panelName)
    _currentPanelName = panelName
end

--获取当前Panel名称
function DataManager.getPanelName()
    return _currentPanelName
end 

--保存apkURl
function DataManager.saveApkUrl(url)
    _apkUrl = url
end

--获取apk分享地址
function DataManager.getApkUrl()
   return _apkUrl
end

--获取分享内容
function DataManager.getShareContent(withUrl)

    
    local server = ConfigManager.getServerName() or '';
    local nickName = DataManager.getNickName() or '';
    local code =DataManager.getUserPlayerId() or '0000';
    local url = '';
    if withUrl then 
        url = DataManager.getApkUrl()
    end 

	local api_share
	local osTarget = CCApplication:sharedApplication():getTargetPlatform() 
    if osTarget == kTargetAndroid then
		api_share = Config.api_share2
	elseif osTarget == kTargetIphone or osTarget == kTargetIpad then
		api_share = Config.api_share1
	else
		api_share = Config.api_share1
	end

    local content = "我在"..server.."服，昵称是"..nickName..api_share.." 成为我的合伙人吧。创建角色时输入我的邀请代码"..code.."，领取超值礼包，强烈推荐！！"

    return content

   
end

--获取30天登陆奖励信息
function DataManager.getThirtyDaysData()
    return DeepCopy(_thirtyDaysData)
end

--保存30天登陆奖励信息
function DataManager.saveThirtyDaysData(msgObj)
    _thirtyDaysData = msgObj
end


--获取30天登陆奖励状态
function DataManager.getGetUserLoginRewardInfo()
    return _getUserLoginRewardInfo
end

--保存三十天登陆奖励状态
function DataManager.savaGetUserLoginRewardInfo(value)
    _getUserLoginRewardInfo = value
end

--获取7天登陆奖励状态
function DataManager.getLoginRewardInfo()
    return _loginRewardInfo
end

--保存7天登陆奖励状态
function DataManager.savaLoginRewardInfo(value)
    _loginRewardInfo = value
end

--获取时限奖励礼包列表
function DataManager.getLimitedRewardList()
    return _limitedRewardList
end

--保存时限奖励礼包列表
function DataManager.saveLimitedRewardList(value)
    _limitedRewardList = value
end

--保存用户是否有时限奖励可以领取
function DataManager.saveLimOnlineReward(value)
    _limOnlineReward = value
end

--获取是否有时限奖励可领取
function DataManager.getLimOnlineReward()
    return _limOnlineReward
end

--set战斗活动对象
function DataManager.saveBattleStartBOList(value)
    _battleStartBOList = DataTranslater.tranFightActInfo(value)
end

--get战斗活动对象
function DataManager.getBattleStartBOList()
    return _battleStartBOList
end

--根据TYPE 获取活动对象列表
function DataManager.getBattleStartBOLisInfoByID(type)
    for i,v in ipairs(_battleStartBOList) do
        if type == _battleStartBOList[i].type then
            return _battleStartBOList[i]
        end
    end
end

--获取pkpage
function  DataManager.getPkPage()
    return _pkPage
end

--设定pkpage
function DataManager.setPkPage(pkPage)
   _pkPage = pkPage
end

--保存活动界面当前选中面板ID
function DataManager.saveEventsPanelCurSlect(par)
    _eventsPanelCurSlect = par
end

--获取活动界面当前选中面板ID
function DataManager.getEventsPanelCurSlect()
    return _eventsPanelCurSlect
end

----------------------war start--------------------------------
--获取国战对象
function DataManager.getWarInfo()
    return _warInfo
end

--set国战对象
function DataManager.setWarInfo(info)
    _warInfo = info
end

--清除国战对象
function DataManager.clearWarData()
    _warInfo = {}
end

--set 国战开始时间
function DataManager.setWarStartTime(warStartTime)
    _warInfo.warStartTime = warStartTime
end

--get 国战开始时间
function DataManager.getWarStartTime()
    return _warInfo.warStartTime
end

--set 国战结束时间
function DataManager.setWarEndTime(warEndTime)
    _warInfo.warEndTime = warEndTime
end

--get 国战结束时间
function DataManager.getWarEndTime()
    return _warInfo.warEndTime
end

--set 国战不能报名国家
function DataManager.setWarCannotSignUpList(list)
    _warInfo.cannotSignUpList = list
end

--get 国战不能报名国家
function DataManager.getWarCannotSignUpList()
    return _warInfo.cannotSignUpList
end

--set 用户当前国战信息
function DataManager.setCurUserWarInfo(info)
    _warInfo.curUserWarInfo = info
end

--get 用户当前国战信息
function DataManager.getCurUserWarInfo()
    return _warInfo.curUserWarInfo
end

--set 用户上次国战信息
function DataManager.setLastUserWarInfo(info)
    _warInfo.lastUserWarInfo = info
end

--get 用户上次国战信息
function DataManager.getLastUserWarInfo()
    return _warInfo.lastUserWarInfo
end

--set 上次国战所有城池状态
function DataManager.setLastAllCityStatu(list)
    _warInfo.lastAllCityStatu = list
end

--get 上次国战所有城池状态
function DataManager.getLastAllCityStatu()
    return _warInfo.lastAllCityStatu
end

--set 当前国战所有城池状态
function DataManager.setAllCityStatu(list)
    _warInfo.allCityStatu = list
end

--get 当前国战所有城池状态
function DataManager.getAllCityStatu()
    return _warInfo.allCityStatu
end

--清除所有战报
function DataManager.removeAllFight()
    _warAllFight = {}
end

--set 添加战报
function DataManager.addWarFight(fight)
    fight.isSee = false
    table.insert(_warAllFight,fight)
end

--已经查看过战报
function DataManager.removeFight(fight)
    for i,v in ipairs(_warAllFight) do
        if fight.rid == _warAllFight[i].rid then
            _warAllFight[i].isSee = true
        end
    end
end

--get 获取五个战报
function DataManager.getFight()
    local list = {}
    local index = 0
    for i,v in ipairs(_warAllFight) do
        if _warAllFight[i].isSee == false then
            table.insert(list,_warAllFight[i])
            index = index + 1
        end
        if index == 3 then
            break
        end
    end
    return list
end

--设置防御次数
function DataManager.setMyDefenseNum(num)
    if not _warInfo.curUserWarInfo then cclog("has not curUserWarInfo") return end
    if not _warInfo.curUserWarInfo.myDefenseNum then cclog("has not myDefenseNum") return end
    _warInfo.curUserWarInfo.myDefenseNum = num
end

--获取防御次数
function DataManager.getMyDefenseNum()
    local num = _warInfo.curUserWarInfo and _warInfo.curUserWarInfo.myDefenseNum or 0
    return num
end

--get  _lookCityList
function DataManager.getLookCityList()
    return _lookCityList
end

--set _lookCityList
function DataManager.setLookCityList(list)
    _lookCityList = list
end

--获取查看列表中的数值
function DataManager.getLookCityInfoByPoint(po)
    for i,v in ipairs(_lookCityList) do
        if tostring(_lookCityList[i].point) == tostring(po) then
            return _lookCityList[i].personNum
        end
    end
end


----------------------war   end--------------------------------



--保存最高充值对象
function DataManager.saveMaxPayment(info)
    _maxPayment = info
end

--获取最高充值对象
function DataManager.getMaxPayment()
    return _maxPayment
end

--获取可以神化的武将
function DataManager.getGodHeroList()
    local list =  DataManager.getHeroList()
    local t = {}
    for i,v in ipairs(list) do
        if v.color == 6 and v.level >= 120 then
            table.insert(t,v)
        end
    end
    table.sort(t,function(v1,v2) return v1.systemDeifyid>v2.systemDeifyid end)
    return t
end


---------------化神数据 start---------------------------
--保存化神数据
function DataManager.saveRepairInfo(info)
    _repairInfo = info
end

--获取化神数据
function DataManager.getRepairInfo()
    return _repairInfo
end

--修炼塔用户数据
function DataManager.saveRepairUserInfo(value)
    _repairInfo['userInfo'] = value
end

--获取修炼塔用户数据
function DataManager.getRepairUserInfo()
    return _repairInfo['userInfo']
end

--修炼塔数据
function DataManager.saveRepairTowerData(tower)
    _repairInfo['towerInfo'] = tower
end

--获取修炼塔数据
function DataManager.getRepairTowerData()
    return _repairInfo['towerInfo']
end

--save当前修炼室数据
function DataManager.saveRepairRoomInfo(value)
    _repairRoomInfo = value
end
--get当前修炼室数据
function DataManager.getRepairRoomInfo()
    return _repairRoomInfo
end

--获取该修炼室是否有人 有人返回false  ，没人返回true
function DataManager.getRepairRoomHasPersonByRoomId(roomId)
    for i,v in ipairs(_repairRoomInfo) do
        if roomId  == v.rid then
            if v.uid == nil then
                return true
            else
                return false
            end
        end
    end
    return false
end

--翻译修炼室更新对象
function DataManager.updateRepairRoomInfo(info)
   for i,v in ipairs(_repairRoomInfo) do
       if v.rid == info.rid then
          _repairRoomInfo[i] = info
       end
   end
   table.sort(_repairRoomInfo, function(v1,v2)return v1.ilu < v2.ilu end) --排序
end

--save当前进入的towerID
function DataManager.saveCurRepairTowerID(id)
    _repairInfo['twid'] = id
end
--get当前towerID
function DataManager.getCurRepairTowerID()
    return _repairInfo['twid']
end

--save当前进入的roomID
function DataManager.saveCurRepairRoomID(id)
    _repairInfo['rid'] = id
end
--get当前roomID
function DataManager.getCurRepairRoomID()
    return _repairInfo['rid']
end
--获取当前节点的总属性
function DataManager.getAllAtt(systemHeroId,nodeLevel)
    local list = StaticDataManager.getSystemDeifyNodeUnderLevel(systemHeroId,nodeLevel)
    local b = 0 
    local a = 0
    local d = 0
    for i,v in ipairs(list) do
        if v.type == 1 then
            b = b + v.life
        elseif v.type == 2 then
            a = a + v.physicalAttack
        elseif v.type == 3 then
            d = d + v.physicalDefense
        end
    end
    return b,a,d
end

--保存一个战报到_repairReportList
function DataManager.saveRepairReportInfo(info)
    table.insert(_repairReportList,info)
end

--根据type取出数据
function DataManager.getRepairReportInfoByType(info)
    for i,v in ipairs(_repairReportList) do
        if info == v.type then
            return DeepCopy(v)
        end
    end
    return nil
end

--获取所有战报
function DataManager.getRepairReportList()
    return _repairReportList
end

--remove一个战报
function DataManager.removeRepairReportInfo(info)
    for i,v in ipairs(_repairReportList) do
        if info.id == v.id then
            table.remove(_repairReportList,i)
        end
    end
end
---------------化神数据   end---------------------------


--
function DataManager.saveBattleUhid(uhid)
    _battleUhid = uhid
end

function DataManager.getBattleUhid()
    return _battleUhid
end

--保存是否购买30天月卡信息
function DataManager.saveMonthlyCard(info)
    _monthlyCard = info
end

function DataManager.getMonthlyCard()
    return _monthlyCard
end

-----------------帮派模块数据--------------------------
--保存 当前在那个界面
function DataManager.saveCurInterface(interface)
    _interface = interface
end

--获取帮派当前活动的界面
function DataManager.getCurInterface()
    return _interface
end

--保存帮派数据
function DataManager.saveFactionInfo(info)
    _factionInfo = DataTranslater.tranFaction(info)
end

--获取帮派数据
function DataManager.getFactionInfo()
    return _factionInfo
end

--获取用户帮派数据
function DataManager.getUserFactionInfo()
    return _factionInfo.userFactionInfo
end

--更新用户帮派公告
function DataManager.updateUserFactionNotice(notice)
    _factionInfo.userFactionInfo.factionNotice = notice
end

--保存用户帮派数据
function DataManager.saveUserFactionInfo(value)
    _factionInfo.userFactionInfo = value
end

--获取帮主ID
function DataManager.getWangPlayerId()
    return _factionInfo.userFactionInfo.factionMasterID
end

--获取帮派列表
function DataManager.getFactionList()
    return _factionInfo.factionList
end

--保存帮派列表
function DataManager.setFactionList(value)
    _factionInfo.factionList = value
end

--增加帮派列表，无翻译
function DataManager.addFactionInfoByList(list)
    if not list or #list == 0 then return end
    for i,v in ipairs(list) do
        local info = DataTranslater.tranFactionInfo(v)
        table.insert(_factionInfo.factionList,info)
    end
end

--增加单个帮派，无翻译
function DataManager.addFactionInfo(info)
    if not info then return end
    local tInfo = DataTranslater.tranFactionInfo(info)
    table.insert(_factionInfo.factionList,tInfo)
end

--删除单个帮派
function DataManager.removeFactionInfo(info)
    if not info then return end
    for i,v in ipairs(_factionInfo.factionList) do
        if info.fid == v.factionId or info.factionId == v.factionId then
            table.remove(_factionInfo.factionList,i)
        end
    end
end

--获取用户帮派成员
function DataManager.getFactionMemberList()
    return _factionInfo.factionMemberList
end

--保存用户帮派成员列表
function DataManager.saveFactionMemberList(value)
    _factionInfo.factionMemberList = value
end

--增加用户帮派成员列表
function DataManager.addFactionMemberByList(list)
    if not list or #list == 0 then return end
    for i,v in ipairs(list) do
        local info = DataTranslater.tranFactionMemberInfo(v)
        table.insert(_factionInfo.factionMemberList,info)
    end
end

--人数本地计算
function DataManager.addMemberIndex(index)
     _factionInfo.userFactionInfo.factionMemberNum = _factionInfo.userFactionInfo.factionMemberNum + (index or 1)
    if  _factionInfo.userFactionInfo.factionMemberNum >  _factionInfo.userFactionInfo.factionMemberLimit then
        _factionInfo.userFactionInfo.factionMemberNum =  _factionInfo.userFactionInfo.factionMemberLimit
    elseif  _factionInfo.userFactionInfo.factionMemberNum < 0 then
         _factionInfo.userFactionInfo.factionMemberNum = 0
    end
end


--增加用户帮派成员列表 单个 翻译
function DataManager.addFactionMemberByListWithTran(info)
    if not info then return end --增加成员的时候增加次数
    DataManager.addMemberIndex(1)
    table.insert(_factionInfo.factionMemberList,info)
end

--增加用户帮派成员列表 单个 没有翻译
function DataManager.addFactionMemberByList(info)
    if not info then return end
    local tInfo = DataTranslater.tranFactionMemberInfo(info)
    table.insert(_factionInfo.factionMemberList,tInfo)
end

--删除用户帮派成员列表 单个
function DataManager.removeFactionMemberList(info)
    if not info then return end
    for i,v in ipairs(_factionInfo.factionMemberList) do
        if info.playerId == v.playerId or info.pid == v.playerId then
            DataManager.addMemberIndex(-1)
            table.remove(_factionInfo.factionMemberList,i)
            break
        end
    end
end

--获取单个申请人员
function DataManager.getFactionApplyInfoByPlayerId(playerId)
    for i,v in ipairs(DataManager.getFactionApplyList()) do
        if v.playerId == playerId then
            return DeepCopy(v)
        end
    end
end

--获取帮派申请人员列表
function DataManager.getFactionApplyList()
    return _factionInfo.factionApplyList
end

--保存帮派申请人员列表
function DataManager.saveFactionApplyList(value)
    _factionInfo.factionApplyList = value
end

--增加申请人员列表 list
function DataManager.addFactionApplyListByList(list)
    if not list or #list == 0 then return end
    for i,v in ipairs(list) do
        local info = DataTranslater.tranFactionMemberInfo(v)
        table.insert(_factionInfo.factionApplyList,info)
    end
end

--增加申请人员列表 单个
function DataManager.addFactionApplyList(info)
    if not info then return end
    local tInfo = DataTranslater.tranFactionMemberInfo(info)
    table.insert(_factionInfo.factionApplyList,tInfo)
end

--删除申请人员 单个删除
function DataManager.removeFactionApplyList(info)
    if not info then return end
    for i,v in ipairs(_factionInfo.factionApplyList) do
        if info.playerId == v.playerId or info.pid == v.playerId then
            table.remove(_factionInfo.factionApplyList,i)
            break
        end
    end
end

function DataManager.saveLastHighFpForbidTime(time)
   _lastChatHighFpForbidTime = time
end

function DataManager.getLastHighFpForbitTime()
  --blt
  return _lastChatHighFpForbidTime or 0
end


function DataManager.saveLastForbidTime(time)
   _lastChatForbidTime = time
end

function DataManager.getLastForbitTime()
  --blt
  return _lastChatForbidTime or 0
end

--保存状态
function DataManager.saveNewMsg(value)
    _hasMsg = value
end

--获取装备
function DataManager.getNewMsg()
    return _hasMsg
end

--获取是否有帮派提醒
function DataManager.getFunctionTips()
    return _functionTips
end

--保存帮派提醒
function DataManager.saveFunctionTips(value)
    _functionTips = value
end
