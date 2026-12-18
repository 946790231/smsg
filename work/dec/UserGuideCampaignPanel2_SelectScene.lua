require("UserGuideHelper")

--新手引导，出征
UserGuideCampaignPanel2_SelectScene = {

}

function UserGuideCampaignPanel2_SelectScene:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel2_SelectScene:Create(para)
    cclog("UserGuideCampaignPanel2_SelectScene:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local function goToNextStep()
        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
        
        --模拟点击了第一个场景
        LayerManager.jump("HomePanel","CampaignUIPanel",{sceneId=DataManager.getSceneId(DataManager.getForcesIdMax())})
        
    end
    
    local para = {
        x=200,
        y=150,
        px=293,
        py=215,
        frameName="frame85_85",
        pointerDeraction="top",
        callback=goToNextStep
    }
    local mask = UserGuideHelper.CreateMask(159,115,76,78)
    layer:addChild(mask)
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel2_SelectScene})
    layer:addChild(npcPanel.layer)
    npcPanel.layer:setPosition(0,100)
    
    local function onTouch(e,x,y)
        if e == "ended" then

        end
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideCampaignPanel2_SelectScene:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel2_SelectScene:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel2_SelectScene:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
