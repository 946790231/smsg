--静态数据加载
--looming
--说明：静态数据的预加载可按需进行

require("StaticDataLoader")

local _equipment_dic
local _forces_dic
local _hero_dic
local _scene_dic
local _task_dic
local _tool_dic
local _tool_equ_dic
local _hero_upgrade
local _hero_level_exp
local _user_level_exp
local _card_level
local _hero_combination_skill
local _scene_forces_dic
local _diagram_dic --图鉴数据表  type 0:魏1:蜀 2:吴3:群雄 4装备
local _rank_score_cfg_dic --排行积分配置表
local _map_position_dic --副本地图上场景的坐标表
local _forces_drop --战斗部队掉落表
local _npc
local _secretary
local _events
local _latest_news
local _raiders
local _fight_effect_dic
local _system_skill --武将技能表
local _system_skill_effect --武将技能特效关联表
local _system_effect--武将特效表
local _system_vip_level
local _events_act_level -- 活动活跃数据
local _online_award_info --在线礼包信息
local _events_act_reward -- 活动活跃奖励数据
local _online_award_detail_info --在线礼包的详细信息
local _system_Passive_Skill  -- 被动技能
local _system_Skill_Upgrade  -- 更新被动
local _system_Skill_Group --武将技能组
local _system_Tower_Stage --转生塔静态数据
local _system_Tower_map --转生塔地图静态数据
local _system_RegenerateFilter --武将转生静态数据
local _tool_exhange_dic --兑换数据
local _activityDrawTool --抽奖的静态数据
local _ritual_dic --血祭数据
local _systemWarCity --系统国战数据
local _systemDeifyTower --系统化神塔数据
local _systemDeifyRoom --系统修炼室数据
local _systemDefiyNode--节点数据
local _systemPolishConsume --消耗
local _systemPolishLimit --上限
local _systemDeifyDefine --systemDeifyDefine
local _systemDeifyAttr --systemDeifyAttr
StaticDataManager = {}



function StaticDataManager.init()
    --执行懒加载，按需加载，不在此一口气加载数据
    --StaticDataLoader.loadLang()
end


function StaticDataManager.getComplexLang(lang)
    if not _lang then _lang = StaticDataLoader.loadLang() end
    return _lang and _lang[lang]
end


--获取武将对象
function StaticDataManager.getHeroBySystemHeroId(systemHeroId)
    if not _hero_dic then _hero_dic = StaticDataLoader.loadHero() end
	return _hero_dic and _hero_dic[systemHeroId]
end
--获取武将品质对象
function StaticDataManager.getHeroColorBySystemHeroId(systemHeroId)
    if not _hero_dic then _hero_dic = StaticDataLoader.loadHero() end
	return _hero_dic and _hero_dic[systemHeroId].color
end

function StaticDataManager.getHeroListByNation(nation)
    if not _hero_dic then _hero_dic = StaticDataLoader.loadHero() end
    
    local hero_list = {}
	for k,v in pairs(_hero_dic) do
        if v.nation == nation then
            table.insert(hero_list,v)
        end
    end
    return hero_list
end

--根据系统装备id获取装备对象
function StaticDataManager.getEquipmentBySystemEquipId(equipId)
    if not _equipment_dic then _equipment_dic = StaticDataLoader.loadEquipment() end
	return _equipment_dic and _equipment_dic[equipId]
end

--获取静态装备列表
function StaticDataManager.getEquipmentDic()
    if not _equipment_dic then _equipment_dic = StaticDataLoader.loadEquipment() end

	return _equipment_dic  
end

--获取静态装备列表
function StaticDataManager.getStaticRitualData()
    if not _ritual_dic then _ritual_dic = StaticDataLoader.loadRitual() end

    return _ritual_dic  
end



--获取VIP对象
function StaticDataManager.getVipByLevel(level)
	local temp_level
	if level > 11 then
		temp_level = 11
	elseif level < 0 then
		temp_level = 0 
	else
		temp_level = level
	end
    if not _system_vip_level then _system_vip_level = StaticDataLoader.loadSystemVipLevel() end

	return _system_vip_level and _system_vip_level[temp_level]
end

function StaticDataManager.getVipMaxLevel()
	if not _system_vip_level then _system_vip_level = StaticDataLoader.loadSystemVipLevel() end
	return _system_vip_level and _system_vip_level.max_level or 0
end

