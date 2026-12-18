require("UserGuideHelper")

--新手引导，开始吞噬
UserGuideHeroUpdatePanel6_StartHeroUpdate = {

}

function UserGuideHeroUpdatePanel6_StartHeroUpdate:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroUpdatePanel6_StartHeroUpdate:Create(para)
    cclog("UserGuideHeroUpdatePanel6_StartHeroUpdate:Create()")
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
		
		HeroUpdatePerviewUIPanel_DoUpdate()
        
        local maskLayer = CCLayer:create()
    	maskLayer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true) 
    	maskLayer:setTouchEnabled(true)
        gamePanel.layer:addChild(maskLayer)
    end

    local para = {
        x=240,
        y=155,
        px=480,
        py=580,
        frameName="frame188_72",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(-213,-450)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 260
    --     para.py = 130
    --     para.pointerDeraction="bottom"
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(-213,-450,
        function()
        layer:removeChild(p,true)
        para.px = 260
        para.py = 130
        para.pointerDeraction="bottom"
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(151,126,199,62)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroUpdatePanel6_StartHeroUpdate})
    layer:addChild(npcPanel.layer)
	 --npcPanel.layer:setPosition(0,-230)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHeroUpdatePanel6_StartHeroUpdate:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroUpdatePanel6_StartHeroUpdate:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroUpdatePanel6_StartHeroUpdate:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
