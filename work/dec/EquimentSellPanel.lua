--装备出售页逻辑
--Erica
--
require("NetRequestHelper")
require("EquipmentInfoUIPanel")
require("EquipmentListSorter")

EquimentSellPanel = {
	panel=nil,
	items,
	g_selectType,	--状态
	waitingUIPanle,
	sellEquNum,
	sellEquGold,
	titleBtn,
	isAllSelect=false,
	equData = {},
	tmpData = {}
}

function EquimentSellPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function EquimentSellPanel:Create(para)
    local p_name = "EquipmentSellUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    
	g_selectType = 1
	self.titleBtn = {}
	self.titleBtn[1] = self.panel.task_weapon_btn
	self.titleBtn[2] = self.panel.task_armor_btn
	self.titleBtn[3] = self.panel.task_horses_btn
	self.titleBtn[g_selectType].item:setEnabled(false)
	
	self.sellEquNum = 0
	self.sellEquGold = 0
	self.panel.sellInfo:setVisible(false)
	self.panel.sellInfoText:setVisible(false)
	
	local idx = {
		item_in_value="in_value",
        item_atck_value="physicalAttack",
        item_pric_value="recyclePrice",
        item_hero_name="heroName",
		item_head_icon ="icon",
		item_equi_name = "equipName",
		
    }
	
	--触摸回调
	function EquimentSellPanel_ItemCall(item,x,y)	
		if x > 6 and x < 92 then
		--if isClickSprite(item.head_frame,x,y) then
			local tmpEquipmentInfo = EquipmentInfoUIPanel:New()
			local tmppanel = tmpEquipmentInfo:Create(item.data.userEquipID,true)

			tmpEquipmentInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)			
		else
			if #item.data.userHeroId > 0 then
				return nil			
			end
			if item.data.isSelect then
				item.select_btn:setVisible(false)
				item.data.isSelect = false
				
				self.sellEquNum = self.sellEquNum - 1
				self.sellEquGold = self.sellEquGold - item.data.recyclePrice
				self.sellEquNum = self.sellEquNum<0 and 0 or self.sellEquNum
				self.sellEquGold = self.sellEquGold<0 and 0 or self.sellEquGold
				
				if self.sellEquNum == 0 then
					self.panel.sellInfo:setVisible(false)
					self.panel.sellInfoText:setVisible(false)
					self:setIsAllSelectState(false)
				else
					self.panel.sellInfo:setVisible(true)
					self.panel.sellInfoText:setVisible(true)
					self.panel.sellInfoText:setString("已选择： ".. self.sellEquNum .."件装备  出售可获得：".. self.sellEquGold.."银币")
				end
			else
				item.select_btn:setVisible(true)
				item.data.isSelect = true
				
				self.sellEquNum = self.sellEquNum + 1
				self.sellEquGold = self.sellEquGold + item.data.recyclePrice
				self.sellEquNum = self.sellEquNum<0 and 0 or self.sellEquNum
				self.sellEquGold = self.sellEquGold<0 and 0 or self.sellEquGold
				
				if self.sellEquNum == 0 then
					self.panel.sellInfo:setVisible(false)
					self.panel.sellInfoText:setVisible(false)
					self:setIsAllSelectState(false)
				else
					self.panel.sellInfo:setVisible(true)
					self.panel.sellInfoText:setVisible(true)
					self.panel.sellInfoText:setString("已选择： ".. self.sellEquNum .."件装备  出售可获得：".. self.sellEquGold.."银币")
				end
			end
		end
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		if #data.userHeroId > 0 then
			item.select_btn:setVisible(false)	
			item.unselect_btn:setVisible(false)				
		else	
			if data.isSelect then
				item.select_btn:setVisible(true)
			else
				item.select_btn:setVisible(false)
			end
		end

		if data.equType == 1 then
			item.info_to_txt:setString("攻击+")
			item.atck_value:setString(data.physicalAttack)
		elseif data.equType == 2 then
			item.info_to_txt:setString("防御+")
			item.atck_value:setString(data.physicalDefense)
		elseif data.equType == 3 then
			item.info_to_txt:setString("生命+")
			item.atck_value:setString(data.life)
		end
		--TODO 产品临时去掉
		-- local equipStar = data.equipStar or 0
		-- for j=1,equipStar do
			-- local star = CreateCCSprite('common/star.png')
			-- star:setPosition(item["star_"..j]:getPosition())
			-- self.panel.scroll_view.container_layer:addChild(star)
			-- item["star_"..j.."fg"] = star
		-- end
		
	
		local equipment = GetEquipmentHead(data)
		item.itemLayer:addChild(equipment)
		equipment:setPosition(item.head_icon:getPosition())
		item["equipment_sprit"] = equipment
	end	
	
	function EquimentSellPanel_freshList(_type) 
		self.panel.show_none_txt:setVisible(false)
		self.equData = DataManager.getSellEquipmentListByType(_type)
		if #self.equData == 0 then
			self.panel.show_none_txt:setVisible(true)
			local msg = ""
			if _type == 1 then
				msg = "没有可出售的武器"
			elseif _type == 2 then
				msg = "没有可出售的防具"
			elseif _type == 3 then
				msg = "没有可出售的马匹"
			end
			self.panel.show_none_txt:setString(msg)
		end
        --排除已穿戴，（强化等级、星级、颜色）升序排列
		EquipmentListSorter.LevelStarColorAsc(self.equData)
		
		self.panel:InitListView(self.equData,idx,OnItemShowCallback,EquimentSellPanel_ItemCall)
		self.items = self.panel.scroll_view.listview_items
	end
	
	function EquimentSellPanel_freshList_on_received_net_response(rc)
		self:hideWaiting()
		if rc == 1000 then
			Tips("装备出售成功！")
			self:setIsAllSelectState(false)
			EquimentSellPanel_freshList(g_selectType)
		elseif rc == 2001 then
			Tips("出售失败，装备不存在！")
		elseif rc == 2002 then
			Tips("穿戴着的装备不能被出售噢！")
		else
			Tips("出售失败！")
		end
		
	end
	
	local function setItemsState(flag)
		self.items = self.panel.scroll_view.listview_items
		for k,v in pairs(self.items) do
			if self.items[k] then		
				self.items[k].data.isSelect=flag
				self.items[k].select_btn:setVisible(flag)
			end
		end
	end
	
	local function getItemsMoney(flag)
		local sellNum=0
		local sellGold=0
		for i=1,#self.equData do
			self.equData[i].isSelect=flag
			if flag then
				sellNum = sellNum + 1
				sellGold = sellGold + self.equData[i].recyclePrice
				sellNum = sellNum<0 and 0 or sellNum
				sellGold = sellGold<0 and 0 or sellGold
			end
		end
		return sellNum,sellGold
	end
	
	--全选事件处理
	local function DoAllSelect()
		self.isAllSelect = not self.isAllSelect
		setItemsState(self.isAllSelect)
		self.sellEquNum,self.sellEquGold = getItemsMoney(self.isAllSelect)

		self:setIsAllSelectState(self.isAllSelect)
		self.panel.sellInfoText:setString("已选择： ".. self.sellEquNum .."件装备  出售可获得：".. self.sellEquGold.."银币")
	end
	
	EquimentSellPanel_freshList(g_selectType)
    
    self.panel.button_EquipmentSellcancel_btn.item:registerScriptTapHandler(function() LayerManager.back("EquimentSellPanel","EquipmentPanel") BtnSoundEffect() end)
    self.panel.button_EquipmentSellsure_btn.item:registerScriptTapHandler(function() self:EquimentSellPanel_Sure_click() BtnSoundEffect() end)
	
    self.panel.task_weapon_btn.item:registerScriptTapHandler(function() self:EquimentSellPanel_WeaponBtn_click() BtnSoundEffect() end)
    self.panel.task_armor_btn.item:registerScriptTapHandler(function() self:EquimentSellPanel_ArmorBtn_click() BtnSoundEffect() end)
    self.panel.task_horses_btn.item:registerScriptTapHandler(function() self:EquimentSellPanel_HorsesBtn_click() BtnSoundEffect() end)

	self.panel.all_select_btn.item:registerScriptTapHandler(function() DoAllSelect() BtnSoundEffect() end)
	-- NetReq.LoadEquipmentSellOnline(-1)
	local scroll_view = self.panel.scroll_view
	function EquimentSellPanel_Ontouch(e,x,y)
		return true
	end
	
	--二次确认框回调
	function EquimentSellPanel_BtnCallBack(i)
		if i ==1 then
			--确定
			self:showWaiting()
			cclog("self.tmpDataself.tmpDataself.tmpData"..#self.tmpData)
			NetReq.LoadEquipmentSellOnline(self.tmpData)		
			self.sellEquNum = 0
			self.sellEquGold = 0
			self.panel.sellInfo:setVisible(false)
			self.panel.sellInfoText:setVisible(false)
		elseif i == 2 then
		--取消
		end
	end

    return self.panel
end

--退出
function EquimentSellPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EquimentSellPanel:Hide()
	if self.panel then
		cclog("EquimentSellPanel Hide")
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EquimentSellPanel:Show()
	if self.panel then
		cclog("EquimentSellPanel Show")
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(EquimentSellPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function EquimentSellPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function EquimentSellPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

function EquimentSellPanel:EquimentSellPanel_Sure_click()
	cclog("EquimentSellPanel_Sure_click star")
	local showMsgType = 0	
	self.tmpData = {}
    local hasEquipColor2 = false
    local hasEquipColor3 = false
    local hasEquipColor4 = false
    local hasEquipColor5 = false
	local hasLevel10 = false

	for i=1,#self.equData do 
		local data = self.equData[i]
		if data.isSelect then		
            if data.equipColor == 2 then hasEquipColor2 = true end
            if data.equipColor == 3 then hasEquipColor3 = true end
            if data.equipColor == 4 then hasEquipColor4 = true end
            if data.equipColor == 5 then hasEquipColor5 = true end
			if data.equipLevel >= 10 then hasLevel10 = true end
			table.insert(self.tmpData,data.userEquipID)	
		end
	end
	
	if #self.tmpData > 0 then
         
		if hasEquipColor5 then
			DialogPanel.ShowMsg("主公，出售的装备中有红色装备，是否确定出售？", 2, EquimentSellPanel_BtnCallBack)
			return nil
		end				
		if hasEquipColor4 then
			DialogPanel.ShowMsg("主公，出售的装备中有橙色装备，是否确定出售？", 2, EquimentSellPanel_BtnCallBack)
			return nil
		end				
		if hasEquipColor3 then
			DialogPanel.ShowMsg("主公，出售的装备中有紫色装备，是否确定出售？", 2, EquimentSellPanel_BtnCallBack)
			return nil
		end	
		if hasEquipColor2 then
			DialogPanel.ShowMsg("主公，出售的装备中有蓝色装备，是否确定出售？", 2, EquimentSellPanel_BtnCallBack)
			return nil
		end	
		
		if hasLevel10 then
			DialogPanel.ShowMsg("主公，出售的装备中有10级以上的装备，是否确定出售？", 2, EquimentSellPanel_BtnCallBack)
			return nil
		end	

		self:showWaiting()
		NetReq.LoadEquipmentSellOnline(self.tmpData)
		self.sellEquNum = 0
		self.sellEquGold = 0
		self.panel.sellInfo:setVisible(false)
		self.panel.sellInfoText:setVisible(false)
	else
		Tips("请选择出售物品")
	end	
end


function EquimentSellPanel:EquimentSellPanel_WeaponBtn_click()
	cclog("EquimentSellPanel_WeaponBtn_click")
	self:DoBtn_click(1)
	EquimentSellPanel_freshList(g_selectType) 
end

function EquimentSellPanel:EquimentSellPanel_ArmorBtn_click()
	cclog("EquimentSellPanel_ArmorBtn_click")
	self:DoBtn_click(2)
	EquimentSellPanel_freshList(g_selectType) 
end

function EquimentSellPanel:EquimentSellPanel_HorsesBtn_click()
	cclog("EquimentSellPanel_HorsesBtn_click")
	self:DoBtn_click(3)
	EquimentSellPanel_freshList(g_selectType) 
end

function EquimentSellPanel:DoBtn_click(i)
	cclog("DoBtn_click")
	self.titleBtn[g_selectType].item:setEnabled(true)
	g_selectType = i
	self.titleBtn[g_selectType].item:setEnabled(false)
	self:setIsAllSelectState(false)
end

function EquimentSellPanel:setIsAllSelectState(flag)
	self.isAllSelect = flag
	self.panel.sellInfo:setVisible(flag)
	self.panel.all_cancel:setVisible(flag)
	self.panel.all_select:setVisible(not flag)
	self.panel.sellInfoText:setVisible(flag)
end