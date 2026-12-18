
--帮派聊天界面
FactionHomePageUIPanel = {}
function FactionHomePageUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionHomePageUIPanel:Create(para)
	local p_name = "FactionHomePageUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)

    local function showNotice(string)
    	self.panel.dialog_msg_txt:setString(string or "")
    end
    
    local function showRank(rank) --显示排名
		self.panel.rank_txt:setString(rank)
	end

	local function showFactionName(factionName) --显示帮派名
		self.panel.faction_name:setString(factionName)
	end

	local function showFactionId(factionId) --帮派ID
		self.panel.faction_id_txt:setString(factionId)
	end

	local function showWangName(wang) --设置帮主名
		self.panel.wang_name:setString("帮主："..wang)
	end

	local function showMemberNum(menberNum) --设置成员数量
		self.panel.member_num:setString(menberNum)
	end

	local data = DataManager.getUserFactionInfo()
	showFactionName(data.factionName)
	showFactionId(data.factionIdToStr)
	showWangName(data.factionMaster)
	local memeberString = data.factionMemberNum.."/"..data.factionMemberLimit
	showMemberNum(memeberString)
	showNotice(data.factionNotice)
	if tostring(DataManager.getUserPlayerId()) == tostring(data.factionMasterID) then
		self.panel.button_save:setVisible(true)
		self.panel.button_save_btn.item:setVisible(true)
		self.panel.button_edit:setVisible(true)
		self.panel.button_edit_btn.item:setVisible(true)
	else
		self.panel.button_save:setVisible(false)
		self.panel.button_save_btn.item:setVisible(false)
		self.panel.button_edit:setVisible(false)
		self.panel.button_edit_btn.item:setVisible(false)
	end
	

	--保存
	function FactionHomePageUIPanel_save()
		local factionNotice = self.panel.dialog_msg_txt:getString()
		if not factionNotice or factionNotice == "" then Tips("请输入内容") return end
		self:showWaiting()
		NetReq.Faction_saveFactionNotice({fn = factionNotice})
	end

	--保存回调
	function FactionHomePageUIPanel_saveCall(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips("保存成功")
		elseif msgObj.rc == 2001 then
			Tips("您还不是帮主")
		elseif msgObj.rc == 2002 then
			Tips("公告不能为空")
		elseif msgObj.rc == 2003 then
			Tips("公告太长")
		elseif msgObj.rc == 2004 then
			Tips("公告含有非法字符")
		else
			Tips("msgObj.rc="..msgObj.rc)
		end
	end

	--编辑
	function FactionHomePageUIPanel_edit()
		require("FactionEditNoticeUIPanel")
		local factionEditNoticeUIPanel = FactionEditNoticeUIPanel:New()
		local factionEditNotice = factionEditNoticeUIPanel:Create({callback=function(str) showNotice(str)  end})
		CurrentRunningScene():addChild(factionEditNotice.layer,9999)
	end

	self.panel.button_save_btn.item:registerScriptTapHandler(function()FactionHomePageUIPanel_save() end)
	self.panel.button_edit_btn.item:registerScriptTapHandler(function()FactionHomePageUIPanel_edit()end)
    return panel
end

--退出
function FactionHomePageUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionHomePageUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionHomePageUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionHomePageUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionHomePageUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end