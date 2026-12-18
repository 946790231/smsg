--数据解析
--作用：对接口返回数据进行加工，整合本地静态数据
require("HeroListSorter")

DataTranslater = {}

function DataTranslater.makeResultList(fightRq)
	if not fightRq then cclog("DataTranslater.makeResultList fightRq->nil") return end
	local boss_result = {}
	local tab_report = {}
	for i=1,3 do
		local reportitem = {}
		local r = {}
		local t = fightRq           
		r.dropList = t.dr           --战斗掉落对象列表
		r.type = t.tp               --1:攻打关卡怪物 2.争霸pk 3.转生塔中的战斗
		r.isFightInNormalScene = (t.tp == 1 and DataManager.isInNormalCampaignScene(t.fid))--是否是普通副本中的战斗
		r.result = t.rf             --1进攻方赢 2: 打平 3: 防守方赢
		r.reportData = t.rp         --战报内容
		r.forcesId = t.fid          --怪物部队
		r.maxForcesId = t.mfid and t.mfid or 0     --已开放的最大的普通怪物ID
		r.maxEliteForcesId = t.mefid and t.mefid or 0   --已开放的最大的精英怪物ID
		r.maxForcesIdSucc = (t.adf and t.adf or 0)==1      --已开放的最大的普通怪物ID,是否已打赢
		r.maxEliteForcesIdSucc = (t.eadf and t.eadf or 0)==1    --已开放的最大的精英怪物ID,是否已打赢
		r.isOpenNewForce = (t.mfid and t.mfid or 0) > DataManager.getForcesIdMax()
		r.isOpenNewEliteForce = (t.mefid and t.mefid or 0) > DataManager.getEliteForcesIdMax()
		r.backgroundId = t.bgid     --战斗背景ID
		r.defUsername = t.dun       --被挑战玩家名称或怪物部队名称
		r.atkUsername = DataManager.getUserInfo().username..i     --挑战玩家名称或怪物部队名称
		r.pkTimes = t.pkt           --剩余挑战次数
		
		
		reportitem.fightresult = r
		reportitem.hero = FightReport.parseFightReport(t.rp).atks
		reportitem.username = DataManager.getUserInfo().username..i
		reportitem.userplayerid = DataManager.getUserPlayerId()+(i-1)
		if i== 1 then
			reportitem.status = 1
		else
			reportitem.status = 0
		end
		table.insert(tab_report,reportitem)
		if reportitem.userplayerid == DataManager.getUserPlayerId() then
			boss_result.my_fight_result = reportitem.fightresult
		end
	end
	boss_result.fightResultList = tab_report
	return boss_result
end

--解析封魔战报
function DataTranslater.tranFightReportList(_reportlist)
	if not _reportlist then cclog("DataTranslater.tranFightReportList _reportlist->nil") return end
	local boss_result = {}
	local tab_report = {}
	 for i=1,#_reportlist do
		local reportitem = {}
		--_reportlist[i].rp = Json.Encode(_reportlist[i].rp)--测试数据，正式时关闭
		reportitem.fightresult = DataTranslater.tranFightResult(_reportlist[i])
		reportitem.hero = _reportlist[i].hero and DataTranslater.tranHero(_reportlist[i].hero) or nil
		reportitem.username = _reportlist[i].un
		reportitem.userplayerid = _reportlist[i].pid
		if i== 1 then
			--测试数据，正式时关闭
			--reportitem.userplayerid = DataManager.getUserPlayerId()
			reportitem.status = 1
		else
			reportitem.status = 0
		end
		table.insert(tab_report,reportitem)
		if reportitem.userplayerid == DataManager.getUserPlayerId() then
			boss_result.my_fight_result = reportitem.fightresult
		end
	end
	boss_result.fightResultList = tab_report
	return boss_result
end

function DataTranslater.tranFightResult(fightRq)
    if not fightRq then cclog("DataTranslater.tranFightResult fightRq->nil") return end
    local r = {}
    local t = fightRq           
    r.dropList = t.dr           --战斗掉落对象列表
    r.type = t.tp               --1:攻打关卡怪物 2.争霸pk 3.转生塔中的战斗
    r.isFightInNormalScene = (t.tp == 1 and DataManager.isInNormalCampaignScene(t.fid))--是否是普通副本中的战斗
    r.result = t.rf             --1进攻方赢 2: 打平 3: 防守方赢
    r.reportData = t.rp and t.rp or nil     --战报内容
    r.forcesId = t.fid          --怪物部队
    r.cp = t.cp and t.cp or 1 --cp值
    r.maxForcesId = t.mfid and t.mfid or 0     --已开放的最大的普通怪物ID
    r.maxEliteForcesId = t.mefid and t.mefid or 0   --已开放的最大的精英怪物ID
	r.maxForcesIdSucc = (t.adf and t.adf or 0)==1      --已开放的最大的普通怪物ID,是否已打赢
	r.maxEliteForcesIdSucc = (t.eadf and t.eadf or 0)==1    --已开放的最大的精英怪物ID,是否已打赢
	r.isOpenNewForce = (t.mfid and t.mfid or 0) > DataManager.getForcesIdMax()
    r.isOpenNewEliteForce = (t.mefid and t.mefid or 0) > DataManager.getEliteForcesIdMax()
    r.backgroundId = t.bgid     --战斗背景ID
    r.defUsername = t.dun       --被挑战玩家名称或怪物部队名称
    r.atkUsername = DataManager.getUserInfo().username       --挑战玩家名称或怪物部队名称
    r.pkTimes = t.pkt           --剩余挑战次数
    return r
end

function DataTranslater.tranPvpFightResult(fightRq)
    if not fightRq then cclog("DataTranslater.tranPvpFightResult fightRq->nil") return end
    local r = {}
    local t = fightRq           
    r.dropList = t.dr           --战斗掉落对象列表
    r.type = t.tp               --1:攻打关卡怪物 2.争霸pk 3.转生塔中的战斗
    r.result = t.rf             --1进攻方赢 2: 打平 3: 防守方赢
    r.reportData = t.rp         --战报内容
	r.coin = t.dr.co				--掉落的银币
	r.defUsername = t.dun       --被挑战玩家名称或怪物部队名称
	r.atkUsername = t.aun       --挑战玩家名称或怪物部队名称
	r.defUserId = t.duid		--防守方用户ID
	r.atkUserId = t.auid		--进攻方用户ID
	r.atkType = t.at--1进攻方，0防守方
    return r
end

--解析转生塔列表数据
function DataTranslater.tranTowerListResult(_floorlist)
    if not _floorlist then cclog("DataTranslater.tranTowerListResult _floorlist->nil") return end
    local floorlist = {}         
    for i=1,#_floorlist do
        local floor_item = _floorlist[i]
		local flootSet = {}
        flootSet.floor = floor_item.fl --楼层
        flootSet.status = floor_item.st --状态，-1:失败, 0:正在打, 1:为通过
        flootSet.stage = floor_item.sg --关卡
		flootSet.times = floor_item.ts --攻打次数，每天只能打一次
		local static_data = StaticDataManager.getSystemTowerStageByStage(flootSet.stage)
		if static_data then
			flootSet.icon = ResourcesManager.getHeroIcon(static_data.bossImgId) --关卡BOSS图片路径
			flootSet.level = static_data.level --BOSS等级
			flootSet.bossName = static_data.bossName --BOSS名称
			flootSet.stageDesc = static_data.stageDesc --楼层描述
			flootSet.bossImgId = static_data.bossImgId --关卡BOSS图片路径
		end

        table.insert(floorlist,flootSet)
    end
    return floorlist
end

--解析转生塔内地图数据
function DataTranslater.tranFloorData(md)
    if not md then cclog("DataTranslater.tranFloorData _floor->nil") return end
    local r = {}
    r.map_id = md[1].mid    --地图id
    r.floor_id = md[1].fl   --楼层id
    r.monsters = {}         --随机分布的怪物列表（宝箱或怪物部队）
    r.troop_count = 0       --已打怪物数
    r.total_troop_count = 0 --总怪物数
    r.box_count = 0         --已打宝箱数
    r.total_box_count = 0   --总宝箱数
    for k,v in ipairs(md) do
        local t = {}
        t.position = v.pos          --位置
        t.monster_type = v.obt      --对象类型，0:怪物, 1:宝箱
        t.is_box = t.monster_type==1    --是否是宝箱
        t.is_troop = t.monster_type==0  --是否是怪物部队
        t.passed = v.psd==1         --是否通过，0:否, 1:是
        t.monster_id = v.obid       --对象ID
        if t.monster_type == 0 then
            if t.passed then
                r.troop_count = r.troop_count + 1
            end
            r.total_troop_count = r.total_troop_count + 1
        elseif t.monster_type == 1 then
            if t.passed then
                r.box_count = r.box_count + 1
            end
            r.total_box_count = r.total_box_count + 1
        end
        
        r.monsters[t.position] = t
    end

    return r
end

--解析充值套餐
function DataTranslater.tranGoldSetList(gss)
    if not gss then cclog("DataManager.parseGoldSetList gss->nil") return end
    local list = {}
    for i=1,#gss do
        local g = gss[i]
		local goldSet = {}
        goldSet.gold = g.gd --获得元宝数量
        goldSet.title = g.ti --标题
        goldSet.description = g.des --说明
        goldSet.money = g.mo --金额
        goldSet.id = g.id -- id
        goldSet.type = g.tp
        goldSet.rr = g.rr --双倍
        table.insert(list,goldSet)
    end
    return list
end

