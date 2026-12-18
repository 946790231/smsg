require("UserGuideHelper")

--新手引导，点击确认
UserGuideHeroUpdatePanel5_ClickSure = {

}

function UserGuideHeroUpdatePanel5_ClickSure:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroUpdatePanel5_ClickSure:Create(para)
    cclog("UserGuideHeroUpdatePanel5_ClickSure:Create()")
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
		
		--模拟点击【确定】
		SelectEngulfHeroPanel_DoSelect()
    end

    local para = {
        x=433,
        y=618,
        px=440,
        py=420,
        frameName="frame95_56",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(40,160)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 480
    --     para.py = 580
    --     para.pointerDeraction="bottom"
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(40,160,function()
        layer:removeChild(p,true)
        para.px = 480
        para.py = 580
        para.pointerDeraction="bottom"
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(344,614,125,44)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroUpdatePanel5_ClickSure})
    layer:addChild(npcPanel.layer)
	 npcPanel.layer:setPosition(0,-150)

    local items = gamePanel.scroll_view.listview_items
    if items and items[1] then
        items[1].select_btn:setVisible(true)
        items[1].data.isSelect = true
    end
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHeroUpdatePanel5_ClickSure:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroUpdatePanel5_ClickSure:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroUpdatePanel5_ClickSure:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
