--选择注灵武将界面
SelectionOfGodUIPanel = {
	panel,
}


function SelectionOfGodUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function SelectionOfGodUIPanel:Create(para)
    local p_name = "SelectionOfGodUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local data = DataManager.getAllGodHero()
    -- table.sort( data, function(v1,v2) return v1.isArms < v1.isArms end)
    HeroListSorter.hasGodEquipAndLever(data)
    self.panel.info_value:setString("只显示已上阵的神将")

    local idx = {		
		item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_do_fight="do_fight",
		item_level_info_value="level",
    }



    --列表item点击回调
	function SelectionOfGodUIPanel_ItemCall(item,x,y)		
		if isClickSprite(item.button98_zhuling,x,y) then
			if item.data.isArms == 0 then --挑战器灵
				local define = StaticDataManager.getSystemDeifyDefineInfoByHeroId(item.data.heroId)
				if not define then cclog("SelectionOfGodUIPanel_ItemCall has a nil value(define)") return end
				LayerManager.back("SelectionOfGodUIPanel","CampaignEliteUIPanel",{uhid = item.data.userHeroId,currentMapIdToShow = 7,godSceneId=define.forcesId})
			else --注灵
				local equipment = DataManager.getEquipmentByTypeAndHero(1,item.data)
				if not equipment then cclog("function SelectionOfGodUIPanel_ItemCall has a nil value(equipment)") Tips("武将拥有神器但未装备") return end
				-- if equipment.star >= 7 then Tips("神器已经达到最高星数") return end
				LayerManager.jump("SelectionOfGodUIPanel","ZhuLingUIPanel",{ueid = equipment.userEquipID})
			end
			-- LayerManager.jump("SelectionOfGodUIPanel","ZhuLingUIPanel",{uhid = item.data.userHeroId})
		end
	end

	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		local x,y = item.head_icon:getPosition()
		hero:setPosition(x,y)
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero

		if data.stage and data.stage ~=0 then
			local stageLabel = CCLabelBMFont:create('+'..data.stage,"fnt/num16_img.fnt")
	        stageLabel:setPosition(x+150,y+26)
	        item.itemLayer:addChild(stageLabel)
		end

		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
			item["star_"..j.."fg"] = star
		end
		
		item.level_info_value:setString("Lv."..data.level)
		
		item.button98_zhuling:setVisible(false)
		item.button98_tiaozhan:setVisible(false)
		item.zhuling:setVisible(false)
		item.tiaozhan:setVisible(false)
		if data.isArms == 0 then --没有注灵
			item.tiaozhan:setVisible(true)
			item.button98_tiaozhan:setVisible(true)
		else
			item.button98_zhuling:setVisible(true)
			item.zhuling:setVisible(true)
		end
		
	end	

	local function backTo()
		LayerManager.back("SelectionOfGodUIPanel","CampaignEliteUIPanel",{currentMapIdToShow = para.currentMapId})
	end

	self.panel:InitListView(data,idx,OnItemShowCallback,SelectionOfGodUIPanel_ItemCall)
	self.panel.back_btn_btn.item:registerScriptTapHandler(function() backTo() BtnSoundEffect() end)
	if #data == 0 then
		self.panel.show_none_txt:setVisible(true)
	else
		self.panel.show_none_txt:setVisible(false)
	end
    return self.panel
end

--退出
function SelectionOfGodUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SelectionOfGodUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function SelectionOfGodUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function SelectionOfGodUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SelectionOfGodUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end