--解析用户信息
function DataTranslater.tranUserInfo(_user_info,uinfo)
    if not uinfo then cclog("DataManager.saveUserInfo uinfo->nil") return end
	_user_info.username = uinfo.un	--用户名称
	_user_info.level = uinfo.lv		--用户等级
	_user_info.exp = uinfo.exp		--用户经验
	_user_info.gold = uinfo.gd		--金币数量
	_user_info.copper = uinfo.co	--银币数量
	_user_info.order = uinfo.od		--军令数量
	_user_info.power = uinfo.fc		--体力值
    _user_info.power_add_time = uinfo.fat		    --下次体力恢复时间点(毫秒)
    _user_info.power_add_interval = uinfo.fai		--恢复一个体力需要的时间(毫秒)	
    _user_info.equipBagLimit = uinfo.ebl         --装备背包上限
    _user_info.heroBagLimit = uinfo.hbl         --武将背包上限
    _user_info.playerId = uinfo.pid         --玩家唯一id
    
    _user_info.vipLevel = uinfo.vl and uinfo.vl or 0         --用户VIP等级
    _user_info.vipExpire = uinfo.ve        --用户VIP到期时间
    _user_info.guideStep = uinfo.gs        --新手引导步骤
	_user_info.payAmount = uinfo.pm and uinfo.pm or 0       --充值金额
	_user_info.pop = uinfo.re and uinfo.re or 0 --声望
	_user_info.mind = uinfo.md and uinfo.md or 0--神魂
	_user_info.factionId = uinfo.fid and uinfo.fid or 0--帮派Id
end

--解析用户争霸信息
function DataTranslater.tranUserPkInfo(_user_pk_info,upkinfo)
    if not upkinfo then cclog("DataManager.tranUserPkInfo upkinfo->nil") return end
	if upkinfo.pkt then
		_user_pk_info.pktimes = upkinfo.pkt      --已挑战次数
	end
    _user_pk_info.score = upkinfo.sc             --积分
    _user_pk_info.totalRank = upkinfo.rk              --排名
    _user_pk_info.groupRank = upkinfo.grk
    _user_pk_info.ig = ig --是否可以领取奖励 （0，可以）
    if upkinfo.bpkt then
    	_user_pk_info.buyTimes = upkinfo.bpkt      --购买挑战次数
    end	
end


--解析血祭预览
function DataTranslater.tranRitualPreInfo(preInfo)
    if not preInfo then cclog("DataTranslater.tranRitualPreInfo preInfo->nil") return end
    local ritualPreInfo = {}
    ritualPreInfo.addLife = preInfo.al
    ritualPreInfo.addPhysicalAttack = preInfo.apa
    ritualPreInfo.addPhysicalDefense = preInfo.apd
    ritualPreInfo.BSSkillID = preInfo.bssid
    ritualPreInfo.outline = preInfo.ol
    ritualPreInfo.toolIds = preInfo.tr
    ritualPreInfo.addStage = preInfo.as
    return ritualPreInfo
end


--解析VIP礼包信息
function DataTranslater.tranVIPGiftInfo(_vip_gift,data)
    if not data then cclog("DataManager.tranVIPGiftInfo data->nil") return end
	if data.tp then
		local data_temp = {}
		data_temp.type = data.tp
		data_temp.status = data.st --1 可以领取 2 已经领取 3 不是VIP 4 没有充过值
		_vip_gift[data_temp.type] = data_temp 
	end
end

--解析扫荡信息
-- st	long	开始时间			startTime
-- et	long	结束时间			endTime
-- ts   int     扫荡次数			times
-- pw   int     扫荡所需的体力值 	power
-- sta	int	扫荡状态				status, -2:没有扫荡，-1:扫荡停止, 0:扫荡中, 1:扫荡完成，未领取，2 :扫荡已领取
function DataTranslater.tranSweepData(data)
    if not data then cclog("DataManager.tranSweepData data->nil") return end
    local _sweep_data = {}
    _sweep_data.startTime = data.st      		--开始时间
    _sweep_data.endTime = data.et             	--结束时间
    _sweep_data.status = data.sta              	--状态
    _sweep_data.power = data.pw 				--消耗的体力
    _sweep_data.times = data.ts 				--扫荡的次数
    _sweep_data.forcesId=data.fid 				--部队ID
    return _sweep_data
end


--解析排行信息

-- pr: PowerRanks,
-- wr: WealthRanks,
-- fr: ForcesRanks,
-- ar: AttackRanks,
-- dr: DefenceRanks,
-- hr: HpRanks,
-- hcr: HeroColorRanks,
-- st: 
function DataTranslater.tranTopRankInfo(_top_rank_info_list)
	local _toprank_list = {}
    if not _top_rank_info_list then cclog("DataManager.tranTopRankInfo _top_rank_info_list->nil") return end
    if not _top_rank_info_list.pr then 
		cclog("DataManager.tranTopRankInfo _top_rank_info_list.pr->nil") 
	else
		_toprank_list.powerRanks = DataTranslater.tranTopRankInfo_PowerRanks(_top_rank_info_list.pr)
	end
	
	if not _top_rank_info_list.wr then 
		cclog("DataManager.tranTopRankInfo _top_rank_info_list.wr->nil")   
	else
		_toprank_list.wealthRanks = DataTranslater.tranTopRankInfo_WealthRanks(_top_rank_info_list.wr)
	end
	
	if not _top_rank_info_list.fr then 
		cclog("DataManager.tranTopRankInfo _top_rank_info_list.fr->nil")  
	else
		_toprank_list.forcesRanks = DataTranslater.tranTopRankInfo_ForcesRanks(_top_rank_info_list.fr)
	end
	
	if not _top_rank_info_list.ar then 
		cclog("DataManager.tranTopRankInfo _top_rank_info_list.ar->nil")  
	else  
		_toprank_list.attackRanks = DataTranslater.tranTopRankInfo_AttackRanks(_top_rank_info_list.ar)
	end
	
	if not _top_rank_info_list.dr then 
		cclog("DataManager.tranTopRankInfo _top_rank_info_list.dr->nil") 
	else 
		_toprank_list.defenceRanks = DataTranslater.tranTopRankInfo_DefenceRanks(_top_rank_info_list.dr)
	end
	
	if not _top_rank_info_list.hr then 
		cclog("DataManager.tranTopRankInfo _top_rank_info_list.hr->nil")  
	else  
		_toprank_list.hpRanks = DataTranslater.tranTopRankInfo_HpRanks(_top_rank_info_list.hr)
	end
	
	if not _top_rank_info_list.hcr then 
		cclog("DataManager.tranTopRankInfo _top_rank_info_list.hcr->nil")  
	else  
		_toprank_list.heroColorRanks = DataTranslater.tranTopRankInfo_HeroColorRanks(_top_rank_info_list.hcr)
	end
	return _toprank_list
end

--解析战斗力排行对象信息
-- rk int 排名 rank 
-- pr int 总战斗力 power 
-- wp int 胜率 winPercent 
-- un string 玩家名称 username 
function DataTranslater.tranTopRankInfo_PowerRanks(_top_rank_info_list)
    local data = {}
    for i=1,#_top_rank_info_list do
        local o = _top_rank_info_list[i]
        local t = {}
		t.rank = o.rk
		t.power = o.pr
		t.winPercent = o.wp.."%"
		t.username = o.un
       
        table.insert(data,t)
    end
	HeroListSorter.RankDesc(data)
    return data
end

--解析财富排行对象信息
-- rk int 排名 rank 
-- cp int 拥有银币数量 copper 
-- un string 玩家名称 username 
function DataTranslater.tranTopRankInfo_WealthRanks(_top_rank_info_list)
    local data = {}
    for i=1,#_top_rank_info_list do
        local o = _top_rank_info_list[i]
        local t = {}
		t.rank = o.rk
		t.copper = o.cp
		t.username = o.un    
        table.insert(data,t)
    end
	HeroListSorter.RankDesc(data)
    return data
end

--解析关卡排行对象信息
-- rk int 排名 rank 
-- pc int 通关卡数 passCount 
-- un string 玩家名称 username 
function DataTranslater.tranTopRankInfo_ForcesRanks(_top_rank_info_list)
	local data = {}
    for i=1,#_top_rank_info_list do
        local o = _top_rank_info_list[i]
        local t = {}
		t.rank = o.rk
		t.passCount = o.pc
		t.username = o.un    
        table.insert(data,t)
    end
	HeroListSorter.RankDesc(data)
    return data
end

--解析攻击力排行对象信息
-- rk int 排名 rank 
-- img string 武将头像图片ID imgId 
-- hn string 武将名称 heroName 
-- av int 攻击力 attackValue 
-- un string 玩家名称 username 
function DataTranslater.tranTopRankInfo_AttackRanks(_top_rank_info_list)
	local data = {}
    for i=1,#_top_rank_info_list do
        local o = _top_rank_info_list[i]
        local t = {}
		t.rank = o.rk
		t.imgId = o.img
		t.icon = ResourcesManager.getHeroIcon(o.img)
		t.systemHeroId = o.shid
		t.color = StaticDataManager.getHeroColorBySystemHeroId(o.shid)
		t.level = o.hl
		t.heroName = o.hn
		t.attackValue = o.av
		t.username = o.un 
		t.life = o.hp	
		t.physicalDefense = o.dv   
		t.physicalAttack = o.av	
        table.insert(data,t)
        
    end
	HeroListSorter.RankDesc(data)
	
    return data
end

--解析防御排行对象信息
-- rk int 排名 rank 
-- img string 武将头像图片ID imgId 
-- hn string 武将名称 heroName 
-- dv int 防御力 defenceValue 
-- un string 玩家名称 username 
function DataTranslater.tranTopRankInfo_DefenceRanks(_top_rank_info_list)
	local data = {}
    for i=1,#_top_rank_info_list do
        local o = _top_rank_info_list[i]
        local t = {}
		t.rank = o.rk
		t.imgId = o.img
		t.icon = ResourcesManager.getHeroIcon(o.img)
		t.systemHeroId = o.shid
		t.color = StaticDataManager.getHeroColorBySystemHeroId(o.shid)
		t.level = o.hl
		t.heroName = o.hn
		t.defenceValue = o.dv
		t.username = o.un   

		t.life = o.hp	
		t.physicalDefense = o.dv   
		t.physicalAttack = o.av	 
        table.insert(data,t)
    end
	HeroListSorter.RankDesc(data)
    return data
end

