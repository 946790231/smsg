require("ResourcesManager")

StaticDataLoader = {}

--从本地取数据
local DIR = "static_data/"
local DIR_CLIENT = "static_data_client/"

--读取json数据，为table
function ReadJsonFileContentTable(filePath)
	-- cclog("filePath:"..filePath)
    local filename = string.sub(filePath,1,-6)
    local luafile = filename..".json"--filename.."_json.lua"
	local isJson=string.find(filePath,DIR)
    if file_exists(luafile) and isJson then
		cclog("load data by lua:"..luafile)
		local str_lua=ReadEncryptFileContent(luafile)
        return loadstring("return "..str_lua)()--require(luafile)--require(filename.."_json")
    else
        return ReadEncryptFileContentTable(filePath)
    end
end



function StaticDataLoader.loadRitual()
	local file = "equipment.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end



	local dic = {}
	
	return dic
end


function StaticDataLoader.loadEquipment()
	local file = "equipment.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_equipId = data.equipId				    --装备id
	--local tab_type=data.type					        --装备道具ID
	local tab_equType=data.type					        --装备类型，1:武器，2:防具, 3:坐骑
	local tab_physicalAttack=data.physicalAttack or {}		--物理攻击
	local tab_physicalDefense=data.physicalDefense or {}		--物理防御
	local tab_life=data.life or {}					        --生命值
	local tab_equipName=data.equipName				    --装备名称
	local tab_equipDesc=data.equipDesc				    --装备描述
	local tab_imgId=data.imgId					        --装备图片id
	local tab_equipStar=data.equipStar				    --装备星级
	local tab_recyclePrice=data.recyclePrice or {}			--回收价格
	local tab_equipColor=data.equipColor 		    --装备颜色品质
	local tab_maxLevel=data.maxLevel			        --该品质的装备，升级上限
	local tab_career=data.career			            --该装备所对应的武将职业，0为全适应
	
	
	local dic = {}
	for i=1,#tab_equipId do
		local equipment = {}
		equipment.equipId = tab_equipId[i]			    --装备id
		equipment.type=2001					        --装备道具ID
		equipment.equType=tab_equType[i]					        --装备类型，1:武器，2:防具, 3:坐骑
		equipment.physicalAttack=tab_physicalAttack[i]		--物理攻击
		equipment.physicalDefense=tab_physicalDefense[i]		--物理防御
		equipment.life=tab_life[i]					        --生命值
		equipment.equipName=tab_equipName[i]				    --装备名称
		equipment.equipDesc=tab_equipDesc[i]				    --装备描述
		equipment.imgId=tab_imgId[i]					        --装备图片id
		equipment.equipStar=tab_equipStar[i]				    --装备星级
		equipment.recyclePrice=tab_recyclePrice[i]			--回收价格
		equipment.equipColor=tab_equipColor[i]			    --装备颜色品质
		equipment.maxLevel=tab_maxLevel[i]			        --该品质的装备，升级上限
		equipment.career=tab_career[i]			            --该装备所对应的武将职业，0为全适应
        equipment.icon = ResourcesManager.getToolIcon(equipment.imgId)		--头像路径
        
		dic[equipment.equipId] = equipment

	end
	return dic
end

--加载怪物部队
function StaticDataLoader.loadForces()
	local file = "forces.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then 
        return nil 
    end
	local tab_forcesId=data.forcesId	        --部队ID
	local tab_forcesName=data.forcesName		--部队名称
	local tab_sceneId=data.sceneId		    --所属场景id
	local tab_forcesLevel=data.forcesLevel	--怪物部队等级
    local tab_timesLimit=data.timesLimit      --可攻击次数上限
    local tab_needPower=data.needPower        --攻击一次消耗的体力
    local tab_imgId=data.imgId                --怪物部队头像id
    local tab_forcesType=data.forcesType
	
	local tab_forces={}
	
	for i=1,#tab_forcesId do
		local forces={}
		forces.forcesId=tab_forcesId[i]	        --部队ID
		forces.forcesName=tab_forcesName[i]		--部队名称
		forces.sceneId=tab_sceneId[i]		    --所属场景id
		forces.forcesLevel=tab_forcesLevel[i]	--怪物部队等级
        forces.timesLimit=tab_timesLimit[i]      --可攻击次数上限
        forces.needPower=tab_needPower[i]        --攻击一次消耗的体力
        forces.imgId=tab_imgId[i]                --怪物部队头像id
        forces.forcesType=tab_forcesType[i]		 --怪物类型
        forces.icon = ResourcesManager.getHeroIcon(forces.imgId)		--头像路径
		table.insert(tab_forces,forces)
	end
    table.sort(tab_forces,function(v1,v2) return v1.forcesId > v2.forcesId end ) --按forcesId降序排列
	
	
    
	local dicForces = {}
    local dicScene = {}
	for i=1,#tab_forces do
		local forces = tab_forces[i]
		-- forces.forcesId=tab_forcesId[i]	        --部队ID
		-- forces.forcesName=tab_forcesName[i]		--部队名称
		-- forces.sceneId=tab_sceneId[i]		    --所属场景id
		-- forces.forcesLevel=tab_forcesLevel[i]	--怪物部队等级
        -- forces.timesLimit=tab_timesLimit[i]      --可攻击次数上限
        -- forces.needPower=tab_needPower[i]        --攻击一次消耗的体力
        -- forces.imgId=tab_imgId[i]                --怪物部队头像id
        -- forces.icon = ResourcesManager.getHeroIcon(forces.imgId)		--头像路径
 	    dicForces[forces.forcesId] = forces --按forceId索引
        
        if not dicScene[forces.sceneId] then
            dicScene[forces.sceneId] = {}
        end
        table.insert(dicScene[forces.sceneId],forces) --按sceneId索引
	end
	-- table.sort(dicForces,sortFunc)
	-- table.sort(dicScene,sortFunc)
    return dicForces,dicScene
end

