

--尚未加入帮派，帮派列表
FactionListUIPanel = {
	index = 1,
	_data = {},
}
function FactionListUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionListUIPanel:Create(para)
	local p_name = "FactionListUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)

    local SCROLL_VIEW_W = 310
    local SCROLL_VIEW_H = 70
    local x,y = 285,461
    local element_Layer = CCLayer:create()
    local item_layer = CCLayer:create()
    local scroll_view = CCScrollView:create()
	scroll_view:setAnchorPoint(ccp(0,0))
	scroll_view:setViewSize(CCSizeMake(SCROLL_VIEW_W,SCROLL_VIEW_H))  
	scroll_view:setDirection(1) -- 方向
	scroll_view:setTouchEnabled(true)  
	scroll_view:setContentOffset(ccp(0,0))
	scroll_view:setPosition(ccp(x-SCROLL_VIEW_W/2,y-SCROLL_VIEW_H/2)) 
	scroll_view:setContainer(item_layer)
	self.panel.layer:addChild(scroll_view)

	DataManager.saveCurInterface("FactionListUIPanel")
	item_layer:addChild(element_Layer)

	local function showNotice(notice) --显示公告
		element_Layer:removeAllChildrenWithCleanup(true)
		local line = CreateLabel(notice or " ",nil,16,ccc3(255,255,255),0,CCSize(310,0)) 
		local size = line:getContentSize()
		line:setPosition(ccp(0,size.height/2))
		element_Layer:addChild(line)
		element_Layer:setContentSize(CCSizeMake(size.width,size.height))
		item_layer:setContentSize(CCSizeMake(size.width,size.height))
		
		scroll_view:setContentOffset(ccp(0,70-size.height))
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

	function showAndHideElement(vis)
		self.panel.faction_name:setVisible(vis)
		self.panel.faction_id_txt:setVisible(vis)
		self.panel.wang_name:setVisible(vis)
		self.panel.member_num:setVisible(vis)
		self.panel.faction_name_bg:setVisible(vis)
		self.panel.member_img:setVisible(vis)
		self.panel.faction_notice:setVisible(vis)
		self.panel.faction_id_img:setVisible(vis)
		self.panel.notice_bg:setVisible(vis)
		self.panel.faction_bg:setVisible(vis)
		self.panel.button_apply:setVisible(vis)
		self.panel.button_apply_btn.item:setVisible(vis)
	end

	local function showFaction(data)
		if not data then showAndHideElement(false)  return end
		showAndHideElement(true)
		self._data = data
		showNotice(data.factionNotice)
		-- showRank(data)
		showFactionName(data.factionName)
		showFactionId(data.factionIdToStr)
		showWangName(data.factionMaster)
		local memberString = data.factionMemberNum.."/"..data.factionMemberLimit
		showMemberNum(memberString)
	end

	local function FactionListUIPanel_ItemCall(item,x,y)
		showFaction(item.data)
	end

	local function FactionListUIPanel_showCall(scroll_view,item,data,i)
		item.item_faction_name:setString(data.factionName or " ") --帮派名 
		item.item_wang_name:setString(data.factionMaster or " ") --帮主名
		local memberString = data.factionMemberNum.."/"..data.factionMemberLimit
		item.item_member_num:setString(memberString or "")
	end

	--获取更多的帮派
	function FactionListUIPanel_getMoreFactionList()
		self:showWaiting()
		self.panel.scroll_view:setTouchEnabled(false)
		self.panel:setListViewOffy(0)
		NetReq.Faction_getFactionListByPage({pn=self.index})
		self.index = self.index + 1
	end

	--获取更多帮派回调
	function FactionListUIPanel_getMoreFactionListCallback(rc)
		self:hideWaiting()
		self.panel.scroll_view:setTouchEnabled(true)
		if rc == 1000 then
			FactionListUIPanel_initUI()
		end
	end

	local function FactionListUIPanel_onMoveCallback()
		if self.panel:getListViewOffY()  and  tonumber(self.panel:getListViewOffY()) > 10 then
			if #self._dataList >= self.index * 20 then
				FactionListUIPanel_getMoreFactionList()	
			end	
		end
	end

	function FactionListUIPanel_initUI()
		local listView_offy = self.panel:getListViewOffY()
	    local dataList = DataManager.getFactionList()
	    self._dataList = dataList
	    self.panel:InitListView(dataList,{},FactionListUIPanel_showCall,FactionListUIPanel_ItemCall,nil,nil,nil,nil,nil,nil,FactionListUIPanel_onMoveCallback)
	end
	FactionListUIPanel_initUI()
	showFaction(self._dataList[1])

	--申请
	function FactionListUIPanel_applyFaction()
		if not self._data then return end
		self:showWaiting()
		NetReq.Faction_applyForFaction({fid = self._data.factionId})
	end

	--申请回调
	function FactionListUIPanel_applyFactionCall(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips("您已成功申请，请耐心等待……")
		elseif msgObj.rc == 2001 then
			Tips("主公，您等级不足")
		elseif msgObj.rc == 2002 then
			Tips("主公，您已经加入帮派")
		elseif msgObj.rc == 2003 then
			Tips("您已经申请该帮派")
		end
	end

	--创建帮派回调
	function FactionListUIPanel_createNetCall(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips("创建帮派成功")
			LayerManager.jump("HomePanel","FactionUIPanel")
		elseif msgObj.rc == 2001 then
			Tips("玩家等级不足")
		elseif msgObj.rc == 2002 then
			Tips("银币不足")
		elseif msgObj.rc == 2003 then
			Tips("名字为空")
		elseif msgObj.rc == 2004 then
			Tips("名字过长")
		elseif msgObj.rc == 2005 then
			Tips("含有非法字符")
		elseif msgObj.rc == 2006 then
			Tips("您已经拥有帮派")
		elseif msgObj.rc == 2007 then
			Tips("帮派名字已经有了")
		elseif msgObj.rc == 2008 then
			Tips("建帮令不足")
		else
			Tips("msgObj.rc="..msgObj.rc)
		end
	end

	--创建框回调
	function FactionListUIPanel_createFactionCall(str)
		self:showWaiting()
		NetReq.Faction_createFaction({fn = str})
	end

	--弹出创建框
	function FactionListUIPanel_createFaction()
		require("FactionCreateUIPanel")
		local factionCreateUIPanel = FactionCreateUIPanel:New()
		local factionPanel = factionCreateUIPanel:Create({callbackFunc = FactionListUIPanel_createFactionCall})
		self.panel.layer:addChild(factionPanel.layer)
	end

	--事件注册
	self.panel.button_apply_btn.item:registerScriptTapHandler(function()FactionListUIPanel_applyFaction()end)
	self.panel.button_createFaction_btn.item:registerScriptTapHandler(function()FactionListUIPanel_createFaction()end)
    return panel
end



--退出
function FactionListUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionListUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionListUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionListUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionListUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end