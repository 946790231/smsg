StarterGuide = {}
local view, overlay, step, waiting

local function clear()
    if overlay then
        overlay:removeFromParentAndCleanup(true)
        overlay = nil
    end
end

function StarterGuide.isStep(number)
    return step == number
end

function StarterGuide.isTraining()
    return step == 1 or step == 2
end

local function drawPointer(parent, x, y, rotation)
    local hand = CreateCCSprite("userguide/pointer.png")
    -- The 88 x 84 image has its fingertip near (8, 8) from the top left.
    hand:setAnchorPoint(ccp(8/88, 1-8/84))
    hand:setPosition(x, y)
    hand:setRotation(rotation or 0)
    hand:setScale(0.68)
    parent:addChild(hand, 2)
    -- Pulse around the fingertip so its hit position stays fixed.
    local press = CCScaleTo:create(0.25, 0.79)
    local release = CCScaleTo:create(0.25, 0.68)
    hand:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(press, release)))
end

function StarterGuide.pointAt(parent, target)
    if not parent or not target then return end
    local node = target.item or target
    local size = node:getContentSize()
    local center = node:convertToWorldSpace(ccp(size.width/2, size.height/2))
    local point = parent:convertToNodeSpace(center)
    local rotation = point.x > DirectorGetWinSize().width/2 and 90 or 0
    drawPointer(parent, point.x, point.y, rotation)
end

local function repaint()
    clear()
    if not view or not step or step == 5 then return end
    local name, panel, control = view.name, view.panel, view.control
    if name=="HomePanel" and ((control.onseriesLoginUIPanel and control.onseriesLoginUIPanel.panel) or (control.onThirtyDaysLoginUIPanel and control.onThirtyDaysLoginUIPanel.panel)) then return end
    local target, arrow
    if name == "HomePanel" then
        if step == 6 then
            target = control.giftStatu==0 and panel.loginIcon_btn or panel.gift_box_icon_btn
        elseif step==9 then target=panel.button_txt_update_btn
        elseif step == 7 or step == 3 or step==10 then
            target = panel.button_txt_equipment_btn
        elseif step == 8 then
            target = control.starterEmptyCard
        elseif StarterGuide.isTraining() then
            arrow = {x=120,y=40}
        elseif step == 4 then
            arrow = {x=205,y=34}
        end
    elseif name=="SelectEngulfHeroPanel" and step==9 then
        if (control.selectHeroIdCount or 0)>0 then target=panel.maksure_btn_btn
        else target=control.starterMaterial end
    elseif name=="HeroUpdatePerviewUIPanel" and step==9 then
        target=panel.start_update_btn
    elseif name=="EquimentUpdatePreUIPanel" and step==10 then
        target=panel.startupdate_btn
    elseif name == "CampaignUIPanel" and StarterGuide.isTraining() and not control.campaignTroopUIPanelBuilder then
        for _, flag in ipairs(control.starterGuideFlags or {}) do
            if flag.scene.isTop then target = flag break end
        end
    elseif name == "ChangeBattleArrayPanel" and StarterGuide.isTraining() and control.forcesId == 100 + step and not control.isPk then
        target = panel.button_txt_sure_btn
    end
    if not target and not arrow then return end
    overlay = CCLayer:create()
    overlay:setTouchEnabled(false)
    view.scene:addChild(overlay, 2)
    if arrow then
        drawPointer(overlay, arrow.x, arrow.y, -90)
    else
        StarterGuide.pointAt(overlay, target)
    end
end

function StarterGuide.reset()
    view, overlay, step, waiting = nil, nil, nil, nil
end

function StarterGuide.refresh()
    if waiting or step == 5 then return end
    waiting = true
    NetReq.User_getStarterGuide()
end

function StarterGuide.enter(scene, name, panel, control)
    view = {scene=scene,name=name,panel=panel,control=control}
    repaint()
    if name == "HomePanel" or name == "CampaignUIPanel" or name == "EquipmentPanel" or name == "TaskPanel" then
        StarterGuide.refresh()
    end
end

function StarterGuide.chapterChanged(control)
    if view and (view.name == "CampaignUIPanel" or view.name == "HomePanel" or view.name=="SelectEngulfHeroPanel") and view.control == control then repaint() end
end

function StarterGuide.onStatus(message)
    waiting = false
    local nextStep = message.dt and message.dt.step
    if message.rc ~= 1000 or type(nextStep) ~= "number" or nextStep < 1 or nextStep > 11 then return end
    step = nextStep
    repaint()
end

function StarterGuide.homeChanged()
    if view and view.name=="HomePanel" then repaint() end
end
