--网络请求方法包装
--looming

require("Network")
require("LayerManager")


NetReq = {}
--登录
function NetReq.User_login()
	local tk = ConfigManager.getTk()
    local sid = ConfigManager.getSid()
    local uid = ConfigManager.getUid()
    local pid = ConfigManager.getPid()
	if tk then
		NetReqAct("User.login",{uid=uid,pid=pid,sid=sid,ut=0,tk=tk})
	else
		NetReqAct("User.login",nil,1)
	end
end


--网络重连成功后，重新登录
function NetReq.User_reLogin()
	local tk = ConfigManager.getTk()
    local sid = ConfigManager.getSid()
    local uid = ConfigManager.getUid()
    local pid = ConfigManager.getPid()

	if tk then
		NetReqAct("User.reLogin",{uid=uid,pid=pid,sid=sid,ut=0,tk=tk})
	else
		NetReqAct("User.reLogin",nil,1)
	end

end

--读取场景中的怪物列表
function NetReq.Scene_loadForces()
	NetReqAct("Scene.loadForces",nil)
end

--恢复体力
function NetReq.User_resumePower()
	NetReqAct("User.resumePower",nil)
end

-- 拉活动列表
function NetReq.Activity_getDisplayAcitvity()
	NetReqAct("Activity.getDisplayAcitvity",nil)
end	
--领取体力
function NetReq.Activity_recivePower(i)
	NetReqAct("Activity.recivePower",{sq=i})
end

--获取领取体力即时数据
function NetReq.Activity_getReciveInfo()
	NetReqAct("Activity.getReciveInfo",nil)
end

--领取礼包码
function NetReq.Activity_receiveGiftBag(code)
    NetReqAct("Activity.receiveGiftBag",{code = code})
end


 --查询礼包状态
function NetReq.Activity_getGiftBagStatus(_type)
    NetReqAct("Activity.getGiftBagStatus",{tp = _type})
end

function NetReq.Activity_receiveFirstPayGiftBag()
    NetReqAct("Activity.receiveFirstPayGiftBag",nil)
end


--签到
function NetReq.Activity_checkIn()
	NetReqAct("Activity.checkIn",nil)
end

-- 获取武将兑换列表
function NetReq.Activity_getHeroExchangeList()
    NetReqAct("Activity.getHeroExchangeList",nil)
end

-- 元宝刷新武将兑换列表
function NetReq.Activity_refreshHeroList()
    NetReqAct("Activity.refreshHeroList",nil)
end


--- 兑换武将
function NetReq.Activity_heroExchange(exchangeId)
   NetReqAct("Activity.heroExchange",{eid=exchangeId})
end

--兑换武将碎片
function NetReq.Hero_exchangeShard(userHeroId)
	NetReqAct("Hero.exchangeShard",{uhid=userHeroId})
end

--武将进阶
function NetReq.Hero_upgrade(upgradeUserHeroId,isSuperUpgrade,userHeroIds)
	NetReqAct("Hero.upgrade",{uhid=upgradeUserHeroId,uhids=userHeroIds, fce=isSuperUpgrade and 1 or 0})
end

--武将进阶预览
function NetReq.Hero_UpgradePre(userHeroIdData)
	NetReqAct("Hero.upgradePre",{uhid=userHeroIdData})
end

--吞噬武将
function NetReq.Hero_devour(userHeroId, userHeroIds)
	NetReqAct("Hero.devour",{uhid=userHeroId, uhids=userHeroIds })
end

--吞噬预览武将
function NetReq.Hero_devourPre(userHeroId, userHeroIds)
	NetReqAct("Hero.devourPre",{uhid=userHeroId, uhids=userHeroIds })
end

