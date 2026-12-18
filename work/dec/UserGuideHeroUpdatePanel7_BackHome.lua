require("UserGuideHelper")

--新手引导，装备马匹
UserGuideHeroUpdatePanel7_BackHome = {

}

function UserGuideHeroUpdatePanel7_BackHome:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroUpdatePanel7_BackHome:Create(para)
    cclog("UserGuideHeroUpdatePanel7_BackHome:Create()")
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
		LayerManager.jump("HomePanel","HomePanel")
    end

   local para = {
        x=52,
        y=40,
        px=260,
        py=130,
        frameName="frame85_85",
        pointerDeraction="top",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    local actionUp = CCRotateBy:create(0.6,-90)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(-160,-30)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 100
    --     para.py = 100
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    local sequence = UserGuideHelper.CreatePointerMoveAction(-160,-30,function()
        layer:removeChild(p,true)
        para.px = 100
        para.py = 100
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end)
    p:runAction(CCSpawn:createWithTwoActions(actionUp,sequence))

    local mask = UserGuideHelper.CreateMask(3,2,77,77)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroUpdatePanel7_BackHome})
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
function UserGuideHeroUpdatePanel7_BackHome:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroUpdatePanel7_BackHome:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroUpdatePanel7_BackHome:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