--加载武将
function StaticDataLoader.loadHero()
	local file = "hero.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then cclog("StaticDataLoader.loadHero() -> load hero.json failed") return nil end
	
	local tab_systemHeroId = data.systemHeroId		--系统武将ID
	local tab_life=data.life or {}				--武将生命值
	local tab_physicalAttack=data.physicalAttack or {}		--武将物理攻击值
	local tab_physicalDefense=data.physicalDefense or {}		--武将物理防御值
	local tab_hit=data.physicalDefense or {}						--武将命中值
	local tab_dodge=data.dodge or {}	 				--武将闪避值
	local tab_crit=data.crit or {}					--武将暴击值
	local tab_parry=data.parry or {}				--武将格挡值
    local tab_heroName=data.heroName 			--武将名称
	local tab_color=data.color				--武将品质，0:白 1:绿 2:蓝 3:紫 4:橙色 5:红
	local tab_nation=data.nation				--武将国家，t.:魏 1:蜀 2:吴 3:群雄
    local tab_career=data.career			--武将职业 0 禁卫1 铁骑 2 神羽 3 谋士 4 医者
	local tab_plan=data.plan					--主动技能ID
	local tab_normalPlan=data.normalPlan	 	--主动技能2ID
	local tab_skill1=data.skill1			--天赋技能1ID
	local tab_skill2=data.skill2			--天赋技能2ID
	local tab_skill3=data.skill3				--天赋技能3ID
	local tab_skill4=data.skill4			--天赋技能4ID
	local tab_imgId=data.imgId					--武将头像ID
	local tab_cardId=data.cardId		--武将图片ID
	local tab_heroDesc=data.heroDesc		--武将描述
	local tab_price=data.price or {}				--武将出售价格
	local tab_heroStar=data.heroStar			--武将星级
	local tab_heroNameImgId=data.heroNameImgId		--武将名称图片id
    local tab_heroId=data.heroId
    local tab_sex = data.sex               --性别 1男0女
    local tab_maxLevel=data.maxLevel        --能升到的最大等级
	local tab_shardNum=data.shardNum --兑换的碎片数
	
	local dic = {}
	for i=1,#tab_systemHeroId do
		local hero = {}
		hero.systemHeroId = tab_systemHeroId[i]		--系统武将ID
		hero.life=tab_life[i]				--武将生命值
		hero.physicalAttack=tab_physicalAttack[i]		--武将物理攻击值
		hero.physicalDefense=tab_physicalDefense[i]		--武将物理防御值
		hero.hit=tab_hit[i]					--武将命中值
		hero.dodge=tab_dodge[i]				--武将闪避值
		hero.crit=tab_crit[i]				--武将暴击值
		hero.parry=tab_parry[i]				--武将格挡值
        hero.heroName=tab_heroName[i]		--武将名称
		hero.color=tab_color[i]				--武将品质，0:白 1:绿 2:蓝 3:紫 4:橙色 5:红
		hero.nation=tab_nation[i]			--武将国家，tab_:魏 1:蜀 2:吴 3:群雄
        hero.career=tab_career[i]			--武将职业 0 禁卫1 铁骑 2 神羽 3 谋士 4 医者
		hero.plan=tab_plan[i]				--主动技能ID
		hero.normalPlan=tab_normalPlan[i] 	--主动技能2ID
		hero.skill1=tab_skill1[i]			--天赋技能1ID
		hero.skill2=tab_skill2[i]			--天赋技能2ID
		hero.skill3=tab_skill3[i]			--天赋技能3ID
		hero.skill4=tab_skill4[i]			--天赋技能4ID
		hero.imgId=tab_imgId[i]				--武将头像ID
		hero.cardId=tab_cardId[i]			--武将图片ID
		hero.heroDesc=tab_heroDesc[i]		--武将描述
		hero.price=tab_price[i]				--武将出售价格
		hero.heroStar=tab_heroStar[i]			--武将星级
		hero.heroNameImgId=tab_heroNameImgId[i]		--武将名称图片id
        hero.heroId=tab_heroId[i]
        hero.sex = tab_sex[i]                --性别 1男0女
        hero.isMan = tab_sex[i] == 1         --是否是男
        hero.maxLevel=tab_maxLevel[i]        --能升到的最大等级
        hero.icon = ResourcesManager.getHeroIcon(hero.imgId)		--头像路径
		hero.shardNum=tab_shardNum[i] --兑换的碎片数
		dic[hero.systemHeroId] = hero
	end
	
	return dic
end

function StaticDataLoader.loadScene()
	local file = "scene.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_sceneId=data.sceneId					--场景ID
	local tab_sceneName=data.sceneName				--场景名称
	local tab_sceneLevel=data.sceneLevel			--开放等级
	local tab_levelInfo=data.levelInfo				--等级信息
	local tab_heroInfo=data.heroInfo				--怪物信息描述
    local tab_sceneType=data.sceneType				--场景类型  
	
	local dic = {}
	for i=1,#tab_sceneId do
		local scene = {}
		scene.sceneId=tab_sceneId[i]				--场景ID
		scene.sceneName=tab_sceneName[i]				--场景名称
		scene.sceneLevel=tab_sceneLevel[i]			--开放等级
		scene.levelInfo=tab_levelInfo[i]				--等级信息
		scene.heroInfo=tab_heroInfo[i]				--怪物信息描述
    	scene.sceneType=tab_sceneType[i]				--场景类型    
		dic[scene.sceneId] = scene
	end
	return dic
end

function StaticDataLoader.loadLang()
	local file = "chineseTranslate.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tb_simplifiedChinese = data.simplifiedChinese

	local tb_complexChinese = data.complexChinese --中问繁体 
	
	local dic = {}
	for i=1,#tb_simplifiedChinese do
		
    	local sim = tb_simplifiedChinese[i] --中文简体

		dic[sim] = tb_complexChinese[i]
	end
	return dic
end

function StaticDataLoader.loadSystemVipLevel()
	local file = "systemVipLevel.json"
	local data = ReadJsonFileContentTable(DIR..file)
	
	
	local tab_buyPowerLimit=data.buyPowerLimit				--购买体力限制次数
	local tab_powerMax=data.powerMax				--体力上限
	local tab_vipLevel=data.vipLevel			--VIP等级
	local tab_pkLimit=data.pkLimit				--争霸赛次数限制
	local tab_needMoney=data.needMoney				--需要充值经验
    local tab_vipDesc=data.vipDesc				--信息描述 
	local tab_resetForcesTimesLimit=data.resetForcesTimesLimit	 --重置副本次数限制  
	local tab_reward = data.reward
	local tab_userExpAddRatio = data.userExpAddRatio    -- 经验加成
	local tab_forcesCopperAddRatio = data.forcesCopperAddRatio  -- 银币加成
	
	
	if not data then return nil end
	local dic = {}
	local max_vip_level = -1
	for i=1,#tab_buyPowerLimit do
		local t =  data[i]
		local scene = {}
		scene.buyPowerLimit=tab_buyPowerLimit[i]			--购买体力限制次数
		scene.powerMax=tab_powerMax[i]			--体力上限
		scene.vipLevel=tab_vipLevel[i]			--VIP等级
		scene.pkLimit=tab_pkLimit[i]				--争霸赛次数限制
		scene.needMoney=tab_needMoney[i]				--需要充值经验
    	scene.vipDesc=tab_vipDesc[i]				--信息描述 
		scene.resetForcesTimesLimit=tab_resetForcesTimesLimit[i]	 --重置副本次数限制  
		scene.reward = tab_reward[i]
		scene.userExpAddRatio = tab_userExpAddRatio[i]    -- 经验加成
		scene.forcesCopperAddRatio = tab_forcesCopperAddRatio[i]  -- 银币加成
		
		dic[scene.vipLevel] = scene
		if max_vip_level ~= -1 then
			if max_vip_level < scene.vipLevel then
				max_vip_level = scene.vipLevel
			end
		else
			max_vip_level = scene.vipLevel
		end
	end
	if max_vip_level then
		dic.max_level = max_vip_level
	end
	
	return dic
