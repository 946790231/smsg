--选择吞噬武将
--looming
--

require("HeroListSorter")

SelectMergeHeroPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel=nil,--作为材料的武将id
selectHeroIdCount = 0,--选中的武将个数
heroBean,
isHeroUpdateUI=nil,
}

function SelectMergeHeroPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function SelectMergeHeroPanel:Create(para)
	local p_name = "SelectMergeHeroUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer

	
    self.userHeroId = para.userHeroId
	self.userHeroIdToDel = para.userHeroIdToDel 
	self.isHeroUpdateUI=para.isHeroUpdateUI

    self.heroBean = DataManager.getHeroById(self.userHeroId)
    
	local data --= DataManager.getMergeHeros(self.userHeroId,self.heroBean and self.heroBean.color) or {}
    --排除上阵、排除非升级武将颜色,大财主沙场兵按（等级，星级，品质）升序排列
    -- HeroListSorter.LevelStarColorAsc(data)
    
    local idx = {	
		item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
		item_exp_txt="forUpdateExp",
		item_level_info_value="level",
    }
	
	--列表item点击回调
	function SelectMergeHeroPanel_ItemCall(item,x,y)
		if x > 6 and x < 92 then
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
                self.selectHeroIdCount  =self.selectHeroIdCount - 1
				--删除默认选中的
				if self.userHeroIdToDel then
				for k,v in ipairs(self.userHeroIdToDel) do
					if v==item.data.userHeroId then
						table.remove(self.userHeroIdToDel,k)
					end
				end
				end
			else
                if self.selectHeroIdCount < 4 then --最多只能选4个
    				item.select_btn:setVisible(true)
    				item.data.isSelect = true
                    self.selectHeroIdCount  =self.selectHeroIdCount + 1
                else
                    Tips("只需要选择4个")
                end
			end
			-- cclog(" self.selectHeroIdCount:".. self.selectHeroIdCount)
		end
	end

    
   
	
	--按 等级，品质，星级升序
	-- HeroListSorter.LevelStarColorAsc(data)
	
	
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		hero:setPosition(item.head_icon:getPosition())
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero
        for j=1,#self.userHeroIdToDel do
            --设置已选择项
            if self.userHeroIdToDel[j] == data.userHeroId then
                data.isSelect = true
            end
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
	
	--列表初始化
    -- self.panel:InitListView(data,idx,OnItemShowCallback,SelectMergeHeroPanel_ItemCall)
	local items --= self.panel.scroll_view.listview_items
	
	-- 返回素材颜色
	function getColor(colorId)
		local color = ""
		if self.heroBean.color == 0 then 
		 	color = "白色"
		elseif self.heroBean.color == 1 then
			color = "绿色"
		elseif self.heroBean.color == 2 then
		 	color = "蓝色"
		elseif self.heroBean.color == 3 then
		 	color = "紫色"
		 elseif self.heroBean.color == 4 then
		 	color = "橙色"	
		end
		return color	
	end

	function SelectMergeHeroPanel_refreshList()
		data = DataManager.getMergeHeros(self.userHeroId,self.heroBean and self.heroBean.color) or {}
		--排除上阵、排除非升级武将颜色,大财主沙场兵按（等级，星级，品质）升序排列
		HeroListSorter.LevelStarColorAsc(data)
		self.userHeroIdToDel=para.userHeroIdToDel 
		
		
		--默认选中前4个
		if not self.userHeroIdToDel then
			self.userHeroIdToDel = {}
			for i=1,#data do
				if i>4 then break end
				if data[i].heroStar < 4 then
					table.insert(self.userHeroIdToDel,data[i].userHeroId)
					self.selectHeroIdCount = self.selectHeroIdCount+1
					-- cclog("self.selectHeroIdCount1111----------------------->:"..self.selectHeroIdCount.."-------------->:"..data[i].userHeroId)
				end
			end
		
		else
			self.selectHeroIdCount = #self.userHeroIdToDel
			-- cclog("self.selectHeroIdCount2222----------------------->:"..self.selectHeroIdCount.."")
		end	
		
		
		self.panel:InitListView(data,idx,OnItemShowCallback,SelectMergeHeroPanel_ItemCall)
		items = self.panel.scroll_view.listview_items
		
		
		 if #data ==0 then
		 	
		 	if self.heroBean.color == 0 then
		 		self.panel.show_none_txt:setString("需要4张白色武将卡作为进阶材料\n没有可作为进阶材料的武将\n可以在出征打怪掉落获得")
		 	else
				local color = getColor(self.heroBean.color)
				if self.heroBean.color == 4 then
					self.panel.show_none_txt:setString("需要4张"..color.."武将卡作为进阶材料\n没有可作为进阶材料的武将\n可在逐鹿群雄活动获得")	
				else
					self.panel.show_none_txt:setString("需要4张"..color.."武将卡作为进阶材料\n没有可作为进阶材料的武将\n1.可在集市购买"..color.."素材卡包\n2.可在逐鹿群雄活动获得")	
				end	
		 	end	
		 	self.panel.show_none_txt:setVisible(true)
		 	self.panel.show_info_txt:setVisible(false)
			else
			self.panel.show_none_txt:setVisible(false)
			self.panel.show_info_txt:setVisible(true)
			self.panel.show_info_txt:setString("需要4张  "..getColor(self.heroBean.color).."武将卡片  作为进阶材料")
		end
		
	end
	SelectMergeHeroPanel_refreshList()
	
	
	--返回按钮
	function SelectMergeHeroPanel_Back()
        cclog(para.from)
        if para.from == "HeroUpgradePerviewPanel" then
            LayerManager.back("SelectMergeHeroPanel","HeroUpgradePerviewPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
		elseif para.from == "HomePanel" then
			 LayerManager.back("SelectMergeHeroPanel","HomePanel")
		elseif "HeroUpdatePanel" == para.from then
			LayerManager.back("SelectMergeHeroPanel","HeroUpdatePanel",{userHeroId=self.userHeroId})
        else
            LayerManager.back("SelectMergeHeroPanel","HeroUpgradePanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        end
	end

	--确定按钮
	function SelectMergeHeroPanel_DoSelect()		
		local tmpAllData = {}
		local showMsgType = 0
        
		local userHeroIdToDel = {}
		
		for k,v in ipairs(data) do
			if v.isSelect and v.isSelect==true then
				table.insert(userHeroIdToDel,v.userHeroId)
			end
		end
		
		-- for i=1, #items do
			-- if items[i].data.isSelect then				
                -- table.insert(userHeroIdToDel,items[i].userHeroId)
			-- end
		-- end
		if #userHeroIdToDel==0 then
		Tips("请选择要4个武将！")
		else
		local data={}
		data.userHeroId=self.userHeroId
		data.userHeroIdToDel=userHeroIdToDel
		data.isHeroUpdateUI=self.isHeroUpdateUI
        LayerManager.jump("SelectMergeHeroPanel","HeroUpgradePerviewPanel",data)
		end
	end
	
	--绑定按钮回调
	self.panel.back_btn_btn.item:registerScriptTapHandler(function() SelectMergeHeroPanel_Back() BtnSoundEffect() end)
	self.panel.maksure_btn_btn.item:registerScriptTapHandler(function() SelectMergeHeroPanel_DoSelect() BtnSoundEffect() end)
	
	--触摸回调
	local touch_pos = nil	
	function SelectMergeHeroPanel_Ontouch(e,x,y)
		return true
	end
	
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step12)
	
    return self.panel
end

--退出
function SelectMergeHeroPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SelectMergeHeroPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectMergeHeroPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectMergeHeroPanel_Ontouch )
		self.panel.layer:setTouchEnabled(true)
	end
end