--解析生命值排行对象信息
-- rk int 排名 rank 
-- img string 武将头像图片ID imgId 
-- hn string 武将名称 heroName 
-- hp int 生命值 hp 
-- un string 玩家名称 username 
function DataTranslater.tranTopRankInfo_HpRanks(_top_rank_info_list)
	local data = {}
    for i=1,#_top_rank_info_list do
        local o = _top_rank_info_list[i]
        local t = {}
		t.rank = o.rk
		t.imgId = o.img
		t.icon = ResourcesManager.getHeroIcon(o.img)
		t.heroName = o.hn
		t.hp = o.hp
		t.systemHeroId = o.shid
		t.color = StaticDataManager.getHeroColorBySystemHeroId(o.shid)
		t.level = o.hl
		t.username = o.un 

		t.life = o.hp	
		t.physicalDefense = o.dv   
		t.physicalAttack = o.av	   
        table.insert(data,t)
    end
	HeroListSorter.RankDesc(data)
    return data
end

--解析品质排行对象信息
-- rk int 排名 rank 
-- img string 武将头像图片ID imgId 
-- hn string 武将名称 heroName 
-- hl int 武将等级 heroLevel 
-- un string 玩家名称 username 
function DataTranslater.tranTopRankInfo_HeroColorRanks(_top_rank_info_list)
	local data = {}
    for i=1,#_top_rank_info_list do
        local o = _top_rank_info_list[i]
        local t = {}
		t.rank = o.rk
		t.imgId = o.img
		t.icon = ResourcesManager.getHeroIcon(o.img)
		t.systemHeroId = o.shid
		t.color = StaticDataManager.getHeroColorBySystemHeroId(o.shid)
		t.heroName = o.hn
		t.level = o.hl
		t.username = o.un   

		t.life = o.hp	
		t.physicalDefense = o.dv   
		t.physicalAttack = o.av	 
        table.insert(data,t)
    end
	HeroListSorter.RankDesc(data)
    return data
end

--解析用户配置信息
function DataTranslater.tranUserConfig(_user_config,userConfig)
    if not userConfig then return end
    _user_config.serverId = userConfig.sid --服务器ID
    _user_config.partnerUserId = userConfig.puid --宜搜用户ID
    _user_config.resumePowerGold = userConfig.rpg --恢复体力需要的金币
end

--解析用户怪物部队列表
function DataTranslater.tranForcesList(fs)
    if not fs then return nil end
    local dic = {}
    for i=1,#fs do
		local force = {}
		force.forcesId = fs[i].fid
        force.times = fs[i].ts
		dic[force.forcesId] = force
	end
    return dic
end

--解析争霸兑奖奖品列表
function DataTranslater.tranAwardList(awardList)
    if not awardList then return nil end
    local dic = {}
    for i=1,#awardList do
        local t = awardList[i]
		local award = {}
		award.awardId = t.id        --兑奖对象ID
        award.awardName = t.an      --兑奖名称
        award.score = t.sc          --兑换积分
        award.desc = t.dsc          --描述
		award.type = t.tp --道具类型
		award.toolId = t.tid --道具ID
		
		dic[award.awardId] = award
	end
    return dic
end

--解析活动配置对象列表
function DataTranslater.tranActivityConfigs(ac)
    if not ac then return nil end
    
    local dic = {}
    for i=1,#ac do
        local t = ac[i]
		local scene = {}
		scene.sceneId = t.sid           --系统场景ID
        scene.openTime = t.opt          --开放时间
        scene.endTime = t.edt           --关闭时间
		dic[scene.sceneId] = scene
	end
    return dic
end

-- 兑换武将列表
function DataTranslater.tranHeroExchangeList(hels)
    if not hels then return nil end
    local list = {}
    for i=1,#hels do
     local hel = hels[i]
     local heroExchange = {}
     heroExchange.heroExchangeId = hel.eid
     heroExchange.systemHeroId = hel.shid
     heroExchange.toolId = hel.tid
     heroExchange.toolNum = hel.tn
	 heroExchange.life=hel.life
	 heroExchange.physicalAttack=hel.pa
	 heroExchange.physicalDefense=hel.pd
     table.insert(list,heroExchange)
    end

    return list
end


--解析活动列表
function DataTranslater.tranEvents(al)
    if not al then return nil end
    local arr = {}
    for i=1,#al do
        local t = al[i]
		local scene = {}
		scene.type = t.tp           --活动类型
        scene.activityName = t.an          --活动名称
		table.insert(arr,scene)
	end
    return arr
end

--吃包子时间段
function DataTranslater.tranRecivePowerList(rpl)
	if not rpl then return nil end
    local arr = {}
    for i=1,#rpl do
        local t = rpl[i]
		local scene = {}
		scene.day = t.sq           --顺序
        scene.startTime = t.st          --开始时间
		scene.endTime = t.et          --结束时间
		scene.times = t.ts --  已经吃了多少个
		table.insert(arr,scene)
	end
    return arr
end

--签到奖励信息
-- day int 签到天数 day 
-- tt int 道具类型 toolType 
-- tid int 道具ID toolId 
-- tn int 道具数量 toolNum 
-- img int 道具图标 imgId 
function DataTranslater.tranCheckInDropList(cidr)
	if not cidr then return nil end
    local arr = {}
    for i=1,#cidr do
        local t = cidr[i]
		local scene = {}
		scene.day = t.day           --签到天数
        scene.toolType = t.tt          --道具类型
		scene.toolId = t.tid          --道具ID
		scene.toolNum = t.tn          --道具数量
		scene.imgId = t.img          --道具图标
		if scene.toolType == 2 then
			scene.icon = "events/corn_2000.png"
			scene.img = "events/silver_big_img.png"
			scene.small_icon = "events/silver.png"
		elseif scene.toolType == 1 then
			scene.icon = "events/gold_10.png"
			scene.img = "events/gold_big_img.png"
			scene.small_icon = "events/gold.png"
		elseif scene.toolType == 0 then
			scene.icon = "events/login_tab.png"
			scene.img = "events/login_tab.png"
		else
			scene.icon = ResourcesManager.getEventIcon(t.img)
			scene.img = ResourcesManager.getEvent(t.img)
		end
		table.insert(arr,scene)
	end
    return arr
end

--用户签到信息
-- day int 用户当前签到天数 day 
-- ci int 用户当天是否已经签到 checkIn 0 未签到 1 签到 
function DataTranslater.tranCheckInInfo(ciif)
	if not ciif then return nil end
	local scene = {}
	scene.day = ciif.day           --用户当前签到天数
	scene.checkIn = ciif.ci          --用户当天是否已经签到
	scene.finishDay = ciif.fd        --多少天后刷新
    return scene
end

--解析用户购买银币信息对象
function DataTranslater.tranBgCopperInfo(_bg_copper_info,bci)
    if not bci then return nil end
    _bg_copper_info.nextConsume = bci.ncm   --下次花费金币数量
    _bg_copper_info.nextCopper = bci.nco    --下次购买获得银币数量
end

--转换争霸可挑战列表
function DataTranslater.translate_Pk_loadPlayersRq(ps)
    if not ps then return nil end
    local data = {}
    for i=1,#ps do
        local o = ps[i]
        local t = {}
        t.nickname = o.nn
        t.playerId = o.pid
        t.score = o.sc
        t.totalRank = o.rk
        t.groupRank = o.grk
        
        t.level = o.lv             --玩家等级
		t.vipLevel = o.vl and o.vl or 0
        t.rankScore = DataManager.getRankSocre(t.rank) --根据排行，获取打败该排行的玩家后，所获得的积分
        t.heroList = {}
        if o.hs then
			for j=1,#o.hs do
				local hero = DataTranslater.tranHero(o.hs[j])
				if hero then table.insert(t.heroList,hero) end
			end
			if #t.heroList > 1 then
				--按星级，品质，等级降序
				HeroListSorter.LevelStarColorDesc(t.heroList)
			end
        end
        table.insert(data,t)
    end
	
    return data
end

--转换排行
function DataTranslater.translate_Pk_showGroupTenRq(ps)
   
    if not ps then return nil end
  

   local data ={}
       for i=1,#ps do
        local o = ps[i]
        local t = {}
        t.nickname = o.nn
        t.playerId = o.pid
        t.score = o.sc
        t.totalRank = o.rk
        t.groupRank = o.grk

        t.level = o.lv             --玩家等级
		t.vipLevel = o.vl and o.vl or 0
        t.rankScore = DataManager.getRankSocre(t.rank) --根据排行，获取打败该排行的玩家后，所获得的积分
        t.heroList = {}
        if o.hs then
			for j=1,#o.hs do
				local hero = DataTranslater.tranHero(o.hs[j])
				if hero then table.insert(t.heroList,hero) end
			end
			if #t.heroList > 1 then
				--按星级，品质，等级降序
				HeroListSorter.LevelStarColorDesc(t.heroList)
			end
        end
        table.insert(data,t)
    end
   return data

end

-- 转换
function DataTranslater.translate_Pk_showGroupRq(ps)
   if not ps then return nil end
   local data ={}
       for i=1,#ps do
        local o = ps[i]
        local t = {}
        t.groupId = o.gro
        t.nickname = o.un
        table.insert(data,t)
    end
   return data
end

-- ["go"]=101,
-- ["co"]=1010,
-- ["un"]="姚休厉",

function DataTranslater.translate_Pk_showGroupAwardLogRq(ps)
   if not ps then return nil end
  

   local data ={}
       for i=1,#ps do
        local o = ps[i]
        local t = {}
        t.nickname = o.un
        t.gold = o.go
        t.groupRank = o.gr
        t.list = o.tls

        table.insert(data,t)
    end
   return data

end



--转换强化装备预览数据
function DataTranslater.tranEquipmentPreInfo(data)
    if not data then return nil end
    local equipment_pre = {}
    equipment_pre.status = data.st   --当前装备是否能强化，1：可以强化，-1：银币不足，-2：表示等级不足
    equipment_pre.physicalAttack= data.eq and data.eq.pha or 0
	equipment_pre.physicalDefense= data.eq and data.eq.phd or 0
	equipment_pre.life= data.eq and data.eq.life or 0
	equipment_pre.upgradeRate= (data.eq and data.eq.ur or 0).."%"
	equipment_pre.equType = data.eq and data.eq.etype or 0
	equipment_pre.type = 2001
	equipment_pre.equipLevel = data.eq and data.eq.elv 
	if data.co then
		equipment_pre.recyclePrice= data.co
	else
		equipment_pre.recyclePrice= 0
	end
    return equipment_pre