end
function StaticDataLoader.loadSystem_hero_upgrade()
	local file = "system_hero_upgrade.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_systemHeroId	= data.systemHeroId		--源武将ID
	local tab_upgradeHeroId	= data.upgradeHeroId		--进阶后武将ID
	local tab_needLevel	= data.needLevel or {}			--进阶需求等级
	local tab_upgradeRate	= data.upgradeRate		    --进阶成功概率
	local tab_forceUpgradeGold	= data.forceUpgradeGold			--100%进阶成功需要花费的金币
	
	local dic = {}
	for i=1,#tab_systemHeroId do
		local upgrade = {}
		upgrade.systemHeroId	= tab_systemHeroId[i]		--源武将ID
		upgrade.upgradeHeroId	= tab_upgradeHeroId[i]		--进阶后武将ID
		upgrade.needLevel	= tab_needLevel[i]			--进阶需求等级
		upgrade.upgradeRate	= tab_upgradeRate[i]		    --进阶成功概率
		upgrade.forceUpgradeGold	= tab_forceUpgradeGold[i]			--100%进阶成功需要花费的金币
        
		dic[upgrade.systemHeroId] = upgrade
	end
	return dic
end
function StaticDataLoader.loadSystem_hero_upgrade_tool()
	local file = "system_hero_upgrade_tool.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local dic = {}
	for i=1,#data do
		local t =  data[i]
		local arr = dic[t.systemHeroId]
        if not arr then
            arr = {}
            dic[t.systemHeroId] = arr
        end
        local upgradeTool = {}
		upgradeTool.systemHeroId	= t.systemHeroId	--源武将ID
		upgradeTool.upgradeHeroId	= t.upgradeHeroId	--进阶后武将ID
		upgradeTool.toolTypeId	= t.toolTypeId			--道具类型ID
		upgradeTool.toolId	= t.toolId					--道具ID
		upgradeTool.toolNum	= t.toolNum					--道具数量
        table.insert(arr,upgradeTool)
	end
	return dic
end

function StaticDataLoader.loadTool()
	local file = "tool.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_toolId=data.toolId				--道具ID
	local tab_type=data.type				--类型
	local tab_name=data.name				--名称
	local tab_description=data.description			--描述
	local tab_price=data.price				--出售价格
	local tab_imgId=data.imgId
	local tab_color = data.color --品质
	local tab_animation=data.animation
	local tab_nameImgId = data.nameImgId
	local tab_source = data.source			--出处
	local tab_checkType = data.checkType --类型
	local tab_sort = data.sort--排序
	
	local dic = {}
	for i=1,#tab_toolId do
		local tool = {}
		tool.toolId=tab_toolId[i]				--道具ID
		tool.type=tab_type[i]				--类型
		tool.name=tab_name[i]				--名称
		tool.description=tab_description[i]			--描述
		tool.price=tab_price[i]			--出售价格
		tool.imgId=tab_imgId[i]
		tool.color =tab_color[i] --品质
		tool.animation=tab_animation[i]
		tool.icon = ResourcesManager.getToolIcon(tool.imgId)	
		tool.nameImgId = tab_nameImgId[i] or 0
		tool.source = tab_source[i]			--出处
		tool.checkType = tab_checkType[i] --类型
		tool.sort = tab_sort[i] --排序

		-- if tool.type == 4001 then
		-- 	tool.sort = 4
		-- else
		-- 	tool.sort = 2
		-- end
		
		dic[tool.toolId] = tool
	end
	return dic
end

function StaticDataLoader.loadSystemEquipUpgradeTool()
	local file = "systemEquipUpgradeTool.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_toolId=data.toolId				--道具ID
	local tab_toolType=data.toolType				--类型
	local tab_equipId=data.equipId				--装备所需
	local tab_needtoolNum=data.toolNum			--所需个数
	
	local dic = {}
	for i=1,#tab_toolId do
		local tool = {}
		tool.toolId=tab_toolId[i]				--道具ID
		tool.toolType=tab_toolType[i]				--类型
		tool.equipId=tab_equipId[i]				--装备所需
		tool.needtoolNum=tab_needtoolNum[i]			--所需个数
		dic[tool.equipId] = tool
	end
	return dic
end

--武将升级经验表
function StaticDataLoader.loadHeroLevelExp()
    local file = "heroLevelExp.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_exp=data.exp
	local tab_level=data.level
	local dic = {}
	for i=1,#tab_level do
		-- local t =  data[i]
		dic[tab_level[i]] = tab_exp[i]
	end
	return dic
end

--用户升级经验表
function StaticDataLoader.loadUserLevelExp()
    local file = "userLevelExp.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_exp = data.exp
    local tab_battleNum = data.battleNum
	local tab_userLevel = data.userLevel
	
	local dic = {}
	for i=1,#tab_userLevel do
        local userLevelExp = {}
        userLevelExp.exp = tab_exp[i]
        userLevelExp.battleNum = tab_battleNum[i]
        userLevelExp.userLevel = tab_userLevel[i]
		dic[userLevelExp.userLevel] = userLevelExp
	end
	return dic
end

