require("UserGuideHelper")

--新手引导，装备马匹
UserGuideHomePanel3_ClickHorseEquipment = {

}

function UserGuideHomePanel3_ClickHorseEquipment:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel3_ClickHorseEquipment:Create(para)
    cclog("UserGuideHomePanel3_ClickHorseEquipment:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    --打开武将页面
    HomePanel_UserGuideHeroCardOpenCallBack( )
    
    local function goToNextStep()
		
        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
		
		gamePanelControl:CloseBattleHeroDialog()
		-- PerformWithDelay(nil,0.5,function() LayerManager.jump("HomePanel","HomePanel") end)
		LayerManager.jump("HomePanel","HomePanel")
    end

   local para = {
        x=390+42.5,
        y=640+42.5,
        px=420,
        py=500,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(40,140)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 460
    --     para.py = 640
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(40,140,function()
        layer:removeChild(p,true)
        para.px = 460
        para.py = 640
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(390,640,72,72)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel3_ClickHorseEquipment})
    layer:addChild(npcPanel.layer)
	npcPanel.layer:setPosition(0,-180)
    
    local function onTouch(e,x,y)
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel3_ClickHorseEquipment:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel3_ClickHorseEquipment:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel3_ClickHorseEquipment:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
