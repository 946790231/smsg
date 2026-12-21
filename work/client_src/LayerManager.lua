require("StarterGuide")
require("UserGuideManager")
require("CacheManager")

local mMainScene --主scene
local mActivePanelControl  --当前活动的ui控制器
local mActivePanel --当前活动的ui容器
local mActivePanelName --当前活动的ui控制器名称
local mPara = nil --当前页面创建时传入的参数
local widerLayer = nil--帮助页面层

LayerManager = {}
--增加出征按钮最后一次访问的副本页面名称 默认为 CampaignUIPanel 仅会在 CampaignActivityUIPanel CampaignEliteUIPanel CampaignUIPanel 中设置值
LayerManager.lastCampaignPanelName = "CampaignUIPanel"

--页面注册,以注册唯一作用在于，将整个应用的所有页面跳转关系展示出来


--切换跳转路径
local jumpPath = 
{
    {"HomePanel","HomePanel"},          --主页 到 主页
    {"EquipmentPanel","HomePanel"},          --背包 到 主页
    {"HomePanel","SweepInfoUIPanel"},   --主页 到 扫荡
    {"SweepInfoUIPanel","SweepInfoUIPanel"},
    {"CampaignUIPanel","SweepInfoUIPanel"},--出征到扫荡
    {"SweepInfoUIPanel","CampaignUIPanel"},--扫荡到出征
    {"HomePanel","CampaignUIPanel"},    --主页 到 出征-普通副本
    {"HomePanel","CampaignEliteUIPanel"},    --主页 到 出征-剧情副本
	{"HomePanel","CampaignActivityUIPanel"},    --主页 到 出征-活动副本
    {"HomePanel","TavernPanel"},        --主页 到 酒馆
	{"HomePanel","EventsUIPanel"},        --主页 到 活动
    {"EventsUIPanel","StoreUIPanel"},        --活动到充值
    {"PkAwardUIPanel","PkUIPanel"},
    {"RankUIPanel","GroupRankUIPanel"},--排行页到个人区间排行
    {"RankUIPanel","TotalRankUIPanel"}, -- 排行页到总排行页
    {"RankUIPanel","PkUIPanel"},     -- 排行页到挑战页
    {"PkUIPanel","RankUIPanel"},     -- 挑战页到排行页
    {"PkTotalRankUIPanel","PkUIPanel"},   --组总挑战 到 挑战排名
    {"PkUIPanel","PkTotalRankUIPanel"},   --组挑战排名 到总挑战
    {"HomePanel","GroupRankUIPanel"},        --主页 到 帮助
    {"HomePanel","HelpUIPanel"},        --主页 到 帮助
    {"HomePanel","HeroUIPanel"},     --主页 到 武将
    {"HomePanel","HeroUpdatePanel"},    --主页 到 武将升级
    {"HomePanel","TaskPanel"},          --主页 到 任务
    {"HomePanel","HeroUpgradePanel"},   --主页 到 武将进阶
    {"HomePanel","EquipmentPanel"},     --主页 到 装备
	{"HomePanel","TopRankUIPanel"},     --主页 到 排行
    {"HomePanel","StoreUIPanel"},       --主页 到 商城
    {"TavernPanel","StoreUIPanel"},     --酒馆 到 商城
    {"HeroUIPanel","HeroSellPanel"}, --武将列表 到 武将出售
	{"TavernPanel","HeroSellPanel"},--酒馆 到 武将出售
	{"TavernPanel","HeroUpdatePanel"},--酒馆 到 武将升级
	{"TavernPanel","EventsUIPanel"},--酒馆 到 活动
	{"CampaignDuplicateUIPanel","HeroSellPanel"},--副本 到 武将出售
    {"CampaignTroopUIPanel","HeroSellPanel"},--出征怪物部队列表页 到 武将出售
    {"CampaignEliteTroopUIPanel","HeroSellPanel"},--出征怪物部队列表页 到 武将出售
	{"TavernPanel","HeroUpdatePanel"},--酒馆 到 武将升级
	{"CampaignDuplicateUIPanel","HeroUpdatePanel"},--副本 到 武将升级
    {"CampaignTroopUIPanel","HeroUpdatePanel"},--出征怪物部队列表页 到 武将升级
	{"CampaignEliteTroopUIPanel","HeroUpdatePanel"},--出征怪物部队列表页 到 武将升级
    {"HomePanel","PkUIPanel"}, --主页 到 争霸fff
    
    {"PkUIPanel","RankUIPanel"}, --争霸 到 排行榜
    {"RankUIPanel","PkUIPanel"}, --排行榜 到 争霸
    {"PkUIPanel","ExchangeUIPanel"}, --争霸 到 兑换
    {"RankUIPanel","ExchangeUIPanel"}, --争霸 到 兑换
    {"ExchangeUIPanel","PkUIPanel"}, --兑换 到 争霸
    {"ExchangeUIPanel","RankUIPanel"}, --兑换 到 排行
    {"PkResultUIPanel","PkTotalRankUIPanel"},-- 结果页到总榜

    {"EquimentUpdatePreUIPanel","CampaignUIPanel"},--新手引导，强化界面到出征界面
    {"SelectUpdateHeroUIPanel","HeroUpdatePanel"}, --选择升级武将 到 武将升级
    {"SelectEngulfHeroPanel","HeroUpgradePerviewPanel"},    --选择吞噬武将 到 武将进阶预览
	{"CampaignDuplicateUIPanel","ChangeBattleArrayPanel"}, --怪物部队列表 到 战前换阵
	{"CampaignUIPanel","CampaignDuplicateUIPanel"}, --出征 到 怪物部队列表
	{"CampaignEliteUIPanel","CampaignDuplicateUIPanel"}, --出征 到 怪物部队列表
	{"CampaignActivityUIPanel","CampaignDuplicateUIPanel"}, --出征 到 怪物部队列表
	{"EquipmentInfoUIPanel","ReplaceWeaponUIPanel"}, --装备详情 到 更换装备
	{"EquipmentPanel","EquimentUpdatePreUIPanel"}, --装备列表页 到 装备强化预览
	{"EquipmentPanel","EquimentUpgradePreUIPanel"}, --装备列表页 到 装备进阶预览
	{"EquipmentPanel","EquimentSellPanel"},--装备列表页 到 装备出售
	{"CampaignDuplicateUIPanel","EquimentSellPanel"},--副本 到 装备出售
	{"CampaignTroopUIPanel","EquimentSellPanel"},--出征怪物部队列表页 到 装备出售
	{"CampaignEliteTroopUIPanel","EquimentSellPanel"},--出征怪物部队列表页 到 装备出售

	{"HeroUpgradePerviewPanel","HeroUpgradePanel"},	--武将进阶预览 到 武将进阶
	{"HeroUpgradePanel","HeroUpgradePerviewPanel"}, --武将进阶 到 武将进阶预览
	{"HeroUpgradePerviewPanel","HeroUpgradePanel"}, --武将进阶预览 到 武将进阶
	{"HeroUpgradePanel","SelectUpgradeHeroUIPanel"}, --武将进阶 到 选择进阶武将
	{"HeroUpgradePanel","SelectMergeHeroPanel"}, --武将进阶 到 选择进阶材料
	{"HeroUpdatePerviewUIPanel","HeroUpdatePanel"}, --武将升级预览 到 武将升级
	{"EquimentUpdatePanel","SelectEquipmentUpgradeUIPanel"}, --装备强化 到 选择强化装备
	{"HeroInfoPanel","HeroUpdatePanel"}, --武将信息 到 武将升级
	{"HeroInfoPanel","HeroUpgradePanel"}, --武将信息 到 武将进阶
	{"HeroInfoPanel","HomePanel"},--武将信息 到 首页
    {"HomePanel","ReplaceWeaponUIPanel"},--首页 到 更换装备 
    {"EquipmentInfoUIPanel","EquimentUpdatePreUIPanel"}, --装备详情 到 装备升级预览
	{"EquipmentInfoUIPanel","EquimentUpgradePreUIPanel"}, --装备详情 到 装备进阶预览
    {"EquipmentInfoUIPanel","ReplaceWeaponUIPanel"}, --装备详情 到 更换装备
    {"HelpUIPanel","HandbookUIPanel"}, --帮助 到 图鉴
	{"HelpUIPanel","RaidersUIPanel"}, --帮助 到 攻略
	{"HelpUIPanel","TopRankUIPanel"}, --帮助 到 排行
    {"HeroUpdatePanel","SelectEngulfHeroPanel"}, --武将升级 到 选择吞噬武将
    {"HeroUpdatePanel","SelectUpdateHeroUIPanel"}, --武将升级 到 选择升级武将
    {"SelectEngulfHeroPanel","HeroUpdatePanel"}, --选择吞噬武将 到 武将升级
    {"SelectEngulfHeroPanel","HeroUpdatePerviewUIPanel"},--选择吞噬武将 到 武将升级预览
    {"EquimentUpdatePanel","EquimentUpdatePreUIPanel"}, --装备升级 到 装备升级预览
    {"SelectUpgradeHeroUIPanel","HeroUpgradePanel"}, --选择进阶武将 到 武将进阶
    {"CampaignUIPanel","CampaignEliteUIPanel"}, --普通副本 到 精英副本
    {"CampaignUIPanel","CampaignActivityUIPanel"}, --普通副本 到 活动
	{"SweepInfoUIPanel","CampaignEliteUIPanel"}, --扫荡 到 精英副本
    {"SweepInfoUIPanel","CampaignActivityUIPanel"}, --扫荡 到 活动
	{"CampaignActivityUIPanel","SweepInfoUIPanel"}, --活动 到 扫荡
	{"CampaignEliteUIPanel","SweepInfoUIPanel"}, --精英副本 到 扫荡
    {"StoreUIPanel","TavernPanel"}, --商城 到 酒馆
    {"StoreUIPanel","EventsUIPanel"},        --充值到活动
    {"CampaignEliteUIPanel","CampaignUIPanel"}, --精英副本 到 普通副本
    {"CampaignEliteUIPanel","CampaignActivityUIPanel"}, --精英副本 到 活动
    {"HeroUpgradePerviewPanel","SelectMergeHeroPanel"}, --武将进阶预览 到 选择合并武将
    {"SelectMergeHeroPanel","HeroUpgradePerviewPanel"}, --选择合并武将 到 武将进阶预览
    {"CampaignActivityUIPanel","CampaignUIPanel"}, --活动 到 普通副本
    {"PkUIPanel","ChangeBattleArrayPanel"}, --争霸 到 换阵
    
	{"TavernPanel","TavernPanel"}, --酒馆 到 酒店
	{"CampaignDuplicateUIPanel","TavernPanel"}, --副本 到 酒店
    {"PkResultUIPanel","PkUIPanel"}, --争霸结果 到 争霸
    {"PkResultUIPanel","CampaignDuplicateUIPanel"}, --争霸结果（出征失败） 到 出征
    {"PkResultUIPanel","CampaignUIPanel"}, --争霸结果（出征失败） 到 出征
    {"PkResultUIPanel","CampaignEliteUIPanel"}, --争霸结果（出征失败） 到 出征


    {"FightResultFailedUIPanel","EquimentUpgradePreUIPanel"},-- 失败到装备进阶
    {"FightResultFailedUIPanel","ReplaceWeaponUIPanel"},-- 失败到更换装备 
    {"FightResultFailedUIPanel","SelectGhostHeroUIPanel"},--失败 到 武将鬼化
    {"FightResultFailedUIPanel","SelectUpgradeHeroUIPanel"}, --失败 到 武将进阶
    {"FightResultFailedUIPanel","ReplaceHeroUIPanel"},--失败 到 上阵
    {"FightResultFailedUIPanel","EquipmentPanel"}, --出征结果失败 到 装备强化
    {"FightResultFailedUIPanel","SelectUpdateHeroUIPanel"}, --出征结果失败 到 选择升级武将
    {"FightResultFailedUIPanel","CampaignDuplicateUIPanel"}, --出征结果失败 到 训练场
    {"FightResultFailedUIPanel","TavernPanel"}, --出征结果 到失败 酒馆 
    {"FightResultFailedUIPanel","HomePanel"}, --出征结果 到失败 到主页

    {"CampaignTroopUIPanel","TavernPanel"}, --从选择怪物部队 到 酒馆
	{"CampaignEliteTroopUIPanel","TavernPanel"}, --从选择怪物部队 到 酒馆
    
      
    {"PkResultFailedUIPanel","EquipmentPanel"}, --争霸结果失败 到 装备强化
    {"PkResultFailedUIPanel","SelectUpdateHeroUIPanel"}, --争霸结果失败 到 选择升级武将
    {"PkResultFailedUIPanel","CampaignUIPanel"}, --争霸结果失败 到 训练场
    {"PkResultFailedUIPanel","TavernPanel"}, --争霸结果失败 到 酒馆
    {"PkResultFailedUIPanel","PkUIPanel"}, --争霸结果失败 到 争霸
    {"PkResultUIPanel","PkUIPanel"}, --争霸结果胜利 到 争霸

    {"FightResultFailedUIPanel","CampaignUIPanel"}, --出征结果失败 到 普通副本地图
    {"FightResultFailedUIPanel","CampaignEliteUIPanel"}, --出征结果失败 到 精英副本地图
    
    {"FightResultUIPanel","CampaignDuplicateUIPanel"}, --出征结果 到 怪物部队列表
    {"FightResultUIPanel","CampaignUIPanel"}, --出征结果 到 普通副本地图
    {"FightResultUIPanel","CampaignEliteUIPanel"}, --出征结果 到 精英副本地图
    {"BossWinReslutUIPanel","CampaignEliteUIPanel"}, --BOSS出征结果 到 精英副本地图
	
    {"HeroBloodRitualUIPanel","HomePanel"}, --  血祭页面 到 首页
    {"HomePanel","HeroBloodRitualUIPanel"}, --首页 到 血祭页面
    {"HeroBloodRitualUIPanel","SelectRitualHeroUIPanel"},----- 返回 血祭页面 到 选择血祭武将
    {"HeroBloodRitualUIPanel","SelectMaterialRitualHeroUIPanel"},----- 返回 血祭页面 到 选择材料武将

    {"HomePanel","HeroExtendsUIPanel"}, --首页 到 传承页面
    {"HeroUIPanel","HeroExtendsUIPanel"}, --武将页面 到 传承页面
    {"HeroExtendsUIPanel","SelectExtendsHeroUIPanel"},--传承到选择被传承的武将
    {"SelectExtendsHeroUIPanel","HeroExtendsUIPanel"},--  选择传承武将 到 传承页面
    {"HeroExtendsUIPanel","SelectAfferentHeroUIPanel"},--传承页面 到  选择被传承武将界面
    {"SelectAfferentHeroUIPanel","HeroExtendsUIPanel"},--选择被传承武将界面 到 传承页面 
  
    {"HomePanel","SelectUpdateHeroUIPanel"}, --首页 到 选择升级武将列表
    {"HomePanel","SelectUpgradeHeroUIPanel"}, --首页 到 选择进阶武将列表
    {"ReplaceWeaponUIPanel","HomePanel"},--更换装备 到 首页
    {"ReplaceHeroUIPanel","HomePanel"},--更换上阵武将 到 首页
	{"ReplaceHeroUIPanel","TavernPanel"},--更换上阵武将 到 酒馆
    {"HomePanel","ReplaceHeroUIPanel"},--首页 到 更换上阵武将
    {"SelectUpdateHeroUIPanel","HeroUpdatePerviewUIPanel"},--武将选择页 到 武将升级预览页
    {"HeroUpdatePerviewUIPanel","SelectUpdateHeroUIPanel"}, --武将升级预览页 到 武将选择页
    {"HeroUpdatePerviewUIPanel","SelectEngulfHeroPanel"},--武将升级预览页 到 选择吞噬武将页
    {"HeroUpgradePerviewPanel","SelectUpgradeHeroUIPanel"},--武将进阶预览页 到 进阶材料选择页
    {"SelectUpgradeHeroUIPanel","HeroUpgradePerviewPanel"},--武将进阶预览页 到 选择进阶武将页
    {"HeroUpgradePerviewPanel","HeroUpgradePanel"}, --武将进阶预览页 到 武将进阶页
    {"CampaignUIPanel","ChangeBattleArrayPanel"}, --从出征副本列表 到 出征前换阵
    {"CampaignEliteUIPanel","ChangeBattleArrayPanel"}, --从出征精英副本列表 到 出征前换阵
    {"ChangeBattleArrayPanel","FightPanel"},--从出征前换阵 到 战斗界面
    {"EquimentUpdatePreUIPanel","RaidersUIPanel"},--从装备强化 到 攻略页面
    {"EquimentUpgradePreUIPanel","RaidersUIPanel"},--从装备进阶 到 攻略页面
    {"CampaignUIPanel","CampaignUIPanel"},--从出征 到 含有扫荡的出征
	{"CampaignEliteTroopUIPanel","CampaignEliteUIPanel"},--从选择怪物部队 到 剧情
	{"CampaignEliteUIPanel","CampaignEliteBabelUIPanel"},--从 剧情 到 转生塔

    {"HeroUpdatePanel","RaidersUIPanel"},-- 从英雄升级 到 帮助
    {"HeroUpgradePanel","RaidersUIPanel"},-- 从英雄进阶 到 帮助
    
    {"CampaignUIPanel","FightDemoPanel"}, --出征 到 战斗演示
    {"FightDemoPanel","CampaignUIPanel"}, --战斗演示 到 出征

    {"FightResultUIPanel","ChangeBattleArrayPanel"}, --战斗结果 到 战斗布局
    
    
	
	--新功能临时加
	{"CampaignUIPanel","HomePanel"},--出征 到 主页
	{"CampaignUIPanel","HeroUpgradePanel"},--出征 到 武将进阶页
	{"CampaignEliteUIPanel","HeroUpgradePanel"},--征讨 到 武将进阶页
	{"CampaignDuplicateUIPanel","HeroUpgradePanel"},--活动副本 到 武将进阶页
	{"CampaignUIPanel","PkUIPanel"},--出征 到 争霸
    {"CampaignUIPanel","TaskPanel"},--出征 到 任务
	{"CampaignEliteUIPanel","PkUIPanel"},--征讨 到 争霸
	{"CampaignDuplicateUIPanel","PkUIPanel"},--活动副本 到 争霸
	{"CampaignUIPanel","TavernPanel"},--出征 到 酒馆
	{"CampaignEliteUIPanel","TavernPanel"},--征讨 到 酒馆
	{"CampaignDuplicateUIPanel","TavernPanel"},--活动副本 到 酒馆
	
	{"EventsUIPanel","CampaignUIPanel"},--活动副本 到 训练
	{"EventsUIPanel","CampaignEliteUIPanel"},--活动副本 到 剧情
	{"EventsUIPanel","PkUIPanel"},--活动副本 到 争霸
	{"EventsUIPanel","PVPUIPanel"},--活动副本 到 百人斩
	{"EventsUIPanel","EquipmentPanel"},--活动副本 到 强化装备
	{"EventsUIPanel","TavernPanel"},--活动副本 到 酒馆
	{"EventsUIPanel","HeroUpdatePanel"},--活动副本 到 吞噬武将
	{"EventsUIPanel","TavernPanel"},--活动副本 到 酒馆
	{"HomePanel","SkillUIPanel"}, -- 主页 到 技能
	{"SkillUIPanel","SkillLearnUIPanel"}, -- 技能 到 技能训练
	{"SkillTrainUIPanel","RaidersUIPanel"},--  技能训练 到 帮助
	--9月10日兑换碎片
	{"HeroUIPanel","ExchangeHeroFragmentsUIPanel"},--武将列表页 到 兑换武将碎片列表页
	{"CampaignEliteBabelUIPanel","TowerMapPanel"},--转生塔 到 转生塔地图
	{"TowerMapPanel","CampaignEliteBabelUIPanel"},--转生塔地图 到 转生塔 
    {"TowerMapPanel","FightPanel"},--转生塔地图 到 战斗页面
	{"FightResultUIPanel","CampaignEliteBabelUIPanel"},--战斗结果页 到 转生塔 
    {"FightResultUIPanel","TowerMapPanel"},--战斗结果页 到 转生塔地图
	{"FightResultFailedUIPanel","CampaignEliteBabelUIPanel"},--战斗失败结果页 到 转生塔 
	{"CampaignEliteBabelUIPanel","RaidersUIPanel"}, --转生塔地图 到 攻略
    {"CampaignEliteBabelUIPanel","CampaignEliteUIPanel"},--从转生塔 到 剧情
	{"HomePanel","PVPUIPanel"},--主界面到百人斩

	--9月25鬼化武将
	{"HomePanel","SelectGhostHeroUIPanel"}, --主页到选择鬼化武将界面
	{"SelectGhostHeroUIPanel","HeroGhostPanel"}, --鬼化武将界面 到 鬼化方式选择界面
	{"HeroGhostPanel","HeroGhostPreviewPanel"},
	{"HeroGhostPanel","SelectGhostMaterialPanel"},
	{"SelectGhostMaterialPanel","HeroGhostPreviewPanel"},
	
	{"HeroGhostPreviewPanel","HeroGhostPanel"},
	{"SelectGhostMaterialPanel","HeroGhostPanel"},

	{"MainUIPanel","PVPUIPanel"},--主界面到百人斩
	{"PVPUIPanel","FightPanel"},--百人斩到战斗
    
    {"CampaignEliteUIPanel","CampaignBossRoomEntryUIPanel"},     -- 剧情页面 到 Boss队伍界面
    {"CampaignBossRoomEntryUIPanel","CampaignEliteUIPanel"},     -- 剧情页面 到 创建队伍页面
    {"CampaignBossRoomEntryUIPanel","CampaignBossRoomUIPanel"}, --从boss模块入口 到 房间组队列表
    {"CampaignBossRoomUIPanel","CampaignBossRoomEntryUIPanel"}, --从房间组队列表 到 boss模块入口
	{"CampaignBossRoomUIPanel","CampaignEliteUIPanel"}, --从房间组队列表 到 剧情入口
	
	{"CampaignBossRoomUIPanel","DevilFightPanel"},--部队 到 封魔
    
    
    {"HomePanel","SelectEngulfHeroPanel"},--主页 到 吞噬
	{"HomePanel","SelectMergeHeroPanel"},--主页 到 吞噬
	{"HeroUpdatePanel","SelectMergeHeroPanel"},--升级 到 进阶
	
	{"HeroUpgradePerviewPanel","HeroUpdatePanel"},
	
	{"HeroUIPanel","SelectEngulfHeroPanel"},
	{"HeroUIPanel","SelectMergeHeroPanel"},
    {"TaskPanel","HomePanel"}, --任务 到 主页

    {"SelectUpdateHeroUIPanel","SelectEngulfHeroPanel"}, -- 武将列表 到 选择吞噬卡牌列表
	
	{"HomePanel","EmailPersonUIPanel"}, --主页 到 个人邮件
    {"HomePanel","EmailSystemUIPanel"}, --主页 到 系统邮件
	{"EmailPersonUIPanel","EmailSystemUIPanel"}, --个人邮件 到 系统邮件
	
	{"EmailSystemUIPanel","EmailPersonUIPanel"}, --系统邮件 到 个人邮件 

    {"CampaignUIPanel","SkillUIPanel"},--出征到技能
    {"CampaignEliteUIPanel","SkillUIPanel"},--剧情到技能

    {"HomePanel","ContestMainUIPanel"},--主页到擂台赛
    {"ContestMainUIPanel","ContestRankUIPanel"},--擂台赛到擂台赛排名

	{"HomePanel","TheCountryWarFightUIPanel"},--主页到国战比赛界面
    {"TheCountryWarFightUIPanel","TheCountryWarSignUpUIPanel"},--国战比赛界面到报名界面
    {"TheCountryWarFightUIPanel","FightPanel"},
    {"HomePanel","RepairUIPanel"} ,
    {"RepairUIPanel","RepairRoomUIPanel"},
    {"RepairRoomUIPanel","FightPanel"},
    {"RepairUIPanel","SelectGodHeroUIPanel"},
    {"SelectGodHeroUIPanel","GodUIPanel"},
    {"ContestMainUIPanel","FightPanel"},--擂台赛跳转到战斗
    {"EquimentUpdatePreUIPanel","EquimentUpgradePreUIPanel"},


    {"EquipmentPanel","EquimentConcisionUIPanel"},
    {"EquipmentInfoUIPanel","EquimentConcisionUIPanel"},

    {"CampaignEliteUIPanel","SelectionOfGodUIPanel"},

    {"CampaignEliteUIPanel","ArtifactForgingUIPanel"},
    {"ArtifactForgingUIPanel","ZhuLingUIPanel"},
    {"SelectionOfGodUIPanel","ZhuLingUIPanel"},
    {"EquipmentPanel","ZhuLingUIPanel"},
    {"EquipmentInfoUIPanel","ZhuLingUIPanel"},
    {"HomePanel","FactionUIPanel"},
    {"CampaignUIPanel","FactionUIPanel"},
    {"CampaignEliteUIPanel","FactionUIPanel"},

    {"HomePanel","HeroSoulOutPutUIPanel"}, --首页到炼魂界面
    {"HeroSoulUIPanel","HeroSoulOutPutUIPanel"},--武魂界面到炼魂界面
    {"HeroSoulUIPanel","HeroSoulBagUIPanel"},--武魂界面到武魂背包界面
    {"HeroSoulUIPanel","SelectHeroSoulUIPanel"},--武魂界面到选择武魂界面
    {"HeroSoulOutPutUIPanel","HeroSoulUIPanel"},--炼魂界面到武魂界面
    {"HeroSoulOutPutUIPanel","HeroSoulBagUIPanel"},--炼魂界面到武魂背包界面
    {"HeroSoulBagUIPanel","HeroSoulUIPanel"},--武魂背包界面到武魂界面
    {"HeroSoulBagUIPanel","HeroSoulOutPutUIPanel"},--武魂背包界面到炼魂界面

}

