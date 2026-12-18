--兑奖页逻辑
--looming
--
require("WarExchangeDialogUIPanel")
WarExchangeUIPanel = {
panel = nil,
g_listView_offy,
waitingUIPanle,
data={},
dialog,
popNum,
}

function WarExchangeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function WarExchangeUIPanel:Create(para)
    local p_name = "WarExchangeUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local panel = self.panel
    local layer = self.panel.layer
    local idx = {
        item_awardName = "awardName",
        item_desc = "desc",
        item_score = "needNum",
    }
	

	--
	function WarExchangeUIPanel_ontouch(e,x,y)
		return true
	end

	local eventLayer = createTranslucentLayer()
	layer:addChild(eventLayer,-1)

	--触摸回调
	function WarExchangeUIPanel_ItemCall(x,item)
		if item.data.isEnable == true then
			self.dialog=WarExchangeDialogUIPanel:New()
			local dialogPanel=self.dialog:Create({product=item.data})
			self.panel.layer:addChild(dialogPanel.layer)
			BtnSoundEffect()
		end
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local head = GetHeadByIdType(data.toolId,data.type)
		item.itemLayer:addChild(head)
		head:setPosition(item.icon:getPosition())
		item["head_sprit"] = head
		for k,v in pairs(item) do
			if self.popNum > data.needNum then
				data.isEnable = true
				-- item.task_statu:setEnabled(true)
				item.task_statu_btn.item:setEnabled(true)	
			else
				data.isEnable = false
				-- item.task_statu:setEnabled(false)
				item.task_statu_btn.item:setEnabled(false)	
			end
			item.task_statu_btn.item['data'] = data
			item.task_statu_btn.item:registerScriptTapHandler(WarExchangeUIPanel_ItemCall)
		end
		
		if i < 3 then
			item.bg_icon:setVisible(true)
		end
	end	

	function transLaterMsgObj(msgObj)
    	local list = {}
    	for i,v in ipairs(msgObj) do
    		local info = {}
    		info.toolId = msgObj[i].tid
    		info.type = msgObj[i].tp
    		info.desc = msgObj[i].dsc
    		info.needNum = msgObj[i].nn --需要的声望
    		info.awardName = msgObj[i].an
    		info.awardId = msgObj[i].id
    		table.insert(list,info)
    	end
    	return list
    end

	function WarExchangeUIPanel_freshList() 
		self.g_listView_offy = self.panel:getListViewOffY()
		self.panel:InitListView(self.data,idx,OnItemShowCallback,nil,self.g_listView_offy)
	end


	--奖励回调
	function WarExchangeUIPanel_netGetAward(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			self.dialog:Release()
			self.popNum = msgObj.dt.num or DataManager.getPop()
			self.panel.pop_value:setString(self.popNum)
			WarExchangeUIPanel_freshList()
			Tips("兑换成功")
		elseif msgObj.rc == 3005 then
			Tips("声望不够")
		elseif msgObj.rc == 3003 then
			Tips("背包已满")
		elseif msgObj.rc == 3004 then
			Tips("背包已满")
		end
	end

	--获取奖励列表
	function WarExchangeUIPanel_netReflesh(msgObj)
		self:hideWaiting()
		self.popNum = DataManager.getPop()
		self.panel.pop_value:setString(self.popNum)
		self.data = transLaterMsgObj(msgObj.dt.al)
		WarExchangeUIPanel_freshList() 
	end
    self.panel.button_back_btn.item:registerScriptTapHandler(function() self:Release() end)

    self:showWaiting()
    NetReq.War_getAwardList()
    return self.panel
end



--退出
function WarExchangeUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function WarExchangeUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function WarExchangeUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(WarExchangeUIPanel_ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function WarExchangeUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function WarExchangeUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end