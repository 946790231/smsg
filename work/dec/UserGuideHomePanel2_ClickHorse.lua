require("UserGuideHelper")

--新手引导，装备马匹
UserGuideHomePanel2_ClickHorse = {

}

function UserGuideHomePanel2_ClickHorse:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel2_ClickHorse:Create(para)
    cclog("UserGuideHomePanel2_ClickHorse:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer

    self.equipment = nil --武将详情Panel



    --显示对话框
    -- local function showHeroInfoDialog()
        -- local data = DataManager.getFightHeros()
        -- HeroListSorter.LevelStarColorDesc(data)
        -- self.equipment = EquipmentShowUIPanel:New()
        -- local equPanel = self.equipment:Create(data[2])
        -- panel.layer:addChild(equPanel.layer,-1)
    -- end
    --显示武将详细信息对话框
    -- showHeroInfoDialog()

    --隐藏武将对话框
    local function dismissHeroInfoDialog()
        self.equipment:Hide()
        self.equipment:Release()
    end
    
   --[[ local function goToNextStep()
        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --隐藏对话框
        dismissHeroInfoDialog()
        --页面跳转
        self:Hide()
        self:Release()
        
        local jumpPara = {}
        jumpPara.type = 3
        jumpPara.newHand = true
        
        local data = DataManager.getFightHeros()
        HeroListSorter.LevelStarColorDesc(data)
        jumpPara.heroId = data[2].userHeroId
		LayerManager.jump("HomePanel","ReplaceWeaponUIPanel", jumpPara)
    end

     local para = {
        x=355,
        y=375,
        px=400,
        py=500,
        frameName="frame85_85",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local mask = UserGuideHelper.CreateMask(313,340,72,72)
    layer:addChild(mask)
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)]]--
	 local function goToNextStep()
        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
		local items = gamePanel.scroll_view.listview_items
        if items and items[1] then
            --模拟点击到第一个条目
            ReplaceWeaponUIPanel_ItemCall(items[1],400,0)
        end
    end

   local para = {
        x=340+47.5,
        y=512+28,
        px=300,
        py=400,
        frameName="frame95_56",
        pointerDeraction="bottom",
        callback=goToNextStep
    }
    local p=UserGuideHelper.CreatePointer(layer,para)
    -- local arr=CCArray:create()
    -- arr:addObject(CCMoveBy:create(1,ccp(120,100)))
    -- arr:addObject(CCCallFunc:create(function()
    --     layer:removeChild(p,true)
    --     para.px = 420
    --     para.py = 500
    --     UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    -- end))
    p:runAction(UserGuideHelper.CreatePointerMoveAction(120,100,function()
        layer:removeChild(p,true)
        para.px = 420
        para.py = 500
        UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    end))

    local mask = UserGuideHelper.CreateMask(340,512,95,45)
    layer:addChild(mask)
    -- UserGuideHelper.CreateClickHerePointer(panel.layer,para)
    
    
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel2_ClickHorse})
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
function UserGuideHomePanel2_ClickHorse:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel2_ClickHorse:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel2_ClickHorse:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