--后退跳转路径
local backPath = 
{
	{"CampaignDuplicateUIPanel","CampaignUIPanel"}, --返回：怪物列表页 到 普通副本
    {"CampaignDuplicateUIPanel","CampaignEliteUIPanel"},--返回：怪物列表页 到 精英副本
    {"CampaignDuplicateUIPanel","CampaignActivityUIPanel"}, --返回：怪物部队 到 活动
	{"ChangeBattleArrayPanel","CampaignDuplicateUIPanel"}, --返回：战前换阵 到 怪物列表页
	{"SelectEquipmentUpgradeUIPanel","EquimentUpdatePanel"},--返回：装备强化预览 到 装备强化
	{"SelectEngulfHeroPanel","HeroUpdatePanel"}, --返回：选择吞噬武将 到 武将升级
    {"SelectEngulfHeroPanel","HeroUpdatePerviewUIPanel"},--选择吞噬武将 到 武将升级预览
	{"EquimentSellPanel","EquipmentPanel"},--返回：装备出售 到 装备列表页
	{"EquimentUpdatePanel","EquipmentPanel"}, --返回：装备强化 到 装备列表
    {"EquimentUpdatePreUIPanel","EquipmentPanel"}, --返回：装备强化预览 到 装备列表
	{"EquimentUpgradePreUIPanel","EquipmentPanel"}, --返回：装备强化预览 到 装备列表
    {"HandbookUIPanel","HelpUIPanel"}, --返回：图鉴 到 帮助
	{"RaidersUIPanel","HelpUIPanel"}, --返回：攻略 到 帮助
    {"HeroSellPanel","HeroUIPanel"}, --返回：武将出售 到 武将列表
    {"HeroUpdatePanel","HomePanel"}, --返回：武将升级 到 主页
	{"TopRankUIPanel","HomePanel"},     -- 返回：排行 到 主页
    {"SelectUpdateHeroUIPanel","HeroUpdatePanel"}, --返回：选择升级武将 到 武将升级
    {"SelectUpgradeHeroUIPanel","HeroUpgradePanel"}, --返回：选择进阶武将 到 武将进阶
    {"SelectMergeHeroPanel","HeroUpgradePanel"}, --返回：选择武将进阶材料 到 武将进阶
    {"HeroUIPanel","HomePanel"}, --返回：武将列表 到 主页
    {"EquipmentPanel","HomePanel"}, --返回：装备 到 主页
    {"TaskPanel","HomePanel"}, --返回：任务 到 主页
    {"StoreUIPanel","EventsUIPanel"},        --充值到活动
    {"SelectMergeHeroPanel","HeroUpgradePerviewPanel"}, --返回：选择合并武将 到 武将进阶预览
    {"ChangeBattleArrayPanel","PkUIPanel"}, -- 返回：换阵 到 争霸
    {"ReplaceWeaponUIPanel","HomePanel"},--更换装备 到 首页
    {"SelectUpdateHeroUIPanel","HomePanel"}, --选择升级武将列表 到 首页
    {"SelectUpgradeHeroUIPanel","HomePanel"}, --选择进阶武将列表 到 首页
    {"ReplaceHeroUIPanel","HomePanel"},--更换上阵武将 到 首页
    {"SelectUpdateHeroUIPanel","HeroUpdatePerviewUIPanel"},--武将升级选择页 到 武将升级预览页
    {"SelectUpgradeHeroUIPanel","HeroUpgradePerviewPanel"},--武将进阶选择页 到 武将进阶预览页
    {"ChangeBattleArrayPanel","CampaignUIPanel"},--出征前换阵 到 从出征副本列表
    {"ChangeBattleArrayPanel","CampaignEliteUIPanel"},--出征前换阵 到 从出征精英副本列表
	{"SkillUIPanel","HomePanel"}, --  技能到 主页
	{"SkillLearnUIPanel","SkillUIPanel"}, -- 技能 到 技能训练
	
	{"ExchangeHeroFragmentsUIPanel","HeroUIPanel"},--武将列表页 到 兑换武将碎片列表页

	
	{"SelectGhostHeroUIPanel","HomePanel"}, --鬼化武将列表 到 主页
	{"HeroGhostPanel","SelectGhostHeroUIPanel"},
	{"SelectGhostMaterialPanel","HeroGhostPanel"},
	{"HeroGhostPreviewPanel","SelectGhostMaterialPanel"},
	{"HeroGhostPreviewPanel","HeroGhostPanel"},

	{"EquimentUpdatePreUIPanel","ReplaceWeaponUIPanel"},--加强到替换
	{"EquimentUpgradePreUIPanel","ReplaceWeaponUIPanel"},--进阶到替换
	{"PVPUIPanel","HomePanel"},--百人斩到主界面
	{"FightPanel","PVPUIPanel"},--战斗到百人斩
	
	 {"SelectEngulfHeroPanel","HomePanel"},--吞噬 到 主页
	 {"SelectMergeHeroPanel","HomePanel"},--主页 到 吞噬
	 
	 {"SelectMergeHeroPanel","HeroUpdatePanel"},--进阶 到 升级
	 {"EquimentUpdatePreUIPanel","HomePanel"},	--武将进阶预览 到 主页
	 {"EquimentUpgradePreUIPanel","HomePanel"}, --武将强化 到 主页
     
     {"HeroBloodRitualUIPanel","HeroUIPanel"},-- --返回：血祭页面 到 首页 
     {"SelectRitualHeroUIPanel","HeroBloodRitualUIPanel"},----- 返回 选择血祭武将 到 血祭页面
     {"SelectMaterialRitualHeroUIPanel","HeroBloodRitualUIPanel"},----- 返回 选择材料武将 到 血祭页面
     {"HeroExtendsUIPanel","HomePanel"}, --返回：传承页面 到 首页 
     {"HeroExtendsUIPanel","HeroUIPanel"}, --返回：传承页面 到 武将页面
     {"SelectExtendsHeroUIPanel","HeroExtendsUIPanel"},-- 返回 选择传承武将 到 传承页面
     {"SelectAfferentHeroUIPanel","HeroExtendsUIPanel"}, --返回：选择被传承武将到 传承页面 
     

     {"GroupRankUIPanel","RankUIPanel"},  --个人区间排名到主区间排名
     {"TotalRankUIPanel","RankUIPanel"},  --总排名到主区间排名
     {"ContestRankUIPanel","ContestMainUIPanel"},--擂台赛排名到比赛界面

     {"TheCountryWarSignUpUIPanel","TheCountryWarFightUIPanel"},--报名界面回到国战界面
     {"TheCountryWarFightUIPanel","HomePanel"},--国战到主页
     {"FightPanel","TheCountryWarFightUIPanel"},
     {"RepairUIPanel","HomePanel"} ,
     {"RepairRoomUIPanel","RepairUIPanel"},
     {"SelectGodHeroUIPanel","RepairUIPanel"},
     {"GodUIPanel","SelectGodHeroUIPanel"},
     {"FightPanel","RepairRoomUIPanel"},
     {"FightPanel","RepairUIPanel"},
     {"FightPanel","ContestMainUIPanel"},--战斗跳转到擂台赛
     {"EquimentUpgradePreUIPanel","EquimentUpdatePreUIPanel"},
     {"EquimentConcisionUIPanel","EquipmentPanel"},
     {"SelectionOfGodUIPanel","CampaignEliteUIPanel"},

     {"ArtifactForgingUIPanel","CampaignEliteUIPanel"},

    {"ZhuLingUIPanel","ArtifactForgingUIPanel"},
    {"ZhuLingUIPanel","SelectionOfGodUIPanel"},
    {"ZhuLingUIPanel","EquipmentPanel"},
    {"ZhuLingUIPanel","HomePanel"},
    {"FactionUIPanel","HomePanel"},

    {"HeroSoulUIPanel","HomePanel"},--武魂界面到首页
    {"HeroSoulOutPutUIPanel","HomePanel"},--炼魂界面到首页
    {"HeroSoulBagUIPanel","HomePanel"},--武魂背包到首页
    {"SelectHeroSoulUIPanel","HeroSoulUIPanel"},
}


