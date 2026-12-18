-- 更换防具逻辑
-- erica
--
require("EquipmentListSorter")

ReplaceWeaponUIPanel = {
panel = nil,
newHand = nil,
}

ReplaceWeapon_Type = 
{
	["ghwq"] = 1,								--更换武器
	["ghfj"] = 2,								--更换防具
	["ghmp"] = 3,								--更换马匹
	["ghbf"] = 4,								--更换兵符
}

local heroID = 0
local Eptype = 0
local selectPlaceIndex = 0
local heroName = ""

function ReplaceWeaponUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function ReplaceWeaponUIPanel:Create(para)
	local p_name = "ReplaceWeaponUI"
    self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	local heroInfo
	local isDress = false
	-- cclog("ReplaceWeaponUIPanel" .. para)
	if para then
		isDress = para.isDress
		heroID = para.heroId
		Eptype = para.type
        heroInfo = DataManager.getHeroById(heroID)
        heroName = heroInfo and heroInfo.heroName or ""
		selectPlaceIndex = para.index
		self.newHand = para.newHand
		local tmpSprite
		if para.type == ReplaceWeapon_Type["ghwq"] then
			tmpSprite = CreateCCSprite("7.2UIReplaceWeapon/ghwq_img.png")
			tmpSprite:setPosition(240,630)
			self.panel.layer:addChild(tmpSprite)
			
		elseif para.type == ReplaceWeapon_Type["ghfj"] then
			tmpSprite = CreateCCSprite("7.2UIReplaceWeapon/ghfj_img.png")
			tmpSprite:setPosition(240,630)
			self.panel.layer:addChild(tmpSprite)
			
		elseif para.type == ReplaceWeapon_Type["ghmp"] then
			tmpSprite = CreateCCSprite("7.2UIReplaceWeapon/ghmp_img.png")
			tmpSprite:setPosition(240,630)
			self.panel.layer:addChild(tmpSprite)
			
		elseif para.type == ReplaceWeapon_Type["ghbf"] then
			tmpSprite = CreateCCSprite("7.2UIReplaceWeapon/ghbf_img.png")
			tmpSprite:setPosition(240,630)
			self.panel.layer:addChild(tmpSprite)
			
		else

		end
	end

	self.panel.show_none_txt:setVisible(false)
	local data = DataManager.getEquipmentListByType(para.type,heroInfo) or {}
    self.data = data
	if #data == 0 then
		self.panel.show_none_txt:setVisible(true)
		local msg = ""
		if para.type == ReplaceWeapon_Type["ghwq"] then
			msg = "没有可更换的武器"
		elseif para.type == ReplaceWeapon_Type["ghfj"] then
			msg = "没有可更换的防具"
		elseif para.type == ReplaceWeapon_Type["ghmp"] then
			msg = "没有可更换的马匹"
		elseif para.type == ReplaceWeapon_Type["ghbf"] then
			msg = "没有可更换的兵符"
		end
		self.panel.show_none_txt:setString(msg)
	end
	local equipment = StaticDataManager.getSystemDeifyDefineInfoByHeroId(heroInfo.heroId)
	--按类筛选，已穿戴（强化等级，星级、颜色）降序排列；
	EquipmentListSorter.LevelStarColorDesc(self.data)
	if equipment and #self.data > 0 then 
		self.data = EquipmentListSorter.sortByExclusive(self.data,equipment.deifyId)
	end
	--是否拥有专属神器，如果有则排最前面

    local idx = {
        item_list_name="equipName",
        item_fight_value="physicalAttack",
        item_grade_value="physicalDefense",
        item_do_fight="in_value",
		item_hero_name="heroName"
		-- item_grade_value = "1"
    }
    

    
    function ConfirmToDressEquipment(item)
        function dress_equipment_confirm_callBack(buttonOrder)
            if buttonOrder==1 then --确定
                self:showWaiting()
                NetReq.DressEquipmentOnline(heroID, Eptype, item.data.userEquipID)
            end
        end
        DialogPanel.ShowMsg("该装备已穿在“"..item.data.heroName.."”身上，是否要卸下并穿在“"..heroName.."”上?", 2, dress_equipment_confirm_callBack);
    end
	
	function ReplaceWeaponUIPanel_ItemCall(item,x,y)
		
		if x > 6 and x < 92 then
			local tmpEquipmentInfo = EquipmentInfoUIPanel:New()
			local tmppanel = tmpEquipmentInfo:Create(item.data.userEquipID,true,false)
			
			tmpEquipmentInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)				
		elseif x > 340 and x < 430 then
            if item.data.userHeroId == nil or item.data.userHeroId == "" then
                self:showWaiting()
    			NetReq.DressEquipmentOnline(heroID, Eptype, item.data.userEquipID)
            else
                ConfirmToDressEquipment(item)
            end
		end

	end
	
	function ReplaceWeaponUIPanel_netCallBack(rc,dt)	
		self:hideWaiting()
		if rc == 1000 then
			if dt.ueid == dt.uueid then
				Tips("武将已穿戴此装备，无需更换")	
			else
				Tips("主公，装备穿戴成功！")
			end	
		elseif rc == 2001 then
			Tips("武将等级不足")
		elseif rc == 2002 then
			Tips("武将职业不符")	
		elseif rc == 2003 then
			Tips("主公，此神兵穿戴武将不符！！")			
		end
		local paras = {}
		paras.isOpen = not self.newHand
		paras.selectPlaceIndex = selectPlaceIndex
		HomePanel_isShowSelectedPos = true
        LayerManager.jump("ReplaceWeaponUIPanel","HomePanel",paras)
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local equipStar = data.equipStar or 0
		item.userEquipID = data.userEquipID
		--TODO 产品临时去掉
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
		
		if data.equType == 1 then
				item.fight_txt:setString("攻击+")
				item.fight_value:setString(data.physicalAttack)
			elseif data.equType == 2 then
				item.fight_txt:setString("防御+")
				item.fight_value:setString(data.physicalDefense)
			elseif data.equType == 3 then
				item.fight_txt:setString("生命+")
				item.fight_value:setString(data.life)
		end
		
		item.exchange:setVisible(isDress)
		item.equiment:setVisible(not isDress)
	end	
	
    self.panel:InitListView(self.data,idx,OnItemShowCallback,ReplaceWeaponUIPanel_ItemCall)
	local items = self.panel.scroll_view.listview_items
	local scroll_view = self.panel.scroll_view

	self.panel.back_btn_btn.item:registerScriptTapHandler(function() self:Back() BtnSoundEffect() end)

	local touch_pos = nil	
	function ReplaceWeaponUIPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end

--退出
function ReplaceWeaponUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ReplaceWeaponUIPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ReplaceWeaponUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(ReplaceWeaponUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

--返回
function ReplaceWeaponUIPanel:Back()
	local paras = {}
	paras.isOpen= not self.newHand
	HomePanel_isShowSelectedPos = true
    LayerManager.back("ReplaceWeaponUIPanel","HomePanel",paras) --打开装备界面
end

function ReplaceWeaponUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function ReplaceWeaponUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end