--战斗结果胜利页
--zhc(Gavin)
--
RepairFightResultWinUIPanel = {
}

function RepairFightResultWinUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function RepairFightResultWinUIPanel:Create(para)
    local p_name = "RepairFightResultWinUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    local fightResult = para.fightResult
    local towerInfo = StaticDataManager.getSystemDeifyTowerById(fightResult.twid)
    local roomInfo = StaticDataManager.getSystemDeifyRoomInfoById(fightResult.rid,fightResult.twid)
    local tips = "恭喜你打败了玩家"..fightResult.defUsername.."，占领了"..towerInfo.towerName..roomInfo.roomName..",每分钟可获得"..towerInfo.output.."神魂。"
    self.panel.dialog_msg_txt:setString(tips)
    function RepairFightResultWinUIPanel_click()
        BtnSoundEffect() 
        self:Hide() 
        self:Release() 
        if fightResult.comeFrom ~= nil and fightResult.comeFrom ~= "" then
            LayerManager.back("FightPanel",fightResult.comeFrom)
        else
            LayerManager.back("FightPanel","RepairRoomUIPanel")
        end
    end
    self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(RepairFightResultWinUIPanel_click)
    self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(RepairFightResultWinUIPanel_click)
    return self.panel
end

--退出
function RepairFightResultWinUIPanel:Release()
    self.panel.layer:removeFromParentAndCleanup(true)
    self.panel = nil
    self = nil
end

--隐藏
function RepairFightResultWinUIPanel:Hide()
    self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    MainBGMusic()
end

--显示
function RepairFightResultWinUIPanel:Show()
    self.panel.layer:setVisible(true)
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_failed")
end