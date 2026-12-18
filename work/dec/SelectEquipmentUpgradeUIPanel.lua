--选择装备强化页逻辑
--Erica
--
require("NetRequestHelper")
require("EquipmentInfoUIPanel")

SelectEquipmentUpgradeUIPanel = {
panel=nil,
g_selectType,	--状态
ueid = nil,
titleBtn = nil,
}

function SelectEquipmentUpgradeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function SelectEquipmentUpgradeUIPanel:Create(para)
    local p_name = "SelectEquipmentUpgradeUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	g_selectType = 1
	self.titleBtn = {}
	self.titleBtn[1] = self.panel.task_all_btn
	self.titleBtn[2] = self.panel.task_weapon_btn
	self.titleBtn[3] = self.panel.task_armor_btn
	self.titleBtn[4] = self.panel.task_horses_btn
	self.titleBtn[5] = self.panel.task_material_btn
	self.titleBtn[g_selectType].item:setEnabled(false)
		
	local function Back()	 
        LayerManager.back("SelectEquipmentUpgradeUIPanel","EquimentUpdatePanel",ueid)
	end	
	
	local data = {
        -- {item_name="曹操",atk_value=999999,in_value="已装备",level_value=21,icon='common/head_img_normal.png',equipStar=5},
		-- {item_name="曹操",atk_value=999999,in_value="已装备",level_value=21,icon='common/head_img_normal.png',equipStar=4},
		-- {item_name="曹操",atk_value=999999,in_value="已装备",level_value=21,icon='common/head_img_normal.png',equipStar=4},
		-- {item_name="曹操",atk_value=999999,in_value="已装备",level_value=21,icon='common/head_img_normal.png',equipStar=3},
		-- {item_name="曹操",atk_value=999999,in_value="已装备",level_value=21,icon='common/head_img_normal.png',equipStar=3},
		-- {item_name="曹操",atk_value=999999,in_value="已装备",level_value=21,icon='common/head_img_normal.png',equipStar=2},
		-- {item_name="曹操",atk_value=999999,in_value="已装备",level_value=21,icon='common/head_img_normal.png',equipStar=0},
    }
	local idx = {
		item_in_value="in_value",
        item_atck_value="physicalAttack",
        item_elev_value="equipLevel",
        item_hero_name="heroName",
		item_head_icon ="icon",
		item_equi_name = "equipName",
    }
	--触摸回调
	function SelectEquipmentUpgradeUIPanel_ItemCall(item,x,y)
		if x > 6 and x < 92 then
		--if isClickSprite(item.head_frame,x,y) then
			local tmpEquipmentInfo = EquipmentInfoUIPanel:New()
			local tmppanel = tmpEquipmentInfo:Create(item.data.userEquipID)
			
			tmpEquipmentInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)			
		else
			ueid = item.data.userEquipID
            LayerManager.jump("EquimentUpdatePanel","EquimentUpdatePreUIPanel",ueid)
		end
	end
	
    cclog("SelectEquipmentUpgradeUIPanel start")
	function SelectEquipmentUpgradeUIPanel_freshList(_type) 
		self.data = DataManager.getEquipmentListByType(_type)
	
		table.sort(self.data,function(a,b) 
			
			if #a.userHeroId>0 and #b.userHeroId<=0 then
				return true
			elseif #a.userHeroId<=0 and #b.userHeroId>0 then
				return false
			elseif #a.userHeroId>0 and #b.userHeroId>0 then
				if a.equipColor >b.equipColor then
					return true
				elseif a.equipColor <b.equipColor then
					return false
				else
					return a.equipLevel > b.equipLevel
				end
			else
				if a.equipColor >b.equipColor then
					return true
				elseif a.equipColor <b.equipColor then
					return false
				else
					return a.equipLevel > b.equipLevel
				end
			end
		end)
	
	
		self.panel:InitListView(self.data,idx,SelectEquipmentUpgradeUIPanel_ItemCall)
		local items = self.panel.scroll_view.listview_items
		for i=1,#self.data do	
			local equipStar = self.data[i].equipStar or 0
			for j=1,equipStar do
				local star = CreateCCSprite('common/star.png')
				star:setPosition(items[i]["star_"..j]:getPosition())
				items[i]:addChild(star)
			end
			
			if self.data[i].equType == 1 then
				items[i].info_to_txt:setString("攻击+")
				items[i].atck_value:setString(self.data[i].physicalAttack)
			elseif self.data[i].equType == 2 then
				items[i].info_to_txt:setString("防御+")
				items[i].atck_value:setString(self.data[i].physicalDefense)
			elseif self.data[i].equType == 3 then
				items[i].info_to_txt:setString("生命+")
				items[i].atck_value:setString(self.data[i].life)
			end
		end
		
		local equipment = GetEquipmentHead(self.data[i])
		items[i]:addChild(equipment)
		equipment:setPosition(items[i].head_icon:getPosition())
	end
	
    cclog("SelectEquipmentUpgradeUIPanel start")
	SelectEquipmentUpgradeUIPanel_freshList(g_selectType-1) 
	
    self.panel.button_txt_strengthen_btn.item:registerScriptTapHandler(function() Back() BtnSoundEffect() end)
	
	self.panel.task_all_btn.item:registerScriptTapHandler(function() self:SelectEquipmentUpgradeUIPanel_AllBtn_click() BtnSoundEffect() end)
    self.panel.task_weapon_btn.item:registerScriptTapHandler(function() self:SelectEquipmentUpgradeUIPanel_WeaponBtn_click() BtnSoundEffect() end)
    self.panel.task_armor_btn.item:registerScriptTapHandler(function() self:SelectEquipmentUpgradeUIPanel_ArmorBtn_click() BtnSoundEffect() end)
    self.panel.task_horses_btn.item:registerScriptTapHandler(function() self:SelectEquipmentUpgradeUIPanel_HorsesBtn_click() BtnSoundEffect() end)
    self.panel.task_power_btn.item:registerScriptTapHandler(function() self:SelectEquipmentUpgradeUIPanel_PowerBtn_click() BtnSoundEffect() end)
	self.panel.task_power_btn:setVisible(false)
	self.panel.task_power:setVisible(false)
	self.panel.task_power_txt_g:setVisible(false)
	self.panel.task_power_txt_y:setVisible(false)
	local scroll_view = self.panel.scroll_view
	function SelectEquipmentUpgradeUIPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end

