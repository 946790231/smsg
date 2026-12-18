require("UserGuideHelper")

--新手引导，开始吞噬
UserGuideHomePanel6_StartStrengthen = {
    
}

function UserGuideHomePanel6_StartStrengthen:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel6_StartStrengthen:Create(para)
    cclog("UserGuideHomePanel6_StartStrengthen:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    local resPara = para
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local function goToNextStep()
        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
		
		gamePanelControl:StartUpgrade()
        
        PerformWithDelay(gamePanel.layer,1, function() LayerManager.refreshCurrentPanel() end)
        
    end

    local para = {
        x=240,
        y=220,
        px=260,
        py=180,
        frameName="frame188_72",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel6_StartStrengthen},goToNextStep)
    layer:addChild(npcPanel.layer)
	npcPanel.layer:setPosition(0,-230)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel6_StartStrengthen:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel6_StartStrengthen:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel6_StartStrengthen:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
