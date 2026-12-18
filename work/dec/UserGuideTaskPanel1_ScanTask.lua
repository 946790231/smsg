require("UserGuideHelper")

--新手引导，查看任务
UserGuideTaskPanel1_ScanTask = {

}

function UserGuideTaskPanel1_ScanTask:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideTaskPanel1_ScanTask:Create(para)
    cclog("UserGuideTaskPanel1_ScanTask:Create()")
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
		LayerManager.jump("HomePanel","TaskPanel")
    end

    local para = {
        x=222,
        y=23,
        px=100,
        py=100,
        frameName="frame85_85",
        pointerDeraction="top",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    p:setRotation(-90)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(150,9)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 250
    --     para.py = 109
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(150,9,function()
        layer:removeChild(p,true)
        para.px = 250
        para.py = 109
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(165,3,77,78)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideTaskPanel1_ScanTask},nil,false)
    layer:addChild(npcPanel.layer)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideTaskPanel1_ScanTask:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideTaskPanel1_ScanTask:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideTaskPanel1_ScanTask:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