end

--转换强化装备成功后，附加的数据
function DataTranslater.tranEquipmentPreInfoAfterUpdate(data)
    if not data then return nil end
    local equipment_pre = {}
    equipment_pre.status = data.st   --当前装备是否能强化，1：可以强化，-1：银币不足，-2：表示等级不足
    equipment_pre.physicalAttack= data.eqPre and data.eqPre.pha or 0
	equipment_pre.physicalDefense= data.eqPre and data.eqPre.phd or 0
	equipment_pre.life= data.eqPre and data.eqPre.life or 0
	equipment_pre.upgradeRate= (data.eqPre and data.eqPre.ur or 0).."%"
	equipment_pre.equType = data.eqPre and data.eqPre.etype or 0
	equipment_pre.type = 2001
	equipment_pre.equipLevel = data.eqPre and data.eqPre.elv 
	if data.co then
		equipment_pre.recyclePrice= data.co
	else
		equipment_pre.recyclePrice= 0
	end
    return equipment_pre
end


--转换装备进阶预览数据
function DataTranslater.tranEquipmentUpgradePreInfo(data)
    if not data then return nil end
    local equipment_pre = {}
    equipment_pre.physicalAttack= data.eq and data.eq.pha or 0
	equipment_pre.physicalDefense= data.eq and data.eq.phd or 0
	equipment_pre.life= data.eq and data.eq.life or 0
	equipment_pre.upgradeRate= (data.eq and data.eq.ur or 0).."%"
	equipment_pre.equType = data.eq and data.eq.etype or 0
	equipment_pre.type = 2001
	equipment_pre.equipLevel = data.eq and data.eq.elv 
	
	equipment_pre.userEquipID = data.eq and data.eq.ueid or 0 
	equipment_pre.equipId = data.eq and data.eq.seid 
	equipment_pre.equType = data.eq and data.eq.etype or 0
	equipment_pre.type = 2001
	equipment_pre.recyclePrice = data.eq and data.eq.pric 
	equipment_pre.recyclePrice = data.eq and data.eq.elv 

	local temp_eq = {}
	temp_eq = StaticDataManager.getEquipmentBySystemEquipId(equipment_pre.equipId)
	equipment_pre.equipStar = temp_eq and temp_eq.equipStar
	equipment_pre.equipName = temp_eq and temp_eq.equipName
	equipment_pre.equipDesc =  temp_eq and temp_eq.equipDesc
	equipment_pre.imgId = temp_eq and temp_eq.imgId
	equipment_pre.equipColor = temp_eq and temp_eq.equipColor --0开始，白绿蓝紫橙红
	equipment_pre.icon = temp_eq and temp_eq.icon
	equipment_pre.career = temp_eq and temp_eq.career

    return equipment_pre
end

--转换装备进阶成功后，附加的数据
function DataTranslater.tranEquipmentPreInfoAfterUpgrade(data)
    if not data then return nil end
    local equipment_pre = {}
    equipment_pre.physicalAttack= data.eqPre and data.eqPre.pha or 0
	equipment_pre.physicalDefense= data.eqPre and data.eqPre.phd or 0
	equipment_pre.life= data.eqPre and data.eqPre.life or 0
	equipment_pre.upgradeRate= (data.eqPre and data.eqPre.ur or 0).."%"
	equipment_pre.equType = data.eqPre and data.eqPre.etype or 0
	equipment_pre.equipId = data.eqPre and data.eqPre.seid 
	equipment_pre.type = 2001
	equipment_pre.equipLevel = data.eqPre and data.eqPre.elv 
	equipment_pre.userEquipID = data.eq and data.eq.ueid or 0 
	--equipment_pre.equipId = data.eq and data.eq.seid 
	equipment_pre.equType = data.eq and data.eq.etype or 0
	equipment_pre.type = 2001
	equipment_pre.recyclePrice = data.eq and data.eq.pric 
	equipment_pre.recyclePrice = data.eq and data.eq.elv 
	
	local temp_eq = {}
	temp_eq = StaticDataManager.getEquipmentBySystemEquipId(equipment_pre.equipId)
	equipment_pre.equipStar = temp_eq and temp_eq.equipStar
	equipment_pre.equipName = temp_eq and temp_eq.equipName
	equipment_pre.equipDesc =  temp_eq and temp_eq.equipDesc
	equipment_pre.imgId = temp_eq and temp_eq.imgId
	equipment_pre.equipColor = temp_eq and temp_eq.equipColor --0开始，白绿蓝紫橙红
	equipment_pre.icon = temp_eq and temp_eq.icon
	equipment_pre.career = temp_eq and temp_eq.career
    return equipment_pre
end

--转换武将列表
function DataTranslater.tranHeroList(heros)
    if not heros then return nil end
    
    local _heros  ={}
    local tmpStaticData = {} --武将静态数据
	local tmpStaticUpData = {} --武将进阶数据
	local tmpStaticSkillData = {}  --武将技能静态数据
	for i=1,#heros do
        _heros[i] = DataTranslater.tranHero(heros[i])
	end
    return _heros
end

--根据系统武将id，获取包含技能信息的武将bean
function DataTranslater.getStaticHero(systemHeroId)
    
	tmpStaticData = StaticDataManager.getHeroBySystemHeroId(systemHeroId)
	tmpStaticUpData = StaticDataManager.getHeroUpgradesById(systemHeroId)

	local _hero ={}
	_hero.systemHeroId = systemHeroId			--系统武将ID
	_hero.userHeroId = nil			--用户武将ID
	_hero.heroId = tmpStaticData and tmpStaticData.heroId or ""			--武将ID
	_hero.heroName = tmpStaticData and tmpStaticData.heroName and 	tmpStaticData.heroName or ""	--武将名称
	_hero.level = 1					--武将等级
	_hero.exp = 0					--武将经验


	_hero.color = tmpStaticData and tmpStaticData.color or 0					--武将品质，0:白 1:绿 2:蓝 3:紫 4:橙色 5:红
	_hero.nation = tmpStaticData and tmpStaticData.nation or 0					--武将国家，0:魏 1:蜀 2:吴 3:群雄
    _hero.career = tmpStaticData and tmpStaticData.career or 0					--武将职业 0 禁卫1 铁骑 2 神羽 3 谋士 4 医者
	_hero.life = tmpStaticData.life					--武将生命值
	_hero.physicalAttack = tmpStaticData.physicalAttack			--武将物理攻击值
	_hero.physicalDefense = tmpStaticData.physicalDefense			--武将物理防御值
	_hero.hit = tmpStaticData.hit					--武将命中值
	_hero.dodge = tmpStaticData.dodge					--武将闪避值
	_hero.crit = tmpStaticData.cri					--武将暴击值
	_hero.parry = tmpStaticData.crit					--武将格挡值
    _hero.price = tmpStaticData.price or 0				--价格
    
	_hero.plan = tmpStaticData and tmpStaticData.plan					--主动技能ID
	_hero.skill1 = tmpStaticData and tmpStaticData.skill1				--天赋技能1ID
	_hero.skill2 = tmpStaticData and tmpStaticData.skill2				--天赋技能2ID
	_hero.skill3 = tmpStaticData and tmpStaticData.skill3				--天赋技能3ID
	_hero.skill4 = tmpStaticData and tmpStaticData.skill4				--天赋技能4ID
	_hero.imgId = tmpStaticData and tmpStaticData.imgId				    --武将头像ID
	_hero.cardId = tmpStaticData and tmpStaticData.cardId				--武将图片ID
    _hero.maxLevel = tmpStaticData and tmpStaticData.maxLevel		    --依该品质的武将最多能升级的等级上限
    local nextLevelExp = DataManager.getExpByHeroLevel(_hero.level+1)
    local curLevelExp = DataManager.getExpByHeroLevel(_hero.level)
    _hero.exp_info = (_hero.exp-curLevelExp).."/"..(nextLevelExp - curLevelExp)  --当前经验 与 升级所需经验
    _hero.exp_percentage = (_hero.exp-curLevelExp)*100 / (nextLevelExp - curLevelExp) --当前经验 与 升级所需经验的百分比值

    
	_hero.pos = 0					--布阵位置			
	_hero.do_fight = _hero.pos == 0 and "未上阵" or "已上阵"
	_hero.upgrade_value = "不可进阶"
	_hero.can_upgrade = false
	_hero.can_update = _hero.level < _hero.maxLevel
	_hero.icon = ResourcesManager.getHeroIcon(_hero.imgId)		--头像路径
	_hero.level_info = _hero.level.."/".._hero.maxLevel		--武将等级信息
	
	_hero.planSkill = ""
	_hero.skillInfo1 = ""
	_hero.skillInfo2 = ""
	_hero.skillInfo3 = ""
	_hero.skillInfo4 = ""
    
	--技能
	local skill0 = StaticDataManager.getSkill(_hero.plan) --普通技能
	local skill1 = StaticDataManager.getSkill(_hero.skill1) --天赋技能
	local skill2 = StaticDataManager.getSkill(_hero.skill2)    
	local skill3 = StaticDataManager.getSkill(_hero.skill3)
	local skill4 = StaticDataManager.getSkill(_hero.skill4)
    
	if skill0 then
		_hero.planSkillName = skill0.name or ""
		_hero.planSkill = skill0.name .. "-" ..skill0.remark
	end
	if skill1 then
		_hero.skillName1 = skill1.name or ""
		_hero.skillInfo1 = skill1.name .. "-" ..skill1.remark
	end
	if skill2 then
		_hero.skillName2 = skill2.name or ""
		_hero.skillInfo2 = skill2.name .. "-" ..skill2.remark
	end
	if skill3 then
		_hero.skillName3 = skill3.name or ""
		_hero.skillInfo3 = skill3.name .. "-" ..skill3.remark
	end
	if skill4 then
		_hero.skillName4 = skill4.name or ""
		_hero.skillInfo4 = skill4.name .. "-" ..skill4.remark
	end
	
	
	_hero.heroDesc = tmpStaticData and tmpStaticData.heroDesc or ""		--武将描述
	_hero.heroStar = tmpStaticData and tmpStaticData.heroStar or 0			--星级
	_hero.heroNameImgId = tmpStaticData and tmpStaticData.heroNameImgId or 0		--武将名称图片ID	

	_hero.needLevel = tmpStaticUpData and tmpStaticUpData.needLevel or 0			--进阶等级	
	_hero.upgradeRate = (tmpStaticUpData and tmpStaticUpData.upgradeRate or 0).."%"			--进阶成功概率	
	_hero.forceUpgradeGold = tmpStaticUpData and tmpStaticUpData.forceUpgradeGold or 0			--100%进阶成功需要花费的金币	
	
	
	_hero.forUpdateExp = 0	--被吞噬提供的经验
    
    
    
	--判断是否能进阶
	_hero.expByHeroLevel = DataManager.getExpByHeroLevel(_hero.level+1) or 0
	if _hero.heroStar >=2 then
    	if _hero.maxLevel < 0 then
    		_hero.canUpgrade = false
    		_hero.upgrade_value = "无法进阶"
    	else
    		_hero.canUpgrade = true
    		
    		if _hero.level >= _hero.maxLevel then
    			_hero.upgrade_value = "可进阶"
                _hero.can_upgrade = true
    		else
    			_hero.upgrade_value = "武将等级不足"
				 _hero.can_upgrade = false
    		end
    	end
    else
		_hero.canUpgrade = false
		_hero.upgrade_value = "星级不够"
    end

    return _hero

