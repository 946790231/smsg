require("UserGuideHelper")

--新手引导，装备马匹
UserGuideHomePanel1_ADD_ClickEquipments = {

}

function UserGuideHomePanel1_ADD_ClickEquipments:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel1_ADD_ClickEquipments:Create(para)
    cclog("UserGuideHomePanel1_ADD_ClickEquipments:Create()")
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
        
        local jumpPara = {}
        jumpPara.type = 3
        
        local data = DataManager.getFightHeros()
        -- HeroListSorter.LevelStarColorDesc(data)
        jumpPara.heroId = data[gamePanelControl.cardView._index].userHeroId
        
		LayerManager.jump("HomePanel","ReplaceWeaponUIPanel", jumpPara)
        -- LayerManager.jump("HomePanel","HomePanel")
    end

    local para = {
        x=322+42.5,
        y=395+42.5,
        px=240,
        py=500,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(140,-100)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 380
    --     para.py = 400
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(140,-100,function()
        layer:removeChild(p,true)
        para.px = 380
        para.py = 400
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(322,395,72,72)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel1_ADD_ClickEquipments})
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
function UserGuideHomePanel1_ADD_ClickEquipments:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel1_ADD_ClickEquipments:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel1_ADD_ClickEquipments:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
