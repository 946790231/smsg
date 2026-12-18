require("UserGuideHelper")

--新手引导，出征
UserGuideCampaignPanel1_OpenMap = {

}

function UserGuideCampaignPanel1_OpenMap:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel1_OpenMap:Create(para)
    cclog("UserGuideCampaignPanel1_OpenMap:Create()")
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
        LayerManager.jump("HomePanel","CampaignUIPanel")
        
    end

-- 手型鼠标移动
    local para = {
        x=150,
        y=43,
        px=240,
        py=500,
        frameName="frame95_56",
        pointerDeraction="top",
        callback=goToNextStep
    }

    local p=UserGuideHelper.CreatePointer(layer,para)
    local actionUp = CCRotateBy:create(0.6,-90)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(-76,-371)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 164
    --     para.py = 129
    --     para.pointerDeraction="top"
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
   local sequence = UserGuideHelper.CreatePointerMoveAction(-76,-371,function()
        layer:removeChild(p,true)
        para.px = 164
        para.py = 129
        para.pointerDeraction="top"
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end)
    p:runAction(CCSpawn:createWithTwoActions(actionUp,sequence))

    --前两个参数表示孔的位置（可点区域），后两个参数（x,y）表示空的大小
    local mask = UserGuideHelper.CreateMask(82,3,77,78)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel1_OpenMap})
    layer:addChild(npcPanel.layer)
    
    local function onTouch(e,x,y)
        if e == "ended" then

        end
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideCampaignPanel1_OpenMap:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel1_OpenMap:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel1_OpenMap:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