--是否包含在某路径集中
local function isInPath(sourcePanelName,targetPanelName,paths)
    for i=1,#paths do
        if(paths[i][1] == sourcePanelName and paths[i][2] == targetPanelName ) then
            return true
        end
    end
    return false
end



--跳转
--增加过滤器不走正常跳转流程，不进行路径判断
function LayerManager.jump(sourcePanelName,targetPanelName,pPara,isFilterJump)
    if targetPanelName == sourcePanelName then--如果是自己跳转到自己，即刷新，则不检测路径
        isFilterJump = true
    end
    NotificationManager.refreshMenuNotification()
	--增加跳转过滤器
	local filter = JumpFilter_checkJumpFilter(sourcePanelName,targetPanelName)
	if filter then
		return 
	end
	
	local para = pPara
    --增加页面来源参数
    
    if type(para) == "table" then
        local para = para or {}
        para.from = sourcePanelName
    end
    
    cclog(sourcePanelName.."->"..targetPanelName)
    
    --如果无参数，则增加来源参数
    if not para then para = {from = sourcePanelName} end
    
    --如果参数不是table，则应该报错
    --TODO把参数包装一次，或将from参数，做为第二个构造参数，传给即将显示的页面
    if not isFilterJump then
		--检测是否在jumpPath中有记录
		if not isInPath(sourcePanelName,targetPanelName,jumpPath) then 
			Tips("jump not path ->"..sourcePanelName.." to "..targetPanelName) 
			ccloge("jump not path ->"..sourcePanelName.." to "..targetPanelName) 
		return end
	else 
		cclog("jump for filterJump->"..sourcePanelName.." to "..targetPanelName)
	end
    
    --显示新页面
    local function showNewPanel()
        --清理缓存资源
        CCSpriteFrameCache:sharedSpriteFrameCache():removeUnusedSpriteFrames()
        CCTextureCache:sharedTextureCache():removeUnusedTextures()
        --CacheManager.purge()
        
        require(targetPanelName)
        local activePanelControl = loadstring("return "..targetPanelName..":New()")()
        if not activePanelControl then cclog(targetPanelName.." New() Failed") return end
        local activePanel = activePanelControl:Create(para)
        if not activePanel.layer then cclog(targetPanelName.." Create() return a nil layer") return end
        
        activePanelControl:Show()
    	
    	mMainScene:addChild(activePanel.layer)
        
        --跳转成功后，才记录当前页面
        mActivePanelControl = activePanelControl
        mActivePanel = activePanel
    	mActivePanelName = targetPanelName
        mPara = para
        
