--出征 looming

require("RechargePopUI")
require("CampaignTroopUIPanel")
require("CampaignEliteTroopUIPanel")
require("CampaignHelper")
require("CampaignMap")
require("NewPerformPopUIPanel")
require("FightDemoPanel")

CampaignUIPanel = {
panel,
campaignTroopUIPanelBuilder,
mapLayer,
mapPanel,
}

function CampaignUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
 
function CampaignUIPanel:Create(para)
    local p_name = "CampaignUI"
    local panel = Panel:New()
    self.panel = panel
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    LayerManager.lastCampaignPanelName = "CampaignUIPanel"
    local function showBackButton()
        self.panel.button_elite_btn:setVisible(false)
        self.panel.button_elite:setVisible(false)
        self.panel.button_activity_btn:setVisible(false)
        self.panel.button_activity:setVisible(false)
        
        self.panel.button_back_btn:setVisible(true)
        self.panel.button_back:setVisible(true)
        
        self.mapPanel.onTurnBackground()
        self.panel.title_txt:setVisible(true)
        self.panel.title_txt_img:setVisible(false)
        if self.help_btn then
            self.help_btn:setVisible(false)
        end

    end
    
    local function hideBackButton()
        self.panel.button_elite_btn:setVisible(true)
        self.panel.button_elite:setVisible(true)
        self.panel.button_activity_btn:setVisible(true)
        self.panel.button_activity:setVisible(true)
        
        self.panel.button_back_btn:setVisible(false)
        self.panel.button_back:setVisible(false)
        
        if self.campaignTroopUIPanelBuilder then
            self.campaignTroopUIPanelBuilder:Hide()
            self.campaignTroopUIPanelBuilder:Release()
            self.campaignTroopUIPanelBuilder = nil
        end

        if self.help_btn then
            self.help_btn:setVisible(true)
        end
        
        self.mapPanel.onTurnForwardground()
        self.panel.title_txt:setVisible(false)
        self.panel.title_txt_img:setVisible(true)
    end
    
	local function ChangeCenter(targetPanelName)        
        if targetPanelName == "CampaignActivityUIPanel" and DataManager.getUserInfo().level < Config.activity_min_level then
            Tips(Config.activity_min_level.."级后才能参与活动副本")
            return
        end
		if targetPanelName == "CampaignEliteUIPanel" and DataManager.getUserInfo().level < Config.elite_min_level then
            Tips(Config.elite_min_level.."级后才能参与剧情副本")
            return
        end
		LayerManager.jump("CampaignUIPanel",targetPanelName)
       
    end
	
	 --把普通副本的最后一个关卡打完后，如果剧情副本没有完成，弹出提示，引导进入精英副本。此提示，对于每张普通副本地图
    local function CampaignUIPanel_ShowDialogToGoToElite()
        function CampaignUIPanel_jump_to_elite_callBack(buttonOrder)
            if buttonOrder==1 then --确定
                if DataManager.getUserInfo().level < Config.elite_min_level then
                    Tips(Config.elite_min_level.."级后才能参与剧情副本")
                    return
                else
                    LayerManager.jump("CampaignUIPanel","CampaignEliteUIPanel")
                end
             end        
        end
        local currentTime = os.date("*t")
        local currentDay = currentTime.day
        local tipDay = ConfigManager.getLocalValueByKey("first_tip_day")
        if currentDay ~= tipDay then
            ConfigManager.saveLocal("first_tip_day",currentDay)
            DialogPanel.ShowMsg("主公，完成当前地图所有剧情后将开启新训练地图！", 2, CampaignUIPanel_jump_to_elite_callBack,"dialog/dialog_goto_pic.png",nil,"dialog/new_perform_img.png")
        end 
       
    end
	
    local function showCampaignTroopUIPanel(sceneId,isOpenNewForce)
        if self.campaignTroopUIPanelBuilder then return end
		local panelBuilder = CampaignTroopUIPanel:New()
		
        showBackButton()
        local scene = DataManager.getSceneById(sceneId)
        self.panel.title_txt:setString(scene.sceneName)
        local campaignTroopUIPanel = panelBuilder:Create({sceneId=sceneId,isOpenNewForce=isOpenNewForce})
        panelBuilder:Show()
        layer:addChild(campaignTroopUIPanel.layer,10)
        self.campaignTroopUIPanelBuilder = panelBuilder
		--判断是否打通整个图
		if DataManager.isFinishLastForce() and DataManager.getEliteTipsStatus() then
            DataManager.saveEliteTipsStatus(false)
			CampaignUIPanel_ShowDialogToGoToElite()     
		end
    end

    self.panel.button_elite_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"button_elite_btn_elite") ChangeCenter("CampaignEliteUIPanel") end)
    self.panel.button_activity_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"CampaignActivityUIPanel") ChangeCenter("CampaignActivityUIPanel") end)
    self.panel.button_back_btn.item:registerScriptTapHandler(hideBackButton)


    


    --训练地图最后一个怪物被打掉之后，当用户滑动地图，想进第下一张地图时，提示要先打完剧情副本
    local function CampaignUIPanel_itemClickCallback(sceneId)
        showCampaignTroopUIPanel(sceneId)
    end
    
    local currentMapId = DataManager.getNormalMapIdFromSceneId(para and para.sceneId)
    local mapList = DataManager.getNormalMapList()
    
    local campaignMap = CampaignMap:New()
    
    local mapPanel = campaignMap:createNormalMap(mapList,currentMapId,CampaignUIPanel_itemClickCallback)
    self.mapPanel = mapPanel
    self.mapLayer = mapPanel.layer
    layer:addChild(self.mapLayer)
    self.mapLayer:setPosition(0,0)

     --帮助
    local help_btn =  WidgetHelper.createRaiders(5,55,140)
    self.panel.layer:addChild(help_btn)
    self.help_btn = help_btn

    --在最后一张地图上，尝试显示更多地图时的回调
    campaignMap:setOnMoveNextInLastMapClickCallback(function()
       if DataManager.isFinishLastForce() then
            cclog("OOOOOOOOOOOOOOOOOOOOO")
            CampaignUIPanel_ShowDialogToGoToElite()
       end
    end)
    
    --显示章节动画
    CampaignHelper.showChapterAnim(mapList[#mapList].id)

	if para and para.sceneId then
		showCampaignTroopUIPanel(para.sceneId,para.isOpenNewForce)
	end

  
	
    return self.panel
end

--退出
function CampaignUIPanel:Release()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
end

--隐藏
function CampaignUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function CampaignUIPanel:Show()
	self.panel.layer:setVisible(true)
end
	
