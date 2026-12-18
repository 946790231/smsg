require("UserGuideHelper")

--新手引导，装备马匹
UserGuideCampaignPanel6_FightResult = {

}

function UserGuideCampaignPanel6_FightResult:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel6_FightResult:Create()
    local panel = Panel:New()
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local function goToNextStep()
        -- 页面跳转
        self:Hide()
        self:Release()
        --关闭战斗结果页
        FightResultUIPanel_closeUserguideFightResult()
        LayerManager.jump("FightResultUIPanel","CampaignUIPanel") 
       
    end

   local para = {
        x=394+15+10,
        y=211.5+460,
        px=174+290,
        py=169+420,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local mask = UserGuideHelper.CreateMask(102+281+4,163+460,85,85)
    layer:addChild(mask)
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel6_FightResult},nil,false)
    layer:addChild(npcPanel.layer)
    npcPanel.layer:setPosition(0,100)

    local function onTouch(e,x,y)
        cclog("x"..x,"y"..y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideCampaignPanel6_FightResult:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel6_FightResult:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel6_FightResult:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