--        mActivePanelControl.panel.layer:setScale(0.5)
--        --mActivePanelControl.panel.layer:setOpacity(0)
--        local inAction = CCSpawn:createWithTwoActions(CCFadeIn:create(0.2),CCScaleTo:create(0.2,1.0))
--        
--        mActivePanelControl.panel.layer:runAction(
--            CCSequence:createWithTwoActions(inAction,CCCallFunc:create(function() end))
--        )
        
        --判断是否要显示新手引导，如有需要，则显示
        UserGuideManager.showUserGuide(mMainScene,mActivePanelName,mActivePanel,mActivePanelControl,DeepCopy(para))
    StarterGuide.enter(mMainScene,mActivePanelName,mActivePanel,mActivePanelControl)
    end
    
    --旧页面清理
    local function releaseOldPanel()
        mActivePanelControl:Hide()
    	mActivePanelControl:Release()
    	mActivePanelControl = nil
    	mActivePanel = nil
    end
    
	if mActivePanelControl then
--        local outAction = CCSpawn:createWithTwoActions(CCFadeOut:create(0.2),CCScaleTo:create(0.2,0.5))
--        mActivePanelControl.panel.layer:runAction(
--            CCSequence:createWithTwoActions(outAction,CCCallFunc:create(function() releaseOldPanel() showNewPanel() end))
--        )
        releaseOldPanel() showNewPanel()
    else
        showNewPanel()
	end