end

--转换武将对象
function DataTranslater.tranHero(hero)
    if not hero then return nil end
    
	tmpStaticData = StaticDataManager.getHeroBySystemHeroId(hero.shid)
	tmpStaticUpData = StaticDataManager.getHeroUpgradesById(hero.shid)

	local _hero ={}
	_hero.systemHeroId = hero.shid			--系统武将ID
	_hero.userHeroId = hero.uhid			--用户武将ID
	_hero.heroId = tmpStaticData and tmpStaticData.heroId or ""			--武将ID
	_hero.heroName = tmpStaticData and tmpStaticData.heroName and 	tmpStaticData.heroName or ""	--武将名称
	_hero.level = hero.lv					--武将等级
	_hero.exp = hero.exp or 0					--武将经验

	_hero.color = tmpStaticData and tmpStaticData.color or 0					--武将品质，0:白 1:绿 2:蓝 3:紫 4:橙色 5:红
	_hero.nation = tmpStaticData and tmpStaticData.nation or 0					--武将国家，0:魏 1:蜀 2:吴 3:群雄
    _hero.career = tmpStaticData and tmpStaticData.career or 0					--武将职业 0 禁卫1 铁骑 2 神羽 3 谋士 4 医者
	_hero.life = hero.hp					--武将生命值
	_hero.physicalAttack = hero.pha			--武将物理攻击值
	_hero.physicalDefense = hero.phd			--武将物理防御值
	_hero.hit = hero.hit					--武将命中值
	_hero.dodge = hero.dk					--武将闪避值
	_hero.crit = hero.cri					--武将暴击值
	_hero.parry = hero.pry					--武将格挡值
    _hero.price = hero.price or 0				--价格
    _hero.outLine = hero.ol
    _hero.stage = hero.stage
    _hero.BloodSacrificeSkillID = hero.bssid --血祭
    _hero.ExclusivePackageID = hero.sskid --专属套装技能
    
	_hero.plan = tmpStaticData and tmpStaticData.plan					--主动技能ID
	_hero.normalPlan = tmpStaticData and tmpStaticData.normalPlan					--主动技能2ID
	_hero.skill1 = tmpStaticData and tmpStaticData.skill1				--天赋技能1ID
	_hero.skill2 = tmpStaticData and tmpStaticData.skill2				--天赋技能2ID
	_hero.skill3 = tmpStaticData and tmpStaticData.skill3				--天赋技能3ID
	_hero.skill4 = tmpStaticData and tmpStaticData.skill4				--天赋技能4ID
    
   

	_hero.imgId = tmpStaticData and tmpStaticData.imgId				    --武将头像ID
	_hero.cardId = tmpStaticData and tmpStaticData.cardId				--武将图片ID
    _hero.maxLevel = tmpStaticData and tmpStaticData.maxLevel		    --依该品质的武将最多能升级的等级上限
    _hero.lockStatus = hero.ls or 0           --武将是否被锁定  

 

    local nextLevelExp --= DataManager.getExpByHeroLevel(_hero.level+1)
	if _hero.level+1>_hero.maxLevel then
	   nextLevelExp=DataManager.getExpByHeroLevel(_hero.level)
	else
	   nextLevelExp=DataManager.getExpByHeroLevel(_hero.level+1)
	end
    local curLevelExp = DataManager.getExpByHeroLevel(_hero.level)
    _hero.exp_info = (_hero.exp-curLevelExp).."/"..(nextLevelExp - curLevelExp)  --当前经验 与 升级所需经验
    _hero.exp_percentage = (_hero.exp-curLevelExp)*100 / (nextLevelExp - curLevelExp) --当前经验 与 升级所需经验的百分比值

    
	_hero.pos = hero.pos					--布阵位置			
	_hero.do_fight = _hero.pos == 0 and "未上阵" or "已上阵"
	_hero.upgrade_value = "不可进阶"
	_hero.can_upgrade = false
	_hero.can_update = _hero.level < _hero.maxLevel
	_hero.icon = ResourcesManager.getHeroIcon(_hero.imgId)		--头像路径
	_hero.level_info = _hero.level.."/".._hero.maxLevel		--武将等级信息
	_hero.shardNum=tmpStaticData.shardNum --兑换碎片数
	
	_hero.planSkill = ""
	_hero.skillInfo1 = ""
	_hero.skillInfo2 = ""
	_hero.skillInfo3 = ""
	_hero.skillInfo4 = ""
    
	--技能
	local skill0 = StaticDataManager.getSkill(_hero.plan) --普通技能
	local skill1 = StaticDataManager.getSkill(_hero.skill1) --天赋技能
	local skill2 = StaticDataManager.getSkill(_hero.skill2)    
	local skill3 = StaticDataManager.getSkill(_hero.skill3)
	local skill4 = StaticDataManager.getSkill(_hero.skill4)
    
	if skill0 then
		_hero.planSkillName = skill0.name or ""
		_hero.planSkill = skill0.name .. "-" ..skill0.remark
	end
	if skill1 then
		_hero.skillName1 = skill1.name or ""
		_hero.skillInfo1 = skill1.name .. "-" ..skill1.remark
	end
	if skill2 then
		_hero.skillName2 = skill2.name or ""
		_hero.skillInfo2 = skill2.name .. "-" ..skill2.remark
	end
	if skill3 then
		_hero.skillName3 = skill3.name or ""
		_hero.skillInfo3 = skill3.name .. "-" ..skill3.remark
	end
	if skill4 then
		_hero.skillName4 = skill4.name or ""
		_hero.skillInfo4 = skill4.name .. "-" ..skill4.remark
	end
	
	
	_hero.heroDesc = tmpStaticData and tmpStaticData.heroDesc or ""		--武将描述
	_hero.heroStar = tmpStaticData and tmpStaticData.heroStar or 0			--星级
	_hero.heroNameImgId = tmpStaticData and tmpStaticData.heroNameImgId or 0		--武将名称图片ID	

	_hero.needLevel = tmpStaticUpData and tmpStaticUpData.needLevel or 0			--进阶等级	
	_hero.upgradeRate = (tmpStaticUpData and tmpStaticUpData.upgradeRate or 0).."%"			--进阶成功概率	
	_hero.forceUpgradeGold = tmpStaticUpData and tmpStaticUpData.forceUpgradeGold or 0			--100%进阶成功需要花费的金币	
	
	
	_hero.forUpdateExp = hero.dexp or 0	--被吞噬提供的经验
    _hero.systemDeifyid = hero.sdfid or 0 --神魂等级
    _hero.isArms = hero.iw or 0 --是否拥有神器
    
    
	--判断是否能进阶
	_hero.expByHeroLevel = DataManager.getExpByHeroLevel(_hero.level+1) or 0
	if _hero.heroStar >=2 then
    	if _hero.maxLevel < 0 then
    		_hero.canUpgrade = false
    		_hero.upgrade_value = "无法进阶"
    	else
    		_hero.canUpgrade = true
    		
    		if _hero.level >= _hero.maxLevel then
    			_hero.upgrade_value = "可进阶"
                _hero.can_upgrade = true
    		else
    			_hero.upgrade_value = "武将等级不足"
				 _hero.can_upgrade = false
    		end
    	end
    else
		_hero.canUpgrade = false
		_hero.upgrade_value = "星级不够"
    end

    return _hero
end


--转换装备对象
function DataTranslater.tranEquipment(eq)
    local t ={}
	t.userHeroId=eq.uhid or ""   --用户武将ID，指出该装备在哪个武将身上，如果没有，就表示没有武将穿戴
	t.userEquipID=eq.ueid      --用户装备ID
	t.equipId=eq.seid          --系统装备ID
	t.equType=eq.etype            --装备类型，1:武器，2:防具, 3:坐骑
	t.type = 2001
	t.sort = 5
	t.equipLevel = eq.elv      --装备等级
	t.physicalAttack = eq.pha    --物理攻击
	t.physicalDefense = eq.phd   --物理防御
	t.life=eq.life              --生命值
	t.recyclePrice = eq.pric    --金币值
	if t.userHeroId == nil or t.userHeroId == "" then
		t.in_value = "未装备"
		t.heroName = ""
	else 
		
		t.in_value = "已装备"
		--根据id获取名字
		local hero_info = {}
		hero_info = DataManager.getHeroById(t.userHeroId)
		t.heroName = hero_info and hero_info.heroName
	end
	local temp_eq = {}
	temp_eq = StaticDataManager.getEquipmentBySystemEquipId(t.equipId)
	t.equipStar = temp_eq and temp_eq.equipStar
	t.isSelect = false
	t.equipName = temp_eq and temp_eq.equipName
	t.equipDesc =  temp_eq and temp_eq.equipDesc
	t.imgId = temp_eq and temp_eq.imgId
	t.equipColor = temp_eq and temp_eq.equipColor --0开始，白绿蓝紫橙红
    t.icon = temp_eq and temp_eq.icon
	t.maxLevel = temp_eq and temp_eq.maxLevel
	t.career = temp_eq and temp_eq.career
	t.userEquipPolish =  StaticDataManager.getSystemPolishLimitByEquimentID(t.equipId) or {}
	t.userEquipPolish.physicsDefense = eq.uep and eq.uep.phd or 0
	t.userEquipPolish.life = eq.uep and eq.uep.life or 0
	t.userEquipPolish.physicsAttack = eq.uep and eq.uep.pha or 0
	t.star = eq.st or 0
    return t
