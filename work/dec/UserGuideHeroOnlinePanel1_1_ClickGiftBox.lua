require("UserGuideHelper")

--新手引导， 首页
--点击礼包
UserGuideHeroOnlinePanel1_1_ClickGiftBox = {

}

function UserGuideHeroOnlinePanel1_1_ClickGiftBox:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel1_1_ClickGiftBox:Create(para)
    cclog("UserGuideHeroOnlinePanel1_1_ClickGiftBox:Create()")
    local panel = Panel:New()
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local function goToNextStep()
        -- 记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
        LayerManager.refreshCurrentPanel()
        --模拟发送打开礼包
        onGiftClick()
    end

    local para = {
        x=50,
        y=600,
        px=110,
        py=540,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }

    
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    local mask = UserGuideHelper.CreateMask(5,560,90,90)
    layer:addChild(mask)
	
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroOnlinePanel1_1_ClickGiftBox},nil,false)
    npcPanel.layer:setPosition(0,-230)
    layer:addChild(npcPanel.layer)
    
    local function onTouch(e,x,y)
        --cclog("ClickGiftBox_Ontouch touch",e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel

end


--退出
function UserGuideHeroOnlinePanel1_1_ClickGiftBox:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel1_1_ClickGiftBox:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel1_1_ClickGiftBox:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