end

--后退
function LayerManager.back(sourcePanelName,targetPanelName,para)
    if type(para) == "table" then
        local para = para or {}
        para.from = sourcePanelName
    end

	--检测是否在backPath中有记录
    if not isInPath(sourcePanelName,targetPanelName,backPath) then 
        Tips("back not path ->"..sourcePanelName.." to "..targetPanelName) 
        cclog("back not path ->"..sourcePanelName.." to "..targetPanelName) 
        return 
    end

	if mActivePanelControl then
		mActivePanelControl:Hide()
		mActivePanelControl:Release()
		mActivePanelControl = nil
		mActivePanel = nil
	end
    require(targetPanelName)
    local activePanelControl = loadstring("return "..targetPanelName..":New()")()
    if not activePanelControl then cclog(targetPanelName.." New() Failed") return end
    local activePanel = activePanelControl:Create(para)
    if not activePanel.layer then cclog(targetPanelName.." Create() return a nil layer") return end
    
    activePanelControl:Show()
	
	mMainScene:addChild(activePanel.layer)
    
    --跳转成功后，才记录当前页面
    mActivePanelControl = activePanelControl
    mActivePanel = activePanel
	mActivePanelName = targetPanelName
    mPara = para
    StarterGuide.enter(mMainScene,mActivePanelName,mActivePanel,mActivePanelControl)
