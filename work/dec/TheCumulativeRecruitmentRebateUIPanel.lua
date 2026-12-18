--累计招募返利
--ZHC
--
TheCumulativeRecruitmentRebateUIPanel = {
	data = nil,
}
function TheCumulativeRecruitmentRebateUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function TheCumulativeRecruitmentRebateUIPanel:Create(para)
	local p_name = "TheRecruitmentOfRebateUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

    local descData = DataManager.getSystemActivityListItemById(26)
	if descData then
		self.panel.events_time_desc:setString(descData.describe)
		self.panel.events_rule_desc:setString(descData.title)
	end

	--回调领取奖励物品
	function TheCumulativeRecruitmentRebateUIPanel_reward_CallBack(rc,msgObj)
		self:hideWaiting()
		self.g_listView_offy = self.panel:getListViewOffY()
		if rc == 1000 then
			Tips("领取奖励成功")
			self.data.awardList = DataTranslater.tranRecruitList(msgObj.strs)
			self.data.bts = msgObj.bts
			self.data.ats = msgObj.ats
			TheCumulativeRecruitmentRebateUIPanel_freshList()
		elseif  rc == 2200 then
			Tips("活动已停止")
		elseif  rc == 2001 then
			Tips("该奖励已领取")
		elseif  rc == 2002 then
			Tips("招募次数不足")
		elseif rc == 2003 then
			Tips("武将背包不足")
		elseif rc == 2004 then
			Tips("装备背包不足")
		end
	end


	--刷新界面上的东西
	function TheCumulativeRecruitmentRebateUIPanel_freshList() 
		local idx = {}
		local rewardList = self.data.awardList
		--创建项回调
		local function OnItemShowCallback(scroll_view,item,data,i)
			local guang_times = self.data.ats 	--广招豪杰次数
			local da_times = self.data.bts 		--大摆筵席次数
			local times = data.times 			--item完成需要的次数
			local st = data.isGet or nil
			item['list_recharge']:setString(times)
			if data.type == 1 or data.type == 3 then --1：每日豪杰，2：每日宴席，3：累计豪杰，4累计宴席
				if guang_times > times then
					item["goods_name"]:setString(times.."/"..times)
				else
					item["goods_name"]:setString(guang_times.."/"..times)
				end
			elseif data.type == 2 or data.type == 4 then
				if da_times > times then
					item["goods_name"]:setString(times.."/"..times)
				else
					item["goods_name"]:setString(da_times.."/"..times)
				end
			end
			--设置title
			local title = CCTextureCache:sharedTextureCache():addImage(self:getTitlePath(data.type))
			item['single_money']:setTexture(title)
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
		function TheCumulativeRecruitmentRebateUIPanel_ItemCall(item,x,y)
			if x > 345 and x < 435 and item.data.isGet == 1  then
				self:showWaiting()
				NetReq.Activity_receiveTavernRebates({id = item.data.id})
			end
		end
		if self.panel then
			self.panel:InitListView(rewardList,idx,OnItemShowCallback,TheCumulativeRecruitmentRebateUIPanel_ItemCall,self.g_listView_offy)
		end
	end

	--获取奖励列表回调
	function TheCumulativeRecruitmentRebateUIPanel_getReduceRebateCall(msgObj)
		self:hideWaiting()
		self.data = msgObj
		TheCumulativeRecruitmentRebateUIPanel_freshList()
	end

	--请求累计招募接口
	self:showWaiting()
	NetReq.Activity_getTavernRebates({tp=2})

    return self.panel
end

--根据类型获取响应的图片path
function TheCumulativeRecruitmentRebateUIPanel:getTitlePath(types)
	if types == 1 then
		return "events/dailyGuangJiaoHaoJie.png"
	elseif types == 2 then
		return "events/dailyDaBaiYanXi.png"
	elseif types == 3 then
		return "events/reDailyGuangJiaoHaoJie.png"
	elseif types == 4 then
		return "events/reDailyDaBaiYanXi.png"
	end
	return ""
end

--退出
function TheCumulativeRecruitmentRebateUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self.data = nil
		self = nil
	end
end

--隐藏
function TheCumulativeRecruitmentRebateUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function TheCumulativeRecruitmentRebateUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function TheCumulativeRecruitmentRebateUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TheCumulativeRecruitmentRebateUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end