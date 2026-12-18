require("UserGuideHelper")

--新手引导，装备
UserGuideHomePanel4_ClickEquipment = {

}

function UserGuideHomePanel4_ClickEquipment:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel4_ClickEquipment:Create(para)
    cclog("UserGuideHomePanel4_ClickEquipment:Create()")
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
		
		LayerManager.jump("HomePanel","EquipmentPanel")
    end

   local para = {
        x=80,
        y=115,
        px=110,
        py=85,
        frameName="frame135_69",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel4_ClickEquipment})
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
function UserGuideHomePanel4_ClickEquipment:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel4_ClickEquipment:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel4_ClickEquipment:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
