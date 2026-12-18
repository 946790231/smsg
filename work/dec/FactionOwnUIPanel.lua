require("FactionOwnUIPanelTab")
require("FactionChatUIPanel") --聊天界面
require("FactionHomePageUIPanel") --帮派主页
require("FactionMemberUIPanel")--帮派成员列表
require("FactionOwnListUIPanel")--帮派列表
require("FactionApplyUIPanel") --申请列表

--拥有帮派主界面
FactionOwnUIPanel = {
	root_layer,
	curIndex=2,
}
function FactionOwnUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionOwnUIPanel:Create(para)
	local p_name = "FactionOwnUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)

    self.root_layer = CCLayer:create()
    self.panel.layer:addChild(self.root_layer)

     --添加tab
	local function selectTab_func(index)
		self.root_layer:removeAllChildrenWithCleanup(true)
		if index == 1 then --聊天界面 暂时先放一边
			DataManager.saveCurInterface("FactionChatUIPanel")
			local factionChatUIPanel = FactionChatUIPanel:New()
			local factionChatPanel = factionChatUIPanel:Create()
			self.root_layer:addChild(factionChatPanel.layer)
		elseif index == 2 then --帮派主页
			DataManager.saveCurInterface("FactionHomePageUIPanel")
			local factionHomePageUIPanel = FactionHomePageUIPanel:New()
			local factionHomePagePanel = factionHomePageUIPanel:Create()
			self.root_layer:addChild(factionHomePagePanel.layer)
		elseif index == 3 then --帮派成员
			DataManager.saveCurInterface("FactionMemberUIPanel")
			local factionMemberUIPanel = FactionMemberUIPanel:New()
			local factionMemberPanel = factionMemberUIPanel:Create()
			self.root_layer:addChild(factionMemberPanel.layer)
		elseif index == 4 then --申请列表
			DataManager.saveCurInterface("FactionApplyUIPanel")
			local factionApplyUIPanel = FactionApplyUIPanel:New()
			local factionApplyPanel = factionApplyUIPanel:Create()
			self.root_layer:addChild(factionApplyPanel.layer)
		elseif index == 5 then --帮派列表
			DataManager.saveCurInterface("FactionOwnListUIPanel")
			local factionOwnListUIPanel = FactionOwnListUIPanel:New()
			local factionOwnUIPanel = factionOwnListUIPanel:Create()
			self.root_layer:addChild(factionOwnUIPanel.layer)
		else
			Tips("enter error")
		end
	end
	
	local faction_tab = FactionOwnUIPanelTab:New()
	local topranktab_layer = faction_tab:create(selectTab_func)	
	self.panel.layer:addChild(topranktab_layer)
	faction_tab:selectTab(self.curIndex)


	--退出帮派
	function FactionOwnUIPanel_exitFaction()
		self:showWaiting()
		NetReq.Faction_quitFaction()
	end

	--退出帮派回调
	function FactionOwnUIPanel_exitFactionCall(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips("退出帮派成功")
			LayerManager.jump("HomePanel","FactionUIPanel")
		elseif msgObj.rc == 2001 then
			Tips("帮主不可以退出帮派")
		else
			Tips("msgObj.rc="..msgObj.rc)
		end
	end

	function FactionOwnUIPanel_showExit()
		local function dialogCall()
			local data = DataManager.getUserFactionInfo()
			if tostring(DataManager.getUserPlayerId()) == tostring(data.factionMasterID) then
				DialogPanel.ShowMsg("您真的这么狠心【解散帮派】吗？",1, function() FactionOwnUIPanel_exitFaction() end)
			else
				FactionOwnUIPanel_exitFaction()
			end
		end
		local tips = "是否退出帮派？"
		DialogPanel.ShowMsg(tips,1, dialogCall)
	end

	function FactionOwnUIPanel_showNotice()
		faction_tab:showMsgNotice()
	end

	function FactionOwnUIPanel_hideNotice()
		DataManager.saveNewMsg(0)
		faction_tab:hideMsgNotice()
	end
   if DataManager.getNewMsg() == 1 then
   		FactionOwnUIPanel_showNotice()
   end

	--注册事件
	self.panel.button_exitFaction_btn.item:registerScriptTapHandler(function() FactionOwnUIPanel_showExit() end)
    return panel
end

--退出
function FactionOwnUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionOwnUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionOwnUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionOwnUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionOwnUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end