end

local function createPanelSafely(name, para)
    if not name or name == "" then
        return nil, nil, "empty panel name"
    end
    if type(para) ~= "table" then
        para = {from = "HomePanel"}
    end
    local okReq, errReq = pcall(require, name)
    if not okReq then
        return nil, nil, errReq
    end
    local okNew, control = pcall(function()
        local loader = loadstring("return "..name..":New()")
        if not loader then error("New() not found: "..name) end
        return loader()
    end)
    if not okNew or not control then
        return nil, nil, okNew and ("New() returned nil: "..name) or control
    end
    local okCreate, panel = pcall(function()
        return control:Create(para)
    end)
    if not okCreate then
        pcall(function() control:Release() end)
        return nil, nil, panel
    end
    if not panel or not panel.layer then
        pcall(function() control:Release() end)
        return nil, nil, "Create() returned nil layer: "..name
    end
    return control, panel, nil
end

local function destroyActivePanel()
    if mActivePanelControl then
        pcall(function() mActivePanelControl:Hide() end)
        pcall(function() mActivePanelControl:Release() end)
        mActivePanelControl = nil
        mActivePanel = nil
    end
end

--刷新当前页面
--forceRecover: 超时/重新同步后的强制恢复；战斗页也会离开并回到首页
function LayerManager.refreshCurrentPanel(forceRecover)
    cclog("\n\n\nLayerManager.refreshCurrentPanel() force="..tostring(forceRecover))
    
    --更新音乐状态,主要是为了处理ios锁屏导致网络中断，然后重连成功，音乐被恢复的问题
    if isNotPlaySound() then
        StopBGMusic()
    end
    
    --例外情况
    --1.当前页面是战斗页，不刷新
    if not forceRecover and LayerManager.IsLayerActive("FightPanel") then
        return false
    end
    -- 2.当前页面是Boss战斗页，不刷新
    if not forceRecover and LayerManager.IsLayerActive("DevilFightPanel") then
        return false
    end
    if not mMainScene then
        cclog("refreshCurrentPanel: main scene not ready")
        return false
    end

    local targetName = mActivePanelName
    local targetPara = mPara
    if forceRecover and (targetName == "FightPanel" or targetName == "DevilFightPanel" or not targetName) then
        targetName = "HomePanel"
        targetPara = {from = "HomePanel"}
    end

    -- 先创建新页面，成功后再释放旧页面，避免创建失败时留下空白界面
    local newControl, newPanel, err = createPanelSafely(targetName, targetPara)
    if not newControl and targetName ~= "HomePanel" then
        cclog("refreshCurrentPanel failed for "..tostring(targetName)..": "..tostring(err)..", fallback HomePanel")
        targetName = "HomePanel"
        targetPara = {from = "HomePanel"}
        newControl, newPanel, err = createPanelSafely(targetName, targetPara)
    end
    if not newControl then
        cclog("refreshCurrentPanel failed: "..tostring(err))
        -- 保留旧页面，不把界面清空
        return false
    end

    destroyActivePanel()
    mActivePanelControl = newControl
    mActivePanel = newPanel
    mActivePanelName = targetName
    mPara = targetPara
    mActivePanelControl:Show()
    mMainScene:addChild(mActivePanel.layer)

    --主面板已重建，清除旧的二级详情页标记，避免旧回调误触发
    if DataManager and DataManager.savePanelName then
        pcall(DataManager.savePanelName, "")
    end

    --判断是否要显示新手引导，如有需要，则显示
    pcall(function()
        UserGuideManager.showUserGuide(mMainScene,mActivePanelName,mActivePanel,mActivePanelControl,DeepCopy(mPara))
    end)
    pcall(function()
        StarterGuide.enter(mMainScene,mActivePanelName,mActivePanel,mActivePanelControl)
    end)
    return true
end

local function jumpToEdit()
    require("UIEditor")
    UIEditor(mActivePanelName)
end

local function showEditButton()
    mMainScene:addChild(createMenuItem("btn_2.png", "btn_1.png",450,700,jumpToEdit))
    local edit = CreateLabel("编辑",nil,20,ccc3(255,0,0))
    edit:setPosition(450,700)
    mMainScene:addChild(edit)
end

--初始化
function LayerManager.Init(scene)
	mMainScene = scene
    --初始化新手引导
    UserGuideManager.init()
    StarterGuide.reset()
end


--跳到活动公告
function LayerManager.SkipLayerToPromotion(net)
	promotion_panel(mMainScene,net)
end


--返回页面是否活跃
--参数：panelName 当前游戏状态
--返回：false-不活跃 true-活跃
function LayerManager.IsLayerActive(panelName)
	return mActivePanelName == panelName
end

--获取主场景
function LayerManager.getMainScene()
    return mMainScene
end

--获取当前活跃panel
function LayerManager.getIsLayerActivePanelControl()
    return mActivePanelControl
end

--set帮助层
function LayerManager.setWiderLayer(para)
    widerLayer = para
end

--get帮助层
function LayerManager.getWiderLayer()
    return widerLayer
end