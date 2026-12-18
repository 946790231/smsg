require("UserGuideHelper")

--新手引导，欢迎页
UserGuideHeroOnlinePanel1_Welcome = {

}

function UserGuideHeroOnlinePanel1_Welcome:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel1_Welcome:Create(para)
    cclog("UserGuideHeroOnlinePanel1_Welcome:Create()")
    local panel = Panel:New()
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local function goToNextStep()
        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
        LayerManager.jump("HomePanel","HomePanel")
    end
     local mask = UserGuideHelper.CreateMask(0,0,0,0)
    layer:addChild(mask)
	
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroOnlinePanel1_Welcome},goToNextStep,true)
    layer:addChild(npcPanel.layer)
    
    local function onTouch(e,x,y)
        if e == "ended" then
            goToNextStep()
        end
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel

end


--退出
function UserGuideHeroOnlinePanel1_Welcome:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel1_Welcome:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel1_Welcome:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
