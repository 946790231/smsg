-- 装备信息逻辑文件
--
--
EquipmentInfoUIPanel = {
panel = nil,
ueid = nil,
equipmentInfoInfo = {},
equipment_info = {},
}

function EquipmentInfoUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--初始化入口
function EquipmentInfoUIPanel:Create(para,btnVisible,isHome,selectData,btnSecVisible,select_Index,selectHeroId)
   	local p_name = "EquipmentInfoUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	if para then
		ueid = para	
		self.equipment_info = DataManager.getEquipmentById(ueid)
		require("CardManager")
		tmpCard = EquipmentCard:New()
		tmpCard:Init(self.equipment_info)
		tmpCard.card:setPosition(self.panel.unknown_card:getPosition())
		self.panel.layer:addChild(tmpCard.card)
		
		self.panel.level_value:setString(self.equipment_info.equipLevel)
		self.panel.txt_detail:setString(self.equipment_info.equipDesc)
		self.panel.blood_value:setString(self.equipment_info.life.."(+"..self.equipment_info.userEquipPolish.life..")")
		self.panel.fight_value:setString(self.equipment_info.physicalAttack.."(+"..self.equipment_info.userEquipPolish.physicsAttack..")")
		self.panel.attect_value:setString(self.equipment_info.physicalDefense.."(+"..self.equipment_info.userEquipPolish.physicsDefense..")")
	end
        
	function ChangeCenter()
        BtnSoundEffect() 
        if self.equipment_info.equipColor == 7 then
        	 LayerManager.jump("EquipmentInfoUIPanel","ZhuLingUIPanel",{comeFrom="HomePanel",ueid = ueid })
        	 return
        end
        LayerManager.jump("EquipmentInfoUIPanel","EquimentUpdatePreUIPanel",{ueid=ueid,selectHeroId=selectHeroId,isHome=isHome,selectData=selectData})
	end	
    		--进阶预览
	function EquipmentInfoUIPanel_UpgradePre()
		 if self.equipment_info.equipColor == 7 then
        	 LayerManager.jump("EquipmentInfoUIPanel","ZhuLingUIPanel",{comeFrom="HomePanel",ueid = ueid })
        	 return
        end
		LayerManager.jump("EquipmentInfoUIPanel","EquimentUpgradePreUIPanel",{ueid=ueid,isHome=isHome,selectData=selectData})
	end
    
    local Type_Name = {"ghwq","ghfj","ghmp","ghbf"}
    
	--更换装备
	function ChangeEquipment()
    	local tmpData = {}
		tmpData.type = self.equipment_info.equType
		tmpData.heroId = selectHeroId 
		tmpData.index = select_Index
        LayerManager.jump("EquipmentInfoUIPanel","ReplaceWeaponUIPanel",tmpData)
	end
	
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
	if btnVisible then
		if btnSecVisible then
			self.panel.button_close_btn.item:registerScriptTapHandler(function() self:Release() end)
			self.panel.button_strengthen_btn.item:registerScriptTapHandler(function() ChangeCenter() end)
			self.panel.button_charge_btn.item:registerScriptTapHandler(function() ChangeEquipment() end)
			self.panel.button_upgrade_btn.item:registerScriptTapHandler(function() EquipmentInfoUIPanel_UpgradePre() end)
			if self.equipment_info then
				if self.equipment_info.maxLevel == self.equipment_info.equipLevel then
					self.panel.button_strengthen_btn:setVisible(false)
					self.panel.button_strengthen:setVisible(false)
					self.panel.button_upgrade_btn:setVisible(true)
					self.panel.button_upgrade:setVisible(true)
					-- self.panel.button_upgrade_btn:setPosition(150,199)
					-- self.panel.button_upgrade:setPosition(150,199)
					local cc = CreateCCSprite('SmeltingFurnace/ZhuLingUI/zhuling_btn_txt.png')
					if self.equipment_info.equipColor == 7 then
						self.panel.button_upgrade:setTexture(cc:getTexture())
					end
				else
					self.panel.button_upgrade_btn.item:setEnabled(false)
				end
				local path1 = 'SmeltingFurnace/ZhuLingUI/zhuling_btn_txt.png'
				local path2 = '6.equiment/equ_upgrade_btn.png'
				local cc
				if self.equipment_info.equipColor == 7 then
					cc = CreateCCSprite(path1)
				else
					cc = CreateCCSprite(path2)
				end
				self.panel.button_strengthen:setTexture(cc:getTexture())
			end
		else
			self.panel.button_strengthen_btn:setVisible(false)
			self.panel.button_strengthen:setVisible(false)
			self.panel.button_charge_btn:setVisible(false)
			self.panel.button_charge:setVisible(false)
			self.panel.button_upgrade_btn:setVisible(false)
			self.panel.button_upgrade:setVisible(false)
			self.panel.button_close_btn.item:registerScriptTapHandler(function() self:Release() end)
		end
	else	
		self.panel.button_charge_btn:setVisible(false)
		self.panel.button_charge:setVisible(false)
		self.panel.button_upgrade_btn:setVisible(true)
		self.panel.button_upgrade:setVisible(true)
		self.panel.button_close_btn.item:registerScriptTapHandler(function() self:Release() end)		
		self.panel.button_strengthen_btn.item:registerScriptTapHandler(function() ChangeCenter() end)
		self.panel.button_upgrade_btn.item:registerScriptTapHandler(function() EquipmentInfoUIPanel_UpgradePre() end)
	end

	function EquipmentInfoUIPanel_enterPolish()
		if DataManager.getUserLevel() >= Config.Equiment_dexterous then
			if self.equipment_info.equipColor > 1 then
				 LayerManager.jump("EquipmentInfoUIPanel","EquimentConcisionUIPanel",{ueid=ueid,selectHeroId=selectHeroId,isHome=isHome,selectData=selectData})
			else
                Tips("需蓝色品质以上，洗练可提高装备属性")
			end 
		else
			Tips("40级开启，可洗练装备，提高装备属性")
		end
	end

	self.panel.button_polish_btn.item:registerScriptTapHandler(function() EquipmentInfoUIPanel_enterPolish() end)

	function EquipmentInfoUIPanel_Ontouch(e,x,y) cclog("EquipmentInfoUIPanel_Ontouch touch",e,x,y)
		return true
	end
	
    return self.panel
