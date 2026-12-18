require("UserGuideHelper")

--新手引导，装备
UserGuideHomePanel6_ClickStrengthen = {

}

function UserGuideHomePanel6_ClickStrengthen:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel6_ClickStrengthen:Create(para)
    cclog("UserGuideHomePanel6_ClickStrengthen:Create()")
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
			if items[1].data.type == 2001 then
				EquipmentPanel_UpdatePre(items[1].data.userEquipID)
			end
        end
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
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel6_ClickStrengthen})
    layer:addChild(npcPanel.layer)
	npcPanel.layer:setPosition(0,-70)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel6_ClickStrengthen:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel6_ClickStrengthen:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel6_ClickStrengthen:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
