--选择进阶武将逻辑
--looming
--

SelectUpgradeHeroUIPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--作为材料的武将id
}

function SelectUpgradeHeroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function SelectUpgradeHeroUIPanel:Create(para)
	local p_name = "SelectUpgradeHeroUI"
    
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel
    
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	local data = DataManager.getUpgradeHeros() or {}

    local idx = {
		item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_do_fight="do_fight",
		item_level_info_value="level",
		item_upgrade_value="upgrade_value",
    }
	
	--列表item点击返回
	function SelectUpgradeHeroUIPanel_ItemCall(item,x,y)		
		if x > 6 and x < 92 then
			local tmpHeroInfo = HeroInfoPanel3:New()
            local para = {}
            para.heroBean = item.data
            para.onlyShowCloseButton = true
			local tmppanel = tmpHeroInfo:Create(para)
			
			tmpHeroInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)			
		else
            if para and para.from == "HeroUpgradePerviewPanel" then
                LayerManager.jump("SelectUpgradeHeroUIPanel","HeroUpgradePerviewPanel",{userHeroId = item.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
            else
                LayerManager.jump("SelectUpgradeHeroUIPanel","HeroUpgradePanel",{userHeroId = item.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
            end
		end
	end
	
	--可进阶武将 | 上阵武将 | 等级、星级、品质降序
    HeroListSorter.CanupgradePositionLevelStarColorDesc(data)
	
	if #data ==0 then
        self.panel.show_none_txt:setVisible(true)
		-- self.panel.no_item_bg_1:setVisible(true)
		-- self.panel.no_item_bg_2:setVisible(true)
        self.panel.show_none_txt:setString("没有符合条件的武将")
    else
        self.panel.show_none_txt:setVisible(false)
		-- self.panel.no_item_bg_1:setVisible(false)
		-- self.panel.no_item_bg_2:setVisible(false)
    end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		item.userHeroId = data.userHeroId
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		hero:setPosition(item.head_icon:getPosition())
		item["hero_sprit"] = hero
		if item.data.upgrade_value ~= "可进阶" then
			item.upgrade_value:setColor(ccc3(255,0,0))
		end
		
		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
			item["star_"..j.."fg"] = star
		end
		item.level_info_value:setString("Lv."..data.level)
	end	
	
	--列表初始化
    self.panel:InitListView(data,idx,OnItemShowCallback,SelectUpgradeHeroUIPanel_ItemCall)
    
    --返回按钮
    function SelectUpgradeHeroUIPanel_Back()
        if "HomePanel" == para.from then
            LayerManager.back("SelectUpgradeHeroUIPanel","HomePanel")
        elseif "HeroUpgradePerviewPanel" == para.from then
            LayerManager.back("SelectUpgradeHeroUIPanel","HeroUpgradePerviewPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
		
        else
            LayerManager.back("SelectUpgradeHeroUIPanel","HeroUpgradePanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        end
    end
    
	self.panel.back_btn_btn.item:registerScriptTapHandler(function() SelectUpgradeHeroUIPanel_Back() BtnSoundEffect() end)
	
	local touch_pos = nil	
	function SelectUpgradeHeroUIPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end

--退出
function SelectUpgradeHeroUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SelectUpgradeHeroUIPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectUpgradeHeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectUpgradeHeroUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end
