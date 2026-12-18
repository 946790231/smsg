--选择魔化武将
--van
--

require("HeroListSorter")

SelectGhostHeroUIPanel = {
panel = nil,
from,
userHeroId,--选择魔化武将ID
userHeroIdToDel,--要吞噬的武将
listview_items,
}

function SelectGhostHeroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function SelectGhostHeroUIPanel:Create(para)
	local p_name = "SelectGhostHeroUI"
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel
    
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

	local data = DataManager.getGhostHeros() or {}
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
	function SelectGhostHeroUIPanel_ItemCall(item,x,y)		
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
			
			LayerManager.jump("SelectGhostHeroUIPanel","HeroGhostPanel",{userHeroId = item.data.userHeroId})
			
			-- if item.data.level >= item.data.maxLevel then
				-- Tips("武将等级已达到品质上限")
            -- elseif item.data.level >= DataManager.getUserLevel() then
                -- Tips("武将等级不能超过用户等级")
			-- else
                -- if para.from == "HeroUpdatePerviewUIPanel" then
                    -- LayerManager.jump("SelectGhostHeroUIPanel","HeroUpdatePerviewUIPanel",{userHeroId = item.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
                -- else
                    -- LayerManager.jump("SelectGhostHeroUIPanel","HeroUpdatePanel",{userHeroId = item.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
                -- end
			-- end
		end
	end
	
	--上阵武将 | 等级、星级、品质降序
    HeroListSorter.PositionLevelStarColorDesc(data)
	
	if #data ==0 then
		self.panel.tip_txt:setVisible(true)
		self.panel.tip_ghost_face:setVisible(true)
		self.panel.tip_ghost_eye:setVisible(true)
        -- self.panel.show_none_txt:setVisible(true)
		-- self.panel.no_item_bg_1:setVisible(true)
		-- self.panel.no_item_bg_2:setVisible(true)
        -- self.panel.show_none_txt:setString("只有符合以下条件的武将可以进行转生:\n1.五星或以上武将\n2.等级到达100级")
    else
		self.panel.tip_txt:setVisible(false)
		self.panel.tip_ghost_face:setVisible(false)
		self.panel.tip_ghost_eye:setVisible(false)
        -- self.panel.show_none_txt:setVisible(false)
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
		
		-- if data.level >= data.maxLevel then
			-- item.level_max:setVisible(true)
        -- elseif data.level >= DataManager.getUserLevel() then
			-- item.level_max:setVisible(true)
            -- item.level_max:setString("武将等级不能超过用户等级")
		-- end

		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
            item.itemLayer:reorderChild(star,100)
            --必须明确增加对新增元素的引用，否则图片对象会对系统临时回收
            item["star_"..j.."fg"] = star
		end
		item.level_info_value:setString("")
	end	
	--列表初始化
	self.panel:InitListView(data,idx,OnItemShowCallback,SelectGhostHeroUIPanel_ItemCall)	

    --返回
    local function SelectGhostHeroUIPanel_Back()
        -- cclog("form -> "..(para.from or "dont know"))
        BtnSoundEffect()
        -- if "HomePanel" == para.from then
            LayerManager.back("SelectGhostHeroUIPanel","HomePanel")
        -- elseif "HeroUpdatePanel" == para.from then
            -- LayerManager.back("SelectGhostHeroUIPanel","HeroUpdatePanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        -- elseif "HeroUpdatePerviewUIPanel" == para.from then
            -- LayerManager.back("SelectGhostHeroUIPanel","HeroUpdatePerviewUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        -- end
    end

	self.panel.back_btn_btn.item:registerScriptTapHandler(SelectGhostHeroUIPanel_Back)
	
	local touch_pos = nil
	function SelectGhostHeroUIPanel_Ontouch(e,x,y)
		return true
	end
	local eyeAction=ActionHelper.createFadeInFadeOutForever()
	self.panel.tip_ghost_eye:runAction(eyeAction)
	
    return self.panel
end

--退出
function SelectGhostHeroUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
        userHeroId = nil
    else
        cclog("SelectGhostHeroUIPanel:Release() panel is nil")
	end
end

--隐藏
function SelectGhostHeroUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectGhostHeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectGhostHeroUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

