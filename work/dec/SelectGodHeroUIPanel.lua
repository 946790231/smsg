--选择化神武将
--zhc(Gavin)
SelectGodHeroUIPanel = {
 	panel = nil,
}

function SelectGodHeroUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function SelectGodHeroUIPanel:Create(para)
	local p_name = "SelectGodHeroUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    -- self.g_listView_offy = self.panel:getListViewOffY()
    local idx = {
        item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_do_fight="do_fight",
		item_level_info_value="level"
    }

    local heroList = DataManager.getGodHeroList()

    --列表item点击回调
	local function SelectGodHeroUIPanel_ItemCall(item,x,y)
		local data = item.userHeroId
		if not data then cclog("function SelectGodHeroUIPanel_ItemCall has a nil value(data)") return end
		LayerManager.jump("SelectGodHeroUIPanel","GodUIPanel",{userHeroId=data})
	end

	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		local x,y = item.head_icon:getPosition()
		hero:setPosition(x,y)
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero

		if data.stage and data.stage ~= 0 then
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

		local godPath = "Repair/god/god_level_"..data.systemDeifyid..".png"
		local godSprite = CreateCCSprite(godPath)
		item.stage:setTexture(godSprite:getTexture())
	end
    
	self.panel:InitListView(heroList,idx,OnItemShowCallback,SelectGodHeroUIPanel_ItemCall,self.g_listView_offy)
    self.panel.info_value:setString("魔将需达到120级才可化神")
    if #heroList == 0 then
    	self.panel.show_none_txt:setVisible(true)
    else
    	self.panel.show_none_txt:setVisible(false)
    end
    function SelectGodHeroUIPanel_Ontouch(e,x,y)

    end
    self.panel.back_btn_btn.item:registerScriptTapHandler(function() LayerManager.back("SelectGodHeroUIPanel","RepairUIPanel") end)
    return self.panel
end

--退出
function SelectGodHeroUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SelectGodHeroUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectGodHeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectGodHeroUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function SelectGodHeroUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SelectGodHeroUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end