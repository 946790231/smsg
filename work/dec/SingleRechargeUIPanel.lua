--单笔充值
--Terry
--
SingleRechargeUIPanel = {
}

function SingleRechargeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function SingleRechargeUIPanel:Create(para)
	local p_name = "SingleRechargeUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	local descData = DataManager.getSystemActivityListItemById(8)
	if descData then
		self.panel.events_time_desc:setString(descData.describe)
		self.panel.events_rule_desc:setString(descData.title)
	end
    
	--回调领取奖励物品
	function SingleRechargeUIPanel_reward_CallBack(rc,msgObj)
		self:hideWaiting()
		self.g_listView_offy = self.panel:getListViewOffY()
		if rc == 1000 then
			if not self.panel then return end
			DataManager.setUserOncePayRewards(msgObj)
			SingleRechargeUIPanel_freshList() 
			Tips("领取成功")
		elseif  rc == 2200 then
			Tips("不在活动期间")
		elseif  rc == 2001 then
			Tips("兑换次数已达上限")
		elseif  rc == 2002 then
			Tips("道具数量不足")
		else
			Tips("领取失败")
		end
	end

	function SingleRechargeUIPanel_freshList() 
		local idx = {
			item_list_recharge = "payMoney",
		 }
		
		--单笔充值列表
		local rewardList = DataManager.getUserOncePayRewards()

		--创建项回调
		local function OnItemShowCallback(scroll_view,item,data,i)
		 	local ts = data.times or nil
		 	local tlm = data.timesLimit or nil
			local st = data.status or nil
			--local giftbagId = data.giftbagId or nil
			local count = #data
			item["goods_name"]:setString(ts.."/"..tlm)
			if st ~= 0  then
				local texture=CCTextureCache:sharedTextureCache():addImage("common/button94_disable.png")
				item["reward_button"]:setTexture(texture)
			end
			--获取礼包详情tab
		    local gifts = DataTranslater.tranDropTool(data.giftList) 
		    if #gifts == 0 then Tips("无单笔充值礼包数据") return end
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

		-- 21	点击单笔领取1
		-- 22	点击单笔领取2
		-- 23	点击单笔领取3
		-- 24	点击单笔领取4
		-- 25	点击单笔领取5
		-- 26	点击单笔领取6
		-- 27	点击单笔领取7
		-- 28	点击单笔领取8
		-- 29	点击单笔领取9
		-- 30	点击单笔领取10
		
		--触摸回调
		function SingleRechargeUIPanel_ItemCall(item,x,y)
			if x > 345 and x < 435 and item.data.status == 0  then
				self:showWaiting()
				NetReq.SingleRecharge_getReward(item.data.rewardId)

				NetHttpReq.sendDot(20+tonumber(item.data.rewardId))
			end
		end
		if self.panel then
			self.panel:InitListView(rewardList,idx,OnItemShowCallback,SingleRechargeUIPanel_ItemCall,self.g_listView_offy)
		end
	end
	
	
	SingleRechargeUIPanel_freshList()
	
    return self.panel
end

--退出
function SingleRechargeUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SingleRechargeUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SingleRechargeUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function SingleRechargeUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SingleRechargeUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end