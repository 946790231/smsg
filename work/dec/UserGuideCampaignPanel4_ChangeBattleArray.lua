require("UserGuideHelper")

--新手引导，出征
UserGuideCampaignPanel4_ChangeBattleArray = {

}

function UserGuideCampaignPanel4_ChangeBattleArray:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function UserGuideCampaignPanel4_ChangeBattleArray:Create(para)
    cclog("UserGuideCampaignPanel4_ChangeBattleArray:Create()")
    local panel = Panel:New()
    local gamePanel = para.gamePanel
    local gamePanelControl = para.gamePanelControl
    
    local layer = CCLayer:create()
	self.panel = panel
    
    panel.layer = layer

    local function NetReq_Embattle_amend(data)
        --遍历找出每个武将的位置
        local fightHeroIds = {}
        
        for k,v in ipairs(data) do
    		fightHeroIds[v.pos] = v.userHeroId
        end
        g_change_battle_array_waterflowcode = g_change_battle_array_waterflowcode + 1
        local timeStamp = os.time()..string.format("%04d",math.mod(g_change_battle_array_waterflowcode,1000))
        NetReq.Embattle_amend(timeStamp,fightHeroIds[1],fightHeroIds[2],fightHeroIds[3],fightHeroIds[4],fightHeroIds[5],fightHeroIds[6])
    end
    
    
    local data = DataManager.getFightHerosWithoutDeepCopy() or {}
    --判断阵位5上是否有武将
    local function isPosition5HasHeor() 
    	--上阵武将动态数据
        for k,v in ipairs(data) do
    	    if v.pos == 5 then
                return true
            end
        end
        return false
    end
    
    local function goToNextStep()
        cclog("goToNextStep")   

        --记录新手引导步骤
        UserGuideManager.increaseStep()
        --页面跳转
        self:Hide()
        self:Release()
        LayerManager.jump("CampaignUIPanel","ChangeBattleArrayPanel",{forcesId=DataManager.getForcesIdMax(),isPk=false})
    end
        
    local posFrom = {x=240,y=511}
    local posTo = {x=240,y=412}
	
	
	local mask = UserGuideHelper.CreateMask(182,309,117,284)
    layer:addChild(mask)

    --创建引导手示
    local pointer = CreateCCSprite("userguide/pointer.png")
    pointer:setPosition(posFrom.x,posFrom.y)
    pointer:setAnchorPoint(ccp(0,0.5))
    layer:addChild(pointer)
    
    local arr = CCArray:create()
    arr:addObject(CCMoveTo:create(0.8,ccp(posTo.x,posTo.y)))
    arr:addObject(CCDelayTime:create(1.5))
    arr:addObject(CCCallFunc:create(function() pointer:setPosition(posFrom.x,posFrom.y) end))
    pointer:runAction(CCRepeatForever:create(CCSequence:create(arr)))
    
    --引导npc对话框
    local npcPanel = UserGuideHelper.CreateGuideNpc({GuideNpcWords.UserGuideCampaignPanel4_ChangeBattleArray})
    layer:addChild(npcPanel.layer)
    npcPanel.layer:setPosition(0,-230)
    
    local function ischosen(x,y)
        local herobg2 = gamePanel["hero_bg2"]
        return isClickSprite(herobg2,x,y)
    end
    
    local function isEndAtRightPostion(x,y)
        local herobg5 = gamePanel["hero_bg5"]
        return isClickSprite(herobg5,x,y)
    end
    
    
    local onchangePosAnim = false
    function changePos()
        --如果阵位5上有人，不做换阵操作
        if isPosition5HasHeor() then
            goToNextStep()
            return
        end
    
    
        local herobg2 = gamePanel["hero_bg2"]
        local herobg5 = gamePanel["hero_bg5"]
        if herobg2.hero then    
            onchangePosAnim = true
            local x,y = herobg5:getPosition()
            herobg2.hero:runAction(CCSequence:createWithTwoActions(CCMoveTo:create(0.5,ccp(x,y)),CCCallFunc:create(goToNextStep)))
            herobg5.hero = herobg2.hero
            herobg5.hero.data.pos = 5
            gamePanel.layer:reorderChild(herobg2.hero,0)
            herobg2.hero = nil
        end
    end
    
    local touch_pos
    local function onTouch(e,x,y)
        if onchangePosAnim then return true end
        if e == "began" then
            if ischosen(x,y) then
                touch_pos={x=x,y=y}
            end
        elseif e == "moved" then
        else
            if touch_pos then
                if isEndAtRightPostion(x,y) then
                    changePos()
                end
            end
            touch_pos = nil
        end
        
        return true
    end
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(onTouch,false,-129,true) 
	panel.layer:setTouchEnabled(true)
    
    return panel
end


--退出
function UserGuideCampaignPanel4_ChangeBattleArray:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserGuideCampaignPanel4_ChangeBattleArray:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function UserGuideCampaignPanel4_ChangeBattleArray:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
