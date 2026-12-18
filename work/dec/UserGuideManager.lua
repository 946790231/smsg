require("DataManager")

UserGuideManager = {}

--新手引导在执行到第step步时,且当前页面为gamepanel时，触发guidePanel
local guideSteps = {
    --上阵
    {step=1001,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel1_Welcome"},
    {step=1002,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel1_1_ClickGiftBox"},
    {step=1003,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel1_2_ClickLoginBox"},
    {step=1004,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel1_3_GetLoginGift"},
    {step=1005,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel1_3_CloseLoginBox"},
    {step=1006,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel1_4_OpenBag"},
    {step=1007,gamePanel="EquipmentPanel",guidePanel="UserGuideHeroOnlinePanel1_5_OpenHeroEgg"},
    {step=1008,gamePanel="EquipmentPanel",guidePanel="UserGuideHeroOnlinePanel1_6_BackHome"},
    {step=1009,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition"},
    {step=1010,gamePanel="HomePanel",guidePanel="UserGuideHeroOnlinePanel3_ClickBigCard"},
    {step=1011,gamePanel="ReplaceHeroUIPanel",guidePanel="UserGuideHeroOnlinePanel4_SelectHero"},
    
    --出征
    {step=2001,gamePanel="HomePanel",guidePanel="UserGuideCampaignPanel1_OpenMap"},
    {step=2002,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel_Add1_NpcChat"},
    {step=2003,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel_Fight_NpcChat1"},
    {step=2004,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel_Fight_NpcChat2"},
    {step=2005,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel_Fight_NpcChat3"},
    {step=2006,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel_Fight_NpcChat4"},
    {step=2007,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel_Add3_NpcChat"},
    {step=2008,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel2_SelectScene"},
    {step=2009,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel3_SelectTroops"},
    {step=2010,gamePanel="ChangeBattleArrayPanel",guidePanel="UserGuideCampaignPanel4_Add_NpcChat"},
    {step=2011,gamePanel="ChangeBattleArrayPanel",guidePanel="UserGuideCampaignPanel4_ChangeBattleArray"},
    {step=2012,gamePanel="ChangeBattleArrayPanel",guidePanel="UserGuideCampaignPanel5_GoFight"},
	{step=2013,gamePanel="CampaignUIPanel",guidePanel="UserGuideCampaignPanel7_BackHome"},

    --武将升级
	{step=3001,gamePanel="HomePanel",guidePanel="UserGuideHeroUpdatePanel1_UpdateHero"},
	{step=3002,gamePanel="SelectUpdateHeroUIPanel",guidePanel="UserGuideHeroUpdatePanel2_ClickHeroToUpdate"},
	{step=3003,gamePanel="SelectEngulfHeroPanel",guidePanel="UserGuideHeroUpdatePanel4_SelectCard"},
	{step=3004,gamePanel="SelectEngulfHeroPanel",guidePanel="UserGuideHeroUpdatePanel5_ClickSure"},
	{step=3005,gamePanel="HeroUpdatePerviewUIPanel",guidePanel="UserGuideHeroUpdatePanel6_StartHeroUpdate"},
	{step=3006,gamePanel="HeroUpdatePanel",guidePanel="UserGuideHeroUpdatePanel7_BackHome"},
    
    --任务领取
	{step=4001,gamePanel="HomePanel",guidePanel="UserGuideTaskPanel1_ScanTask"},
	{step=4002,gamePanel="TaskPanel",guidePanel="UserGuideTaskPanel2_GetTheAward"},
	{step=4003,gamePanel="TaskPanel",guidePanel="UserGuideTaskPanel3_BackHome"},
    
    --穿戴装备
	{step=5001,gamePanel="HomePanel",guidePanel="UserGuideHomePanel1_EquipmentOfHorses"},
    {step=5002,gamePanel="HomePanel",guidePanel="UserGuideHomePanel1_ADD_ClickEquipments"},
	{step=5003,gamePanel="ReplaceWeaponUIPanel",guidePanel="UserGuideHomePanel2_ClickHorse"},
	{step=5004,gamePanel="HomePanel",guidePanel="UserGuideHomePanel3_ClickHorseEquipment"},
    
    --装备强化
	{step=6001,gamePanel="HomePanel",guidePanel="UserGuideHomePanel5_ClickEquipment"},
	{step=6002,gamePanel="EquipmentPanel",guidePanel="UserGuideHomePanel6_ClickStrengthen"},
	{step=6003,gamePanel="EquimentUpdatePreUIPanel",guidePanel="UserGuideHomePanel7_StartStrengthen"},
	{step=6004,gamePanel="EquimentUpdatePreUIPanel",guidePanel="UserGuideHomePanel8_Finished"},
	{step=6005,gamePanel="CampaignUIPanel",guidePanel="UserGuideHomePanel9_Finished"},
	
	--用户等级功能提示
	{step=100001,gamePanel="CampaignUIPanel",guidePanel="NewPerformPopUIPanel"},
	{step=100002,gamePanel="CampaignEliteUIPanel",guidePanel="NewPerformPopUIPanel"},
	{step=100003,gamePanel="CampaignDuplicateUIPanel",guidePanel="NewPerformPopUIPanel"},
}


--引导步骤
function UserGuideManager.init()
    if Config.isOpenUserGuide then
        currentStep = (DataManager.getGuideStep() + 1)*1000+1
		cclog("currentStep------------------------------:"..currentStep)
		if currentStep>=2011 and currentStep<3001 then
			currentStep=3001
		elseif currentStep>=3005 and currentStep<3006 then
			currentStep=4001
		elseif currentStep>=4003 and currentStep<5001 then
			currentStep=5001
		elseif currentStep>=5003 and currentStep<6001 then
			currentStep=6001
		elseif currentStep>=6003 and currentStep<6005 then
			currentStep=7001
		end
    else
	    currentStep = 99999999
    end
    -- currentStep = 99999999
end

function UserGuideManager.isFirstEntryGame()
    return currentStep == 1001
end


function UserGuideManager.isFinish()
    return currentStep > guideSteps[#guideSteps-3].step

end

--按分段节点，保存已完成的步骤
function saveStepToServer()
    if currentStep == 1011 --完成武将上阵
        or (currentStep>=2011 and currentStep <= 2013) --完成出征	
        or (currentStep>=3005 and currentStep <= 3006) --完成武将升级
        or (currentStep>=4002 and currentStep <= 4003) --完成任务领取
        or  (currentStep>=5003 and currentStep <= 5004) --完成穿戴装备
        or (currentStep>=6003 and currentStep <= 6005) --完成装备强化
        then
        NetReq.User_saveGuideStep(math.floor(currentStep/1000))
   
	end
end

function UserGuideManager.increaseStep()
    saveStepToServer()
	
	if currentStep == 1011 then 
		currentStep = 2001
	elseif currentStep == 2013 then
		currentStep = 3001
	elseif currentStep == 3006 then
		currentStep = 4001
	elseif currentStep == 4003 then
		currentStep = 5001
	elseif currentStep == 5004 then
		currentStep = 6001
	elseif currentStep == 6005 then
		currentStep = 7001
	else
		currentStep = currentStep + 1
	end
	cclog("currentStep-------------------------:"..currentStep)
end

--是否需要显示用户等级功能引导
local function getUserLevelGuide(guide,panelName)
	if (guide.step == 100001 or guide.step == 100002 or guide.step == 100003 ) and guide.gamePanel == panelName then
		local _type = checkCurPerform()
		if Config.isShowNewPerform then
			if _type > 0 then
				Config.isShowNewPerform = false
				return guide
			end
		end
	end
end

--是否需要显示新手引导
local function getUserGuide(panelName)
    for i=1,#guideSteps do
        local guide = guideSteps[i] 
        if guide.step == currentStep and guide.gamePanel == panelName then
            return guide
        end
		local guide_level = getUserLevelGuide(guide,panelName)
		if guide_level then
			return guide
		end
    end
end

--显示新手引导
function UserGuideManager.showUserGuide(scene,panelName,gamePanel,gamePanelControl,para)
    local guide = getUserGuide(panelName)
    
    --断线重连后会刷新页面，如果当前页在断线前显示了引导页，则先隐藏该引导页
    if scene.user_guide_control and scene.user_guide_panel then
        scene.user_guide_control:Hide()
        scene.user_guide_control:Release()
    end
    
    if guide then
        require(guide.guidePanel)
        local control = loadstring("return "..guide.guidePanel..":New()")()
        if not control then cclog(guide.guidePanel.." New() Failed") return end
        local panel = control:Create({panelName=panelName,gamePanel=gamePanel,gamePanelControl=gamePanelControl,resPara=para})
        if not panel.layer then cclog(guide.guidePanel.." Create() return a nil layer") return end
        
        control:Show()
    	scene:addChild(panel.layer,1024)
        scene.user_guide_panel = panel
        scene.user_guide_control = control
    end
end