end
--商品列表转换
function DataTranslater.tranProductList( productList )
	if not productList then return nil end
    local _product_list  ={}	--商品列表数据
    --初始化打折状态
    DataManager.saveToolGoodDiscountStatus(false)
	for i=1,#productList do
		if productList[i].tag == '2' then
			local tool_item = DataTranslater.tranProduct(productList[i])
			table.insert(_product_list,tool_item)
		end
	end
    return _product_list
end

--武将道具列表转换
function DataTranslater.tranHeroProductList( _productList )
	if not _productList then return nil end
    local _hero_product_list  ={}	--武将商品列表数据
    --初始化打折状态
    DataManager.saveHeroGoodDiscountStatus(false)
	for i=1,#_productList do
		
		if _productList[i].tag == '1' then

			local hero_item = DataTranslater.tranProduct(_productList[i])
			table.insert(_hero_product_list,hero_item)
		end 
	end
    return _hero_product_list
end

--vip商城列表转换
function DataTranslater.tranVIPProductList( _productList )
	if not _productList then return nil end
    local _vip_product_list  ={}	--vip商品列表数据
    --初始化打折状态
    DataManager.saveVipGoodDiscountStatus(false)
	for i=1,#_productList do
		
		if _productList[i].tag == '3' then

			local vip_item = DataTranslater.tranProduct(_productList[i])
			table.insert(_vip_product_list,vip_item)
		end 
	end
    return _vip_product_list
end	

--转换商品
function DataTranslater.tranProduct( product )
	if not product then return nil end
	local _product ={}
	_product.good_Id = product.mid 		--商品ID
	_product.good_Name = product.nm 	--名称
	_product.good_Desc = product.ds   	--商品描述
	_product.tool_Type = product.tp 	--道具类型
	_product.tool_Id = product.tid 		--道具ID
	_product.tool_Num = product.tn 		--道具数量
	_product.money_Type = product.mt 	--货币类型 1: 金币 2: 银币 3:契约碎片
	_product.money_Num = product.am 	--商品价格
	_product.tag = product.tag 			--商品种类 1：武将道具  2: 道具
	_product.bigIcon = ResourcesManager.getProductBigIcon(product.img) --大图标
	_product.smallIcon = ResourcesManager.getProductSmallIcon(product.img) --小图标
	_product.smallHeroIcon = ResourcesManager.getHeroIcon(product.img) --武将头像小图标
	_product.dailyRemainder  = product.rd 	--当日剩余可购买次数 
	_product.discounts  = product.dc <= 0 and 100 or product.dc 	--道具折扣 
	_product.need_VipLevel = product.nvl   --vip商品购买的vip资格
	_product.see_VipLevel  = product.svl   --vip商品的可见vip等级
	_product.totalRemainder = product.trd  --总剩余可购买的次数

	
	--保存打折状态
	if  _product.discounts>0 and _product.discounts <100 then
		if _product.tag == "1" then
			--保存武将打折状态
			DataManager.saveUserToolDiscounts(1)
			DataManager.saveHeroGoodDiscountStatus(true)
		elseif _product.tag == "2" then
			--保存道具打折状态
			DataManager.saveUserToolDiscounts(1)
			DataManager.saveToolGoodDiscountStatus(true)
		elseif _product.tag == "3" then
			--保存vip商城道具打折状态
			DataManager.saveUserToolDiscounts(1)
			DataManager.saveVipGoodDiscountStatus(true)		
		end
	
	end
	
	--if DataManager.getUserToolDiscounts() ~= 0 then
	if (DataManager.getHeroGoodDiscountStatus() and _product.tag == "1") or (DataManager.getToolGoodDiscountStatus()  and _product.tag == "2") or (DataManager.getVipGoodDiscountStatus()  and _product.tag == "3") then
		_product.discountsNum = math.floor(product.am * _product.discounts /100) --道具折扣后的价格
	else
		_product.discountsNum = product.am
	end
	
	return _product
end

--在线礼包信息
function DataTranslater.tranOnlineAwardInfo( olgb )
	if not olgb then return nil end
	local _online_award_info = {}
	_online_award_info.subType = olgb.stp 	--在线礼包类型
	_online_award_info.reciveTime = olgb.rt 	--可领取的时间
	_online_award_info.time = olgb.min 		--倒计时时长
	return _online_award_info
end

--查询用户活跃度完成列表
function DataTranslater.tranTaskList(atls)
	if not atls then return nil end
	local _atls_list = {}
	for i=1,#atls do
		local task = DataTranslater.tranActivityTask(atls[i])
		table.insert(_atls_list,task)
	end
	return _atls_list
end

--已经领取的奖励ID列表
function DataTranslater.tranRewardIdList(reward)
	if not reward then return nil end
	local _reward_list = {}
	for i=1,#reward do
		local re = DataTranslater.tranRewardId(reward[i])
		table.insert(_reward_list,re)
	end
	return _reward_list
end

--积天充值奖励
function DataTranslater.tranTotalDayPayRewards(reward)
   if not reward then return nil end
	local _reward_list = {}
	for i=1,#reward do
			local _reward = {}
			_reward.rewardId = reward[i].rid -- 奖厉ID
			_reward.st = reward[i].st --领取状态 -1表示未达条件，不可领取，0表示可领取，1表示已领取
		    _reward.dropToolList = reward[i].tls -- 列表
		    _reward.day = reward[i].day -- 天
		table.insert(_reward_list,_reward)
	end

	return _reward_list
end

--活跃度对象列表
function DataTranslater.tranActivityTask(task)
	if not task then return nil end
	local _task = {}
	_task.activityTaskId = task.atid -- 项目ID
	_task.finishTIme = task.ft --完成次数 
	return _task
end

--系统活动对象列表解析  网络返回
function DataTranslater.tranSystemActivityList(acl)
	if not acl then return nil end
	local systemActivityList = {}
	for i=1,#acl do
		local d = acl[i]
		local activity_item = {}
		activity_item.eventsId = d.tp
        activity_item.title = d.tt
		activity_item.describe = d.desc
        activity_item.imgId = d.tp
		activity_item.icon = ResourcesManager.getEventImg(activity_item.imgId)
		table.insert(systemActivityList,activity_item)
	end
	return systemActivityList
end

--已经领取的奖励ID列表
function DataTranslater.tranRewardId(reward)
	if not reward then return nil end
	local _reward = {}
	_reward.rewardId = reward.rid -- 奖厉ID
	_reward.st = reward.st --领取状态 0 不可领取, 1 可领取 2 已经领取
	return _reward
end

function DataTranslater.tranHeroSkillList(hero)
	if not hero then return nil end
	local _hero_list = {}
	for i=1,#hero do
		local h = DataTranslater.tranHeroSkill(hero[i])
		table.insert(_hero_list,h)
	end
	return _hero_list
end
--武将技能列表
function DataTranslater.tranHeroSkill(heroSkill)
	if not heroSkill then return nil end
	local _heroSkill = {}
	_heroSkill.hero = heroSkill.hskid --武将技能ID
	_heroSkill.userHeroId = heroSkill.uhid --用户武将ID
	_heroSkill.skillGroupId = heroSkill.sgid --技能分组ID
	_heroSkill.skillId = heroSkill.skid --技能ID
	return _heroSkill
end


--转换Boss入口数据
function DataTranslater.tranBossData(bossData)
    if not bossData then return nil end
    local _bossData = {}
    _bossData.existing = bossData.ex == 2 --boss是否存在  2存在  其他不存在
    _bossData.forcesId = bossData.fid     --部队Id
	_bossData.mapId = _bossData.forcesId and math.mod(_bossData.forcesId,10000) or 0 --boss所在地图，5000x，x表示所在地图id
    _bossData.times = bossData.ts         --已成功封魔次数,
    _bossData.maxtimes = bossData.mt      --封魔最大次数
    _bossData.cd = bossData.cd            --冷却完成时间
    _bossData.bossDisappearTime = bossData.bdt           --boss消失时间
    return _bossData
end

-- 转换Boss队伍数据
function DataTranslater.tranBossTeamList(teamList)
	if not teamList then return nil end
	local list = {}
	for i=1,#teamList do
		local t = DataTranslater.tranBossTeamData(teamList[i])
	 	if t then table.insert(list,t) end
	end	
	return list
end
-- 转换单个队伍信息
function DataTranslater.tranBossTeamData(teamData)
	if not teamData then return nil end
	local ret = {}
	ret.teamId = teamData.tid --队伍id
	ret.captainName = teamData.cn --队长名
	ret.captainLv = teamData.cl --队长等级
	ret.captainPower = teamData.cp --队长战力
	ret.teamNum = teamData.mn.."/"..teamData.mmn --队伍人数
	ret.teamMaxNum = teamData.mmn --队伍最大人数
	ret.captainId = teamData.cid --队长id
	-- ret.captain = teamData.hrl --队长英雄列表
	ret.heroList = {} --队长英雄列表
	if teamData.hrl then
		for j=1,#teamData.hrl  do
			local hero = DataTranslater.tranHero(teamData.hrl[j])
			if hero then table.insert(ret.heroList,hero) end
		end
	end	
	return ret
end
--转换队伍成员数据
function DataTranslater.tranTeamData(teamData)
    if not teamData or not teamData.bs then return nil end

    local ret = {}
    ret.members = {}
    
    local bs = teamData.bs
    
    for i=1,#bs do
        local m = bs[i]
        local t = DataTranslater.tranTeamMember(m)
        if t.isCaptain then--我是否是队长
            ret.captainIsMe = t.playerId == DataManager.getUserPlayerId()
        end
        
        if t then table.insert(ret.members,t) end
    end
    return ret