--出售武将
function NetReq.Hero_sell(userHeroIdData)
	cclog("NetReq.Hero_sell:"..#userHeroIdData)
	NetReqAct("Hero.sell",{uhids=userHeroIdData})
end

--传承武将 
-- uhid	string	要传承的用户武将 ID
-- uhid	string	被传承的用户武将 ID
-- type	int	传承类型，0：普通传承，1：元宝传承
function NetReq.Hero_inherit(uhidGiving ,uhidInherit,type)
	NetReqAct("Hero.inherit",{uhidGiving=uhidGiving,uhidInherit=uhidInherit,type=type})
end

--传承预览
function NetReq.Hero_inheritPre(uhidGiving ,uhidInherit,type)
	NetReqAct("Hero.inheritPre",{uhidGiving=uhidGiving,uhidInherit=uhidInherit,type=type})
end

--血祭
function NetReq.Hero_bloodSacrifice(uhid,hids)
	NetReqAct("Hero.bloodSacrifice",{uhid=uhid,hids=hids})
end

--血祭预览
function NetReq.Hero_bloodSacrificePre(uhid)
	NetReqAct("Hero.bloodSacrificePre",{uhid=uhid})
end

-- 武将解锁
function NetReq.Hero_unlockHero(uhid)

	NetReqAct("Hero.unlockHero",{uhid=uhid})
end

-- 武将锁定
function NetReq.Hero_lockHero(uhid)

	NetReqAct("Hero.lockHero",{uhid=uhid})
end

--武将换阵
function NetReq.ChangeFightHeros(userHeroIdData,posData)
	NetReqAct("Embattle.change",{uhid=userHeroIdData, pos=posData})
end

--武将换阵,战斗前互换位置
--ts为时间戳（秒）+加四位流水号
function NetReq.Embattle_amend(ts,p1,p2,p3,p4,p5,p6)
    local para = {ts=ts,p1=p1,p2=p2,p3=p3,p4=p4,p5=p5,p6=p6}
	NetReqAct("Embattle.amend",para)
end

--出售装备列表
function NetReq.LoadEquipmentSellOnline(i)
	NetReqAct("Equipment.sell",{ueids=i})
end

--强化装备列表
function NetReq.LoadUpgradeEquipmentOnline(i)
	NetReqAct("Equipment.upgrade",{ueid = i})
end

--强化装备预览
function NetReq.LoadUpgradePreEquipmentOnline(i)
	NetReqAct("Equipment.upgradePre",{ueid = i})
end

--装备进阶
function NetReq.Equipment_merge(i,t)
	NetReqAct("Equipment.merge",{ueid = i,tp = t or 0})
end

--进阶装备预览
function NetReq.Equipment_mergePre(i)
	NetReqAct("Equipment.mergePre",{ueid = i})
end

--穿戴装备
function NetReq.DressEquipmentOnline(_hid,_pid,_eid)
	NetReqAct("Equipment.dress",{uhid=_hid,dp=_pid,ueid=_eid})
end

--一键强化接口
function NetReq.Equipment_autoUpgrade(i)
	NetReqAct("Equipment.autoUpgrade",{ueid = i})
end

--购买背包 1武将背包 2.装备背包
function NetReq.BuyUserBag(bagtype)
	NetReqAct("User.buyBag",{tp=bagtype})
end

--购买银币
function NetReq.BuyUserCorn()
	NetReqAct("User.buyCopper",nil)
end

--领取VIP奖励
function NetReq.ReceiveVipGiftBag()
	NetReqAct("Activity.receiveVipGiftBag",nil)
end

--跳过战斗
function NetReq.BattlePass()
	NetReqAct("Battle.pass",nil)
end

--重置副本攻打次数
function NetReq.ResetForcesTimes(sceneList)
	NetReqAct("Scene.resetForcesTimes",{sids = sceneList})
end

--获取活动副本攻打次数
function NetReq.Scene_getForcesTimes()
	NetReqAct("Scene.getForcesTimes",nil)
end
--购买VIP
function NetReq.BuyUserVip(viplevel)
	NetReqAct("User.buyVip",{lv=viplevel})
end

--抽奖
function NetReq.LoadTavernDrawOnline(i,times)
	if i == 1 then
		NetReqAct("Tavern.draw",{tp=0,ts=times})
	elseif  i == 2 then
		NetReqAct("Tavern.draw",{tp=1,ts=times})
	elseif  i == 3 then
		NetReqAct("Tavern.draw",{tp=2,ts=times})
	end
end

--领取任务
function NetReq.getTasksOnline(i)
	NetReqAct("Task.receive",{tid=i})
end

--打开宝箱
function NetReq.openGiftBox(i)
	NetReqAct("Tool.openGiftBox",{tid=i})
end

--发起战斗 目标数据，鼓舞次数，目标id
function NetReq.BattleFight(targetType,inspireCount,targetId,p1,p2,p3,p4,p5,p6,ts)
    local para = {tp=targetType,bc=inspireCount,pa=tostring(targetId),p1=p1,p2=p2,p3=p3,p4=p4,p5=p5,p6=p6,ts=ts}
    NetReqAct("Battle.fight",para)
end

--昵称检测
function NetReq.Username_check(username)
	NetReqAct("User.checkName",{un=username })
end

--创建角色
function NetReq.User_create(systemHeroId, username)
	NetReqAct("User.create",{sh=systemHeroId, rn=username })
end

--开始突击
function NetReq.Scene_assault(sceneId)
	NetReqAct("Scene.assault",{sid=sceneId})
end


--分组展示页，显示所有组别第一名
function NetReq.Pk_showGroup()
	NetReqAct("Pk.showGroup",nil)
end

--显示组排名前10
function NetReq.Pk_showGroupTen(gid)
	NetReqAct("Pk.showGroupTen",{gid=gid})
end

--显示总排名前10
function NetReq.Pk_showTotalTen()
	NetReqAct("Pk.showTotalTen",nil)
end

--分组奖励历史
function NetReq.Pk_showGroupAwardLog(gid)
	NetReqAct("Pk.showGroupAwardLog",{gid=gid})
end

--争霸领取组排名奖励
function NetReq.Pk_receiveAward()
	NetReqAct("Pk.receiveAward",nil)
end


--请求争霸所有数据 0，组 1，全部
function NetReq.Pk_enterPk()
	NetReqAct("Pk.enterPk",nil)
end

--请求争霸所有数据 0，组 1，全部
function NetReq.Pk_groupEnterPk()
	NetReqAct("Pk.groupEnterPk",nil)
end

--请求争霸可挑战列表
function NetReq.Pk_loadPlayers()
	NetReqAct("Pk.loadPlayers",nil)
end

--请求争霸排行列表
function NetReq.Pk_loadRank()
    NetReqAct("Pk.loadRank",nil)
end

--请求争霸赛中可攻击用户列表飞跃(刷新)
function NetReq.Pk_attackAbleJump()
    NetReqAct("Pk.attackAbleJump",nil)
end

--争霸兑奖
function NetReq.Pk_exchange(awardId)
    NetReqAct("Pk.exchange",{aid=awardId})
end

--争霸批量兑奖
function NetReq.Pk_batchExchange(awardId,n)
    NetReqAct("Pk.batchExchange",{aid=awardId,num=n})
end

-- 争霸购买挑战次数
function NetReq.Pk_buyPkTimes()
	NetReqAct("Pk.buyPkTimes",nil)
end

--争霸兑奖
function NetReq.System_ack(reqId,act)
    NetReqAct("System.ack",{reqId=reqId,act=act})
end

--排行列表获取
function NetReq.Rank_getRanks()
    NetReqAct("Rank.getRanks",nil)
end
--保存新手引导步骤
function NetReq.User_saveGuideStep(step)
    NetReqAct("User.guideStep",{gs=step})
end

--获取系统时间
function NetReq.System_getTime()
    NetReqAct("System.getTime",nil)
end

--开始扫荡
function NetReq.Scene_sweep(fid,ts)
    NetReqAct("Scene.sweep",{fid=fid,ts=ts})
end

--加速扫荡
function NetReq.Scene_finishSweep()
    NetReqAct("Scene.finishSweep",nil)
end

--停止扫荡
function NetReq.Scene_stopSweep()
    NetReqAct("Scene.stopSweep",nil)
end

--领取奖励
function NetReq.Scene_receiveSweep()
    NetReqAct("Scene.receiveSweep",nil)
end

--请求扫荡状态
function NetReq.getSweepStatus()
	NetReqAct("Scene.getSweepStatus",nil)
end

--请求商品数据列表 type:1 普通商城  2 vip商城
function NetReq.getMallList(type)
	NetReqAct("Mall.getMallList",{tp=type})
end

--购买商品
function NetReq.MailBuy(mid,nm,dc)
	--mid 商品ID  nm  商品数量 dc折扣率
	NetReqAct("Mall.buy",{mid=mid,nm=nm,dc=dc})
end

--查询活跃度完成列表
function NetReq.Activity_getActivityTaskList()
	NetReqAct("Activity.getActivityTaskList")
end

--活动度奖励领取
function NetReq.Activity_receiveActivityReward(arid)
	NetReqAct("Activity.receiveActivityReward",{arid=arid})
end

--领取在线奖励
function NetReq.Activity_receiveOnlineGiftBag()
	NetReqAct("Activity.receiveOnlineGiftBag")
end

--学习技能
function NetReq.Hero_studySkill(uhid,tid)
	NetReqAct("Hero.studySkill",{uhid=uhid,tid=tid})
end

--读取上次技能训练结果
function NetReq.Hero_getTrainList(uhid)
	NetReqAct("Hero.getTrainList",{uhid=uhid})
end

--技能训练
function NetReq.Hero_trainSkill(uhid,lhskids)
	NetReqAct("Hero.trainSkill",{uhid=uhid,lhskids=lhskids})
end

--技能训练放弃
function NetReq.Hero_trainSkillCancel(uhid)
	NetReqAct("Hero.trainSkillCancel",{uhid=uhid})
end

--技能训练保存
function NetReq.Hero_trainSkillSave(uhid)
	NetReqAct("Hero.trainSkillSave",{uhid=uhid})
end

--技能遗忘
function NetReq.Hero_forgetSkill(uhid,hskid)
	NetReqAct("Hero.forgetSkill",{uhid=uhid,hskid=hskid})
end

--技能升级
function NetReq.Hero_upgradeSkill(uhid,hskid)
	NetReqAct("Hero.upgradeSkill",{uhid=uhid,hskid=hskid})
end

--进入转生塔模块
function NetReq.Tower_enter()
	NetReqAct("Tower.enter",nil)
end

--重置爬塔
function NetReq.Tower_reset()
	NetReqAct("Tower.reset",nil)
end

--行动消耗体力
function NetReq.Tower_usePower()
	NetReqAct("Tower.usePower",nil)
end

--打开宝箱接口
function NetReq.Tower_openBox()
	NetReqAct("Tower.openBox",nil)
end

--进入转生塔关卡
function NetReq.Tower_enterFloor(floorId)
	NetReqAct("Tower.enterFloor",{fl=floorId})
end

--用户在转生塔中行动消耗道具
function NetReq.Tower_useTool(floor_id,map_id,position)
    NetReqAct("Tower.useTool",{fl=floor_id,mid=map_id,pos=position})
end

--用户在转生塔中打开宝箱
function NetReq.Tower_openBox(tool_id,floor_id,map_id,position)
    NetReqAct("Tower.openBox",{tid=tool_id,fl=floor_id,mid=map_id,pos=position})
end

--发起宝塔战斗
function NetReq.Tower_fight(force_id,position,floor_id,map_id,inspireCount,p1,p2,p3,p4,p5,p6,ts)
    local para = {fl=floor_id,pos=position,fid=force_id,mid=map_id,bc=inspireCount,p1=p1,p2=p2,p3=p3,p4=p4,p5=p5,p6=p6,ts=ts}
    NetReqAct("Tower.fight",para)
end

--推送连胜排行榜信息
function NetReq.Arena_pushRank()
	NetReqAct("Arena.pushRank")
end

--推送用户个人信息
function NetReq.Arena_pushUserInfo()
	NetReqAct("Arena.pushUserInfo")
end

--推送战斗
function NetReq.Arena_pushBattle()
	NetReqAct("Arena.pushBattle")
end

--推送战斗记录
function NetReq.Arena_pushBattleRecord()
	NetReqAct("Arena.pushBattleRecord")
end

--推送奖励结算结果
function NetReq.Arena_pushReward()
	NetReqAct("Arena.pushReward")
end

 --进入活动
function NetReq.Arena_enter()
	NetReqAct("Arena.enter")
end

--退出活动
function NetReq.Arena_quit()
	NetReqAct("Arena.quit")
end

--战斗鼓舞
function NetReq.Arena_encourage()
	NetReqAct("Arena.encourage")
end

--战斗排队
function NetReq.Arena_matcher()
	NetReqAct("Arena.matcher")
end

--契约转生
function NetReq.Hero_contractTransform(userHeroId)
    NetReqAct("Hero.contractTransform",{uhid=userHeroId})
end

--相同转生
function NetReq.Hero_heroTransform(userHeroId,list)
    NetReqAct("Hero.heroTransform",{uhid=userHeroId,uhids=list})
end

--转生预览
function NetReq.Hero_transformPre(userHeroId)
    NetReqAct("Hero.transformPre",{uhid=userHeroId})
end

--创建队伍
function NetReq.Boss_createTeam(mapId)
    NetReqAct("Boss.createTeam",{mid = mapId})
end

--踢人
function NetReq.Boss_kickoutTeamMember(playerId)
    NetReqAct("Boss.kickoutTeamMember",{pid=playerId})
end

--快速更换队伍
function NetReq.Boss_quickSwapping(mapId)
    NetReqAct("Boss.quickSwapping",{mid = mapId})
end

--退出队伍
function NetReq.Boss_exitTeam()
    NetReqAct("Boss.exitTeam",nil)
end

--获取用户的Boss信息
function NetReq.Boss_getUserBoss()
    NetReqAct("Boss.getUserBoss")
end

--快速开始打Boss(如果进入怪物关卡后，有队伍存在，则可以进行快速开始打怪)
function NetReq.Boss_quickStart(mapId)
	NetReqAct("Boss.quickStart",{mid = mapId})
end

-- 获取boss战挑战队伍列表
function NetReq.Boss_getTeams(mapId)
	NetReqAct("Boss.getTeams",{mid = mapId})
end

-- boss加入特定队伍
function NetReq.Boss_joinTeam(teamId)
	NetReqAct("Boss.joinTeam",{tid = teamId})
end

--付费跳过Boss冷却时间的请求
function NetReq.Boss_resetCooldown(mapId)
    NetReqAct("Boss.resetCooldown",{mid = mapId})
end

--打Boss请求
function NetReq.Boss_challengeBoss(mapId)
	NetReqAct("Boss.challengeBoss",{mid = mapId}) 
end

--物品兑换
function NetReq.Activity_toolExchange(toolExchangeId,num)
	NetReqAct("Activity.toolExchange",{toolExchangeId=toolExchangeId,num=num}) 
end

--打Boss战斗结果推送
function NetReq.Boss_pushFightResult()
	NetReqAct("Boss.pushFightResult") 
end

--队伍成员满后，30秒不开始战斗，则请求解散队伍
function NetReq.Boss_dismissTeam()
	NetReqAct("Boss.dismissTeam") 
end

--查询单笔充值列表
function NetReq.SingleRecharge_getList()
	NetReqAct("Activity.getUserOncePayRewards")
end

--查询累计充值列表
function NetReq.TotalRecharge_getList()
	NetReqAct("Activity.getUserTotalPayRewards")
end

function NetReq.Activity_toolExchangeCount()
	NetReqAct("Activity.toolExchangeCount")
end

--单笔充值领取奖励
function NetReq.SingleRecharge_getReward(aid)
	NetReqAct("Activity.receiveOncePayReward",{aid=aid})
end

--累计充值领取奖励
function NetReq.TotalRecharge_getReward(aid)
	NetReqAct("Activity.receiveTotalPayReward",{aid=aid})
end

--积天充值领取奖励       receiveTotalPayReward
function NetReq.Activity_receiveTotalDayPayReward(rid)
	NetReqAct("Activity.receiveTotalDayPayReward",{rid=rid})
end

--积天充值奖励列表
function NetReq.Activity_getUserTotalDayPayRewards()
	NetReqAct("Activity.getUserTotalDayPayRewards",nil)
end


--请求准备战斗
function NetReq.Boss_ackPrepareToFight(mapId)
	NetReqAct("Boss.ackPrepareToFight",{mid = mapId})
end

--新手引导礼包领取
function NetReq.Activity_receiveRookieGuideGiftBag(_gbid)
	NetReqAct("Activity.receiveRookieGuideGiftBag",{gbid=_gbid})
end

--条件触发
function NetReq.User_recordGuideStep(gs)
	NetReqAct("User.recordGuideStep",{gs=gs})
end


--读取邮件列表
function NetReq.Email_getList(id)
	NetReqAct("Email.getList",{mid=id})
end


--读取邮件
function NetReq.Email_read(eid)
	NetReqAct("Email.read",{emid=eid})
end


--领取附件
function NetReq.Email_receive(eid)
	NetReqAct("Email.receive",{emid=eid})
end


--删除邮件
function NetReq.Email_delete(eid)
	NetReqAct("Email.delete",{emid=eid})
end

--删除所有邮件
function NetReq.Email_deleteAll()
	NetReqAct("Email.deleteAll",nil)
end

--用户感恩节抽奖数据
function NetReq.ActivityDraw_drawData()
	NetReqAct("ActivityDraw.drawData",nil)
end

--用户抽奖接口 arg times 抽奖次数
 function NetReq.ActivityDraw_draw(times)
 	NetReqAct("ActivityDraw.draw",times)
 end

 --用户感恩节积分排行列表
 function NetReq.ActivityDraw_drawRank()
 	NetReqAct("ActivityDraw.drawRank",nil)
 end

--检测激活码是否有效
function NetReq.User_checkCode(data)
	NetReqAct("User.checkCode",{code=data})
end

--有邀请码注册
function NetReq.User_ininvited(systemHeroId,username,codeValue)
	NetReqAct("User.invited",{sh=systemHeroId,rn = username , code = codeValue})
end

--分享地址
function NetReq.System_getApkUrl()
	NetReqAct("System.getApkUrl",nil)
end

--获取连续七天登陆礼包
function NetReq.Activity_getLoginRewardList(data)
	NetReqAct("Activity.getLoginRewardList",{v=2})
end

--领取连续七天登陆礼包
function NetReq.Activity_getLoginReward(data)
	NetReqAct("Activity.getLoginReward",data)
end

--30登陆奖励信息
function NetReq.Activity_get30LoginRewardGift(data)
	NetReqAct("Activity.get30LoginRewardGift",{v=2})
end

--30登陆奖励信息状态
function NetReq.Activity_get30LoginRewardInfo(data)
	NetReqAct("Activity.get30LoginRewardInfo",nil)
end

--30登陆领取奖励
function NetReq.Activity_receive30LoginReward(data)
	NetReqAct("Activity.receive30LoginReward",data)
end

--获取时限奖励列表奖励列表
function NetReq.Activity_getLimOnlineRewardList(data)
	NetReqAct("Activity.getLimOnlineRewardList",nil)
end

--领取时限奖励
function NetReq.Activity_getLimOnlineReward(data)
	NetReqAct("Activity.getLimOnlineReward",nil)
end

--获取擂台赛处于什么状态
function NetReq.Contest_getStatus(data)
	NetReqAct("Contest.getStatus",nil)
end

--进入报名界面
function NetReq.Contest_enterReg(data)
	NetReqAct("Contest.enterReg",nil)
end

--报名接口
function NetReq.Contest_register(data)
	NetReqAct("Contest.register",nil)
end

--进入下注界面
function NetReq.Contest_enterVersus(data)
	NetReqAct("Contest.enterVersus",nil)
end

--上届排名信息
function NetReq.Contest_getLastSessionRank(data)
	NetReqAct("Contest.getLastSessionRank",nil)
end

--进入领奖界面
function NetReq.Contest_enterRecReward(data)
	NetReqAct("Contest.enterRecReward",nil)
end

--擂台赛领取奖励
function NetReq.Contest_recReward(data)
	NetReqAct("Contest.recReward",data)
end

--下注
function NetReq.Contest_bet(data)
	NetReqAct("Contest.bet",data)
end

--请求战斗结果
function NetReq.Contest_getRoundResult(data)
	NetReqAct("Contest.getRoundResult",data)
end

--查询用户信息
function NetReq.Contest_getUserInfo(data)
	NetReqAct("Contest.getUserInfo",data)
end

--进入国战
function NetReq.War_enter(data)
	NetReqAct("War.enter",nil)
end

--选择国家参数  cid = 0 1 2 3
function NetReq.War_choose(data)
	NetReqAct("War.choose",data)
end

--领取城池停留奖励  po = "A1" 坐标
function NetReq.War_drawStay(data)
	NetReqAct("War.drawStay",data)
end

--攻打城池 po = "A1" 坐标
function NetReq.War_attackCity(data)
	NetReqAct("War.attackCity",data)
end

--清除行动CD ct = 0 金币  1 银币
function NetReq.War_clearActionCD(data)
	NetReqAct("War.clearActionCD",data)
end

--清除复活CD
function NetReq.War_clearLiftCD(data)
	NetReqAct("War.clearLiftCD",nil)
end

--鼓舞
function NetReq.War_inspire(data)
	NetReqAct("War.inspire",nil)
end

--侦查 
function NetReq.War_look(data)
	NetReqAct("War.look",nil)
end

--获取冷切CD以及各项数据
function NetReq.War_getCDAndAttackNum(data)
	NetReqAct("War.getCDAndAttackNum",nil)
end

--获取奖励列表
function NetReq.War_getAwardList(data)
	NetReqAct("War.getAwardList",nil)
end

--兑换奖励
function NetReq.War_exchange(data)
	NetReqAct("War.exchange",data)
end

--退出国战
function NetReq.War_exitWar(data)
	NetReqAct("War.exitWar",nil)
end

--War.getAttackRankList 击杀排行列表
function NetReq.War_getAttackRankList(data)
	NetReqAct("War.getAttackRankList",nil)
end

--War.receive 领取击杀奖励
function NetReq.War_receive(data)
	NetReqAct("War.receive",data)
end

--返利接口，tp == 1 每日 == 2累计
function NetReq.Activity_getReduceRebate(data)
	NetReqAct("Activity.getReduceRebate",data)
end

--领取返利接口 id int 奖励ID
function NetReq.Activity_receiveReduceRebates(data)
	NetReqAct("Activity.receiveReduceRebates",data)
end

--招募返利接口 Activity.getTavernRebates tp 1每日 2 累计
function NetReq.Activity_getTavernRebates(data)
	NetReqAct("Activity.getTavernRebates",data)
end

--领取招募返利接口Activity.receiveTavernRebates id
function NetReq.Activity_receiveTavernRebates(data)
	NetReqAct("Activity.receiveTavernRebates",data)
end

--分享回调服务端
function NetReq.User_getShareGift(data)
	NetReqAct("User.getShareGift",nil)
end

--发送小喇叭接口
function NetReq.System_sendMsg(data)
	NetReqAct("System.sendMsg",data)
end

------------------------神将系统（接口） start------------------------------
--获取塔列表
--return dt：{
--   twls :
--   snum:
--   cd:
-- }
-- twls list 修神塔对象列表 
-- snum int 用户拥有的魂数量 
-- cd long 修炼结束时间 
-- rc 2001 玩家未到开放等级 
function NetReq.Deify_getTowerList()
	NetReqAct("Deify.getTowerList",nil)
end

--获取修炼室列表
--para twid int 修炼塔id 
--return dt：{
--   rol：
-- }
--rol list 修炼室对象列表 
--
function NetReq.Deify_getRoomList(data)
	NetReqAct("Deify.getRoomList",data)
end

--占领修炼室
--para twid int 修神塔id 
--      rid int 修炼室id 
--return ro 修炼室对象 
-- 		 rf 1进攻方赢 2: 打平 3: 防守方赢 result 
-- 	 	 rp 战报，战报内容格式请参考战报说明 
-- 		 tp int 战斗类型 
function NetReq.Deify_occupy(data)
	NetReqAct("Deify.occupy",data)
end

--开启双倍收益
--para type int 双倍收益类型 
--return dptm long 双倍收益结束时间 
function NetReq.Deify_doubleProfit(data)
	NetReqAct("Deify.doubleProfit",data)
end

--开启保护
--para type int 修炼保护类型 
--return ptm long 修炼保护结束时间 
function NetReq.Deify_protect(data)
	NetReqAct("Deify.protect",data)
end

--神化魔将
--para     uhid 武将ID userHeroId string 
--         sdnid 化神节点ID systemDeifyNodeid int 
-- return dt: {hero:heroObj}
-- rc  2001 武将不存在 
-- 2002 武将不是魔将 
-- 2003 该节点以激活 
-- 2004 前置节点未激活 
-- 2005 神魄不足 
function NetReq.Deify_activateNode(data)
	NetReqAct("Deify.activateNode",data)
end


--获取状态
function NetReq.Deify_getDeifyStatus()
	NetReqAct("Deify.getDeifyStatus",nil)
end

--是否开放修炼室
function NetReq.Deify_checkLevel(data)
	NetReqAct("Deify.checkLevel",data)
end

--延时Deify.buyDeifyTime type int 1表示购买1小时延长，2表示购买3小时延长 
function NetReq.Deify_buyDeifyTime(data)
	NetReqAct("Deify.buyDeifyTime",data)
end

------------------------神将系统（接口）   end------------------------------

--擂台赛,获取战报
function NetReq.Contest_getReport(data)
	NetReqAct("Contest.getReport",data)
end

--洗练装备
function NetReq.Equipment_polish(data)
	NetReqAct("Equipment.polish",data)
end

--保存装备洗练属性 Equipment.savePolish
function NetReq.Equipment_savePolish(data)
	NetReqAct("Equipment.savePolish",data)
end

--发起神器怪物战斗
function NetReq.Deify_deifyBattle(data)
	NetReqAct("Deify.deifyBattle",data)
end

--锻造
function NetReq.Deify_forge(data)
	NetReqAct("Deify.forge",data)
end

--进入锻造页面
function NetReq.Deify_forgePre(data)
	NetReqAct("Deify.forgePre",data)
end

--进入注灵页面
function NetReq.Deify_animaPre(data)
	NetReqAct("Deify.animaPre",data)
end

--注灵
function NetReq.Deify_anima(data)
	NetReqAct("Deify.anima",data)
end

-------------------帮派-----------------------------
--进入帮派
function NetReq.Faction_enterFaction(data)
	NetReqAct("Faction.enterFaction",nil)
end

--获取更多帮派
function NetReq.Faction_getFactionListByPage(data)
	NetReqAct("Faction.getFactionListByPage",data)
end

--申请加入帮派
function NetReq.Faction_applyForFaction(data)
	NetReqAct("Faction.applyForFaction",data)
end

--创建帮派
function NetReq.Faction_createFaction(data)
	NetReqAct("Faction.createFaction",data)
end

--退出帮派
function NetReq.Faction_quitFaction(data)
	NetReqAct("Faction.quitFaction",nil)
end

--保存公告
function NetReq.Faction_saveFactionNotice(data)
	NetReqAct("Faction.saveFactionNotice",data)
end

--开出帮派成员
function NetReq.Faction_kickFaction(data)
	NetReqAct("Faction.kickFaction",data)
end

--申请处理
function NetReq.Faction_approveAddFaction(data)
	NetReqAct("Faction.approveAddFaction",data)
end

--发送消息
function NetReq.Chat_sendMessage(data)
	NetReqAct("Chat.sendMessage",data)
end

--屏蔽用户
function NetReq.Chat_bannedToPost(data)
	NetReqAct("Chat.bannedToPost",nil)
end

--新版轻量新手引导
function NetReq.User_getStarterGuide()
    NetReqAct("User.getStarterGuide", {v=3})
end

--精英副本状态/重置/剧情首领
function NetReq.Scene_eliteStatus(sceneId)
    NetReqAct("Scene.eliteStatus",{sid=sceneId})
end
function NetReq.Scene_resetElite(sceneId)
    NetReqAct("Scene.resetElite",{sid=sceneId})
end
function NetReq.Boss_challengeElite(sceneId)
    NetReqAct("Boss.challengeElite",{sid=sceneId})
end

--武魂系统
function NetReq.Soul_enter()
	NetReqAct("Soul.enter")
end
function NetReq.Soul_pickup(data)
	NetReqAct("Soul.pickup",data)
end
function NetReq.Soul_autoRefine(data)
	NetReqAct("Soul.autoRefine",data)
end
function NetReq.Soul_call()
	NetReqAct("Soul.call")
end
function NetReq.Soul_dress(data)
	NetReqAct("Soul.dress",data)
end
function NetReq.Soul_upgrad(data)
	NetReqAct("Soul.upgrad",data)
end
function NetReq.Soul_sell(data)
	NetReqAct("Soul.sell",data)
end
function NetReq.Soul_unload(data)
	NetReqAct("Soul.unload",data)
end

-------------------帮派-----------------------------
--进入帮派
function NetReq.Faction_enterFaction(data)
	NetReqAct("Faction.enterFaction",nil)
end

--获取更多帮派
function NetReq.Faction_getFactionListByPage(data)
	NetReqAct("Faction.getFactionListByPage",data)
end

--申请加入帮派
function NetReq.Faction_applyForFaction(data)
	NetReqAct("Faction.applyForFaction",data)
end

--创建帮派
function NetReq.Faction_createFaction(data)
	NetReqAct("Faction.createFaction",data)
end

--退出帮派
function NetReq.Faction_quitFaction(data)
	NetReqAct("Faction.quitFaction",nil)
end

--保存公告
function NetReq.Faction_saveFactionNotice(data)
	NetReqAct("Faction.saveFactionNotice",data)
end

--开出帮派成员
function NetReq.Faction_kickFaction(data)
	NetReqAct("Faction.kickFaction",data)
end

--申请处理
function NetReq.Faction_approveAddFaction(data)
	NetReqAct("Faction.approveAddFaction",data)
end

--发送消息
function NetReq.Chat_sendMessage(data)
	NetReqAct("Chat.sendMessage",data)
end

--屏蔽用户
function NetReq.Chat_bannedToPost(data)
	NetReqAct("Chat.bannedToPost",nil)
end

--新版轻量新手引导
function NetReq.User_getStarterGuide()
    NetReqAct("User.getStarterGuide", {v=3})
end

--精英副本状态/重置/剧情首领
function NetReq.Scene_eliteStatus(sceneId)
    NetReqAct("Scene.eliteStatus",{sid=sceneId})
end
function NetReq.Scene_resetElite(sceneId)
    NetReqAct("Scene.resetElite",{sid=sceneId})
end
function NetReq.Boss_challengeElite(sceneId)
    NetReqAct("Boss.challengeElite",{sid=sceneId})
end

--武魂系统
function NetReq.Soul_enter()
	NetReqAct("Soul.enter")
end
function NetReq.Soul_pickup(data)
	NetReqAct("Soul.pickup",data)
end
function NetReq.Soul_autoRefine(data)
	NetReqAct("Soul.autoRefine",data)
end
function NetReq.Soul_call()
	NetReqAct("Soul.call")
end
function NetReq.Soul_dress(data)
	NetReqAct("Soul.dress",data)
end
function NetReq.Soul_upgrad(data)
	NetReqAct("Soul.upgrad",data)
end
function NetReq.Soul_sell(data)
	NetReqAct("Soul.sell",data)
end
function NetReq.Soul_unload(data)
	NetReqAct("Soul.unload",data)
end