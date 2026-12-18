require("UserGuideHelper")

--新手引导，完成
UserGuideHomePanel8_Finished = {

}

function UserGuideHomePanel8_Finished:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideHomePanel8_Finished:Create(para)
    cclog("UserGuideHomePanel8_Finished:Create()")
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
		-- LayerManager.refreshCurrentPanel()
        LayerManager.jump("EquimentUpdatePreUIPanel","CampaignUIPanel")
    end

   --手指部分
    local para = {
        x=150,
        y=43,
        px=164,
        py=129,
        frameName="frame85_85",
        pointerDeraction="top",
        callback=goToNextStep
    }
    local mask = UserGuideHelper.CreateMask(82,3,77,78)
    layer:addChild(mask)
    UserGuideHelper.CreateClickHerePointer(panel.layer,para)

    -- local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel8_Finished},goToNextStep,true)
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideHomePanel8_Finished})
    layer:addChild(npcPanel.layer)
	-- npcPanel.layer:setPosition(0,-230)
    npcPanel.layer:setPosition(0,50)
    
    local function onTouch(e,x,y)
		-- goToNextStep()
		--记录新手引导步骤
        -- UserGuideManager.increaseStep()
        --页面跳转
        -- self:Hide()
        -- self:Release()
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-128,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideHomePanel8_Finished:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideHomePanel8_Finished:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideHomePanel8_Finished:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
