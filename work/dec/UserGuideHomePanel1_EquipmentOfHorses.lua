require("UserGuideHelper")

--新手引导，装备马匹
UserGuideHomePanel1_EquipmentOfHorses = {

}

function UserGuideHomePanel1_EquipmentOfHorses:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel1_EquipmentOfHorses:Create(para)
    cclog("UserGuideHomePanel1_EquipmentOfHorses:Create()")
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
		
        -- 待完善
		-- HomePanel_on_hero_head_click_callback(2)
		LayerManager.jump("HomePanel","HomePanel")
    end
    
    local para = {
        x=130,
        y=546,
        px=100,
        py=100,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    p:setRotation(-90)
    local actionUp = CCRotateBy:create(0.6,90)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(140,400)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 240
    --     para.py = 500
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    local sequence = UserGuideHelper.CreatePointerMoveAction(140,400,function()
        layer:removeChild(p,true)
        para.px = 240
        para.py = 500
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end)
    p:runAction(CCSpawn:createWithTwoActions(actionUp,sequence))

	 local mask = UserGuideHelper.CreateMask(133,420,214,232)
    layer:addChild(mask)
	-- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel1_EquipmentOfHorses})
    layer:addChild(npcPanel.layer)
	 --npcPanel.layer:setPosition(0,-230)
    
    local function onTouch(e,x,y)
		 if e == "ended" then
			local cX,cY=gamePanelControl.cardView._containerLayer:convertToNodeSpace(ccp(x,y)).x,gamePanelControl.cardView._containerLayer:convertToNodeSpace(ccp(x,y)).y
			if gamePanelControl.cardView and gamePanelControl.cardView._list[gamePanelControl.cardView._index] then
				local sprite=tolua.cast(gamePanelControl.cardView._list[gamePanelControl.cardView._index],"CCSprite")
				if sprite then
					if sprite:boundingBox():containsPoint(ccp(cX,cY)) then
						gamePanelControl.cardView:PanelClick(gamePanelControl.cardView._index)
						goToNextStep()
					end
				end
			end
		end
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel1_EquipmentOfHorses:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel1_EquipmentOfHorses:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel1_EquipmentOfHorses:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
