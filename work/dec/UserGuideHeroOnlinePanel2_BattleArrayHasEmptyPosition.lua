require("UserGuideHelper")

--新手引导，武将上阵
UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition = {

}

function UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition:Create(para)
    cclog("UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local function goToNextStep()
        -- 待完善
        -- HomePanel_on_hero_head_click_callback(2)
        -- 记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
        LayerManager.jump("HomePanel","HomePanel")
    end
    
    local para = {
        x=131,
        y=546,
        px=400,
        py=500,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
	
	-- local arr=CCArray:create()
	-- arr:addObject(CCMoveBy:create(1,ccp(-200,0)))
	-- arr:addObject(CCCallFunc:create(function()
	-- 	p:setPosition(ccp(para.px,para.py))
	-- end))
	-- p:runAction(CCRepeatForever:create(CCSequence:create(arr)))
    p:runAction(CCRepeatForever:create(UserGuideHelper.CreatePointerMoveAction(-200,0,function()
        p:setPosition(ccp(para.px,para.py))
    end)))
    local mask = UserGuideHelper.CreateMask(0,420,480,225)
    layer:addChild(mask)
    
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition})
    layer:addChild(npcPanel.layer)
    
    local function onTouch(e,x,y)
		-- cclog("x:"..x.." i:"..gamePanelControl.cardView._index)
		if gamePanelControl.cardView._index==3 then
			goToNextStep()
		else
			gamePanelControl.cardView:OnTouch(e,x,y)
		end
        if e == "ended" then
			
        end
        return true
    end
	
	gamePanelControl.cardView:setClicked(false)
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel2_BattleArrayHasEmptyPosition:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
