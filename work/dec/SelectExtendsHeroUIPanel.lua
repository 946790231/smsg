--选择吞噬武将
--looming
--

require("HeroListSorter")

SelectExtendsHeroUIPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel=nil,--作为材料的武将id
selectHeroIdCount = 0,--选中的武将个数
heroBean,
isHeroUpdateUI=nil,
}

function SelectExtendsHeroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function SelectExtendsHeroUIPanel:Create(para)
	local p_name = "SelectExtendsHeroUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    local layer = self.panel.layer
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel

	local data = DataManager.getExtendsHeros(self.userHeroId) or {}
	self.panel.list_data = data
    
    local idx = {	
		item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_level_info_value="level",
		-- item_do_fight="do_fight",
    }
	
	--列表item点击回调
	function SelectExtendsHeroUIPanel_ItemCall(item,x,y)
		if x > 6 and x < 92 then--点击头像位置显示武将信息
			--点击头像
			local tmpHeroInfo = HeroInfoPanel3:New()
            local para = {}
            para.heroBean = item.data
            para.onlyShowCloseButton = true
			local tmppanel = tmpHeroInfo:Create(para)
			tmpHeroInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)	
		else
			if item.data.isSelect then
				item.select_btn:setVisible(false)
				item.data.isSelect = false
                self.selectHeroIdCount  = self.selectHeroIdCount - 1
			else
                if self.selectHeroIdCount < 1 then --最多只能选1个
    				item.select_btn:setVisible(true)
    				item.data.isSelect = true
                    self.selectHeroIdCount  = self.selectHeroIdCount + 1
                    self.userHeroIdToDel = item.data.userHeroId
                else
                    Tips("只可以选择一张卡片")
                end
			end

		end
	end

    
	if #data ==0 then
        self.panel.show_none_txt:setVisible(true)
        self.panel.show_none_txt:setString("没有可以传承的武将")
    else
        self.panel.show_none_txt:setVisible(false)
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
		
		if data.isSelect then
			item.select_btn:setVisible(true)
		else
			item.select_btn:setVisible(false)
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
	
	-- 列表初始化
    self.panel:InitListView(data,idx,OnItemShowCallback,SelectExtendsHeroUIPanel_ItemCall)
	
	
	--返回按钮
	function SelectExtendsHeroUIPanel_Back()
      LayerManager.back("SelectExtendsHeroUIPanel","HeroExtendsUIPanel",{userHeroId=self.userHeroId})
	end

	--传承按钮
	function SelectExtendsHeroUIPanel_DoSelect()		
		LayerManager.back("SelectExtendsHeroUIPanel","HeroExtendsUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
		
	end
	
	--绑定按钮回调
	self.panel.back_btn_btn.item:registerScriptTapHandler(function() SelectExtendsHeroUIPanel_Back() BtnSoundEffect() end)
	self.panel.maksure_btn_btn.item:registerScriptTapHandler(function() SelectExtendsHeroUIPanel_DoSelect() BtnSoundEffect() end)
	
	--触摸回调
	local touch_pos = nil	
	function SelectExtendsHeroUIPanel_Ontouch(e,x,y)
		return true
	end

    return self.panel
end

--退出
function SelectExtendsHeroUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SelectExtendsHeroUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectExtendsHeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectExtendsHeroUIPanel_Ontouch )
		self.panel.layer:setTouchEnabled(true)
	end
end
