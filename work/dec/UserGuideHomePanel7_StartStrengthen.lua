require("UserGuideHelper")

--新手引导，开始吞噬
UserGuideHomePanel7_StartStrengthen = {
    
}

function UserGuideHomePanel7_StartStrengthen:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel7_StartStrengthen:Create(para)
    cclog("UserGuideHomePanel7_StartStrengthen:Create()")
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

        local maskLayer = CCLayer:create()
        maskLayer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true) 
        maskLayer:setTouchEnabled(true)
        gamePanel.layer:addChild(maskLayer)
        gamePanelControl:StartUpgrade()
        
        PerformWithDelay(gamePanel.layer,3, function() LayerManager.refreshCurrentPanel() end)
    end

    local para = {
        x=140,
        y=195,
        px=420,
        py=440,
        frameName="frame188_72",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(-160,-260)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 260
    --     para.py = 180
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(-160,-260,function()
        layer:removeChild(p,true)
        para.px = 260
        para.py = 180
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    -- local mask = UserGuideHelper.CreateMask(139,169,200,60)
    local mask = UserGuideHelper.CreateMask(110,175,125,45)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel7_StartStrengthen},goToNextStep)
    layer:addChild(npcPanel.layer)
	npcPanel.layer:setPosition(0,50)

    -- local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel7_StartStrengthenEnd},goToNextStep)
    -- layer:addChild(npcPanel.layer)
    -- npcPanel.layer:setPosition(0,-230)
    
    local function onTouch(e,x,y)

        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel7_StartStrengthen:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel7_StartStrengthen:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel7_StartStrengthen:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
