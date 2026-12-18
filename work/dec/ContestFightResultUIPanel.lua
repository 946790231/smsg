--擂台赛战报框
--zhc(Gavin)
ContestFightResultUIPanel = {
	panel,
}

function ContestFightResultUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ContestFightResultUIPanel:Create(para)
	local p_name = "ContestFightResultUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    local fightResult = para.fightResult
    local winUserName = ""
    if fightResult.result == 1 then --进攻方赢
    	winUserName = fightResult.atkUsername
    else --防守方赢
    	winUserName = fightResult.defUsername
    end
    local tips = winUserName.." 获得了胜利！"
    self.panel.dialog_msg_txt:setString(tips)

    function ContestFightResultUIPanel_click()
        BtnSoundEffect() 
        self:Hide() 
        self:Release() 
        if fightResult.comeFrom ~= nil and fightResult.comeFrom ~= "" then
            LayerManager.back("FightPanel",fightResult.comeFrom)
        else
            --LayerManager.back("FightPanel","RepairRoomUIPanel")
        end
    end

    self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(ContestFightResultUIPanel_click)
    self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(ContestFightResultUIPanel_click)

    return self.panel
end


--退出
function ContestFightResultUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ContestFightResultUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function ContestFightResultUIPanel:Show()
	self.panel.layer:setVisible(true)
end