--获取场景
function StaticDataManager.getSceneById(sceneId)
    if not _scene_dic then _scene_dic = StaticDataLoader.loadScene() end

	return _scene_dic and _scene_dic[sceneId]
end

function StaticDataManager.getSceneId(forcesId)
    if not _forces_dic then _forces_dic,_scene_forces_dic = StaticDataLoader.loadForces() end

    local forces = _forces_dic[forcesId]
    return forces and forces.sceneId or 0
end

--获取开放的场景列表
function StaticDataManager.getSceneList(sceneType,maxSceneId)
    if not _scene_dic then _scene_dic = StaticDataLoader.loadScene() end
    
	local t = {}
    for k,v in pairs(_scene_dic) do
        if v.sceneType == sceneType then
            if not maxSceneId then --场景为nil，则开放所有场景
                table.insert(t,v)
            elseif v.sceneId <= maxSceneId then
                table.insert(t,v)
            end
        end
    end
    return t
end

--获取怪物部队
function StaticDataManager.getForcesById(forcesId)
    if not _forces_dic then _forces_dic,_scene_forces_dic = StaticDataLoader.loadForces() end
    
	return _forces_dic and _forces_dic[forcesId]
end

function StaticDataManager.getForcesListBySceneId(sceneId)
    if not _forces_dic then _forces_dic,_scene_forces_dic = StaticDataLoader.loadForces() end
    
    return _scene_forces_dic[sceneId]
end

--获取材料信息
function StaticDataManager.getToolById(toolId)
    if not _tool_dic then _tool_dic = StaticDataLoader.loadTool() end
    
	return _tool_dic and _tool_dic[toolId]
end

--获取装备进阶材料信息
function StaticDataManager.getSystemEquipUpgradeToolBy(equId)
    if not _tool_equ_dic then _tool_equ_dic = StaticDataLoader.loadSystemEquipUpgradeTool() end
	return _tool_equ_dic and _tool_equ_dic[equId]
end

--获取武将进阶所需等级
function StaticDataManager.getHeroUpgradesById(systemHeroId)
    if not _hero_upgrade then _hero_upgrade = StaticDataLoader.loadSystem_hero_upgrade() end

	return _hero_upgrade and _hero_upgrade[systemHeroId]
end

--获取技能数据
function StaticDataManager.getSkill(skill_id)
    if not _system_skill then _system_skill = StaticDataLoader.loadSystem_skill() end
    return _system_skill[skill_id]
end

--获取技能效果关联数据
function StaticDataManager.getSkillEffect(skill_effect_id)
    if not _system_skill_effect then _system_skill_effect = StaticDataLoader.loadSystem_skill_effect() end
    return _system_skill_effect[skill_effect_id]
end


--获取效果数据
function StaticDataManager.getEffect(effect_id)
    if not _system_effect then _system_effect = StaticDataLoader.loadSystem_effect() end
    return _system_effect[effect_id]
end


--战斗特效资源表
function StaticDataManager.getFightEffectRes(effect_id)
    if not _fight_effect_dic then
        _fight_effect_dic = StaticDataLoader.loadFightEffect()
    end
    return _fight_effect_dic[effect_id]
end

--获取武将升级所需经验
function StaticDataManager.getExpByHeroLevel(heroLevel)
    if not _hero_level_exp then _hero_level_exp = StaticDataLoader.loadHeroLevelExp() end

    if not _hero_level_exp then return nil end
    return _hero_level_exp[heroLevel]
end

--获取用户升级所需经验
function StaticDataManager.getExpByUserLevel(userLevel)
    if not _user_level_exp then _user_level_exp = StaticDataLoader.loadUserLevelExp() end

    return _user_level_exp[userLevel] and _user_level_exp[userLevel].exp or -1
end

--获取用户等级所能开放的卡槽数
function StaticDataManager.getBattleNumByUserLevel(userLevel)
    if not _user_level_exp then _user_level_exp = StaticDataLoader.loadUserLevelExp() end
    local battleNum = _user_level_exp[userLevel] and _user_level_exp[userLevel].battleNum
    if not battleNum then
        ccloge("StaticDataManager.getBattleNumByUserLevel userLevel="..userLevel.." is larger then MaxUserLevel")
        userLevel = 0
        for k,v in pairs(_user_level_exp) do
            if userLevel < v.userLevel then userLevel = v.userLevel end
        end
        battleNum = _user_level_exp[userLevel].battleNum
    end
    return battleNum
end


--获取卡槽等级开放
function StaticDataManager.getBattleCardLevel(pos)
    if not _card_level then _card_level = StaticDataLoader.loadCardLevel() end	
	return _card_level[pos]
