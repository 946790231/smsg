
--帮派成员界面
FactionMemberUIPanel = {}
function FactionMemberUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionMemberUIPanel:Create(para)
	local p_name = "FactionMemberUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
    
   	local function memberName(string)
   		self.panel.user_name:setString(string)
   	end

   	local function memberLevel(level)
   		self.panel.level_txt:setString("Lv."..level)
   	end

   	local function isFactionMemberMaster(value)
   		self.panel.wang:setVisible(value)
   	end

   	local function memberVipLevel(vlevel)
   		self.panel.vip_value:setString(vlevel)
   	end

   	local function memberRank(rank)
   		self.panel.rank_txt:setString(rank)
   	end

    function setKickButtonVis(vis)
       self.panel.button_kick:setVisible(vis)
       self.panel.button_kick_btn.item:setVisible(vis)
    end

    function showAndHideElement(vis)
     
  end

   	function FactionMemberUIPanel_show(data)
   		if not data then showAndHideElement(false) return end
      showAndHideElement(true)
   		memberName(data.username)
   		memberLevel(data.level)
   		isFactionMemberMaster(data.playerId == DataManager.getWangPlayerId())
   		memberVipLevel(data.vipLevel)
   		memberRank(data.rank)
   		
      local vis = false
      if DataManager.getUserPlayerId() == DataManager.getWangPlayerId() then
         vis = true
         if  DataManager.getWangPlayerId() == data.playerId then
           vis = false
         end
      else
         vis = false
      end

      setKickButtonVis(vis)
      self._data = data
   	end

   	local function itemCall(item,x,y)
   		if item.data then
   			FactionMemberUIPanel_show(item.data)
   		end
   	end

   	local function itemShow(scroll_view,item,data,i)
   		item.item_user_name:setString(data.username)
   		item.item_vip_value:setString(data.vipLevel)
   		item.item_wang:setVisible(data.playerId == DataManager.getWangPlayerId())
   	end

   	function FactionMemberUIPanel_initUI()
   		local listView_offy = self.panel:getListViewOffY()
   		local dataList = DataManager.getFactionMemberList()
   		self._dataList = dataList
   		self.panel:InitListView(dataList,{},itemShow,itemCall,listView_offy)
   	end
   	FactionMemberUIPanel_initUI()
   	FactionMemberUIPanel_show(self._dataList[1])

   	function FactionMemberUIPanel_kickMember()
   		 self:showWaiting()
       NetReq.Faction_kickFaction({pid=self._data.playerId})
   	end

   	function FactionMemberUIPanel_kickMemberCall(msgObj)
      self:hideWaiting()
   		if msgObj.rc == 1000 then
        Tips("开除成员成功")
        FactionMemberUIPanel_initUI()
        FactionMemberUIPanel_show(self._dataList[1])
      elseif msgObj.rc == 2001 then
        Tips("您不是帮主，没有权限开除人员")
      elseif msgObj.rc == 2002 then
        Tips("帮主不能被开除")
      else
        Tips("msgObj.rc="..msgObj.rc)
      end
   	end

    function FactionMemberUIPanel_showKick()
        local function dialogCall()
          FactionMemberUIPanel_kickMember()
        end
        local tips = "是否开除该成员？"
        DialogPanel.ShowMsg(tips,1, dialogCall)
    end
   
   	self.panel.button_kick_btn.item:registerScriptTapHandler(function() FactionMemberUIPanel_showKick() end)
    return panel
end

--退出
function FactionMemberUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionMemberUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionMemberUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionMemberUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionMemberUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end