EliteExtras = {}
local current

local function setTickets(count)
    local id = Constant.tool_id_assault_elite
    if count > 0 then
        DataManager.insertToolsWithoutTranslateAndUpdateNum({{tid=id, cnt=count}})
    else
        local tool = DataManager.getToolById(id)
        if tool and tool.toolNum and tool.toolNum > 0 then
            DataManager.removeToolListAfterMerge(id, tool.toolNum)
        end
    end
end

local function applyStatus(entry, status)
    entry.status = status
    setTickets(status.tkt)
    local panel = entry.builder.panel
    panel.go_assault_value:setString("快速突击x"..status.tkt)
    local enabled = status.tkt > 0 and status.assaultReady
    panel.go_assault_btn:setTouchEnabled(enabled)
    panel.go_assault_btn.item:setEnabled(enabled)
end

local function sendChapterRequest(entry, request)
    if entry.pending then return end
    entry.pending = true
    entry.builder:showWaiting()
    request(entry.scene)
end

function EliteExtras.attach(builder, scene, refresh)
    local entry = {builder=builder, scene=scene, refresh=refresh}
    current = entry
    local panel = builder.panel
    panel.go_assault_btn.item:registerScriptTapHandler(function()
        if entry.status and entry.status.tkt > 0 and entry.status.assaultReady then
            sendChapterRequest(entry, NetReq.Scene_assault)
        end
    end)
    panel.elite_reset_btn.item:registerScriptTapHandler(function()
        local status = entry.status
        if not status then
            Tips("正在读取剧情关卡")
        elseif status.resetUsed then
            Tips("今天的剧情重置次数已用完")
        elseif not status.resettable then
            Tips("本图还没有已使用的手动挑战次数")
        else
            DialogPanel.ShowMsg("消耗"..status.price.."银币，恢复本图手动关卡的挑战次数？", 2, function(choice)
                if choice == 1 then sendChapterRequest(entry, NetReq.Scene_resetElite) end
            end)
        end
    end)
    panel.elite_boss_btn.item:registerScriptTapHandler(function()
        local status = entry.status
        if not status then
            Tips("正在读取剧情关卡")
        elseif not status.bossOpen then
            Tips("打通本图后开放剧情首领")
        elseif status.bossUsed then
            Tips("本图首领今天已挑战")
        else
            LayerManager.jump("CampaignEliteUIPanel", "ChangeBattleArrayPanel", {forcesId=status.last, eliteBossScene=scene})
        end
    end)
    NetReq.Scene_eliteStatus(scene)
end

function EliteExtras.statusReply(message)
    local entry = current
    if message.rc == 1000 and entry and entry.builder.panel and message.dt and message.dt.sid == entry.scene then
        applyStatus(entry, message.dt)
    end
end

function EliteExtras.chapterReply(message, assault)
    local entry = current
    if not entry or not entry.builder.panel or not entry.pending then return end
    entry.pending = false
    entry.builder:hideWaiting()
    local data = message.dt
    if message.rc ~= 1000 or not data or not data.elite or data.elite.sid ~= entry.scene then
        if message.rc == 2003 then
            Tips("银币不足")
        elseif message.rc == 2002 then
            Tips(assault and "突击令不足" or "今天的剧情重置次数已用完")
        elseif message.rc == 2001 then
            Tips(assault and "没有可突击的关卡" or "没有可重置的关卡")
        else
            Tips(assault and "快速突击失败" or "重置失败")
        end
        NetReq.Scene_eliteStatus(entry.scene)
        return
    end
    DataManager.saveForcesList(data.fs)
    setTickets(data.elite.tkt)
    local updated = entry.refresh()
    if not assault then
        Tips("本图挑战次数已重置")
    elseif updated then
        local rewards = SweepResultUIPanel:New()
        local panel = rewards:Create({dropList=data.dr, sceneId=entry.scene})
        rewards:Show()
        updated.panel.layer:addChild(panel.layer, 20)
    end
end

function EliteExtras.bossReply(message)
    if not LayerManager.IsLayerActive("ChangeBattleArrayPanel") then return end
    local result
    if message.rc == 1000 and message.dt and message.dt.elite then
        setTickets(message.dt.elite.tkt)
        result = DataTranslater.tranFightResult(message.dt)
        result.eliteBossScene = message.dt.elite.sid
    end
    ChangeBattleArrayPanel_OnFightRqCallback(message.rc, result)
end
