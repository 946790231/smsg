require("UserGuideHelper")

--新手引导，点击吞噬按钮
UserGuideHeroUpdatePanel3_ClickButtonToSelect = {

}

function UserGuideHeroUpdatePanel3_ClickButtonToSelect:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroUpdatePanel3_ClickButtonToSelect:Create(para)
    cclog("UserGuideHeroUpdatePanel3_ClickButtonToSelect:Create()")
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

        HeroUpdatePanel_jumpToSelectEngulfHeroPanel()
    end

    local para = {
        x=240,
        y=245,
        px=260,
        py=220,
        frameName="frame188_72",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local mask = UserGuideHelper.CreateMask(125,213,230,63)
    layer:addChild(mask)
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroUpdatePanel3_ClickButtonToSelect})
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
function UserGuideHeroUpdatePanel3_ClickButtonToSelect:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroUpdatePanel3_ClickButtonToSelect:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroUpdatePanel3_ClickButtonToSelect:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