--卡槽开放等级数据
function StaticDataLoader.loadCardLevel()
    local file = "userLevelExp.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_exp = data.exp
    local tab_battleNum = data.battleNum
	local tab_userLevel = data.userLevel
	
	local dic = {}
	for i=1,#tab_userLevel do
		if not dic[tab_battleNum[i]] then
			local cardLevelExp = {}
			cardLevelExp.level = tab_userLevel[i]
			cardLevelExp.battleNum =tab_battleNum[i]
			cardLevelExp.exp = tab_exp[i]
			dic[tab_battleNum[i]] = cardLevelExp
		end
	end
	return dic
end

--武将组合技
function StaticDataLoader.loadHeroCombinationSkill()
    local file = "systemHeroSkill.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_heroId = data.heroId
	local tab_skillName = data.skillName
	local tab_skillDesc = data.skillDesc
    local tab_skillId = data.skillId
	
	local dic = {}
	for i=1,#tab_heroId do
        local arr = dic[tab_heroId[i]]
        if not arr then
            arr = {}
            dic[tab_heroId[i]] = arr
        end
        local skill = {}
		skill.heroId = tab_heroId[i]
		skill.skillName = tab_skillName[i]
		skill.skillDesc = tab_skillDesc[i]
        skill.skillId = tab_skillId[i]
        table.insert(arr,skill)
	end
	return dic
end

--随机姓名表
function StaticDataLoader.loadName()
    local file = "name.json"
	local data = ReadJsonFileContentTable(DIR_CLIENT..file)
	if not data then return nil end
	local dic = {}
	dic.familyNames = data[1]
    dic.secondNames = data[2]
	return dic
end

--加载图鉴表,以类别为字典的key，以图鉴元素的数组为value
--type 0:魏1:蜀 2:吴3:群雄 4装备
function StaticDataLoader.loadDiagram()
    local file = "systemDiagram.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_diagramId = data.diagramId
	local tab_type = data.type
	local tab_diagramAssId = data.diagramAssId
	
	local dic = {}
	for i=1,#tab_diagramId do
        local arr = dic[tab_type[i]]
        if not arr then
            arr = {}
            dic[tab_type[i]] = arr
        end
        local diagram = {}
		diagram.diagramId = tab_diagramId[i]
		diagram.type = tab_type[i]
		diagram.diagramAssId = tab_diagramAssId[i]
        table.insert(arr,diagram)
	end
	return dic
end


--排行积分配置表
function StaticDataLoader.loadRankScoreCfg()
    local file = "rankScoreCfg.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_rank=data.rank
	local tab_score=data.score
	local dic = {}
	for i=1,#tab_rank do
        dic[tab_rank[i]] = tab_score[i]
	end
	return dic
end

--副本地图上场景的坐标表
function StaticDataLoader.loadMap()
    local file = "map.json"
	local data = ReadJsonFileContentTable("map/"..file)
    if not data then return nil end
	local dic = {}
	for i=1,#data do
		local t =  data[i]
        dic[t.sceneId] = t
	end
	return dic
end


--攻打副本潜在掉落表
function StaticDataLoader.loadForcesDrop()
    if file_exists(DIR.."forcesDropTool.json") then
		local data=ReadJsonFileContentTable(DIR.."forcesDropTool.json")
		local tab_forcesId =data.forcesId
		local tab_toolType = data.toolType
		local tab_toolId = data.toolId
		local idx = {}
		for i=1,#tab_forcesId do
        -- local d = data[i]
        -- table.insert(tab_forcesId,d.forcesId)
        -- table.insert(tab_toolType,d.toolType)
        -- table.insert(tab_toolId,d.toolId)
			if not idx[tostring(tab_forcesId[i])] then
				idx[tostring(tab_forcesId[i])] = {}
			end
			table.insert(idx[tostring(tab_forcesId[i])],i)
		end
		data.idx=idx
        return data--ReadJsonFileContentTable(DIR.."forcesDropTool.json")
    end


    -- local file = "forcesDropTool.json"
	-- local data = ReadJsonFileContentTable(DIR..file)
    -- if not data then return nil end
	-- local dic = {}
	-- for i=1,#data do
        -- local d = data[i]
		-- local t =  {}
        -- t.forcesId = d.forcesId
        -- t.toolType = d.toolType--2:银币,5:经验,2001:装备,3001:卡牌
        -- t.toolId = d.toolId
        
        -- if not dic[tostring(t.forcesId)] then
            -- dic[tostring(t.forcesId)] = {}
        -- end
        -- table.insert(dic[tostring(t.forcesId)],t)
	-- end
    
    -- local tab_forcesId = {}
    -- local tab_toolType = {}
    -- local tab_toolId = {}
    -- local idx = {}
    -- for i=1,#data do
        -- local d = data[i]
        -- table.insert(tab_forcesId,d.forcesId)
        -- table.insert(tab_toolType,d.toolType)
        -- table.insert(tab_toolId,d.toolId)
        -- if not idx[tostring(d.forcesId)] then
            -- idx[tostring(d.forcesId)] = {}
        -- end
        -- table.insert(idx[tostring(d.forcesId)],i)
    -- end
    
    -- WriteFile(DIR.."forcesDropTool_dic.json",{forcesId=tab_forcesId,toolType=tab_toolType,toolId=tab_toolId,idx=idx})
    
	return dic
end

--获取小秘书静态数据
function StaticDataLoader.loadSecretary()
    local file = "secretary.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_imgId = data.imgId
    local tab_name = data.name
    local tab_secretaryId = data.secretaryId
	
	local dic = {}
	for i=1,#tab_secretaryId do
		local t =  {}
        t.imgId = tab_imgId[i]
        t.name = tab_name[i]
        t.secretaryId = tab_secretaryId[i]
		t.conditionContent = StaticDataLoader.loadSecretaryDialogCondition(t.secretaryId)
		t.randomContent = StaticDataLoader.loadSecretaryDialogRandom(t.secretaryId)
		
        dic[t.secretaryId] = t
	end
	return dic
end

--获取指定秘书条件提示语静态数据
function StaticDataLoader.loadSecretaryDialogCondition(secretaryId)
    local file = "secretaryDialog.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_content = data.content
	local tab_keyName = data.keyName
	local tab_condition = data.condition    
	local tab_jumpName = data.jumpName  
	local tab_secretaryId = data.secretaryId  
	
	local dic = {}
	for i=1,#tab_secretaryId do
		if tab_secretaryId[i] == secretaryId and tab_keyName[i] ~= "" then
			local t =  {}
			t.content = tab_content[i]
			t.keyName = tab_keyName[i]
			t.condition = tab_condition[i]    
			t.jumpName = tab_jumpName[i]  
			t.secretaryId = tab_secretaryId[i]
			dic[t.condition] = t
		end	
	end
	return dic
