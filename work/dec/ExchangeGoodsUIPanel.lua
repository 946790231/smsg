--单笔充值
--Terry
--
require('GoldConsumerTipsUIPanel')
ExchangeGoodsUIPanel = {
_dataList = nil,
_selectId = nil,
g_listView_offy = nil
}

function ExchangeGoodsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function ExchangeGoodsUIPanel:Create(para)
	local p_name = "ExchangeGoodsUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	local descData = DataManager.getSystemActivityListItemById(7)
	if descData then
		self.panel.events_time_desc:setString(descData.title)
		self.panel.events_rule_desc:setString(descData.describe)
	end
	
	function ExchangeGoodsUIPanel_freshList(dataList) 
		local idx = {
			--item_list_recharge = "recharge",
		 }
		 --创建项回调
		 local function OnItemShowCallback(scroll_view,item,data,i)
			local preItems = data.preExchangeItems
			local postItems = data.postExchangeItems
			local count = #preItems
			for k=count+1,3,1 do
				item["head_img"..k]:setVisible(false)
				item["iconbox"..k]:setVisible(false)
				item["exchange_bg"..k]:setVisible(false)
				item["name_text"..k]:setVisible(false)
				item["name_num"..k]:setVisible(false)
				item["head_bg"..k]:setVisible(false)
			end
			--需兑换的东西
			for k,v in pairs(preItems) do
				local info = DataManager.getToolsInfoByToolTypeAndId(v)
				local imgId = info.icon
				local imgId1,toolName = DataManager.getToolExchangeInfo(v)
				local texture = CreateCCSprite(imgId)
				local path
				if info then
					path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor) ..".png"
				else
					path = "10.UIHelp/handbook_icon_frame_0.png"
				end
				local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
				item["iconbox"..k]:setTexture(bg_textture)
				item["head_img"..k]:setTexture(texture:getTexture())
				item["name_text"..k]:setString(toolName)
				item["name_num"..k]:setString("X"..v.toolNum)
				if v.toolType == 1 then
					item.showConsumerTip = true
					item.consumerNum = v.toolNum
				end	
			end
			
			--兑换的东西
			for k,v in pairs(postItems) do
				local imgId,toolName = DataManager.getToolExchangeInfo(v)
				local texture=CCTextureCache:sharedTextureCache():addImage(imgId)
				local info = DataManager.getToolsInfoByToolTypeAndId(v)
				local path
				if info then
					path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor) ..".png"
				else
					path = "10.UIHelp/handbook_icon_frame_0.png"
				end
				local bg_textture = CreateCCSprite(path)
				item["iconbox"..k+3]:setTexture(bg_textture:getTexture())
				item["head_img"..k+3]:setTexture(texture)
				item["name_text"..k+3]:setString(toolName)
				item["name_num"..k+3]:setString("X"..v.toolNum)
			end
			
			item.goods_name:setString(data.ut.."/"..data.st)
			if data.ut >= data.st then
				local btnTexture=CCTextureCache:sharedTextureCache():addImage("common/button84_red_disable.png")
				item.button84_red_normal:setTexture(btnTexture)
			end
			
		 end	
		
		--触摸回调
		function ExchangeGoodsUIPanel_ItemCall(item,x,y)
			if x > 365 and x < 460 and item.data.ut < item.data.st then
				self.exchangeId = nil
				if item.showConsumerTip then
					local userGold=DataManager.getUserInfoGold()
					if userGold < item.consumerNum then
						Tips("元宝不够啦，请充值！")
					else 
						-- 二次确认兑换框
						
						local rf = GoldConsumerTipsUIPanel:New()
						self.exchangeId = item.data.exchangeId
						local para={gold_num=item.consumerNum,btnCallback=sure_toolExchange}
						self.exchangeId = item.data.exchangeId
						local tempPanel=rf:Create(para)
        				rf:Show()
        				self.panel.layer:addChild(tempPanel.layer)	
					end	
				else
					self.exchangeId = item.data.exchangeId
					sure_toolExchange()	
				end	
			end
		end
		if self.panel then
			self.panel:InitListView(dataList,idx,OnItemShowCallback,ExchangeGoodsUIPanel_ItemCall,self.g_listView_offy)
		end
	end

-- 确定兑换
	function sure_toolExchange()
		self:showWaiting()
		self._selectId = self.exchangeId
		NetReq.Activity_toolExchange(self.exchangeId,1) --目前支持1兑换
		NetHttpReq.sendDot(80+tonumber(self.exchangeId))
	end

	function ExchangeGoodsUIPanel_Activity_toolExchange(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips('兑换成功')
			for k,v in pairs(self._dataList)do
				if self._selectId == v.exchangeId then
					self._dataList[k].ut = self._dataList[k].ut + 1
					break
				end
			end
			self.g_listView_offy = self.panel:getListViewOffY()
			ExchangeGoodsUIPanel_freshList(self._dataList)
		elseif msgObj.rc == 2001 then
			Tips('用户道具数量不足')
		elseif msgObj.rc == 2103 then
			Tips('活动时间已过')
		elseif msgObj.rc == 2007 then
			Tips('作为材料的武将被锁定')	
		end
	end
	
	--物品兑换计数返回
	function ExchangeGoodsUIPanel_Activity_toolExchangeCount(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			if msgObj.dt and msgObj.dt.extc then
				local extc = msgObj.dt.extc
				--local dataList = DataManager.getToolExchange()
				local dataList = DataTranslater.tranActivityCollocation(msgObj.dt.ecl)
				for k,v in pairs(dataList)do
					dataList[k].ut = 0
					dataList[k].st = 3
					for m,n in pairs(extc) do
						if n.uextId == v.exchangeId then
							dataList[k].ut = n.ut
							dataList[k].st = n.st
							break
						end
					end
				end
				self._dataList = dataList
				ExchangeGoodsUIPanel_freshList(dataList)
			end
		end
	end
	
	--物品兑换计数
	self:showWaiting()
	NetReq.Activity_toolExchangeCount()
	
    return self.panel
end

--退出
function ExchangeGoodsUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ExchangeGoodsUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ExchangeGoodsUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function ExchangeGoodsUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ExchangeGoodsUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end