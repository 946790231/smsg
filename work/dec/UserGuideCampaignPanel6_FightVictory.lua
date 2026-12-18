require("UserGuideHelper")

--新手引导，出征
UserGuideCampaignPanel6_FightVictory = {

}

function UserGuideCampaignPanel6_FightVictory:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel6_FightVictory:Create(para)
    cclog("UserGuideCampaignPanel6_FightVictory:Create()")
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

    local para = {
        x=240,
        y=165,
        px=345,
        py=110,
        frameName="frame188_72",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel6_FightVictory})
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
function UserGuideCampaignPanel6_FightVictory:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel6_FightVictory:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel6_FightVictory:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
