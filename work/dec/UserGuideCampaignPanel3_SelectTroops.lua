require("UserGuideHelper")

--新手引导，出征
UserGuideCampaignPanel3_SelectTroops = {

}

function UserGuideCampaignPanel3_SelectTroops:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel3_SelectTroops:Create(para)
    cclog("UserGuideCampaignPanel3_SelectTroops:Create()")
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
        
        --模拟点击了第一支怪物部队
        LayerManager.jump("CampaignUIPanel","ChangeBattleArrayPanel",{forcesId=DataManager.getForcesIdMax(),isPk=false})
        
    end

    -- local para = {
    --     x=240,
    --     y=522,
    --     px=250,
    --     py=470,
    --     frameName="frame439_108",
    --     pointerDeraction="bottom",
    --     callback=goToNextStep
    -- }

    -- 手型鼠标移动
    local para = {
        x=240,
        y=522,
        px=293,
        py=215,
        frameName="frame439_108",
        pointerDeraction="bottom",
        callback=goToNextStep
    }

    local p=UserGuideHelper.CreatePointer(layer,para)

    local arr=CCArray:create()
    arr:addObject(CCMoveBy:create(1,ccp(-43,255)))
    arr:addObject(CCCallFunc:create(function()
        layer:removeChild(p,true)
        para.px = 250
        para.py = 470
        para.pointerDeraction="bottom"
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))
    p:runAction(CCSequence:create(arr))

    local mask = UserGuideHelper.CreateMask(21,462,336,124)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel3_SelectTroops})
    layer:addChild(npcPanel.layer)
    npcPanel.layer:setPosition(0,-150)
    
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
function UserGuideCampaignPanel3_SelectTroops:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel3_SelectTroops:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel3_SelectTroops:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
