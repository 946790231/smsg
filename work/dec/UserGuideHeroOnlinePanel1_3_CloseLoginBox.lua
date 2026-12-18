require("UserGuideHelper")

--新手引导，首页
--领取登录礼包
UserGuideHeroOnlinePanel1_3_CloseLoginBox = {

}

function UserGuideHeroOnlinePanel1_3_CloseLoginBox:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel1_3_CloseLoginBox:Create(para)
    cclog("UserGuideHeroOnlinePanel1_3_CloseLoginBox:Create()")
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
    end

    local para = {
        x=420,
        y=670,
        px=440,
        py=480,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(330,240)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 440
    --     para.py = 480
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(20,130,function()
        layer:removeChild(p,true)
        para.px = 460
        para.py = 610
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    mask = UserGuideHelper.CreateMask(390,635,75,65)
    layer:addChild(mask)
  
    local function onTouch(e,x,y)
        cclog("ClickGiftBox_Ontouch touch",e,x,y)
        return true
    end
    
   -- 屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-129,true) 
	panel.layer:setTouchEnabled(true)

    return panel

end


--退出
function UserGuideHeroOnlinePanel1_3_CloseLoginBox:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel1_3_CloseLoginBox:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel1_3_CloseLoginBox:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
