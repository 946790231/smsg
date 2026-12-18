--擂台赛战报框
--zhc(Gavin)
RepairDeFightResultUIPanel = {
	panel,
}

function RepairDeFightResultUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function RepairDeFightResultUIPanel:Create(para)
	local p_name = "RepairDeFightResultUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    local fightResult = para.fightResult
    local winUserName = fightResult.atkUsername --攻击名
    local defUsername = fightResult.defUsername --防守名
    self.panel.title:setVisible(false)
    local x,y = self.panel.title:getPosition()
    if fightResult.result == 1 then --进攻方赢
        local tips = "主公，没能守住修炼室哟！        Σ(￣ロ￣lll)"
        self.panel.dialog_msg_txt:setString(tips)
        local cc = CreateCCSprite("Repair/defDef_title.png")
        self.panel.layer:addChild(cc,1)
        cc:setPosition(ccp(x,y))
    else --防守方赢
        local tips = "恭喜主公，守住了修炼室(>ω< )"
        self.panel.dialog_msg_txt:setString(tips)
        local cc = CreateCCSprite("Repair/defWin_title.png")
        self.panel.layer:addChild(cc,1)
        cc:setPosition(ccp(x,y))
    end
    
    function RepairDeFightResultUIPanel_click()
        BtnSoundEffect() 
        self:Hide() 
        self:Release() 
        if fightResult.comeFrom ~= nil and fightResult.comeFrom ~= "" then
            LayerManager.back("FightPanel",fightResult.comeFrom)
        else
            cclog("RepairDeFightResultUIPanel_click has a nil value(fightResult.comeFrom)")
            --LayerManager.back("FightPanel","RepairRoomUIPanel")
        end
    end

    self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(RepairDeFightResultUIPanel_click)
    self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(RepairDeFightResultUIPanel_click)

    return self.panel
end


--退出
function RepairDeFightResultUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function RepairDeFightResultUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function RepairDeFightResultUIPanel:Show()
	self.panel.layer:setVisible(true)
end