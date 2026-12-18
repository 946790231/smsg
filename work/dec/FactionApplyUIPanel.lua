
--帮派成员界面
FactionApplyUIPanel = {}
function FactionApplyUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionApplyUIPanel:Create(para)
	local p_name = "FactionApplyUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
    
    local function memberName(string)
   		self.panel.user_name:setString(string)
   	end

   	local function memberLevel(level)
   		self.panel.level_txt:setString("Lv."..level)
   	end

   	local function memberVipLevel(vlevel)
   		self.panel.vip_value:setString(vlevel)
   	end

   	local function memberRank(rank)
   		self.panel.rank_txt:setString(rank)
   	end

    function showAndHideElement(vis)
      self.panel.bg:setVisible(vis)
      self.panel.faction_name_bg:setVisible(vis)
      self.panel.rank_img:setVisible(vis)
      self.panel.vip:setVisible(vis)
      self.panel.button_disagree:setVisible(vis)
      self.panel.button_disagree_btn.item:setVisible(vis)
      self.panel.button_agree:setVisible(vis)
      self.panel.button_agree_btn.item:setVisible(vis)
      self.panel.user_name:setVisible(vis)
      self.panel.vip_value:setVisible(vis)
      self.panel.rank_txt:setVisible(vis)
      self.panel.level_txt:setVisible(vis)
  end

   	function FactionApplyUIPanel_show(data)
   		if not data then showAndHideElement(false) return end
      showAndHideElement(true)
   		memberName(data.username)
   		memberLevel(data.level)
   		memberVipLevel(data.vipLevel)
   		memberRank(data.rank)
   		self._data = data

      local userFactionInfo = DataManager.getUserFactionInfo()
      if userFactionInfo.factionMasterID == DataManager.getUserPlayerId() then
          self.panel.button_disagree:setVisible(true)
          self.panel.button_disagree_btn.item:setVisible(true)
          self.panel.button_agree:setVisible(true)
          self.panel.button_agree_btn.item:setVisible(true)
      else
          self.panel.button_disagree:setVisible(false)
          self.panel.button_disagree_btn.item:setVisible(false)
          self.panel.button_agree:setVisible(false)
          self.panel.button_agree_btn.item:setVisible(false)
      end
   	end

   	local function itemCall(item,x,y)
   		if item.data then
   			FactionApplyUIPanel_show(item.data)
   		end
   	end

   	local function itemShow(scroll_view,item,data,i)
   		item.item_user_name:setString(data.username)
   		item.item_vip_value:setString(data.vipLevel)
   		item.item_level_txt:setString("Lv"..data.level)
   	end

   	function FactionApplyUIPanel_initUI()
   		local listView_offy = self.panel:getListViewOffY()
   		local dataList = DataManager.getFactionApplyList()
   		self._dataList = dataList
   		self.panel:InitListView(dataList,{},itemShow,itemCall,listView_offy)
   	end

   	FactionApplyUIPanel_initUI()
   	FactionApplyUIPanel_show(self._dataList[1])

   	function FactionApplyUIPanel_dealWithApply(index)
   		if not self._data then return end
   		self:showWaiting()
   		if index == 0 then
   			NetReq.Faction_approveAddFaction({pid=self._data.playerId,flag=2})
   		elseif index == 1 then
   			NetReq.Faction_approveAddFaction({pid=self._data.playerId,flag=1})
   		end
   	end

   	function FactionApplyUIPanel_dealWithApplyCall(msgObj)
   		self:hideWaiting()
   		if msgObj.rc == 1000 then
   			Tips("操作成功")
   			FactionApplyUIPanel_initUI()
   			FactionApplyUIPanel_show(self._dataList[1])
   		elseif msgObj.rc == 2001 then
   			Tips("您不是帮主")
   		elseif msgObj.rc == 2002 then
   			Tips("他已加入别的帮派")
   		elseif msgObj.rc == 2003 then
   			Tips("您的帮派已经满员")
   		else
   			Tips("msgObj.rc=="..msgObj.rc)
   		end
   	end


   	self.panel.button_disagree_btn.item:registerScriptTapHandler(function() FactionApplyUIPanel_dealWithApply(0) end)
   	self.panel.button_agree_btn.item:registerScriptTapHandler(function() FactionApplyUIPanel_dealWithApply(1) end)
    return panel
end

--退出
function FactionApplyUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionApplyUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionApplyUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionApplyUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionApplyUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end