end


--获取武将组合技数组
function StaticDataManager.getHeroCombinationSkillList(heroId)
    if not _hero_combination_skill then _hero_combination_skill=StaticDataLoader.loadHeroCombinationSkill() end
    return _hero_combination_skill[heroId]
end

--根据武将角色id 及 组合技id 获取武将组合技
function StaticDataManager.getOneHeroCombinationSkill(heroId,skillId)
    if not _hero_combination_skill then _hero_combination_skill=StaticDataLoader.loadHeroCombinationSkill() end
    local skills = _hero_combination_skill[heroId]
    for i=1,#skills do
        if skills[i].heroId == heroId and skills[i].skillId == skillId then
            return skills[i]
        end
    end
end

--随机生成用户角色昵称
function StaticDataManager.getRandomName()
    --无需缓存数据
    local dic = StaticDataLoader.loadName()
    local familyNames = dic.familyNames
    local secondNames = dic.secondNames
    local familyNamesCount = #familyNames
    local secondNamesCount = #secondNames
    return familyNames[math.random(familyNamesCount)]..secondNames[math.random(secondNamesCount)]..secondNames[math.random(secondNamesCount)]
end

--type 0:魏1:蜀 2:吴3:群雄 4装备
function StaticDataManager.getDiagram(type)
    if not _diagram_dic then _diagram_dic=StaticDataLoader.loadDiagram() end

    return _diagram_dic[type]
end

--根据排行，获取打败该排行的玩家后，所获得的积分
function StaticDataManager.getRankSocre(rank)
    if not _rank_score_cfg_dic then _rank_score_cfg_dic=StaticDataLoader.loadRankScoreCfg() end
    return _rank_score_cfg_dic[rank]
end

--获取场景在地图上的坐标
function StaticDataManager.getScenePosition(sceneId)
    if not _map_position_dic then
        _map_position_dic = StaticDataLoader.loadMap()
    end
    return _map_position_dic and _map_position_dic[sceneId]
end

--战斗潜在掉落表
function StaticDataManager.getForcesDrop(forcesId)
    if not _forces_drop then
        _forces_drop = StaticDataLoader.loadForcesDrop()
    end
    
    if _forces_drop.idx then
        local ids = _forces_drop.idx[tostring(forcesId)]
        local ret = {}
        local forcesId = _forces_drop.forcesId
        local toolType = _forces_drop.toolType
        local toolId = _forces_drop.toolId
        for i=1,#ids do
            local id = ids[i]
            table.insert(ret,{forcesId=forcesId[id],toolType=toolType[id],toolId=toolId[id]})
        end
        return ret
    end
    
    return _forces_drop[tostring(forcesId)]
end

--获得小秘书数据信息
function StaticDataManager.getSecretary()
    if not _secretary then
        _secretary = StaticDataLoader.loadSecretary()
    end
    return _secretary
end

--获得小秘书数据信息
function StaticDataManager.getEvents()
    if not _events then
        _events = StaticDataLoader.loadEvents()
    end
    return _events
end

--感恩节抽奖活动静态数据表
function StaticDataManager.getActivityDrawTool()
    if not _activityDrawTool then
        _activityDrawTool = StaticDataLoader.loadActivityDrawTool()
    end
    return _activityDrawTool
end

--获得最新公告数据信息
function StaticDataManager.getLatestNews()
    if not _latest_news then
        _latest_news = StaticDataLoader.loadLatestNews()
    end
    return _latest_news
end

--获得攻略数据信息
function StaticDataManager.getRaiders()
    if not _raiders then
        _raiders = StaticDataLoader.loadRaiders()
    end
    return _raiders
end

--获得攻略条目数据
function StaticDataManager.getRaidersItemById(Id)
    if not _raiders then
        _raiders = StaticDataLoader.loadRaiders()
    end
    return _raiders[Id]
end


--获取战报样例
function StaticDataManager.getTestFightReport()
    return StaticDataLoader.loadTestFightReport()
end

--获取演示战报
function StaticDataManager.getDemoFightReport()
    return StaticDataLoader.loadDemoFightReport()
end

--获得活跃度数据信息
function StaticDataManager.getEventsActLevel()
    if not _events_act_level then
        _events_act_level = StaticDataLoader.loadEvents_actLevel()
    end
    return _events_act_level
end

