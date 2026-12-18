--兑奖页逻辑
--looming
--
require("ExchangeDialogUIPanel")
ExchangeUIPanel = {
panel = nil,
g_listView_offy,
waitingUIPanle,
}

function ExchangeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ExchangeUIPanel:Create(para)
    local p_name = "ExchangeUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local panel = self.panel
    local layer = self.panel.layer
    local idx = {
        item_awardName = "awardName",
        item_desc = "desc",
        item_score = "score",
    }
	
	local function ExchangeUIPanel_JumpToPK()
		LayerManager.jump("ExchangeUIPanel","PkUIPanel")
	end
	
	local function ExchangeUIPanel_JumpToRank()
		LayerManager.jump("ExchangeUIPanel","RankUIPanel")
	end
	
	--触摸回调
	function ExchangeUIPanel_ItemCall(item,x,y)
		-- if x > 6 and x < 92 then
			-- local tmpEquipmentInfo = EquipmentInfoUIPanel:New()
			-- local tmppanel = tmpEquipmentInfo:Create(item.data.userEquipID)
			
			-- tmpEquipmentInfo:Show()
			-- self.panel.layer:addChild(tmppanel.layer)			
		-- else
		if x > 340 and x < 440 then
			if item.isEnable then
				-- self:Pk_exchange(item.data.awardId) 
				
				local dialog=ExchangeDialogUIPanel:New()
				local dialogPanel=dialog:Create({product=item.data})
				self.panel.layer:addChild(dialogPanel.layer)
				
				BtnSoundEffect()
			end
		end
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local head = GetHeadByIdType(data.toolId,data.type)
		item.itemLayer:addChild(head)
		head:setPosition(item.icon:getPosition())
		item["head_sprit"] = head
		for k,v in pairs(item) do
			if DataManager.getScore() and (data.score <= DataManager.getScore()) then
				local normal_img = CreateCCSprite("common/button94_normal.png")
				item.task_statu:setTexture(normal_img:getTexture())
				item.isEnable = true
			else
				local unclick_img = CreateCCSprite("common/button94_disable.png")
				item.task_statu:setTexture(unclick_img:getTexture())
				item.isEnable = false
			end			
		end
		
		if i < 3 then
			item.bg_icon:setVisible(true)
		end
	end	

	function ExchangeUIPanel_freshList() 
        --更新顶部信息
	  	 panel.my_group_rank:setVisible(true)
	     panel.my_pk_limit:setVisible(true)
	     panel.my_rank:setVisible(true)
	  -- --   	panel.my_item_bg:setVisible(true)
	  -- --   	panel.page_bottom_bg:setVisible(true)

	  -- --   	--更新顶部信息
	     panel.my_group_rank:setString(DataManager.getGroupRank() or '')
	     panel.my_pk_limit:setString(DataManager.getPkTimeLimit() or "")
	     panel.my_rank:setString(DataManager.getRank()>DataManager.getRankMax() and DataManager.getRankMax().."+" or DataManager.getRank())


        panel.score_get_detail:setString("保留在当前排名10分钟获得积分"..DataManager.getRankSocre(DataManager.getRank()))
        --panel.my_rank:setString(DataManager.getRank()>DataManager.getRankMax() and DataManager.getRankMax().."+" or DataManager.getRank())
    
        self.data = DataManager.getAwardList() or {}
        
		self.g_listView_offy = self.panel:getListViewOffY()
		self.panel:InitListView(self.data,idx,OnItemShowCallback,ExchangeUIPanel_ItemCall,self.g_listView_offy)
	
		ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step19)
	end
	
	function ExchangeUIPanel_Pk_exchangeRq_callback(rc,score) 	
		self:hideWaiting()
		
		if rc == 1000 then
			ExchangeUIPanel_freshList() 
			Tips("兑换成功！")
		elseif rc == 2001 then
			Tips("主公，积分不够噢！")
		elseif rc == 2002 then
			Tips("主公，武将背包空间不足！")
		elseif rc == 2003 then
			Tips("主公，装备背包空间不足！")
		else
			Tips("主公，兑换失败了！")
		end

	end
	--注册争霸按钮点击事件
    self.panel.button_go_to_pk_btn.item:registerScriptTapHandler(function() ExchangeUIPanel_JumpToPK() end)
    --注册排行按钮点击事件
    self.panel.button_go_to_rank_btn.item:registerScriptTapHandler(function() ExchangeUIPanel_JumpToRank() end)
   
    ExchangeUIPanel_freshList() 
    return self.panel
end

--兑奖
function ExchangeUIPanel:Pk_exchange(awardId)
    self:showWaiting()
	NetReq.Pk_exchange(awardId)
end


--退出
function ExchangeUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ExchangeUIPanel:Hide()
	if self.panel then
		cclog("ExchangeUIPanel Hide")
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ExchangeUIPanel:Show()
	if self.panel then
		cclog("ExchangeUIPanel Show")
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function ExchangeUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ExchangeUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end