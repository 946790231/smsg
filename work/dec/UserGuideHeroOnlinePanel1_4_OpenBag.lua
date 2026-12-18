require("UserGuideHelper")

--新手引导，首页
--领取登录礼包
UserGuideHeroOnlinePanel1_4_OpenBag = {

}

function UserGuideHeroOnlinePanel1_4_OpenBag:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel1_4_OpenBag:Create(para)
    cclog("UserGuideHeroOnlinePanel1_4_OpenBag:Create()")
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
        LayerManager.jump("HomePanel","EquipmentPanel",{selectType=4})
    end

    local para = {
        x=19+42.5,
        y=185+42.5,
        px=440,
        py=480,
        frameName="frame135_69",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(-350,-295)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 90
    --     para.py = 185
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(-350,-295,function()
        layer:removeChild(p,true)
        para.px = 90
        para.py = 185
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(19,185,124,100)
    layer:addChild(mask)

    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroOnlinePanel1_2_OpenHeroEgg})
    npcPanel.layer:setPosition(0,-230)
    layer:addChild(npcPanel.layer)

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
function UserGuideHeroOnlinePanel1_4_OpenBag:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel1_4_OpenBag:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel1_4_OpenBag:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
