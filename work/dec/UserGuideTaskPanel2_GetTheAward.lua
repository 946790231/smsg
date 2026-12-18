require("UserGuideHelper")

--新手引导，领取奖励
UserGuideTaskPanel2_GetTheAward = {

}

function UserGuideTaskPanel2_GetTheAward:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideTaskPanel2_GetTheAward:Create(para)
    cclog("UserGuideTaskPanel2_GetTheAward:Create()")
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
            TaskPanel_AwardTask(1)
        end
		 LayerManager.jump("HomePanel","TaskPanel")
    end

    local para = {
        x=390,
        y=524,
        px=250,
        py=109,
        frameName="frame95_56",
        pointerDeraction="bottom",
        callback=goToNextStep
    } 
    local p=UserGuideHelper.CreatePointer(layer,para)
    p:setRotation(-90)
    local actionUp = CCRotateBy:create(0.6,90)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(165,379)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 415
    --     para.py = 488
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    local sequence = UserGuideHelper.CreatePointerMoveAction(165,379,function()
        layer:removeChild(p,true)
        para.px = 415
        para.py = 488
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end)
    p:runAction(CCSpawn:createWithTwoActions(actionUp,sequence))

    local mask = UserGuideHelper.CreateMask(334,508,95,43)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideTaskPanel2_GetTheAward})
    layer:addChild(npcPanel.layer)
	npcPanel.layer:setPosition(0,-180)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideTaskPanel2_GetTheAward:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideTaskPanel2_GetTheAward:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideTaskPanel2_GetTheAward:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
