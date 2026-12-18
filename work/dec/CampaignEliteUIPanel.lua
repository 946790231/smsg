--出征 looming

require("CampaignDuplicateUIPanel")
require("NewPerformPopUIPanel")
require("CampaignHelper")
require("CampaignMap")
require("CampaignEliteTroopUIPanel")
require("CampaignEliteBabelUIPanel")
require("CampaignGodUIPanel")

CampaignEliteUIPanel = {
panel,
campaignEliteTroopUIPanelBuilder,
campaignTroopUIPanelBuilder,
mapLayer,
mapPanel,
}
local current_panel
function CampaignEliteUIPanel_isEliteTroop()
	if current_panel then
		if current_panel == "CampaignEliteTroopUIPanel" then
			return true
		end
	end
	return false
end
function CampaignEliteUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
 
function CampaignEliteUIPanel:Create(para)
    local p_name = "CampaignEliteUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
	
	LayerManager.lastCampaignPanelName = "CampaignEliteUIPanel"
	local button_restore
	local restore_value
	current_panel = nil 
    function showBackButton()
        self.panel.button_elite_btn:setVisible(false)
        self.panel.button_elite:setVisible(false)
        self.panel.button_activity_btn:setVisible(false)
        self.panel.button_activity:setVisible(false)
        
        self.panel.button_back_btn:setVisible(true)
        self.panel.button_back:setVisible(true)
        
        self.mapPanel.onTurnBackground()
        self.panel.title_txt:setVisible(true)
        self.panel.title_txt_img:setVisible(false)
    end
	
	function CampaignEliteUIPanel_clickBabelBtn()
		LayerManager.jump("CampaignEliteUIPanel","CampaignEliteBabelUIPanel",{isOpenNewForce=false}) 
		BtnSoundEffect()
	end
	
    function hideBackButton()
        self.panel.button_elite_btn:setVisible(true)
        self.panel.button_elite:setVisible(true)
        self.panel.button_activity_btn:setVisible(true)
        self.panel.button_activity:setVisible(true)
		
        self.panel.button_back_btn:setVisible(false)
        self.panel.button_back:setVisible(false)
        current_panel = nil   
        if self.campaignEliteTroopUIPanelBuilder then
            self.campaignEliteTroopUIPanelBuilder:Hide()
            self.campaignEliteTroopUIPanelBuilder:Release()
            self.campaignEliteTroopUIPanelBuilder = nil    
		end
        if self.campaignTroopUIPanelBuilder then
            self.campaignTroopUIPanelBuilder:Hide()
            self.campaignTroopUIPanelBuilder:Release()
            self.campaignTroopUIPanelBuilder = nil
        end
        self.mapPanel.onTurnForwardground()
        self.panel.title_txt:setVisible(false)
        self.panel.title_txt_img:setVisible(true)

		showPanelResetButton(true)
    end
    
	function CampaignEliteUIPanel_restoreCallback(msgObj)
		self:hideWaiting()
		local rc = msgObj.rc
        if rc == 1000 then
			-- 重置数据
			if self.mapPanel then
				DataManager.ResetCurrentEliteMap(self.mapPanel.getCurrentMapId())
                self.mapPanel.onResetForceAttackTimes(self.mapPanel.getCurrentMapId())
			end
            --更新重置次数
		    DataManager.refreshResetForcesTimes()
			showPanelResetButton(true)
        else
            Tips("重置失败！")
        end
	
	end
	
	function showPanelResetButton(show_value)
		if show_value then
			local restore_times =  DataManager.getResetForcesTimes()
			self.panel.button_restore_btn:setVisible(true)
			self.panel.restore_value:setVisible(true)
			self.panel.restore_value:setString("重置x"..restore_times)
		else
			self.panel.button_restore_btn:setVisible(false)
			self.panel.restore_value:setVisible(false)
		end
	end
    
    function addLayerToCuurentLayer()
        UIUtils.addCoverToShieldTouchEvent(self.panel.layer)
    end
	
    function showcampaignEliteTroopUIPanel(sceneId,isOpenNewForce)
        current_panel = "CampaignEliteTroopUIPanel"
		showBackButton()
		if self.campaignEliteTroopUIPanelBuilder then return end
		showPanelResetButton(false)
        local panelBuilder = CampaignEliteTroopUIPanel:New()
        local campaignEliteTroopUIPanel = panelBuilder:Create({sceneId=sceneId,isOpenNewForce=isOpenNewForce,refreshFunc=addLayerToCuurentLayer})
        panelBuilder:Show()
        layer:addChild(campaignEliteTroopUIPanel.layer,10)

        self.campaignEliteTroopUIPanelBuilder = panelBuilder
        
        local scene = DataManager.getSceneById(sceneId)
        self.panel.title_txt:setString(scene.sceneName)
    end
    
	local function ChangeCenter(targetPanelName)        
        if targetPanelName == "CampaignActivityUIPanel" and DataManager.getUserInfo().level < Config.activity_min_level then
            Tips(Config.activity_min_level.."级后才能参与活动副本")
            return
        end
        LayerManager.jump("CampaignEliteUIPanel",targetPanelName)
    end
	
	local function CampaignEliteUIPanel_itemClickCallback(sceneId)
        showcampaignEliteTroopUIPanel(sceneId)
    end
	
    local currentMapId = DataManager.getEliteMapIdFromSceneId(para and para.sceneId)
    local mapList = DataManager.getEliteMapList()
    
	--根据参数，定位到指定地图
	if para.currentMapIdToShow then
		currentMapId = para.currentMapIdToShow
	end
    
    local campaignMap = CampaignMap:New()
    self.campaignMap = campaignMap
	local mapPanel = campaignMap:createEliteMap(mapList,currentMapId,CampaignEliteUIPanel_itemClickCallback)

    self.mapPanel = mapPanel
    self.mapLayer = mapPanel.layer

    layer:addChild(self.mapLayer)
    self.mapLayer:setPosition(0,0)
    
    --跳转到boss战入口界面
    local function jumpToCampaignBossRoomEntryUIPanel()
        local bossList =  DataManager.getBossListData()
        local bossData = DataManager.getBossListDataByMapID(self.campaignMap.currentMapId)
        if not bossList or not bossData then return end
        if #bossList == 0 then return end
        local remainTime = bossData.cd - DataManager.getServerSystemTimeNow()
        if bossData.times == 4 then Tips("次数已用完") return  end --次数等于4的时候不进入boss站
        if bossData.cd == 0 or remainTime<=0 then
            LayerManager.jump("CampaignEliteUIPanel","CampaignBossRoomEntryUIPanel",{currentMapIdToShow=self.mapPanel.getCurrentMapId()})
        else
            local function QuickCooldown_dialog_callback(buttonOrder)
                if buttonOrder == 1 then
                    self:showWaiting()
                    NetReq.Boss_resetCooldown(self.mapPanel.getCurrentMapId())--付费加速冷却
                end
            end
        
            --付费加速冷却
            DialogPanel.ShowMsg("重置冷却时间，需要花费50元宝", 2, QuickCooldown_dialog_callback)
        end
    end
    
    --点击boss后的回调
    campaignMap:setOnBossClickCallback(jumpToCampaignBossRoomEntryUIPanel)
    
    --boss重置冷却时间回调
    function CampaignEliteUIPanel_boss_resetCooldownRq_callback(rc)
        self:hideWaiting()
        if rc == 1000 then
            Tips("重置冷却时间成功！")
        elseif rc == 9011 then
            Tips("元宝不足")
        elseif rc == 9010 then
            Tips("现在不在CD中") 
        elseif rc == 9004 then
            Tips("封魔次数已经用完")        
        else
            Tips("重置冷却时间失败 rc="..rc)
        end
    end
    
    --更新boss信息
    function CampaignEliteUIPanel_boss_pushUserBoss_callback()
        cclog("CampaignEliteUIPanel_boss_pushUserBoss_callback")
        campaignMap:updateBoss()
    end
	
	campaignMap:setOnBabelClickCallback(function() CampaignEliteUIPanel_clickBabelBtn() end)

	
	--重置副本对话框回调
    function ResetEliteOK(buttonOrder)
    	if buttonOrder==1 then --确定
			if not self.mapPanel then
				return
			end 
			local map_Data = DataManager.getEliteMap(self.mapPanel.getCurrentMapId())
			local sceneList = map_Data.sceneList
			local temp_sceneList = {}
			for i=1, #sceneList do
				local scene = sceneList[i]
				table.insert(temp_sceneList,scene.sceneId)	
			end
			self:showWaiting() 
			NetReq.ResetForcesTimes(temp_sceneList)
        end
    end
    
    --体力恢复二次确认框
    function CampaignEliteUIPanel_ResetBtn()	
		local restore_times =  DataManager.getResetForcesTimes()
		if restore_times > 0 then
			DialogPanel.ShowMsg("重置副本需要".."200".."元宝", 2, ResetEliteOK)
		else
			Tips("重置数已经用完！")
		end
    end
	

	self.panel.button_elite_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"button_elite_btn")
        ChangeCenter("CampaignUIPanel")     end)
    self.panel.button_activity_btn.item:registerScriptTapHandler(function()  UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"CampaignActivityUIPanel")
        ChangeCenter("CampaignActivityUIPanel")     end)
    self.panel.button_back_btn.item:registerScriptTapHandler(hideBackButton)
	self.panel.button_restore_btn.item:registerScriptTapHandler(CampaignEliteUIPanel_ResetBtn)
	self.panel.layer:reorderChild(self.panel.button_restore_btn,1)
	self.panel.layer:reorderChild(self.panel.restore_value,1)
	
	showPanelResetButton(true)

    if para and para.sceneId then
        showcampaignEliteTroopUIPanel(para.sceneId,para.isOpenNewForce)
	end

	--把剧情副本的某张地图打完后，如果没有进一步的关卡可打，弹出提示，引导进入普通副本。此提示，对于每张剧情副本地图，只出现一次
    local isShowedDialogToElite = ConfigManager.getLocalValueByKey(ConfigManager.KEY_is_dialog_to_elite_showed.."_"..mapList[#mapList].id) == 1
	if not isShowedDialogToElite and not DataManager.canGoOnInEliteScene() then
        ConfigManager.saveLocal(ConfigManager.KEY_is_dialog_to_elite_showed.."_"..mapList[#mapList].id,1)
        
        function CampaignEliteUIPanel_jump_to_nomal_callBack(buttonOrder)
            if buttonOrder==1 then --确定
        		ChangeCenter("CampaignUIPanel")
             end  
        end
        DialogPanel.ShowMsg("主公，已完成当前地图所有剧情,新训练地图已开启！", 2, CampaignEliteUIPanel_jump_to_nomal_callBack,"dialog/dialog_goto_pic.png")
    end
    
    --如果无boss信息，则发送网络请求
    if not DataManager.getBossListData() then
        self:showWaiting("读取BOSS信息")
        NetReq.Boss_getUserBoss()
    end
    
    
    --回调，隐藏boss
    function CampaignEliteUIPanel_Boss_pushDisappear_callback()
		if self.panel then
			campaignMap:removeBoss()
		end
    end
    
    --回调，获取到boss信息
    function CampaignEliteUIPanel_Boss_getUserBossRq_callback()
        self:hideWaiting()
        local boss = DataManager.getBossListData()
        if boss and #boss ~= 0 then 
            campaignMap:createBoss()
            campaignMap:setOnBossClickCallback(jumpToCampaignBossRoomEntryUIPanel)
        end
    end

    -- 回调 点击炼炉器
    function CampaignEliteUIPanel_clickSmelthingFurnace()
         if DataManager.getUserLevel() >= Config.SmelthingFurnace_level then
            LayerManager.jump("CampaignEliteUIPanel","SelectionOfGodUIPanel",{currentMapId = currentMapId})
         else
            Tips("主公，"..Config.SmelthingFurnace_level.."级才可使用炼器炉！")
         end
    end

    --添加炼炉器
    function CampaignEliteUIPanel_createSmeltingFurnace()
        campaignMap:createSmeltingFurnace()
        campaignMap:setOnsmelthingFurnaceIconClick(CampaignEliteUIPanel_clickSmelthingFurnace)
    end
    CampaignEliteUIPanel_createSmeltingFurnace()

    --显示挑战器灵页面
    function CampaignEliteUIPanel_showPKSmelthingPanel(godSceneId,uhid)
        showBackButton()
        if self.campaignTroopUIPanelBuilder then return end
        showPanelResetButton(false)
        local panelBuilder = CampaignGodUIPanel:New()
        local campaignTroopUIPanel = panelBuilder:Create({uhid = uhid,sceneId=godSceneId,isOpenNewForce=isOpenNewForce,isGodMonster=true})
        panelBuilder:Show()
        layer:addChild(campaignTroopUIPanel.layer,10)
        self.campaignTroopUIPanelBuilder = panelBuilder
        local scene = DataManager.getSceneById(godSceneId)
        self.panel.title_txt:setString(scene.sceneName)
    end

    if para and para.godSceneId and para.uhid then
        CampaignEliteUIPanel_showPKSmelthingPanel(para.godSceneId,para.uhid)
    end

	--新手引导
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step7)
    return self.panel
end

--退出
function CampaignEliteUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function CampaignEliteUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.campaignMap:endTick()
end

--显示
function CampaignEliteUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.campaignMap:startTick()
end

function CampaignEliteUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignEliteUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end