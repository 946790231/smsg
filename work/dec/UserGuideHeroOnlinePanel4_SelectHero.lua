require("UserGuideHelper")

--新手引导，武将上阵
UserGuideHeroOnlinePanel4_SelectHero = {

}

function UserGuideHeroOnlinePanel4_SelectHero:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHeroOnlinePanel4_SelectHero:Create(para)
    cclog("UserGuideHeroOnlinePanel4_SelectHero:Create()")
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
        
        
        local items = gamePanel.scroll_view.listview_items
        if items and items[1] then
            --模拟点击到第一个条目
            ReplaceHeroUIPanel_ItemCall(items[1],400,0)
        end
    end
    
-- 手型鼠标移动
    local para = {
        x=338+47,
        y=495+28,
        px=240,
        py=500,
        frameName="frame95_56",
        pointerDeraction="bottom",
        callback=goToNextStep
    }

	local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(180,-5)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 420
    --     para.py = 495
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(180,-5,function()
        layer:removeChild(p,true)
        para.px = 420
        para.py = 495
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(338,495,95,45)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHeroOnlinePanel4_SelectHero})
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
function UserGuideHeroOnlinePanel4_SelectHero:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHeroOnlinePanel4_SelectHero:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHeroOnlinePanel4_SelectHero:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