--获得在线礼包数据
function StaticDataManager.getGetOnlineAwardInfo()
    if not _online_award_info then
        _online_award_info = StaticDataLoader.loadOnlineAwardInfo()
    end
    return _online_award_info
end

--礼包数据详细信息
function StaticDataManager.getGiftbagDropTool()
    if not _online_award_detail_info then
        _online_award_detail_info = StaticDataLoader.loadGiftbagDropTool()
    end
    return _online_award_detail_info
end

--获得活跃度奖励数据信息
function StaticDataManager.getEventsTaskReward()
    if not _events_act_reward then
        _events_act_reward = StaticDataLoader.loadEvents_TaskReward()
    end
    return _events_act_reward
end

--武将技能升级配置
function StaticDataManager.getSystemPassiveSkill()
    if not _system_Passive_Skill then
        _system_Passive_Skill = StaticDataLoader.systemPassiveSkill()
    end
    return _system_Passive_Skill
end
--武将被动技能
function StaticDataManager.getSystemSkillUpgrade(skillGroupId)
    if not _system_Skill_Upgrade then
        _system_Skill_Upgrade = StaticDataLoader.systemSkillUpgrade()
    end
    return _system_Skill_Upgrade[skillGroupId]
end

--武将技能组
function StaticDataManager.getSystemSkillGroup()
    if not _system_Skill_Group then
        _system_Skill_Group = StaticDataLoader.systemSkillGroup()
    end
    return _system_Skill_Group
end

--转生塔静态数据
function StaticDataManager.getSystemTowerStageByStage(stage)
    if not _system_Tower_Stage then
        _system_Tower_Stage = StaticDataLoader.systemTowerStage()
    end
    return _system_Tower_Stage[stage] and _system_Tower_Stage[stage] or nil
end

--转生塔静态数据
function StaticDataManager.getSystemTowerStageByIndex(_index)
    if not _system_Tower_Stage then
        _system_Tower_Stage = StaticDataLoader.systemTowerStage()
    end
	
	local stage_list = {}
    for k,v in pairs(_system_Tower_Stage) do
        if v.index == _index  then
            return v
        end
    end
    return stage_list
end

--转生塔地图静态数据
function StaticDataManager.getSystemTowerMap(towerMapId)
    if not _system_Tower_map then _system_Tower_map = {} end
    if not _system_Tower_map[towerMapId] then
        _system_Tower_map[towerMapId] = StaticDataLoader.systemTowerMap(towerMapId)
    end
    return _system_Tower_map[towerMapId]
end

--武将转生静态数据
function StaticDataManager.getSystemRegenerateFilter()
    if not _system_RegenerateFilter then
        _system_RegenerateFilter = StaticDataLoader.systemRegenerateFilter()
    end
    return _system_RegenerateFilter
end

--获取兑换材料信息
function StaticDataManager.getToolExchangeById(toolId)
    if not _tool_exhange_dic then _tool_exhange_dic = StaticDataLoader.loadToolExchange() end
    
	return _tool_exhange_dic and _tool_exhange_dic[toolId]
end

--获取兑换材料信息
function StaticDataManager.getToolExchange()
    if not _tool_exhange_dic then _tool_exhange_dic = StaticDataLoader.loadToolExchange() end
	return _tool_exhange_dic
end


--国战静态数据表
function StaticDataManager.getSystemWarCity()
    if not _systemWarCity then 
        _systemWarCity = StaticDataLoader.loadSystemWarCity()
    end
    return _systemWarCity
end

--化神塔静态数据表
function StaticDataManager.getSystemDeifyTower()
    if not _systemDeifyTower then
        _systemDeifyTower = StaticDataLoader.loadSystemDeifyTower()
    end
    return _systemDeifyTower
end

--根据化神塔ID获取塔数据
function StaticDataManager.getSystemDeifyTowerById(systemID)
     if not _systemDeifyTower then
        _systemDeifyTower = StaticDataLoader.loadSystemDeifyTower()
    end
    local info = nil
    for i,v in ipairs(_systemDeifyTower) do
        if systemID == v.systemTowerId then
            info = v
            break
        end
    end
    return info
end

--修炼室数据
function StaticDataManager.getSystemDeifyRoom()
    if not _systemDeifyRoom then
        _systemDeifyRoom = StaticDataLoader.loadSystemDeifyRoom()
    end
    return _systemDeifyRoom
end

