require("UserGuideHelper")

--新手引导，装备
UserGuideHomePanel5_ClickEquipment = {

}

function UserGuideHomePanel5_ClickEquipment:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel5_ClickEquipment:Create(para)
    cclog("UserGuideHomePanel5_ClickEquipment:Create()")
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
		
		LayerManager.jump("HomePanel","EquipmentPanel",{selectType=3})
    end

    local para = {
        x=19+42.5,
        y=185+42.5,
        px=460,
        py=640,
        frameName="frame135_69",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(-370,-455)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 90
    --     para.py = 185
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(-370,-455,function()
        layer:removeChild(p,true)
        para.px = 90
        para.py = 185
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(19,185,124,100)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel5_ClickEquipment})
    layer:addChild(npcPanel.layer)
	npcPanel.layer:setPosition(0,100)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel5_ClickEquipment:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel5_ClickEquipment:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel5_ClickEquipment:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