end

--获取指定秘随机提示语静态数据
function StaticDataLoader.loadSecretaryDialogRandom(secretaryId)
    local file = "secretaryDialog.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_content = data.content
	local tab_keyName = data.keyName
	local tab_condition = data.condition    
	local tab_jumpName = data.jumpName  
	local tab_secretaryId = data.secretaryId  
	
	local arr = {}
	for i=1,#tab_secretaryId do
		if tab_secretaryId[i] == secretaryId and tab_keyName[i] == "" then
			local t =  {}
			t.content = tab_content[i]
			t.keyName = tab_keyName[i]
			t.condition = tab_condition[i]    
			t.jumpName = tab_jumpName[i]  
			t.secretaryId = tab_secretaryId[i]
			table.insert(arr,t)
		end	
	end
	return arr
end

--获取最新公告静态数据
function StaticDataLoader.loadLatestNews()
	local file_java = "latestnews.txt"
	local file_lua = "latestnews.json"
	local data = ReadFileContentTableFromWritablePath(file_java)
	if not data then
		data = ReadJsonFileContentTable(DIR_CLIENT..file_lua)
	end
    
    if not data then return nil end
	local dic = {}
	for i=1,#data do
        local d = data[i]
		local t =  {}
		t.newsid = d.newsid
        t.title = d.title
        t.detail = d.detail
		--t.isGoto = "123"
		t.detail_height = 0--getLabelRowHeight(d.detail,17,410)
        dic[t.newsid] = t
	end
	return dic
end

--获取攻略静态数据
function StaticDataLoader.loadRaiders()
    local file = "raiders.json"
	local data = ReadJsonFileContentTable(DIR_CLIENT..file)
    if not data then return nil end
	local dic = {}
	for i=1,#data do
        local d = data[i]
		local t =  {}
		t.raidersid = d.raidersid
        t.title = d.title
        t.detail = d.detail
		t.detail_height = 0--getLabelRowHeight(d.detail,17,400)
        dic[t.raidersid] = t
	end
	return dic
end

--获取战斗特效播放静态数据
function StaticDataLoader.loadFightEffect()
    local file = "fight_effect.json"
	local data = ReadJsonFileContentTable(DIR_CLIENT..file)
    if not data then return nil end
	local dic = {}
	for i=1,#data do
        local d = data[i]
		local t =  {}
        t.effect_id = d.effect_id
        t.comment = d.comment
		t.frame_count = d.frame_count
        t.particle = d.particle
		t.offset_x = d.offset_x
		t.offset_y = d.offset_y
		t.flip_y = d.flip_y
		t.sound = d.sound
		t.duration = d.duration
		t.duration_consume = d.duration_consume
		t.scale = d.scale
		t.speed = d.speed
		t.ext_action = d.ext_action
        t.delay = d.delay
        t.copy_list = d.copy_list
        dic[t.effect_id] = t
	end
	return dic
end

--技能静态数据
function StaticDataLoader.loadSystem_skill()
    local file = "system_skill.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	local dic = {}
	for k,v in pairs(data) do
        local d = v
		local t =  {}
        t.remark = d.remark
        t.resId = d.resId
        t.name = d.name
        t.prop = d.prop
		t.imgId = d.imgId
        t.skillId = d.skillId
        dic[t.skillId] = t
	end
	return dic
end

--获取战斗特效描述说明信息
function StaticDataLoader.loadSystem_effect()
    local file = "system_effect.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	local dic = {}
	for k,v in pairs(data) do
        local d = v
		local t =  {}
        t.type = d.type --1为增益 2为减损
        t.remark = d.remark
        t.effectId = d.effectId
        t.name = d.name
        dic[t.effectId] = t
	end
	return dic
end

--技能特效关联表
function StaticDataLoader.loadSystem_skill_effect()
    local file = "skill_effect_list.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	local dic = {}
	for k,v in pairs(data) do
        local d = v
		local t =  {}
        t.textName = d.textName
        t.skillEffectId = d.skillEffectId
        t.textId = d.textId
        t.showIcons = d.showIcons
        t.imgId = d.imgId
        t.effectId = d.effectId
        t.showText = d.showText
        t.skillId = d.skillId
        dic[t.skillEffectId] = t
	end
	return dic
end

--获取活动静态数据
function StaticDataLoader.loadEvents()
    local file = "events.json"
	local data = ReadJsonFileContentTable(DIR_CLIENT..file)
    if not data then return nil end
	local arr = {}
	for i=1,#data do
        local d = data[i]
		local t =  {}
        t.eventsId = d.eventsId
        t.dec_1 = d.dec_1
		t.dec_2 = d.dec_2
        t.imgId = d.imgId
		t.panel_name = d.panel_name
		if t.imgId~=0 then
			table.insert(arr,t)
		end
	end
	return arr
end
--获取抽奖活动静态掉落表
function StaticDataLoader.loadActivityDrawTool()
	local file = 'activityDrawTool.json'
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_toolID = data.toolID
    local tab_toolName = data.toolName
    local tab_toolType = data.toolType
	local tab_isLight = data.isLight
    local tab_pos = data.pos
	local arr = {}
	for i=1,#tab_toolID do
		local t =  {}
		t.toolID = tab_toolID[i]
        t.toolName = tab_toolName[i]
        t.toolType = tab_toolType[i]
		t.isLight = tab_isLight[i]
        t.pos = tab_pos[i]
        table.insert(arr,t)
	end
	return arr
end

--获取战报样例
function StaticDataLoader.loadTestFightReport()
    local file = "FightReport.json"
    return Json.Encode(ReadJsonFileContentTable(DIR_CLIENT..file))
end

--获取演示战报
function StaticDataLoader.loadDemoFightReport()
    local file = "fight_demo.json"
    return Json.Encode(ReadJsonFileContentTable(DIR_CLIENT..file))
end

--获取演示战报
function StaticDataLoader.loadBoss_fightJson()
    local file = "boss_fight.json"
    return ReadJsonFileContentTable(DIR_CLIENT..file)
end