--根据id获取修炼室单个数据
function StaticDataManager.getSystemDeifyRoomInfoById(roomId , towerId)
    if not _systemDeifyRoom then
        _systemDeifyRoom = StaticDataLoader.loadSystemDeifyRoom()
    end
    local info = nil
    local list = {}
    for i,v in ipairs(_systemDeifyRoom) do
        if towerId == v.towerId then
            table.insert(list,v)
        end
    end
    for i,v in ipairs(list) do
        if roomId == v.roomId then
            return v
        end
    end
    return info
end

--化神节点数据
function StaticDataManager.getSystemDeifyNode()
    if not _systemDefiyNode then
        _systemDefiyNode = StaticDataLoader.loadSystemDeifyNode()
    end
    return _systemDefiyNode
end

--化神info数据
function StaticDataManager.getSystemDeifyNodeInfoByIDAndLevel(id,nodeLevel)
    if not _systemDefiyNode then
        _systemDefiyNode = StaticDataLoader.loadSystemDeifyNode()
    end
    local info = nil
    local heroList = {}
    for i,v in ipairs(_systemDefiyNode) do
        if id == v.heroId then
            table.insert(heroList,v)
        end
    end
    for i,v in ipairs(heroList) do
        if nodeLevel == v.deifyNodeLevel then
            return v
        end
    end
    return info
end


--化神list数据
function StaticDataManager.getSystemDeifyNodeInfoByID(id)
    if not _systemDefiyNode then
        _systemDefiyNode = StaticDataLoader.loadSystemDeifyNode()
    end
    local heroList = {}
    for i,v in ipairs(_systemDefiyNode) do
        if id == v.heroId then
            table.insert(heroList,v)
        end
    end
   return heroList
end

--获取等级该等级总属性list
function StaticDataManager.getSystemDeifyNodeUnderLevel(id,nodeLevel)
    if not _systemDefiyNode then
        _systemDefiyNode = StaticDataLoader.loadSystemDeifyNode()
    end
    local heroList = {}
    local allList = {}
    for i,v in ipairs(_systemDefiyNode) do
        if id == v.heroId then
            table.insert(heroList,v)
        end
    end
    for i,v in ipairs(heroList) do
        if nodeLevel >= v.deifyNodeLevel then
            table.insert(allList,v)
        end
    end
    return allList
end

--获取洗练消耗列表
function StaticDataManager.getSystemPolishConsume()
    if not _systemPolishConsume then
        _systemPolishConsume = StaticDataLoader.loadSystemPolishConsume()
    end
    return _systemPolishConsume
end

--洗练获取消耗
function StaticDataManager.getSystemPolishConsumeByType(tp)
    if not _systemPolishConsume then
        _systemPolishConsume = StaticDataLoader.loadSystemPolishConsume()
    end
    for i,v in ipairs(_systemPolishConsume) do
        if v.polishType == tp then
            return v
        end
    end
    return nil
end

--获取洗练上限
function StaticDataManager.getSystemPolishLimitByEquimentID(equipId)
    if not _systemPolishLimit then
        _systemPolishLimit = StaticDataLoader.loadSystemPolish()
    end
    for i,v in ipairs(_systemPolishLimit) do
        if v.systemEquipId == equipId then
            return DeepCopy(v)
        end
    end
    return nil
end


--获取器灵信息
function StaticDataManager.getSystemDeifyDefineInfoByEquId(deifyId)
    if not _systemDeifyDefine then
        _systemDeifyDefine = StaticDataLoader.loadSystemDefine()
    end
    for i,v in ipairs(_systemDeifyDefine) do
        if v.deifyId == deifyId then
            return DeepCopy(v)
        end
    end
    return nil 
end

--获取器灵信息
function StaticDataManager.getSystemDeifyDefineInfoByHeroId(heroId)
    if not _systemDeifyDefine then
        _systemDeifyDefine = StaticDataLoader.loadSystemDefine()
    end
    for i,v in ipairs(_systemDeifyDefine) do
        if v.heroId == heroId then
            return DeepCopy(v)
        end
    end
    return nil 
end

--获取灵气的等级属性信息
function StaticDataManager.getSystemDeifyAttrAndLevel(deifyId,level)
    if not _systemDeifyAttr then
        _systemDeifyAttr =  StaticDataLoader.loadSystemDeifyAttr()
    end
    local list = {}
    for i,v in ipairs(_systemDeifyAttr) do
        if v.deifyId == deifyId then
            table.insert(list,v)
        end
    end
    for i,v in ipairs(list) do
        if v.deifyLevel == level then
            return v
        end
    end
    return nil
end