end

function DataTranslater.tranTeamMember(teamMember)
    if not teamMember then return nil end
    
    local m = teamMember
    local t = {}
    t.teamId = m.tid       --队伍Id  
    t.isCaptain = m.ic==1     --	是否为队长：1为真，0为假
    t.playerId = m.pid     --玩家Id
    t.userName = m.un      --用户名称
    t.userLevel = m.ul     --用户等级
    t.power = m.po         --战斗力
    t.heroList = {}        --解析后的武将列表
    if m.hls  then
		for j=1,#m.hls  do
			local hero = DataTranslater.tranHero(m.hls[j])
			if hero then table.insert(t.heroList,hero) end
		end
		if #t.heroList > 1 then
			--按星级，品质，等级降序
			HeroListSorter.LevelStarColorDesc(t.heroList)
		end
    end
    
    return t
end


--查询用户单笔充值列表
function DataTranslater.oncePayRewards(atls)
	if not atls then return nil end
	local _atls_list = {}
	for i=1,#atls do
		local task = DataTranslater.tranOncePayRewards(atls[i])
		table.insert(_atls_list,task)
	end
	return _atls_list
end



--转化用户单笔充值列表
function DataTranslater.tranOncePayRewards(task)
	if not task then return nil end
	local _task = {}
	_task.rewardId = task.rid -- 项目ID
	_task.payMoney = task.pm --完成次数 
	_task.giftbagId = task.gid --完成次数 
	_task.times = task.ts --完成次数 
	_task.status = task.st --完成次数 
	_task.timesLimit = task.tlm --次数上线 
	_task.giftList = task.tls --掉落对象
	return _task
end

--转化任务列表
function DataTranslater.getTaskDic(data)
	if data == nil then data={} end
	local _task = {}
	for i=1,#data do
		_task[i] = DataTranslater.tranTask(data[i])
	end
	return _task
end

--转化任务对象
function DataTranslater.tranTask(tk)
	if not tk then return nil end
	local t =  tk
	local task = {}
	task.taskid=t.tid				--任务id
	task.taskName=t.tn				--任务名称
	task.needFinishTimes=t.nct		--需要完成次数
	task.finishTimes = t.ct 		--任务完成的次数
	task.taskDesc=t.desc			--任务描述
	task.imgId=t.img				--任务图标ID
	task.sort=t.sort				--排序 
	task.status = t.st      		--任务状态，0未完成，1完成却未领取，2完成已领取
	task.type = t.tt or 0           --任务类型
	task.dropTool = t.dr or {}		--掉落物品
    task.task_value= task.finishTimes.."/"..task.needFinishTimes
	if task.imgId then 
		task.icon =  ResourcesManager.getTaskIcon(task.imgId) 			--任务图标
	else
		task.icon="common/head_img_normal.png"
	end
    return task
end


--转化30天登陆静态数据对象
-- 转化为一个Object
-- 包含day和list
-- list对象有toolType，toolId，toolNum，iimageId
function DataTranslater.tranThirtyDays(value)
	local list = {}
	local function transLaterTool(list)--重新组合里面的对象  返回一个数组
		local newList = {}
		for i,v in ipairs(list) do
			local info = {}
			info['toolType'] = v.tt --类型
			info['toolId'] = v.tid --ID
			info['toolNum'] = v.cnt--数量
			local imageId =  ResourcesManager.getHeadPathByIdType(v.tid,v.tt)
			info['imageId'] = imageId
			table.insert(newList,info)
		end
		return newList
	end
	for i,v in ipairs(value) do
		local data = {}
		local tlist = transLaterTool(v.list)
		data['day'] = v.day
		data['list'] = tlist
		table.insert(list,data)
	end
	return list
end


--转化时限奖励对象
--转化为一个列表{[],[]}
--[1]包含toolType，toolId，toolNum，iimageId
function DataTranslater.tranLimitedReward(value)
	local list = {}
	for i,v in ipairs(value) do
		local info = {}
		info['toolType'] = v.tt --类型
		info['toolId'] = v.tid --ID
		info['toolNum'] = v.cnt--数量
		local imageId =  ResourcesManager.getHeadPathByIdType(v.tid,v.tt)
		info['imageId'] = imageId
		table.insert(list,info)
	end
	return list
end

--转化服务端传过来的兑换活动配置对象
function DataTranslater.tranActivityCollocation(value)
	local giftList = {}
	for i,v in ipairs(value) do
		local info = {}
		info.exchangeId = v.id
		info.postExchangeItems = {}
		info.preExchangeItems = {}
		info.times = v.ts --次数限制
		for k,j in ipairs(v.ptit) do
			local posInfo = {}
			posInfo.toolType = j.tt
			posInfo.toolId = j.tid
			posInfo.toolNum = j.cnt
			table.insert(info.postExchangeItems,posInfo)
		end
		for k1,j1 in ipairs(v.prit) do
			local preInfo = {}
			preInfo.toolType = j1.tt
			preInfo.toolId = j1.tid
			preInfo.toolNum = j1.cnt
			table.insert(info.preExchangeItems,preInfo)
		end
		table.insert(giftList , info)
	end
	return giftList
end

--翻译包含类型 ID 数量的物品
function DataTranslater.tranDropTool(list)
	local giftList = {}
	for i,v in ipairs(list) do
		local info = {}
		info.toolType = v.tt
		info.toolId = v.tid
		info.toolNum = v.cnt
		info.icon = ResourcesManager.getHeadPathByIdType(v.tid,v.tt)
		info.name = DataManager.getToolsInfoByToolTypeAndId({toolType = v.tt , toolId = v.tid}).name and DataManager.getToolsInfoByToolTypeAndId({toolType = v.tt , toolId = v.tid}).name or DataManager.getToolsInfoByToolTypeAndId({toolType = v.tt , toolId = v.tid}).heroName and DataManager.getToolsInfoByToolTypeAndId({toolType = v.tt , toolId = v.tid}).heroName or DataManager.getToolsInfoByToolTypeAndId({toolType = v.tt , toolId = v.tid}).equipName and DataManager.getToolsInfoByToolTypeAndId({toolType = v.tt , toolId = v.tid}).equipName or ""
		table.insert(giftList , info)
	end
	return giftList
end

--翻译包含类型 名字 ID  数量 是否高亮的抽奖物品
function DataTranslater.tranToolLottery(value)
	local giftList = {}
	for i,v in ipairs(value) do
		local info = {}
		info.toolType = v.tt
		info.toolId = v.tid
		info.toolNum = v.cnt
		info.isLight = v.isl
		info.toolName = v.nm
		info.pos = v.pos
		table.insert(giftList , info)
	end
	return giftList
end



--翻译用户排名信息
function DataTranslater.tranContestRank(list)
	local rankList = {}
	for i,v in ipairs(list) do
		local info = {}
		info.username = v.un 
		info.rank = v.rk
		info.vipLevel = v.uv
		info.userLevel = v.ul
		info.userHero = DataManager.getHeroBySystemHeroId(v.uh.shid)
		table.insert(rankList,info)
	end
	return rankList
end

--擂台赛奖励信息翻译
function DataTranslater.tranContestReward(value)
	local info = {}
	local list = {}
	info.lunshu = value.st --轮数
	info.jieshu = value.se --结束
	info.cd = value.cd
	for i,v in ipairs(value.cls) do
		local t = {}
		local tlist = {}
		t.reward = v.ro --某一轮的奖励
		t.id = v.id--奖励ID
		t.flag = v.flag --状态
		for h,k in ipairs(v.tls) do
			local c = {}
			c.toolType = k.tt
			c.toolId = k.tid
			c.toolNum = k.cnt
			table.insert(tlist , c)
		end
		t.toolList = tlist
		table.insert(list , t)
	end
	info.rewardList = list
	return info
end


function DataTranslater.tranContestUserInfo(ps)
	if not ps then return nil end
    local o = ps
    local t = {}
    t.nickname = o.nk
    t.playerId = o.pid 
    t.level = o.level             --玩家等ji
    t.heroList = {}
    if o.hls then
		for j=1,#o.hls do
			local hero = DataTranslater.tranHero(o.hls[j])
			if hero then table.insert(t.heroList,hero) end
		end
		if #t.heroList > 1 then
			--按星级，品质，等级降序
			HeroListSorter.LevelStarColorDesc(t.heroList)
		end
    end
    return t
end



----------------war start----------------------
--翻译进入对象
function DataTranslater.tranEnterInfo(msgobj)
	local info = {}
	if not msgobj then  return info end
	info.warStartTime = msgobj.stm --开始时间
	info.warEndTime = msgobj.etm --结束时间
	info.cannotSignUpList = msgobj.hl -- 不能点击的国家列表
	info.curUserWarInfo = DataTranslater.tranWarInfo(msgobj.uws) --当前用户国战信息
	info.lastUserWarInfo = DataTranslater.tranWarInfo(msgobj.pus) --上次用户国战信息
	info.allCityStatu = DataTranslater.tranCityInfo(msgobj.cl) --当前所有城池状态
	info.lastAllCityStatu = DataTranslater.tranCityInfo(msgobj.pcl) --上次所有城池状态
	return info
end

--翻译国战对象
function DataTranslater.tranWarInfo(msgobj)
	local info = {}
	if not msgobj or msgobj == {} then return nil end
	info.point = msgobj.po --位置
	info.countryID = msgobj.cid --国家ID
	info.myDefenseNum = msgobj.mdn -- 防御胜利次数
	info.myAttackNum = msgobj.man --攻击胜利次数
	info.inspireCD = msgobj.icd --鼓舞冷却cd
	info.actionTime = msgobj.acd --行动cd
	info.liftTime = msgobj.lcd -- 复活cd
	info.drawTime = msgobj.dcd --领奖cd
	info.inspireNum = msgobj.inm --鼓舞次数
	return info
end