--获取活动活跃度静态数据
function StaticDataLoader.loadEvents_actLevel()
    local file = "activityTask.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_activityTaskId = data.activityTaskId
    local tab_targetType = data.targetType
    local tab_targetDesc = data.targetDesc
	local tab_needFinishTimes = data.needFinishTimes
    local tab_point = data.point
	
	local arr = {}
	for i=1,#tab_activityTaskId do
		local t =  {}
		t.activityTaskId = tab_activityTaskId[i]
        t.targetType = tab_targetType[i]
        t.targetDesc = tab_targetDesc[i]
		t.needFinishTimes = tab_needFinishTimes[i]
        t.point = tab_point[i]
        table.insert(arr,t)
	end
	return arr
end

--在线奖励静态数据
function StaticDataLoader.loadOnlineAwardInfo()
	local file = "systemGiftbag.json"	--在线礼包 type 为4时表示在线礼包
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_type=data.type
	local tab_subType = data.subType --在线礼包的种类，通过这个值去取的获取该礼包所需的条件
	local tab_name = data.name 				--礼包名称
	local tab_giftBagId = data.giftBagId 		--在线礼包ID
	
	local dic = {}
	for i=1,#tab_giftBagId do
		local award = {}
		if tab_type[i] == 4 then  	--在线礼包 type 为4时表示在线礼包
			-- award.type = t.type				    
			award.subType = tab_subType[i] --在线礼包的种类，通过这个值去取的获取该礼包所需的条件
			award.name = tab_name[i] 				--礼包名称
			award.giftBagId = tab_giftBagId[i] 		--在线礼包ID
			-- award.icon = ResourcesManager.getProductBigIcon(product.img) --商品图标
			table.insert(dic,award)
		end
	end
	return dic
end

--奖励包信息静态数据
function StaticDataLoader.loadGiftbagDropTool()
	local file = "giftbagDropTool.json"	
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_toolNum = data.toolNum 			--道具数量
	local tab_name = data.name 				--道具名称
	local tab_toolId = data.toolId 			--道具ID
	local tab_toolType = data.toolType 		--道具类型
	local tab_giftBagId = data.giftBagId 		--在线礼包ID
	
	
	local dic = {}
	for i=1,#tab_toolNum do
		local award = {}
		award.toolNum = tab_toolNum[i]			--道具数量
		award.name =tab_name[i]				--道具名称
		award.toolId = tab_toolId[i]			--道具ID
		award.toolType = tab_toolType[i] 		--道具类型
		award.giftBagId = tab_giftBagId[i]		--在线礼包ID
		table.insert(dic,award)
	end
	return dic
end

--获取活动活跃度奖励静态数据
function StaticDataLoader.loadEvents_TaskReward()
    local file = "activityTaskReward.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_activityTaskRewardId = data.activityTaskRewardId
    local tab_toolNum = data.toolNum
    local tab_toolId = data.toolId
	local tab_toolType = data.toolType
    local tab_point = data.point
	
	local arr = {}
	for i=1,#tab_activityTaskRewardId do
		local t =  {}
		t.activityTaskRewardId =tab_activityTaskRewardId[i]
        t.toolNum = tab_toolNum[i]
        t.toolId = tab_toolId[i]
		t.toolType = tab_toolType[i]
        t.point = tab_point[i]
        table.insert(arr,t)
	end
	return arr
end

--武将被动技能
function StaticDataLoader.systemPassiveSkill()
	local file = "systemPassiveSkill.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_skillGroupId = data.skillGroupId  --技能组ID
    local tab_skillId = data.skillId --技能ID
	local tab_type = data.type --技能类型
    local tab_value = data.value --技能数值
	
	local skill = {}
	for i=1,#tab_skillId do
        local d = data[i]
		local t =  {}
        t.skillGroupId =tab_skillGroupId[i] --技能组ID
        t.skillId =tab_skillId[i] --技能ID
		t.type =tab_type[i] --技能类型
        t.value =tab_value[i] --技能数值
        table.insert(skill,t)
	end
	return skill
end
--武将技能升级配置
function StaticDataLoader.systemSkillUpgrade()
	local file = "systemSkillUpgrade.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_skillGroupId = data.skillGroupId  --升级前分组ID
    local tab_upgradeSkillGroupId = data.upgradeSkillGroupId --升级后分组ID
	local tab_needToolId = data.needToolId --需要的技能书ID
	
	
	local skill_upgrade_dic = {}
	for i=1,#tab_skillGroupId do
		local t =  {}
        t.skillGroupId =tab_skillGroupId[i]  --升级前分组ID
        t.upgradeSkillGroupId = tab_upgradeSkillGroupId[i] --升级后分组ID
		t.needToolId = tab_needToolId[i] --需要的技能书ID
        skill_upgrade_dic[t.skillGroupId]=t
	end
	return skill_upgrade_dic
end
--武将技能组
function StaticDataLoader.systemSkillGroup()
	local file = "systemSkillGroup.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_skillGroupId = data.skillGroupId  --技能分组ID
    local tab_type = data.type --技能类型
	local tab_toolId = data.toolId --道具ID(技能书)
	local tab_color = data.color --品质
	local tab_trainPrice = data.trainPrice --训练花费银币
	local tab_lockPrice = data.lockPrice --训练锁定花费银币
	
	local skill = {}
	for i=1,#tab_skillGroupId do
		local t =  {}
        t.skillGroupId = tab_skillGroupId[i]  --技能分组ID
        t.type = tab_type[i] --技能类型
		t.toolId = tab_toolId[i] --道具ID(技能书)
		t.color = tab_color[i] --品质
		t.trainPrice = tab_trainPrice[i] --训练花费银币
		t.lockPrice = tab_lockPrice[i] --训练锁定花费银币
        table.insert(skill,t)
	end
	return skill
end

--转生塔静态数据
function StaticDataLoader.systemTowerStage()
	local file = "systemTowerStage.json"
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_stage = data.stage --关卡
	local tab_bossImgId = data.bossImgId --关卡BOSS图片ID
	local tab_level = data.level --BOSS等级
	local tab_bossName = data.bossName --BOSS名称
	local tab_stageDesc = data.stageDesc --楼层描述
	
	local _towerlist = {}
	for i=1,#tab_stage do
		local t =  {}
		t.stage = tab_stage[i] --关卡
		t.bossImgId = tab_bossImgId[i] --关卡BOSS图片ID
		t.icon = ResourcesManager.getHeroIcon(t.bossImgId)
		t.level = tab_level[i] --BOSS等级
		t.bossName = tab_bossName[i] --BOSS名称
		t.stageDesc = tab_stageDesc[i] --楼层描述
		t.index = i
		_towerlist[t.stage] = t
	end
	return _towerlist
end

