require("UserGuideHelper")

--新手引导，装备马匹
UserGuideCampaignPanel_Fight_NpcChat3 = {

}

function UserGuideCampaignPanel_Fight_NpcChat3:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel_Fight_NpcChat3:Create(para)
    cclog("UserGuideCampaignPanel_Fight_NpcChat3:Create()")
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
        LayerManager.jump("CampaignUIPanel","CampaignUIPanel")  
    end

  
   local para = {
        x=-100,
        y=-100,
        px=-100,
        py=-100,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    -- local mask = UserGuideHelper.CreateMask(0,0,0,0)
    -- layer:addChild(mask)
    local bg = CreateCCSprite("userguide/main_bg.png")
    bg:setPosition(240,400)
    layer:addChild(bg)

    local fight_img = CreateCCSprite("userguide/fight3.png")
    fight_img:setPosition(240,400)
    layer:addChild(fight_img)
    
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel_Fight_NpcChat3},goToNextStep,true)
    layer:addChild(npcPanel.layer)
    npcPanel.layer:setPosition(0,200)
    
    local function onTouch(e,x,y)
        goToNextStep()
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideCampaignPanel_Fight_NpcChat3:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel_Fight_NpcChat3:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel_Fight_NpcChat3:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
