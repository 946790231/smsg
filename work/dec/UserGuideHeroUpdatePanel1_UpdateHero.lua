require("UserGuideHelper")

--新手引导，升级
UserGuideHeroUpdatePanel1_UpdateHero = {

}

function UserGuideHeroUpdatePanel1_UpdateHero:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroUpdatePanel1_UpdateHero:Create(para)
    cclog("UserGuideHeroUpdatePanel1_UpdateHero:Create()")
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
        LayerManager.jump("HomePanel","SelectUpdateHeroUIPanel")
    end

    -- 手型鼠标移动
    local para = {
        x=350+42.5,
        y=85+42.5,
        px=100,
        py=100,
        frameName="frame135_69",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(325,-15)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 425
    --     para.py = 85
    --     para.pointerDeraction="bottom"
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(325,-15,function()
        layer:removeChild(p,true)
        para.px = 425
        para.py = 85
        para.pointerDeraction="bottom"
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))
   
    local mask = UserGuideHelper.CreateMask(350,85,124,100)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroUpdatePanel1_UpdateHero})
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
function UserGuideHeroUpdatePanel1_UpdateHero:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroUpdatePanel1_UpdateHero:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroUpdatePanel1_UpdateHero:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
