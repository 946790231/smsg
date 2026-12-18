--选择吞噬武将
--

SelectEngulfHeroPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
selectHeroIdCount = 0,--选中的武将个数
toatalLevelExp=0,
heroBean=nil,
heroData={},
items,
toLevel,
level,
backHeroData=nil,
}

function SelectEngulfHeroPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function SelectEngulfHeroPanel:Create(para)
	local p_name = "SelectEngulfHeroUI"
    self.p_name = p_name
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
	
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel or {}
	
	
	self.heroBean= DataManager.getHeroById(self.userHeroId)
	
	--当前品质上限需要的总经验
	self.level=self.heroBean.maxLevel
	if self.level>DataManager.getUserLevel() then
		self.level=DataManager.getUserLevel()
	end
	-- cclog("level:"..level)
	self.toatalLevelExp=DataManager.getExpByHeroLevel(self.level)

    local idx = {	
		item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
		item_exp_txt="forUpdateExp"
    }
	
	--列表item点击回调
	local function SelectEngulfHeroPanel_ItemCall(item,x,y)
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
				
				-- self.selectHeroExp=item.data.
			else
                -- if self.selectHeroIdCount < 5 then --最多只能选5个
				if self.toLevel>=self.heroBean.maxLevel then
					Tips("已经达到当前品质的最大等级！")
					return
				end

				if self.toLevel == DataManager.getUserLevel() then
					Tips("武将等级不能超过用户等级！")
					return
				end

				if self.heroBean.level==self.heroBean.maxLevel then
					item.select_btn:setVisible(true)
					item.select_btn:setVisible(false)
					item.data.isSelect = false
					self.selectHeroIdCount  =self.selectHeroIdCount - 1
					Tips("已经达到当前品质的最大等级！")
				elseif self.heroBean.level==DataManager.getUserLevel() then
					item.select_btn:setVisible(false)
					item.data.isSelect = false
					self.selectHeroIdCount  =self.selectHeroIdCount - 1
					Tips("武将等级不能超过用户等级！")
				else
    				item.select_btn:setVisible(true)
    				item.data.isSelect = true
                    self.selectHeroIdCount  = self.selectHeroIdCount + 1
				end
                -- else
                    -- Tips("每次最多只能吞噬5个武将噢！")
                -- end
			end
			
			self:RefreshlData(item.data.userHeroId,item.data.isSelect)
		end
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		hero:setPosition(item.head_icon:getPosition())
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero
        
        for j=1,#self.userHeroIdToDel do
            -- 设置已选择项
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
	end	
	
	local items --= self.panel.scroll_view.listview_items
	
	--列表刷新
	function SelectEngulfHeroPanel_freshList(index,isAll) 
		self.selectHeroIdCount=0
		self.isAllSelect=false
		self.panel.show_info:setVisible(false)
		data = DataManager.getEngulfHeros(self.userHeroId,index) or {}
		self.toLevel=self.heroBean.level
		
		
		--按 沙场兵 | 等级、星级、品质升序 | 大财主
		HeroListSorter.SoldierLevelStarColorAscRich(data)
		
		if #data ==0 then
			self.panel.show_none_txt:setVisible(true)
			self.panel.show_none_txt:setString("武将背包里没有"..index.."星将")
			-- self.panel.show_info:setVisible(false)
			
			self.panel.all_select:setVisible(false)
			self.panel.all_select_btn:setVisible(false)
			self.panel.all_cancel:setVisible(false)
		else
			-- self.panel.show_info:setVisible(true)
			self.panel.all_select:setVisible(true)
			self.panel.all_select_btn:setVisible(true)
			self.panel.all_cancel:setVisible(false)
			self.panel.show_none_txt:setVisible(false)
		end
		
		if  isAll then
			self.isAllSelect=true
			self.panel.all_select:setVisible(false)
			self.panel.all_select_btn:setVisible(true)
			self.panel.all_cancel:setVisible(true)
			-- self.panel.show_none_txt:setVisible(false)
		end
		
		
		self.heroData=data
		for i=1, #self.heroData do
			self.heroData[i].isSelect=false
		end
		self.panel:InitListView(data,idx,OnItemShowCallback,SelectEngulfHeroPanel_ItemCall)
		items = self.panel.scroll_view.listview_items
		self.items=items
		
		self.panel["button_star_"..index.."_btn"].item:setEnabled(false)
		
		star_index=index
		for j=1,5 do
			if index~=j then
					self.panel["button_star_"..j.."_btn"].item:setEnabled(true)
			end
		end
	end
	
	for i=1,5 do
		data = DataManager.getEngulfHeros(self.userHeroId,i) or {}
		if self.userHeroIdToDel and  #self.userHeroIdToDel == #data and #data~=0 then
			-- if data[i]==self.userHeroIdToDel[i] then
			SelectEngulfHeroPanel_freshList(i,true)
			self:RefreshlData(nil,true)
			-- cclog("..."..i)
			break
			-- end
		else
			if #data ==0 then
			
			else
				SelectEngulfHeroPanel_freshList(i)
				break
			end
		end
		
		if i==5 and #data==0 then
			SelectEngulfHeroPanel_freshList(1)
		end
	end
	

    
    if #self.heroData ==0 then
        self.panel.show_none_txt:setVisible(true)
		-- self.panel.no_item_bg_1:setVisible(true)
		-- self.panel.no_item_bg_2:setVisible(true)
        self.panel.show_none_txt:setString("没有可被吞噬的武将")
    else
        self.panel.show_none_txt:setVisible(false)
		-- self.panel.no_item_bg_1:setVisible(false)
		-- self.panel.no_item_bg_2:setVisible(false)
    end
	
		
	
	--默认选中前5个
    if not self.userHeroIdToDel then
        self.userHeroIdToDel = {}
    	-- for i=1,#self.heroData  do
			-- if self.heroData [i].color>=1 or self.heroData [i].heroStar >= 4 or self.heroData [i].systemHeroId == "873" or self.heroData [i].systemHeroId == "892" or self.heroData [i].systemHeroId == "893" or self.heroData [i].level>1 then
			-- else
				 -- if i>5 then break end
                -- table.insert(self.userHeroIdToDel,self.heroData [i].userHeroId)
				-- self.selectHeroIdCount = self.selectHeroIdCount+1
			-- end    
        -- end
    else
        self.selectHeroIdCount = #self.userHeroIdToDel
		
		for i=1,#self.userHeroIdToDel do
			-- cclog("self.userHeroIdToDel:"..self.userHeroIdToDel[i].uhid)
			self:RefreshlData(self.userHeroIdToDel[i],true)
		end
    end
	
	

	--列表初始化
    -- self.panel:InitListView(data,idx,OnItemShowCallback,SelectEngulfHeroPanel_ItemCall)
	
	
	--二次确认框回调
	function SelectEngulfHeroPanel_BtnCallBack(buttonOrder)
		if buttonOrder ==1 then
			
			--确定
			local tmpData = {}
			for i=1,#self.heroData do	
			if self.heroData[i].isSelect==true then
                    table.insert(tmpData,self.heroData[i].userHeroId)			
				end
			end
			
			if #tmpData > 0 then
                LayerManager.jump("SelectEngulfHeroPanel","HeroUpdatePerviewUIPanel",{userHeroId = self.userHeroId,userHeroIdToDel=tmpData})
			end			
		elseif buttonOrder == 2 then
		--取消
		end
	end
	
	--返回按钮
	function SelectEngulfHeroPanel_Back()
		if self.backHeroData and #self.backHeroData > 0 then
			self.userHeroIdToDel=self.backHeroData
		end
        if para.from == "HeroUpdatePerviewUIPanel" then
            LayerManager.back("SelectEngulfHeroPanel","HeroUpdatePerviewUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
		elseif  para.from == "HomePanel" then
			 LayerManager.back("SelectEngulfHeroPanel","HomePanel")
        else
            LayerManager.back("SelectEngulfHeroPanel","HeroUpdatePanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        end
	end

	--确定按钮
	function SelectEngulfHeroPanel_DoSelect()		
		local tmpData = {}
		local showMsgType = 0
       
        local hasHeroColor1 = false
        local hasHeroColor2 = false
        local hasHeroColor3 = false
        local hasHeroColor4 = false
        local hasHeroColor5 = false
        local hasHeroStar4 = false
        local hasHeroStar5 = false
		
		for i=1,#self.heroData do	
			if self.heroData[i].isSelect==true then
				if self.heroData[i].color == 1 then hasHeroColor1 = true end
                if self.heroData[i].color == 2 then hasHeroColor2 = true end
                if self.heroData[i].color == 3 then hasHeroColor3 = true end
                if self.heroData[i].color == 4 then hasHeroColor4 = true end
                if self.heroData[i].color == 5 then hasHeroColor5 = true end
                if self.heroData[i].heroStar == 4 then hasHeroStar4 = true end
                if self.heroData[i].heroStar == 5 then hasHeroStar5 = true end
				table.insert(tmpData, self.heroData[i].userHeroId)		
			end
		end
		
		if #tmpData > 0 then
			
			if hasHeroStar5 then
				DialogPanel.ShowMsg("吞噬的武将当中有5星，是否吞噬?", 2, SelectEngulfHeroPanel_BtnCallBack)
				return nil
			end				
			if hasHeroStar4 then
				DialogPanel.ShowMsg("吞噬的武将当中有4星，是否吞噬?", 2, SelectEngulfHeroPanel_BtnCallBack)
				return nil
			end				
			if hasHeroColor5 then
				DialogPanel.ShowMsg("吞噬的武将当中有红色品质，是否吞噬?", 2, SelectEngulfHeroPanel_BtnCallBack)
				return nil
			end				
			if hasHeroColor4 then
				DialogPanel.ShowMsg("吞噬的武将当中有橙色品质，是否吞噬?", 2, SelectEngulfHeroPanel_BtnCallBack)
				return nil
			end				
			if hasHeroColor3 then
				DialogPanel.ShowMsg("吞噬的武将当中有紫色品质，是否吞噬?", 2, SelectEngulfHeroPanel_BtnCallBack)
				return nil
			end				
			if hasHeroColor2 then
				DialogPanel.ShowMsg("吞噬的武将当中有蓝色品质，是否吞噬?", 2, SelectEngulfHeroPanel_BtnCallBack)
				return nil
			end
			if hasHeroColor1 then
				DialogPanel.ShowMsg("吞噬的武将当中有绿色品质，是否吞噬?", 2, SelectEngulfHeroPanel_BtnCallBack)
				return nil
			end
			self.backHeroData=nil
            LayerManager.jump("SelectEngulfHeroPanel","HeroUpdatePerviewUIPanel",{userHeroId = self.userHeroId,userHeroIdToDel=tmpData})
		else
			Tips("请选择要吞噬的武将！")
		end	
			
		
	end
	
	--全选事件处理
	local function DoAllSelect()
		cclog("select all")
		self.selectHeroIdCount=0
		-- sellHeroGold=0
		if self.isAllSelect then
			self.isAllSelect=false
			self.panel.all_cancel:setVisible(false)
			self.panel.all_select:setVisible(true)
			for k,v in pairs(items)do	
				if items[k] then	
					items[k].data.isSelect=false
					items[k].select_btn:setVisible(false)
				end
			end
			self:RefreshlData(nil,false)
			-- for i=1,#self.heroData do
				-- if self.heroData[i] then
					-- self.heroData[i].isSelect=false
					-- self.selectHeroIdCount=selectHeroIdCount-1
					-- self:RefreshlData(self.heroData[i].userHeroId,false)
				-- end
			-- end
		else
			
			
			if self.heroBean.level==self.heroBean.maxLevel then
					-- item.select_btn:setVisible(false)
					-- item.data.isSelect = false
					-- self.selectHeroIdCount  =self.selectHeroIdCount - 1
					Tips("已经达到当前品质的最大等级！")
			elseif self.heroBean.level==DataManager.getUserLevel() then
					Tips("武将等级不能超过用户等级！")
			else
			self.isAllSelect=true
			self.panel.all_cancel:setVisible(true)
			self.panel.all_select:setVisible(false)
			
			for k,v in pairs(items)do	
				if items[k] then		
					items[k].data.isSelect=true
					items[k].select_btn:setVisible(true)
				end
			end
			
			self:RefreshlData(nil,true)
			end
			
			-- for i=1,#self.heroData do
				-- if self.heroData[i] then
					-- cclog("self.heroData[i]:"..i)
					-- self.heroData[i].isSelect=true
					-- self.selectHeroIdCount=self.selectHeroIdCount+1
					-- self:RefreshlData(self.heroData[i].userHeroId,true)
				-- end
			-- end
		
		end
		
		-- self.panel.sellInfoNum:setString(sellHeroNum)
		-- self.panel.sellInfoGold:setString(sellHeroGold)
	end
	
	--星级按钮绑定
	for i=1,5 do
		self.panel["button_star_"..i.."_btn"].item:registerScriptTapHandler(function()
			if not self.backHeroData then
				self.backHeroData=DeepCopy(self.userHeroIdToDel)
			end
			self.userHeroIdToDel={} 
			SelectEngulfHeroPanel_freshList(i) 
			BtnSoundEffect() 
		end)
	end
	
	--绑定按钮回调
	self.panel.back_btn_btn.item:registerScriptTapHandler(function() SelectEngulfHeroPanel_Back() BtnSoundEffect() end)
	self.panel.maksure_btn_btn.item:registerScriptTapHandler(function() SelectEngulfHeroPanel_DoSelect() BtnSoundEffect() end)
	self.panel.all_select_btn.item:registerScriptTapHandler(function() DoAllSelect() BtnSoundEffect() end)
	--触摸回调
	local touch_pos = nil	
	function SelectEngulfHeroPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end


function SelectEngulfHeroPanel:RefreshlData(uid,isSelect)
	local num=#self.heroData
	local totalExp=self.heroBean.exp
	local gold=0
	local isShow=false
	local isFirst=true
	-- local tempSelectIds={}
	for i=1,#self.heroData do
		if self.heroData[i] then
			if not uid then
				self.heroData[i].isSelect=isSelect
			else
				if self.heroData[i].userHeroId==uid then
					self.heroData[i].isSelect=isSelect
				end
			end
			
			if self.heroData[i].isSelect==false then
				num=num-1
				-- table.insert(tempSelectIds,self.heroData[i].userHeroId)
			elseif self.heroData[i].isSelect==true then
				totalExp=totalExp+self.heroData[i].forUpdateExp
				-- 超出经验处理
				if totalExp>self.toatalLevelExp then
					if isFirst then
						isFirst=false
						
					else
						self.heroData[i].isSelect=false
						-- table.insert(tempSelectIds,self.heroData[i].userHeroId)
						num=num-1
						totalExp=totalExp-self.heroData[i].forUpdateExp
						isShow=true
						for k=1,#self.items do
							if self.items[k] ~= nil then
								if self.items[k].data.userHeroId == self.heroData[i].userHeroId then
									self.items[k].data.isSelect=false
									self.items[k].select_btn:setVisible(false)
								end	
							end
						end	
						if self.level~=self.heroBean.maxLevel then
						Tips("武将等级不能超过用户等级！")
						else
						Tips("已经达到品质等级所需的最大经验！")
						end
					end
				end
			end
		end
	end
	
	
	if self.heroBean.level==self.heroBean.maxLevel then
		self.isAllSelect=false
		self.panel.all_cancel:setVisible(false)
		self.panel.all_select:setVisible(true)
		self.panel.show_info:setVisible(false)
	else
	if num==#self.heroData or isShow==true  then
		self.isAllSelect=true
		self.panel.all_cancel:setVisible(true)
		self.panel.all_select:setVisible(false)
	else
		self.isAllSelect=false
		self.panel.all_cancel:setVisible(false)
		self.panel.all_select:setVisible(true)
	end
	
	
	self.toLevel=self.heroBean.level
	if num>0 then
		self.panel.show_info:setVisible(true)
		
		for i=self.heroBean.level,self.level do
			if totalExp<DataManager.getExpByHeroLevel(i) then
				break
			end
			self.toLevel=i
		end
		self.selectHeroIdCount=0
		for i=1,#self.heroData do
			if self.heroData[i].isSelect==true then
				self.selectHeroIdCount=self.selectHeroIdCount+1
			end
		end
		if totalExp>self.toatalLevelExp then
			totalExp=self.toatalLevelExp
		end
		-- cclog("totalExp:"..totalExp.."  self.heroBean.exp:"..self.heroBean.exp)
		--（0.035*武将当前等级+0.5）*武将此次升级操作所得经验值0.035*self.heroBean.level+0.5)
		gold=math.floor(0.4*(totalExp-self.heroBean.exp))
		self.panel.show_info:setString("消耗"..self.selectHeroIdCount.."张卡牌,提升经验到"..self.toLevel.."级.需要:"..gold.."银币")
	else
		self.panel.show_info:setVisible(false)
	end
	
	end
	
	
end

--退出
function SelectEngulfHeroPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SelectEngulfHeroPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectEngulfHeroPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectEngulfHeroPanel_Ontouch )
		self.panel.layer:setTouchEnabled(true)
	end
end
