require("UserGuideHelper")

--新手引导，首页
--点击登录礼包
UserGuideHeroOnlinePanel1_2_ClickLoginBox = {

}

function UserGuideHeroOnlinePanel1_2_ClickLoginBox:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel1_2_ClickLoginBox:Create(para)
    cclog("UserGuideHeroOnlinePanel1_2_ClickLoginBox:Create()")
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
        --模拟点击登录礼包
        onThirtyLoginClick()
    end

    local para = {
        x=50,
        y=440,
        px=110,
        py=560,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(0,-180)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 110
    --     para.py = 240
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    -- p:runAction(CCSequence:create(arr))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(0,-180,function()
        layer:removeChild(p,true)
        para.px = 110
        para.py = 380
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(5,400,90,90)
    layer:addChild(mask)
   
    local function onTouch(e,x,y)
        return true
    end
    
   -- 屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)

     --打开礼包
    -- onGiftClick()
    return panel

end


--退出
function UserGuideHeroOnlinePanel1_2_ClickLoginBox:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel1_2_ClickLoginBox:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel1_2_ClickLoginBox:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
