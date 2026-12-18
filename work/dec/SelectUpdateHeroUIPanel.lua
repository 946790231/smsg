--选择吞噬武将
--looming
--

require("HeroListSorter")

SelectUpdateHeroUIPanel = {
panel = nil,
from,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
listview_items,
}

function SelectUpdateHeroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function SelectUpdateHeroUIPanel:Create(para)
	local p_name = "SelectUpdateHeroUI"
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel
    
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

	local data = DataManager.getHeroListByExclude() or {}
    self.panel.list_data = data

    local idx = {
        item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_level_info_value="level",
		item_do_fight="do_fight",
    }

	--列表item点击回调
	function SelectUpdateHeroUIPanel_ItemCall(item,x,y)		
		if x > 6 and x < 92 then
			--点击头像
			local tmpHeroInfo = HeroInfoPanel3:New()
            local para = {}
            para.heroBean = item.data
            para.onlyShowCloseButton = true
			local tmppanel = tmpHeroInfo:Create(para)
			
			tmpHeroInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)			
		else
			if item.data.level >= item.data.maxLevel then
				Tips("武将等级已达到品质上限")
            elseif item.data.level >= DataManager.getUserLevel() then
                Tips("武将等级不能超过用户等级")
			else
                if para.from == "HeroUpdatePerviewUIPanel" then
                    LayerManager.jump("SelectUpdateHeroUIPanel","HeroUpdatePerviewUIPanel",{userHeroId = item.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
                else
                    LayerManager.jump("SelectUpdateHeroUIPanel","HeroUpdatePanel",{userHeroId = item.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
                end
			end
		end
	end
	
	--上阵武将 | 等级、星级、品质降序
    HeroListSorter.PositionLevelStarColorDesc(data)
	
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
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
        item.itemLayer:reorderChild(hero,100)
        --必须明确增加对新增元素的引用，否则图片对象会对系统临时回收
        item["hero_sprit"] = hero
        local x,y = item.head_icon:getPosition()
		hero:setPosition(x,y)
		item.userHeroId = data.userHeroId
		
		if data.stage and data.stage ~= 0 then
			local stageLabel = CCLabelBMFont:create('+'..data.stage,"fnt/num16_img.fnt")
	        stageLabel:setPosition(x+150,y+26)
	        item.itemLayer:addChild(stageLabel)
		end


		if data.level >= data.maxLevel then
			item.level_max:setVisible(true)
        elseif data.level >= DataManager.getUserLevel() then
			item.level_max:setVisible(true)
            item.level_max:setString("武将等级不能超过用户等级")
		end

		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
            item.itemLayer:reorderChild(star,100)
            --必须明确增加对新增元素的引用，否则图片对象会对系统临时回收
            item["star_"..j.."fg"] = star
		end
		item.level_info_value:setString("Lv."..data.level)
	end	
	--列表初始化
	self.panel:InitListView(data,idx,OnItemShowCallback,SelectUpdateHeroUIPanel_ItemCall)	

    --返回
    local function SelectUpdateHeroUIPanel_Back()
        cclog("form -> "..(para.from or "dont know"))
        BtnSoundEffect()
        if "HomePanel" == para.from then
            LayerManager.back("SelectUpdateHeroUIPanel","HomePanel")
        elseif "HeroUpdatePanel" == para.from then
            LayerManager.back("SelectUpdateHeroUIPanel","HeroUpdatePanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        elseif "HeroUpdatePerviewUIPanel" == para.from then
            LayerManager.back("SelectUpdateHeroUIPanel","HeroUpdatePerviewUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        else
			LayerManager.back("SelectUpdateHeroUIPanel","HomePanel")
		end
    end

	self.panel.back_btn_btn.item:registerScriptTapHandler(SelectUpdateHeroUIPanel_Back)
	
	local touch_pos = nil
	function SelectUpdateHeroUIPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end

--退出
function SelectUpdateHeroUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
        userHeroId = nil
    else
        cclog("SelectUpdateHeroUIPanel:Release() panel is nil")
	end
end

--隐藏
function SelectUpdateHeroUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectUpdateHeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectUpdateHeroUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

