require("UserGuideHelper")

--新手引导，武将上阵
UserGuideHeroOnlinePanel3_ClickBigCard = {

}

function UserGuideHeroOnlinePanel3_ClickBigCard:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel3_ClickBigCard:Create(para)
    cclog("UserGuideHeroOnlinePanel3_ClickBigCard:Create()")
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
        LayerManager.jump("HomePanel","ReplaceHeroUIPanel")
    end
    
    local para = {
        x=128,
        y=373,
        px=240,
        py=500,
        pointerDeraction="bottom",
        callback=goToNextStep
    }
	
	-- UserGuideHelper.CreatePointer(layer,para)
    local mask = UserGuideHelper.CreateMask(133,420,214,232)
    layer:addChild(mask)
	
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroOnlinePanel3_ClickBigCard})
    layer:addChild(npcPanel.layer)
    npcPanel.layer:runAction(CCMoveTo:create(0.5,ccp(0,-230)))
    
    local function onTouch(e,x,y)
        if e == "ended" then
			local cX,cY=gamePanelControl.cardView._containerLayer:convertToNodeSpace(ccp(x,y)).x,gamePanelControl.cardView._containerLayer:convertToNodeSpace(ccp(x,y)).y
			if gamePanelControl.cardView and gamePanelControl.cardView._list[2] then
				local sprite=tolua.cast(gamePanelControl.cardView._list[2],"CCSprite")
				if sprite then
					if sprite:boundingBox():containsPoint(ccp(cX,cY)) then
						gamePanelControl.cardView:PanelClick(2)
						goToNextStep()
					end
				end
			end
        end
        return true
    end
	
	gamePanelControl.cardView:setClicked(true)
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHeroOnlinePanel3_ClickBigCard:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel3_ClickBigCard:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel3_ClickBigCard:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
