require("UserGuideHelper")

--新手引导，完成
UserGuideHomePanel9_Finished = {

}

function UserGuideHomePanel9_Finished:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel9_Finished:Create(para)
    cclog("UserGuideHomePanel9_Finished:Create()")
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
		--LayerManager.jump("HeroUpdatePanel","SelectEngulfHeroPanel")
    end


    local mask = UserGuideHelper.CreateMask(0,0,0,0)
    layer:addChild(mask)
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel9_Finished},goToNextStep,true)
    layer:addChild(npcPanel.layer)
	npcPanel.layer:setPosition(0,-230)
    
    local function onTouch(e,x,y)
		--记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel9_Finished:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel9_Finished:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel9_Finished:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