--转生塔静态数据
function StaticDataLoader.systemTowerMap(towerMapId)
	local file = "tower_map/"..towerMapId..".json"
	local data = ReadJsonFileContentTable(DIR_CLIENT..file)
    if not data then return nil end

    local d = data
	local t =  {}
	t.towerMapId = d.towerMapId     --地图id
	t.height = d.height             --地图高
	t.width = d.width               --地图宽
	t.endPos = d.endPos             --地图出口
	t.startPos = d.startPos         --楼层入口
    t.grid = {}
    for j=1,#d.grid do
        local cell = {}
        local c = d.grid[j]            --所有格子
        cell.left = c.left          --从格子出发，是否能向左走
        cell.right = c.right        --从格子出发，是否能向右走
        cell.top = c.top            --从格子出发，是否能向上走
        cell.bottom = c.bottom      --从格子出发，是否能向下走
        cell.pos = c.pos            --格子位置编号
        cell.empty =c.empty         --是否可走
        cell.empty = c.deck_id      --路障性道具id
        table.insert(t.grid,cell)
    end

	return t
end


--武将转生静态数据
function StaticDataLoader.systemRegenerateFilter()
	local file = "regenerateFilter.json"
	
	
	local data = ReadJsonFileContentTable(DIR..file)
    if not data then return nil end
	
	local tab_preHeroId = data.preHeroId     --转生前武将 ID
	local tab_postHeroId = data.postHeroId             --转生后武将 ID
	local tab_pillNum = data.pillNum               --转生消耗的转生丹数量
	local tab_contractNum = data.contractNum             --转生消耗的魔之契约数量
	local tab_heroNum=data.heroNum		--转生消耗的相同武将数量
	
	local regenerateFilterList = {}
    for i=1,#tab_preHeroId do
		local t =  {}
		t.preHeroId = tab_preHeroId[i]     --转生前武将 ID
		t.postHeroId = tab_postHeroId[i]             --转生后武将 ID
		t.pillNum = tab_pillNum[i]               --转生消耗的转生丹数量
		t.contractNum = tab_contractNum[i]             --转生消耗的魔之契约数量
		t.heroNum=tab_heroNum[i]		--转生消耗的相同武将数量
        table.insert(regenerateFilterList,t)
    end

	return regenerateFilterList
end

function StaticDataLoader.loadToolExchange()
	local file = "toolExchange.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	
	local tab_preExchangeItems=data.preExchangeItems
	local tab_postExchangeItems=data.postExchangeItems
	local tab_exchangeId=data.exchangeId				--类型
	local tab_description=data.description				--名称
	
	
	local dic = {}
	for i=1,#tab_preExchangeItems do
		local tool = {}
		local preData = Split(tab_preExchangeItems[i],"|")--道具ID
		local postData = Split(tab_postExchangeItems[i],"|")--描述
		tool.preExchangeItems={}
		tool.postExchangeItems={}
		for k,v in pairs(preData)do
			local preItems = {}
			local pre = Split(v,",")
			preItems.toolType = pre[1]
			preItems.toolId = tonumber(pre[2])
			preItems.toolNum = pre[3]
			table.insert(tool.preExchangeItems,preItems)
		end
		for k,v in pairs(postData)do
			local postItems = {}
			local pre = Split(v,",")
			postItems.toolType = pre[1]
			postItems.toolId = tonumber(pre[2])
			postItems.toolNum = pre[3]
			table.insert(tool.postExchangeItems,postItems)
		end
		tool.exchangeId=tab_exchangeId[i]				--类型
		tool.description=tab_description[i]			--名称
		dic[tool.exchangeId] = tool
	end
	return dic
end

--获取静态国战数据
function StaticDataLoader.loadSystemWarCity()
	local file = 'systemWarCity.json'
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_id = data.id -- 系统id
	local tab_cityName = data.cityName --城市名字
	local tab_cityId = data.cityId --坐标 ID
	local tab_cityType = data.cityType --城池类型
	local tab_cityFull = data.cityFull --城池规模
    local tab_multiple = data.multiple --产出基础
    local tab_ratio = data.ratio --产出率
    local tab_attackCity = data.attackCity --可攻打城池
    local tab_centerXPoint = data.centerXPoint --城池中心点x坐标
    local tab_centerYPoint = data.centerYPoint --城池中心点x坐标
	local tab_nameRelativeYPoint = data.nameRelativeYPoint --名字相对于城坐标y
	local tab_nameRelativeXPoint = data.nameRelativeXPoint --名字相对于城坐标x
	local tab_bannerRelativeYPoint = data.bannerRelativeYPoint --旗子相对于城坐标y
	local tab_bannerRelativeXPoint = data.bannerRelativeXPoint --旗子相对于城坐标x
    local tab_markRelativeYPoint = data.markRelativeYPoint --标记位置y
    local tab_markRelativeXPoint = data.markRelativeXPoint --标记位置x
    local tab_cityNameImg = data.cityNameImg --城池名字图片
    local tab_cityImg = data.cityImg -- 城池图片
	local arr = {}
	for i=1,#tab_cityId do
		local t =  {}
		t.cityId = tab_cityId[i]
        t.cityFull = tab_cityFull[i]
		t.cityType = tab_cityType[i]
        t.multiple = tab_multiple[i]
        t.attackCity = tab_attackCity[i]
        t.id = tab_id[i]
        t.ratio = tab_ratio[i]
        t.cityName = tab_cityName[i]
        t.cityImg = tab_cityImg[i]
        t.centerXPoint = tab_centerXPoint[i]
        t.centerYPoint = tab_centerYPoint[i]
        t.nameRelativeYPoint = tab_nameRelativeYPoint[i]
        t.nameRelativeXPoint = tab_nameRelativeXPoint[i]
        t.bannerRelativeYPoint = tab_bannerRelativeYPoint[i]
        t.bannerRelativeXPoint = tab_bannerRelativeXPoint[i]
        t.markRelativeYPoint = tab_markRelativeYPoint[i]
        t.markRelativeXPoint = tab_markRelativeXPoint[i]
        t.cityNameImg = tab_cityNameImg[i]
        table.insert(arr,t)
	end
	return arr
end

