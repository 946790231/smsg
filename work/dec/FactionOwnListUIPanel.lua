
--已经加入帮派，帮派列表
FactionOwnListUIPanel = {
	index=1,
}
function FactionOwnListUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionOwnListUIPanel:Create(para)
	local p_name = "FactionOwnListUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)

    local SCROLL_VIEW_W = 310
    local SCROLL_VIEW_H = 70
    local x,y = 285,395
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
		self.panel.wang_name:setString(wang)
	end

	local function showMemberNum(menberNum) --设置成员数量
		self.panel.member_num:setString(menberNum)
	end

	local function showFaction(data)
		if not data then  return end
		showNotice(data.factionNotice)
		-- showRank(data)
		showFactionName(data.factionName)
		showFactionId(data.factionIdToStr)
		showWangName(data.factionMaster)
		local memberString = data.factionMemberNum.."/"..data.factionMemberLimit
		showMemberNum(memberString)
	end


	--获取更多的帮派
	function FactionOwnListUIPanel_getMoreFactionList()
		self:showWaiting()
		self.panel.scroll_view:setTouchEnabled(false)
		self.panel:setListViewOffy(0)
		NetReq.Faction_getFactionListByPage({pn=self.index})
		self.index = self.index + 1
	end

	--获取更多帮派回调
	function FactionOwnListUIPanel_getMoreFactionListCallback(rc)
		self:hideWaiting()
		self.panel.scroll_view:setTouchEnabled(true)
		if rc == 1000 then
			FactionOwnListUIPanel_initUI()
		end
	end

	local function FactionOwnListUIPanel_ItemCall(item,x,y)
		if item.data then
			showFaction(item.data)
		end
	end

	local function FactionOwnListUIPanel_showCall(scroll_view,item,data,i)
		item.item_faction_name:setString(data.factionName or " ") --帮派名 
		item.item_wang_name:setString(data.factionMaster or " ") --帮主名
		local memberString = data.factionMemberNum.."/"..data.factionMemberLimit
		item.item_member_num:setString(memberString or "")
	end


	local function FactionOwnListUIPanel_onMoveCallback()
		if self.panel:getListViewOffY() and tonumber(self.panel:getListViewOffY()) > 40 then
			if #self._dataList >= self.index * 20 then 
				FactionOwnListUIPanel_getMoreFactionList()
			end
		end
	end

	function FactionOwnListUIPanel_initUI()
		-- local listView_offy = self.panel:getListViewOffY()
	    local dataList = DataManager.getFactionList()
	    self._dataList = dataList
	    self.panel:InitListView(dataList,{},FactionOwnListUIPanel_showCall,FactionOwnListUIPanel_ItemCall,nil,nil,nil,nil,nil,nil,FactionOwnListUIPanel_onMoveCallback)
	end
	FactionOwnListUIPanel_initUI()
	showFaction(self._dataList[1])
    return panel
end



--退出
function FactionOwnListUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionOwnListUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionOwnListUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionOwnListUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionOwnListUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end