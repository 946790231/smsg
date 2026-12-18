require("UserGuideHelper")

--新手引导，开四星蛋
UserGuideHeroOnlinePanel1_5_OpenHeroEgg = {

}

function UserGuideHeroOnlinePanel1_5_OpenHeroEgg:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel1_5_OpenHeroEgg:Create(para)
    cclog("UserGuideHeroOnlinePanel1_5_OpenHeroEgg:Create()")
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
        if items and items[1] then
            --模拟点击到第一个条目
			if items[1].data.type == 7001 then
				EquipmentPanel_OpenGiftBox(items[1].data.toolId)
			end
        end
        -- LayerManager.refreshCurrentPanel()
         PerformWithDelay(gamePanel.layer,2, function() LayerManager.refreshCurrentPanel() end)
    end

    local para = {
        x=350+42.5,
        y=440+22.5,
        px=90,
        py=185,
        frameName="frame95_56",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(330,255)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 420
    --     para.py = 440
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(330,255,function()
        layer:removeChild(p,true)
        para.px = 420
        para.py = 440
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))
    local mask = UserGuideHelper.CreateMask(340,439,98,44)
    layer:addChild(mask)
    
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHeroOnlinePanel1_5_OpenHeroEgg:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel1_5_OpenHeroEgg:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel1_5_OpenHeroEgg:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