--翻译城池对象
function DataTranslater.tranCityInfo(cityList)
	local list = {}
	if not cityList then return nil end
	for i,v in ipairs(cityList) do
		local info = {}
		info.point = cityList[i].po
		info.countryID = cityList[i].cid
		info.personNum = cityList[i].pn
		table.insert(list,info)
	end
	return list
end

--刷新cd已经位置  因为和以前对象是不一致的  所以需要拿到以前的对象
function DataTranslater.updateCityWarInfo(msgobj,warInfo)
	local info = {}
	if not msgobj or msgobj == {} then return warInfo end
	info.point = msgobj.po or warInfo.point --位置
	info.countryID = msgobj.cid or warInfo.countryID --国家ID
	info.myDefenseNum = msgobj.mdn or warInfo.myDefenseNum -- 防御胜利次数
	info.myAttackNum = msgobj.man or warInfo.myAttackNum --攻击胜利次数
	info.inspireCD = msgobj.icd or warInfo.inspireCD --鼓舞冷却cd
	info.actionTime = msgobj.acd or warInfo.actionTime --行动cd
	info.liftTime = msgobj.lcd or warInfo.liftTime -- 复活cd
	info.drawTime = msgobj.dcd or warInfo.drawTime --领奖cd
	info.inspireNum = msgobj.inm  or warInfo.inspireNum --次数
	return info
end

--翻译国战战报
function DataTranslater.tranWarFight(fightRq)
	if not fightRq then cclog("DataTranslater.tranWarFight fightRq->nil") return end
    local r = {}
    local t = fightRq           
    r.dropList = t.dr           --战斗掉落对象列表
    r.type = t.tp               --1:攻打关卡怪物 2.争霸pk 3.转生塔中的战斗
    r.isFightInNormalScene = (t.tp == 1 and DataManager.isInNormalCampaignScene(t.fid))--是否是普通副本中的战斗
    r.result = t.rf             --1进攻方赢 2: 打平 3: 防守方赢
    r.reportData = t.rp and t.rp or nil     --战报内容
    r.forcesId = t.fid          --怪物部队
    r.maxForcesId = t.mfid and t.mfid or 0     --已开放的最大的普通怪物ID
    r.maxEliteForcesId = t.mefid and t.mefid or 0   --已开放的最大的精英怪物ID
	r.maxForcesIdSucc = (t.adf and t.adf or 0)==1      --已开放的最大的普通怪物ID,是否已打赢
	r.maxEliteForcesIdSucc = (t.eadf and t.eadf or 0)==1    --已开放的最大的精英怪物ID,是否已打赢
	r.isOpenNewForce = (t.mfid and t.mfid or 0) > DataManager.getForcesIdMax()
    r.isOpenNewEliteForce = (t.mefid and t.mefid or 0) > DataManager.getEliteForcesIdMax()
    r.backgroundId = t.bgid     --战斗背景ID
    r.defUsername = t.dun       --被挑战玩家名称或怪物部队名称
    r.atkUsername = t.aun or DataManager.getUserInfo().username       --挑战玩家名称或怪物部队名称
    r.pkTimes = t.pkt           --剩余挑战次数
    r.acid = t.acid         --攻击方国家ID
    r.dcid = t.dcid			--防守方国家ID
    r.auid = t.auid   		--进攻方用户ID
    r.duid = t.duid			--防守发用户ID
    r.aun = t.aun 			--进攻方名字
    r.dun = t.dun 			--防守方名字
    r.occ = t.occ			--是否占领城池 0没有 1 有
    r.dpo = t.dpo			--防守方国家城池
    r.isc = t.isc 			--是否是攻击方
    return r
end

--翻译服务端推送战斗活动对象
function DataTranslater.tranFightActInfo(list)
	local a = {}
	if not list then return a end
	for i,v in ipairs(list) do
		local info = {}
		info.type = list[i].tp
		info.isStart = list[i].ist
		info.isEnd = list[i].iet
		table.insert(a,info)
	end
	return a
end

--翻译获取服务端排行列表对象 return list
function DataTranslater.tranWarRankList(msgObj)
	local list = {}
	for i,v in ipairs(msgObj) do
		local info = {}
		info.nickname = msgObj[i].un
		info.rank = msgObj[i].rk
		info.userLevel = msgObj[i].ul
		info.userVipLevel = msgObj[i].uv
		info.systemHeroID = msgObj[i].shid
		info.attackNum = msgObj[i].atn
		info.status = msgObj[i].st --0不可以领取 1可以领取 2 已经领取
		table.insert(list,info)
	end
	return list
end

----------------war   end----------------------

--翻译每日消耗和累计消耗返利
function DataTranslater.tranRebate(dt)
	local info = {}
	info.amt = dt.amt	
	info.awardList = DataTranslater.tranRebateList(dt.srrs)
	return info
end

--翻译每日消耗和累计消耗返利info
function DataTranslater.tranRebateList(tlist)
	local list = {}
	for i,v in ipairs(tlist) do
		local lInfo = {}
		lInfo.id = v.id --奖励ID
		lInfo.gold = v.gl--金币数
		lInfo.isGet = v.ig --是否领取 1可领取 2已领取 3不可以领取
		lInfo.dropToolList = DataTranslater.tranDropTool(v.tls)
		table.insert(list,lInfo)
	end
	table.sort(list,function(v1,v2)return v1.gold < v2.gold end)
	return list
end


--翻译招募返利
function DataTranslater.tranRecruit(dt)
	local info = {}
	info.ats = dt.ats	
	info.bts = dt.bts
	info.awardList = DataTranslater.tranRecruitList(dt.strs)
	return info
end

--翻译招募消耗返利列表info
function DataTranslater.tranRecruitList(tlist)
	local list = {}
	for i,v in ipairs(tlist) do
		local lInfo = {}
		lInfo.id = v.id --奖励ID
		lInfo.times = v.ts--金币数
		lInfo.isGet = v.ig --是否领取 1可领取 2已领取 3不可以领取
		lInfo.type = v.tp
		lInfo.dropToolList = DataTranslater.tranDropTool(v.tls)
		table.insert(list,lInfo)
	end
	-- table.sort(list,function(v1,v2)return v1.gold < v2.gold and end)
	-- table.sort(list,function(v1,v2)return v1.type < v2.type and end)
	return list
end

--翻译修炼室战报
function DataTranslater.tranRepairerReport(msgObj)
	if not msgObj then cclog("DataTranslater.tranRepairerReport msgObj->nil") return end
    local r = {}
    local t = msgObj           
    r.dropList = t.dr           --战斗掉落对象列表
    r.type = t.tp               --1:攻打关卡怪物 2.争霸pk 3.转生塔中的战斗
    r.result = t.rf             --1进攻方赢 2: 打平 3: 防守方赢
    r.reportData = t.rp and t.rp or nil     --战报内容
    r.backgroundId = t.bgid     --战斗背景ID
    r.defUsername = t.defu       --被挑战玩家名称或怪物部队名称
    r.atkUsername = t.atu or DataManager.getUserInfo().username       --挑战玩家名称或怪物部队名称
    r.forcesId = t.fid          --怪物部队
    r.twid = t.twid
    r.rid = t.rid
    r.aod = t.aod  or 1           --当前玩家是进攻方或者防守方（1 or 2）
    return r
end


--翻译擂台赛战报
function DataTranslater.tranContestFightReport(msgObj)
	if not msgObj then cclog("DataTranslater.tranContestFightReport msgObj->nil") return end
    local r = {}
    local t = msgObj           
    r.type = t.tp               --1:攻打关卡怪物 2.争霸pk 3.转生塔中的战斗
    r.result = t.rf             --1进攻方赢 2: 打平 3: 防守方赢
    r.reportData = t.rp and t.rp or nil     --战报内容
    r.backgroundId = t.bgid     --战斗背景ID
    r.defUsername = t.defu       --被挑战玩家名称或怪物部队名称
    r.atkUsername = t.atu or DataManager.getUserInfo().username       --挑战玩家名称或怪物部队名称
    return r
end
---------------------------帮派模块-------------------------------
--翻译单个帮派对象
function DataTranslater.tranFactionInfo(info)
	if not info then return nil end
	local t = {}
	t.factionId = info.fid
	t.factionName = info.fn
	t.factionNotice = info.fnt
	t.factionMaster = info.fm
	t.factionMemberNum = info.mn
	t.factionMemberLimit = info.ml
	t.factionIdToStr = info.fids
	t.factionMasterID = info.fmid
	return t
end

--翻译帮派成员对象
function DataTranslater.tranFactionMemberInfo(info)
	if not info then return nil end
	local t = {}
	t.username = info.un
	t.level = info.lv
	t.playerId = info.pid
	t.rank = info.rk
	t.vipLevel = info.vl
	return t
end

--帮派数据
function DataTranslater.tranFaction(info)
	local t = {}
	t.factionList = {} --帮派列表对象
	t.factionMemberList = {}--帮派成员列表对象
	t.factionApplyList = {}--申请成员列表
	t.userFactionInfo = DataTranslater.tranFactionInfo(info.fi) --user帮派对象
	if info.fls then
		for i,v in ipairs(info.fls) do
			local tInfo = DataTranslater.tranFactionInfo(v)
			table.insert(t.factionList,tInfo)
		end
	end
	if info.mls then
		for i,v in ipairs(info.mls) do
			local tInfo = DataTranslater.tranFactionMemberInfo(v)
			table.insert(t.factionMemberList,tInfo)
		end
	end
	if info.als then
		for i,v in ipairs(info.als) do
			local tInfo = DataTranslater.tranFactionMemberInfo(v)
			table.insert(t.factionApplyList,tInfo)
		end
	end
	return t
end

--翻译消息
function DataTranslater.tranMsg(msgObj)
	local msg = {}
	if not msgObj then cclog("function DataTranslater.tranMsg has a nil value(msgObj)") return msg end
	msg.channel = msgObj.channel
	msg.userName = msgObj.un
	msg.level = msgObj.lv
	msg.vipLevel = msgObj.vl
	msg.content = msgObj.ct
	msg.rUserName = msgObj.run or DataManager.getNickName()
	msg.uid = msgObj.uid
	return msg
end
--file end
