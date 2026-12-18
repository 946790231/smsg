require("UserGuideHelper")

--新手引导，点击武将升级
UserGuideHeroOnlinePanel6_ClickHeroToUpdate = {

}

function UserGuideHeroOnlinePanel6_ClickHeroToUpdate:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel6_ClickHeroToUpdate:Create(para)
    cclog("UserGuideHeroOnlinePanel6_ClickHeroToUpdate:Create()")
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
		
        LayerManager.jump("SelectUpdateHeroUIPanel","HeroUpdatePanel",{userHeroId = 0,userHeroIdToDel=0})
    end
	
    local para = {
        x=233,
        y=530,
        px=250,
        py=470,
        frameName="frame439_108",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local mask = UserGuideHelper.CreateMask(26,254,204,223)
    layer:addChild(mask)
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroOnlinePanel6_ClickHeroToUpdate})
    layer:addChild(npcPanel.layer)
	 npcPanel.layer:setPosition(0,-230)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHeroOnlinePanel6_ClickHeroToUpdate:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel6_ClickHeroToUpdate:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel6_ClickHeroToUpdate:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
