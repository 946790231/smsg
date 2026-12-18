--单笔充值
--Terry
--
AddUpRechargeUIPanel = {
}

function AddUpRechargeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function AddUpRechargeUIPanel:Create(para)
	local p_name = "AddUpRechargeUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

    local descData = DataManager.getSystemActivityListItemById(12)

	if descData then
		self.panel.events_time:setString('活动时间：永久开启')
		self.panel.events_rule:setString('活动规则：充值送好礼，每天充值任意金额都能领取相应好礼，连续拿满30天，奖励越来越丰富！')
	end
  
    
	--回调领取奖励物品
	function AddUpRechargeUIPanel_reward_CallBack(rc,msgObj)
		self:hideWaiting()
		self.g_listView_offy = self.panel:getListViewOffY()
		if rc == 1000 then
			if not self.panel then return end
			DataManager.setUserTotalDayPayRewards(msgObj)
			AddUpRechargeUIPanel_freshList() 
			Tips("领取成功")
		elseif  rc == 2001 then
			Tips("该奖励已经领取")
		elseif  rc == 2002 then
			Tips("未满足领取条件，无法领取")
		else
			Tips("领取失败")
		end
		
	end

	                    --显示武将图标
    function showHeroIcon(systemHeroId)
        local heroBean = DataManager.getHeroBySystemHeroId(systemHeroId)
        local heroIcon = GetHeroHeadForHandbook(heroBean)
        heroIcon:setScale(0.77)
        return heroIcon
    end

    --显示装备图标
    function showEquimentIcon(systemEquimentId)
        local equimentBean = DataManager.getEquipmentBySystemEquipId(systemEquimentId)
        local equimentIcon = GetEquipmentHeadForHandbook(equimentBean)
        equimentIcon:setScale(0.77)
        return equimentIcon
    end
    
    --显示材料图标
    function showToolIcon(toolId,cnt)
        local toolBean = DataManager.getToolById(toolId)
        local toolIcon = GetToolHead(toolBean,cnt)
        toolIcon:setScale(0.77)
        toolIcon['data'] = toolBean
        return toolIcon
    end
    local idx = {
			item_list_day = "day",
    }
    --获取几天奖励列表返回
    function AddUpRechargeUIPanel_getUserTotalDayPayRewardsRq(rc,list)
        self:hideWaiting()

        if rc == 1000 then
                AddUpRechargeUIPanel_freshList()
            
        else
            Tips("读取排行数据出错 rc="..(rc or -1))
        end
    end
	

	function AddUpRechargeUIPanel_freshList() 
		-- reward.rewardId = reward.rid -- 奖厉ID
		-- 	_reward.st = reward.st --领取状态 0 不可领取, 1 可领取 2 已经领取
		--     _reward.dropToolList = reward.tls -- 列表
		--累计充值列表
		local rewardList = DataManager.getUserTotalDayPayRewards()
		 --创建项回调
		local function OnItemShowCallback(scroll_view,item,data,i)
			
             if data.st ~= 1 then
                local texture=CCTextureCache:sharedTextureCache():addImage("common/button94_disable.png")
				item["reward_button"]:setTexture(texture)
             end
             if data.st == 2 then
                local texture=CCTextureCache:sharedTextureCache():addImage("events/receiveed_text.png")
				item["reward_text"]:setTexture(texture)
             end

            
            local gifts = DataTranslater.tranDropTool(data.dropToolList)
		    
		    for i=1,#gifts do
		        --设置礼物图片
		        local texture=CCTextureCache:sharedTextureCache():addImage(gifts[i].icon)
		        local info = DataManager.getToolsInfoByToolTypeAndId(gifts[i])
				local path
				if info then
					path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor) ..".png"
				else
					path = "10.UIHelp/handbook_icon_frame_0.png"
				end
				local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
				item["iconbox"..i]:setTexture(bg_textture)
			    item["head_img"..i]:setTexture(texture)   
			    item["name_text"..i]:setString(gifts[i].name)
			    --武将背包上限跟道具背包上限道具特殊处理
			    if (gifts[i].toolId == 6 and gifts[i].toolType == 6 ) or (gifts[i].toolId == 7 and gifts[i].toolType == 7) then
			    	item["name_num"..i]:setString("X"..gifts[i].toolNum/5)
			    else
			    	item["name_num"..i]:setString("X"..gifts[i].toolNum)
			    end	


			    item["head_img"..i]:setVisible(true)
			    item["iconbox"..i]:setVisible(true)
			    item["exchange_bg"..i]:setVisible(true)
			    item["name_text"..i]:setVisible(true)
			    item["name_num"..i]:setVisible(true)
			    
			end
		end	
		
		--触摸回调
		function AddUpRechargeUIPanel_ItemCall(item,x,y)
            if item.data and item.data.st == 1 and isClickSprite(item.reward_button,x,y) then 
               self:showWaiting()
			   NetReq.Activity_receiveTotalDayPayReward(item.data.rewardId)
			   NetHttpReq.sendDot(120+tonumber(item.data.rewardId))
            end
		end
		self.panel:InitListView(rewardList,idx,OnItemShowCallback,AddUpRechargeUIPanel_ItemCall,self.g_listView_offy)
	end
	
	
	NetReq.Activity_getUserTotalDayPayRewards()
	self:showWaiting()
	
    return self.panel
end

--退出
function AddUpRechargeUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function AddUpRechargeUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function AddUpRechargeUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function AddUpRechargeUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function AddUpRechargeUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end