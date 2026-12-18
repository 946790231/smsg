require("UserGuideHelper")

--新手引导，选择吞噬卡牌
UserGuideHeroUpdatePanel4_SelectCard = {

}

function UserGuideHeroUpdatePanel4_SelectCard:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroUpdatePanel4_SelectCard:Create(para)
    cclog("UserGuideHeroUpdatePanel4_SelectCard:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    local resPara = para.resPara
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    local items = gamePanel.scroll_view.listview_items
	--先模拟点击第一个条目，取消选中
    if items and items[1] then
        items[1].select_btn:setVisible(false)
    end
	
    
    local userHeroId = gamePanel.userHeroId
	
    local function goToNextStep()
        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
         
        --直接再跳转一次，刷新界面，会默认选中第一项
        LayerManager.jump("HeroUpdatePanel","SelectEngulfHeroPanel",{userHeroId = resPara.userHeroId})
    end

    local para = {
        x=410,
        y=460,
        px=250,
        py=470,
        frameName="frame55_55",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(190,-50)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 440
    --     para.py = 420
    --     para.pointerDeraction="bottom"
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(190,-50,function()
        layer:removeChild(p,true)
        para.px = 440
        para.py = 420
        para.pointerDeraction="bottom"
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(395,440,34,34)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroUpdatePanel4_SelectCard})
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
function UserGuideHeroUpdatePanel4_SelectCard:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroUpdatePanel4_SelectCard:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroUpdatePanel4_SelectCard:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