--加载化神塔json
function StaticDataLoader.loadSystemDeifyTower()
	local file = 'systemDeifyTower.json'
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_practiceImg = data.practiceImg --图片，表示名字2
	local tab_openLevel = data.openLevel --开放等级
	local tab_roomNum = data.roomNum --房间数量
	local tab_img = data.img --图片，表示名字1
	local tab_towerName = data.towerName --塔名
	local tab_doubleOutputPrice = data.doubleOutputPrice --双倍收益金币
	local tab_protectTimePrice = data.protectTimePrice --保护时间金币
	local tab_id = data.id --id
	local tab_output = data.output --产出每分钟
	local tab_copper = data.copper --消耗银币
	local tab_systemTowerId = data.systemTowerId --系统id
	local tab_buyDeifyTimePrice = data.buyDeifyTimePrice --时长金币
	local arr = {}
	for i=1,#tab_systemTowerId do
		local t =  {}
		t.practiceImg = tab_practiceImg[i]
		t.openLevel = tab_openLevel[i]
		t.roomNum = tab_roomNum[i]
		t.img = tab_img[i]
		t.towerName = tab_towerName[i]
		t.doubleOutputPrice = tab_doubleOutputPrice[i]
		t.protectTimePrice = tab_protectTimePrice[i]
		t.id = tab_id[i]
		t.output = tab_output[i]
		t.copper = tab_copper[i]
		t.systemTowerId = tab_systemTowerId[i]
		t.buyDeifyTimePrice = tab_buyDeifyTimePrice[i]
        table.insert(arr,t)
	end
	return arr
end

--加载修炼室的json
function StaticDataLoader.loadSystemDeifyRoom()
	local file = 'systemDeifyRoom.json'
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_id = data.id
	local tab_roomName = data.roomName
	local tab_roomId = data.roomId
	local tab_towerId = data.towerId
	local arr = {}
	for i=1,#tab_id do
		local t = {}
		t.id = tab_id[i]
		t.roomName = tab_roomName[i]
		t.roomId = tab_roomId[i]
		t.towerId = tab_towerId[i]
		table.insert(arr,t)
	end
	return arr
end

--加载化神节点数据
function StaticDataLoader.loadSystemDeifyNode()
	local file = 'systemDeityNode.json'
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_life = data.life
	local tab_physicalAttack = data.physicalAttack
	local tab_systemDeityNode = data.systemDeityNode
	local tab_needGodSoulNum = data.needGodSoulNum
	local tab_physicalDefense = data.physicalDefense
	local tab_deifyNodeLevel = data.deifyNodeLevel
	local tab_heroId = data.heroId
	local tab_type = data.type
	local arr = {}
	for i=1,#tab_life do
		local t = {}
		t.life = tab_life[i]
		t.physicalAttack = tab_physicalAttack[i]
		t.systemDeityNode = tab_systemDeityNode[i]
		t.needGodSoulNum = tab_needGodSoulNum[i]
		t.heroId = tab_heroId[i]
		t.deifyNodeLevel = tab_deifyNodeLevel[i]
		t.physicalDefense = tab_physicalDefense[i]
		t.type = tab_type[i]
		table.insert(arr,t)
	end
	return arr
end

--加载洗练消耗数据
function StaticDataLoader.loadSystemPolishConsume()
	local file = "systemPolishConsume.json"
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_polishType = data.polishType
	local tab_polishStone = data.polishStone
	local tab_copper = data.copper
	local tab_gold = data.gold
	local arr = {}
	for i=1,#tab_polishType do
		local t = {}
		t.copper = tab_copper[i]
		t.polishType = tab_polishType[i]
		t.polishStone = tab_polishStone[i]
		t.gold = tab_gold[i]
		table.insert(arr,t)
	end
	return arr
end

--加载洗练属性数据
function StaticDataLoader.loadSystemPolish()
	local file = "systemPolish.json" 
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_lifeLimit = data.lifeLimit
	local tab_systemEquipId = data.systemEquipId
	local tab_attackLimit = data.attackLimit
	local tab_defenseLimit = data.defenseLimit
	local arr = {}
	for i=1,#tab_systemEquipId do
		local t = {}
		t.lifeLimit = tab_lifeLimit[i]
		t.attackLimit = tab_attackLimit[i]
		t.systemEquipId = tab_systemEquipId[i]
		t.defenseLimit = tab_defenseLimit[i]
		table.insert(arr,t)
	end
	return arr
end

--systemDeifyDefine.json
function StaticDataLoader.loadSystemDefine()
	local file = "systemDeifyDefine.json" 
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_deifyName = data.deifyName
	local tab_forcesId = data.forcesId
	local tab_color = data.color
	local tab_suitId = data.suitId
	local tab_imgId = data.imgId
	local tab_desc = data.desc
	local tab_toolIds = data.toolIds
	local tab_deifyId = data.deifyId
	local tab_heroId = data.heroId
	local tab_id = data.id
	local tab_equipType = data.equipType
	local arr = {}
	for i=1,#tab_deifyName do
		local t = {}
		t.deifyName = tab_deifyName[i]
		t.forcesId = tab_forcesId[i]
		t.color = tab_color[i]
		t.suitId = tab_suitId[i]
		t.imgId = tab_imgId[i]
		t.desc = tab_desc[i]
		t.toolIds = tab_toolIds[i]
		t.deifyId = tab_deifyId[i]
		t.heroId = tab_heroId[i]
		t.equipType = tab_equipType[i]
		t.id = tab_id[i]
		table.insert(arr,t)
	end
	return arr
end



--systemDeifyAttr.json
function StaticDataLoader.loadSystemDeifyAttr()
	local file = "systemDeifyAttr.json" 
	local data = ReadJsonFileContentTable(DIR..file)
	if not data then return nil end
	local tab_succLower = data.succLower
	local tab_defense = data.defense
	local tab_failLower = data.failLower
	local tab_deifyLevel = data.deifyLevel
	local tab_upgradeTool = data.upgradeTool
	local tab_life = data.life
	local tab_succUpper = data.succUpper
	local tab_deifyId = data.deifyId
	local tab_id = data.id
	local tab_failUpper = data.failUpper
	local tab_attack = data.attack
	local arr = {}
	for i=1,#tab_succLower do
		local t = {}
		t.succLower = tab_succLower[i]
		t.defense = tab_defense[i]
		t.failLower = tab_failLower[i]
		t.deifyLevel = tab_deifyLevel[i]
		t.upgradeTool = tab_upgradeTool[i]
		t.life = tab_life[i]
		t.succUpper = tab_succUpper[i]
		t.deifyId = tab_deifyId[i]
		t.id = tab_id[i]
		t.failUpper = tab_failUpper[i]
		t.attack = tab_attack[i]
		table.insert(arr,t)
	end
	return arr
end