end



--初始化入口
function EquipmentInfoUIPanel:CreateStatic(para)
   	local p_name = "EquipmentInfoUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	
	if para then
		self.equipmentInfoInfo = para
		
		tmpCard = EquipmentCard:New()
		cclog(Json.Encode(self.equipmentInfoInfo))
		self.equipmentInfoInfo.ishandbook = true
		tmpCard:Init(self.equipmentInfoInfo)
		tmpCard.card:setPosition(self.panel.pic_bg:getPosition())
		self.panel.layer:addChild(tmpCard.card)
		self.panel.txt_detail:setString(self.equipmentInfoInfo.equipDesc)
		self.panel.blood_value:setString(self.equipmentInfoInfo.life or 0)
		self.panel.fight_value:setString(self.equipmentInfoInfo.physicalAttack or 0 )
		self.panel.attect_value:setString(self.equipmentInfoInfo.physicalDefense or 0)
	end
	
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
	self.panel.button_strengthen_btn:setVisible(false)
	self.panel.button_strengthen:setVisible(false)
	self.panel.button_charge_btn:setVisible(false)
	self.panel.button_charge:setVisible(false)
	self.panel.button_close_btn.item:registerScriptTapHandler(function() self:Release() end)

	function EquipmentInfoUIPanel_Ontouch(e,x,y) cclog("HeroInfoPanel_Ontouch touch",e,x,y)
		return true
	end
	
    return self.panel
end

--退出
function EquipmentInfoUIPanel:Exit()
	self:Release()
	BattleArrayUIPanel_flush()
end

--退出
function EquipmentInfoUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EquipmentInfoUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EquipmentInfoUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(EquipmentInfoUIPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end