function SelectEquipmentUpgradeUIPanel_back_click()
	cclog("SelectEquipmentUpgradeUIPanel_back_click start")
	SelectEquipmentUpgradeUIPanel_Reset()
end


function SelectEquipmentUpgradeUIPanel:SelectEquipmentUpgradeUIPanel_AllBtn_click()
	cclog("SelectEquipmentUpgradeUIPanel_AllBtn_click")
	self:DoBtn_click(1)
	SelectEquipmentUpgradeUIPanel_freshList(g_selectType-1)
end

function SelectEquipmentUpgradeUIPanel:SelectEquipmentUpgradeUIPanel_WeaponBtn_click()
	cclog("SelectEquipmentUpgradeUIPanel_WeaponBtn_click")
	self:DoBtn_click(2)
	SelectEquipmentUpgradeUIPanel_freshList(g_selectType-1)
end

function SelectEquipmentUpgradeUIPanel:SelectEquipmentUpgradeUIPanel_ArmorBtn_click()
	cclog("SelectEquipmentUpgradeUIPanel_ArmorBtn_click")
	self:DoBtn_click(3)
	SelectEquipmentUpgradeUIPanel_freshList(g_selectType-1)
end

function SelectEquipmentUpgradeUIPanel:SelectEquipmentUpgradeUIPanel_HorsesBtn_click()
	cclog("SelectEquipmentUpgradeUIPanel_HorsesBtn_click")
	self:DoBtn_click(4)
	SelectEquipmentUpgradeUIPanel_freshList(g_selectType-1)
end

function SelectEquipmentUpgradeUIPanel:SelectEquipmentUpgradeUIPanel_PowerBtn_click()
	cclog("SelectEquipmentUpgradeUIPanel_PowerBtn_click")
	self:DoBtn_click(5)
	SelectEquipmentUpgradeUIPanel_freshList(0)
end

function SelectEquipmentUpgradeUIPanel:DoBtn_click(i)
	self.titleBtn[g_selectType].item:setEnabled(true)
	g_selectType = i
	self.titleBtn[g_selectType].item:setEnabled(false)
	--[[
	cclog("DoBtn_click")
	self.panel.task_all_txt_y:setVisible(true)
	self.panel.task_weapon_txt_y:setVisible(true)
	self.panel.task_armor_txt_y:setVisible(true)
	self.panel.task_horses_txt_y:setVisible(true)
	-- self.panel.task_power_txt_y:setVisible(true)
	g_selectType = i
	if i == 1 then
		self.panel.task_all_txt_y:setVisible(false)
	elseif  i == 2 then
		self.panel.task_weapon_txt_y:setVisible(false)
	elseif  i == 3 then
		self.panel.task_armor_txt_y:setVisible(false)
	elseif  i == 4 then
		self.panel.task_horses_txt_y:setVisible(false)
	-- elseif  i == 5 then
		-- self.panel.task_power_txt_y:setVisible(false)
	end]]
end

--退出
function SelectEquipmentUpgradeUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SelectEquipmentUpgradeUIPanel:Hide()
	if self.panel then
		cclog("SelectEquipmentUpgradeUIPanel Hide")
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectEquipmentUpgradeUIPanel:Show()
	if self.panel then
		cclog("SelectEquipmentUpgradeUIPanel Show")
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectEquipmentUpgradeUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end



