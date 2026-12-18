require("UserGuideHelper")

--新手引导，出征
UserGuideCampaignPanel5_GoFight = {

}

function UserGuideCampaignPanel5_GoFight:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel5_GoFight:Create(para)
    cclog("UserGuideCampaignPanel5_GoFight:Create()")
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
        
        --模拟发送攻击请求
        ChangeBattleArrayPanel_fightNetReq()
    end

-- 手型鼠标移动
    local para = {
        x=240,
        y=165,
        px=240,
        py=412,
        frameName="frame188_72",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)

    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(90,-317)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 345
    --     para.py = 110
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(90,-317,function()
        layer:removeChild(p,true)
        para.px = 345
        para.py = 110
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))
	local mask = UserGuideHelper.CreateMask(140,130,199,63)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel5_GoFight})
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
function UserGuideCampaignPanel5_GoFight:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel5_GoFight:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel5_GoFight:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
