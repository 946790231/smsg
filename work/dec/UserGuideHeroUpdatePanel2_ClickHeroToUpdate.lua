require("UserGuideHelper")

--新手引导，点击武将升级
UserGuideHeroUpdatePanel2_ClickHeroToUpdate = {

}

function UserGuideHeroUpdatePanel2_ClickHeroToUpdate:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroUpdatePanel2_ClickHeroToUpdate:Create(para)
    cclog("UserGuideHeroUpdatePanel2_ClickHeroToUpdate:Create()")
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
		local items = gamePanel.scroll_view.listview_items
        LayerManager.jump("SelectUpdateHeroUIPanel","SelectEngulfHeroPanel",{userHeroId=items[1].data.userHeroId})
    end

     -- 手型鼠标移动
    local para = {
        x=233,
        y=530,
        px=425,
        py=85,
        frameName="frame439_108",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(-175,385)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 250
    --     para.py = 470
    --     para.pointerDeraction="bottom"
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(-175,385,function()
        layer:removeChild(p,true)
        para.px = 250
        para.py = 470
        para.pointerDeraction="bottom"
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(18,491,427,105)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroUpdatePanel2_ClickHeroToUpdate})
    layer:addChild(npcPanel.layer)
	 npcPanel.layer:setPosition(0,-150)
    
    local function onTouch(e,x,y)
        goToNextStep()
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHeroUpdatePanel2_ClickHeroToUpdate:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroUpdatePanel2_ClickHeroToUpdate:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroUpdatePanel2_ClickHeroToUpdate:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
