--消耗返利
--ZHC
--
TheCumulativeConsumptionRebateUIPanel = {
	data = nil,
}

function TheCumulativeConsumptionRebateUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function TheCumulativeConsumptionRebateUIPanel:Create(para)
	local p_name = "DailyConsumptionRebateUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	local descData = DataManager.getSystemActivityListItemById(28)
	if descData then
		self.panel.events_time_desc:setString(descData.describe)
		self.panel.events_rule_desc:setString(descData.title)
	end
    
	--回调领取奖励物品
	function TheCumulativeConsumptionRebateUIPanel_reward_CallBack(rc,msgObj)
		self:hideWaiting()
		self.g_listView_offy = self.panel:getListViewOffY()
		if rc == 1000 then
			Tips("领取奖励成功")
			self.data.awardList = DataTranslater.tranRebateList(msgObj.srrs)
			self.data.amt = msgObj.amt
			TheCumulativeConsumptionRebateUIPanel_freshList()
		elseif  rc == 2200 then
			Tips("活动已停止")
		elseif  rc == 2001 then
			Tips("该奖励已领取")
		elseif  rc == 2002 then
			Tips("消耗元宝不足")
		elseif rc == 2003 then
			Tips("武将背包不足")
		elseif rc == 2004 then
			Tips("装备背包不足")
		end
	end

	--刷新界面上的东西
	function TheCumulativeConsumptionRebateUIPanel_freshList() 
		local idx = {}
		local rewardList = self.data.awardList

		--创建项回调
		local function OnItemShowCallback(scroll_view,item,data,i)
		 	local ts = self.data.amt
		 	local tlm = data.gold or nil
			local st = data.isGet or nil
			if ts > tlm then
				item["goods_name"]:setString(tlm.."/"..tlm)
			else
				item["goods_name"]:setString(ts.."/"..tlm)
			end
			item['list_recharge']:setString(tlm)
			if st == 1  then --可以领取
				
			elseif st == 2 then --已领取 
				local lTexture=CCTextureCache:sharedTextureCache():addImage("common/button94_disable.png")
				item["reward_button"]:setTexture(lTexture)
				local texture=CCTextureCache:sharedTextureCache():addImage("5.UITask/getOver_txt_img.png")
				item["reward_text"]:setTexture(texture)
			elseif st == 3 then --不可领取
				local texture=CCTextureCache:sharedTextureCache():addImage("common/button94_disable.png")
				item["reward_button"]:setTexture(texture)
			end

			--设置title
			local title = CCTextureCache:sharedTextureCache():addImage("events/reDailyPay.png")
			item['single_money']:setTexture(title)

			--获取礼包详情tab
		    local gifts = data.dropToolList
		    if #gifts == 0 then Tips("无奖励数据") return end
		    for i=1,#gifts do
		        --设置礼物图片
		        local texture=CCTextureCache:sharedTextureCache():addImage(gifts[i].icon)
			    item["head_img"..i]:setTexture(texture)   
			    item["name_text"..i]:setString(gifts[i].name)
			    --武将背包上限跟道具背包上限道具特殊处理
			    if (gifts[i].toolId == 6 and gifts[i].toolType == 6) or (gifts[i].toolId == 7 and gifts[i].toolType == 7) then
			    	item["name_num"..i]:setString("X"..gifts[i].toolNum/5)
			    else
			    	item["name_num"..i]:setString("X"..gifts[i].toolNum)
			    end	
			    local info = DataManager.getToolsInfoByToolTypeAndId(gifts[i])
				local path
				if info then
					path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor) ..".png"
				else
					path = "10.UIHelp/handbook_icon_frame_0.png"
				end
				local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
				item["iconbox"..i]:setTexture(bg_textture)
			    item["head_img"..i]:setVisible(true)
			    item["iconbox"..i]:setVisible(true)
			    item["exchange_bg"..i]:setVisible(true)
			    item["name_text"..i]:setVisible(true)
			    item["name_num"..i]:setVisible(true)
			end
		end	

		--触摸回调
		function TheCumulativeConsumptionRebateUIPanel_ItemCall(item,x,y)
			if x > 345 and x < 435 and item.data.isGet == 1  then
				self:showWaiting()
				NetReq.Activity_receiveReduceRebates({id = item.data.id})
			end
		end
		if self.panel then
			self.panel:InitListView(rewardList,idx,OnItemShowCallback,TheCumulativeConsumptionRebateUIPanel_ItemCall,self.g_listView_offy)
		end
	end

	--获取奖励列表回调
	function TheCumulativeConsumptionRebateUIPanel_getReduceRebateCall(msgObj)
		self:hideWaiting()
		self.data = msgObj
		TheCumulativeConsumptionRebateUIPanel_freshList()
	end
	
	--请求每日消耗返利接口
	self:showWaiting()
	NetReq.Activity_getReduceRebate({tp=2})
    return self.panel
end

--退出
function TheCumulativeConsumptionRebateUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self.data = nil
		self = nil
	end
end

--隐藏
function TheCumulativeConsumptionRebateUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function TheCumulativeConsumptionRebateUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function TheCumulativeConsumptionRebateUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TheCumulativeConsumptionRebateUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end