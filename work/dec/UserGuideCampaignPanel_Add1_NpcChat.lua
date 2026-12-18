require("UserGuideHelper")

--新手引导，完成
UserGuideCampaignPanel_Add1_NpcChat = {

}

function UserGuideCampaignPanel_Add1_NpcChat:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function UserGuideCampaignPanel_Add1_NpcChat:Create(para)
    cclog("UserGuideCampaignPanel_Add1_NpcChat:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    
    local layer = CCLayer:create()
    self.panel = panel
    panel.layer = layer
    local counter = 0
    local npcPanel =nil
    
    local function goToNextStep()
         -- 7为 1~6个总共6对话
        counter = counter + 1
        if counter > 2 then
            --记录新手引导步骤
            UserGuideManager.increaseStep()
            --页面跳转
            self:Hide()
            self:Release()
            LayerManager.jump("CampaignUIPanel","CampaignUIPanel")  
        end

        if npcPanel ~= nil then
            npcPanel.layer:removeFromParentAndCleanup(true)
        end

        if counter == 1 then --诸葛亮
            npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel_Add1_NpcChat_1,npcName="诸葛亮"},goToNextStep,true)
            layer:addChild(npcPanel.layer)
            npcPanel.layer:setPosition(0,-230)
        elseif counter == 2 then --魔 吕布
            npcPanel = UserGuideHelper.CreateGuideNpcRight({GuideNpcWords.UserGuideCampaignPanel_Add1_NpcChat_2},goToNextStep,true)
            layer:addChild(npcPanel.layer)
            npcPanel.layer:setPosition(0,-230)
        end
    end


    local mask = UserGuideHelper.CreateMask(0,0,0,0)
    layer:addChild(mask)
    npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel_Add1_NpcChat},goToNextStep,true)
    layer:addChild(npcPanel.layer)
    -- npcPanel.layer:setPosition(0,-150)
    npcPanel.layer:setPosition(0,-230)
    
    local function onTouch(e,x,y)
        if e == "began" then
            goToNextStep()
        elseif e == "moved" then
        end
        return true
    end
    
    --屏蔽触摸事件
    panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
    panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideCampaignPanel_Add1_NpcChat:Release()
    if self.panel then
        self.panel.layer:removeFromParentAndCleanup(true)
        self.panel = nil
        self = nil
    end
end

--隐藏
function UserGuideCampaignPanel_Add1_NpcChat:Hide()
    if self.panel then
        self.panel.layer:setVisible(false)
    end 
end

--显示
function UserGuideCampaignPanel_Add1_NpcChat:Show()
    if self.panel then
        self.panel.layer:setVisible(true)
    end
end
