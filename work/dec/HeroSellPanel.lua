--选择吞噬武将
--wurui
--

HeroSellPanel = {
panel = nil,
waitingUIPanle,
index=0,
isAllSelect=false,
heroData={},
}

local sellHeroNum = 0	--记录选择的出售武将数量
local sellHeroGold = 0	--记录出售的价格

function HeroSellPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroSellPanel:Create(para)
	local p_name = "HeroSellUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
	
	-- layer:reorderChild(self.panel.all_select_btn,1)
	-- layer:reorderChild(self.panel.all_select,1)
	-- layer:reorderChild(self.panel.all_cancel,1)
	
	-- self.panel.all_select:setVisible(false)
	
	--数据及按钮初始化
	local sellHeroNum = 0
	local sellHeroGold = 0
	-- local self.heroData
	-- self.panel.sellInfo:setVisible(false)
	-- self.panel.sellInfo_btn:setVisible(false)
	-- self.panel.sellInfoText:setVisible(false)

    local idx = {
        item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_do_fight="price",
		item_level_info_value="level"
    }
	--返回
	function HeroSellPanel_ItemCall(item,x,y)		

		if x > 6 and x < 92 then
			--如果点击的是头像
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
				
				
				
				
				sellHeroNum = sellHeroNum - 1
				sellHeroGold = sellHeroGold - item.data.price
				sellHeroNum = sellHeroNum<0 and 0 or sellHeroNum
				sellHeroGold = sellHeroGold<0 and 0 or sellHeroGold
				
				--出售预览
				if sellHeroNum == 0 then
					-- self.panel.sellInfo:setVisible(false)
					-- self.panel.sellInfo_btn:setVisible(false)
					-- self.panel.sellInfoText:setVisible(false)
					self.panel.sellInfoNum:setString(sellHeroNum)
					self.panel.sellInfoGold:setString(sellHeroGold)
				else
					self.panel.sellInfo:setVisible(true)
					-- self.panel.sellInfo_btn:setVisible(true)
					-- self.panel.sellInfoText:setVisible(true)
					-- self.panel.sellInfoText:setString("已选择：".. sellHeroNum .."个武将  共获得:".. sellHeroGold .."银币")
					
					self.panel.sellInfoNum:setString(sellHeroNum)
					self.panel.sellInfoGold:setString(sellHeroGold)
				end
			else
				item.select_btn:setVisible(true)
				item.data.isSelect = true
				sellHeroNum = sellHeroNum + 1
				sellHeroGold = sellHeroGold + item.data.price
				sellHeroNum = sellHeroNum<0 and 0 or sellHeroNum
				sellHeroGold = sellHeroGold<0 and 0 or sellHeroGold
				
				--出售预览
				if sellHeroNum == 0 then
					-- self.panel.sellInfo:setVisible(false)
					-- self.panel.sellInfo_btn:setVisible(false)
					-- self.panel.sellInfoText:setVisible(false)
					self.panel.sellInfoNum:setString(sellHeroNum)
					self.panel.sellInfoGold:setString(sellHeroGold)
				else
					-- self.panel.sellInfo:setVisible(true)
					-- self.panel.sellInfo_btn:setVisible(true)
					-- self.panel.sellInfoText:setVisible(true)
					-- self.panel.sellInfoText:setString("已选择：".. sellHeroNum .."个武将  共获得:".. sellHeroGold .."银币")
					
					self.panel.sellInfoNum:setString(sellHeroNum)
					self.panel.sellInfoGold:setString(sellHeroGold)
				end
			end
			
			self:RefreshSellData(item.data.userHeroId,item.data.isSelect)
		end
	end
   
	-- local data = DataManager.getSellHeroList() or {}
	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		hero:setPosition(item.head_icon:getPosition())
		item["hero_sprit"] = hero
		item.userHeroId = data.userHeroId
		if self.isAllSelect then
			data.isSelect = true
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
		if data.pos > 0 then
			item.unselect_btn:setVisible(false)
		end
	end	
	local items --= self.panel.scroll_view.listview_items
	
	local star_index
	--列表刷新
	function HeroSellPanel_freshList(index) 
		sellHeroNum = 0
		sellHeroGold = 0
		self.panel.sellInfoNum:setString(sellHeroNum)
		self.panel.sellInfoGold:setString(sellHeroGold)
		self.isAllSelect=false
		-- self.panel.all_select:setVisible(false)
		
		data = DataManager.getSellHeroListByStar(index) or {}
		-- 排除上阵 | 大财主 | 等级、星级、品质升序 武将id | 沙场兵
		HeroListSorter.RichLevelStarColorAscSoldier(data)
		
		if #data ==0 then
			self.panel.show_none_txt:setVisible(true)
			self.panel.show_none_txt:setString("武将背包里没有"..index.."星将")
			
			
			self.panel.all_select:setVisible(false)
			self.panel.all_select_btn:setVisible(false)
			self.panel.all_cancel:setVisible(false)
		else
			self.panel.all_select:setVisible(true)
			self.panel.all_select_btn:setVisible(true)
			self.panel.all_cancel:setVisible(false)
			self.panel.show_none_txt:setVisible(false)
		end
		self.heroData=data
		for i=1, #self.heroData do
			self.heroData[i].isSelect=false
		end
		self.panel:InitListView(data,idx,OnItemShowCallback,HeroSellPanel_ItemCall)
		items = self.panel.scroll_view.listview_items
		
		
		self.panel["button_star_"..index.."_btn"].item:setEnabled(false)
		
		star_index=index
		for j=1,5 do
			if index~=j then
					self.panel["button_star_"..j.."_btn"].item:setEnabled(true)
			end
		end
	end
	
	-- cclog("para.index："..para.index)
	if para.index then
		HeroSellPanel_freshList(para.index)
	else
		for i=1,5 do
		data = DataManager.getSellHeroListByStar(i) or {}
		if #data ==0 then
			
		else
			HeroSellPanel_freshList(i)
			break
		end
		end
	end
	--星级按钮绑定
	for i=1,5 do
		self.panel["button_star_"..i.."_btn"].item:registerScriptTapHandler(function() HeroSellPanel_freshList(i) BtnSoundEffect() end)
	end
	
	--列表初始化
    -- self.panel:InitListView(data,idx,OnItemShowCallback,HeroSellPanel_ItemCall)
	
	
	--二次确认框回调
	function HeroSellPanel_BtnCallBack(i)
		if i ==1 then
			--确定
			local tmpData = {}
			local j=1
			for i=1, #self.heroData do
				if self.heroData[i].isSelect==true then				
					tmpData[j] = self.heroData[i].userHeroId	
					j = j+1		
				end
			end
			
			if j > 1 then
				self:showWaiting()
				NetReq.Hero_sell(tmpData)
			end			
		elseif i == 2 then
		--取消
		end
	end
	
	--出售接口网络回调
	function HeroSellPanel_sellCallBack(rc, hls)	
		self:hideWaiting()
		if rc==1000 then
		--出售成功 
			local tmpUserInfo = DataManager.getUserInfo()
			tmpUserInfo.copper = hls.co
			if hls.uhids then
				for i=1, #hls.uhids do				
					DataManager.RemoveHeroById(hls.uhids[i])
				end
			end			
			Main_freshUserInfo()	
			Tips("武将出售成功")		
            -- LayerManager.back("HeroSellPanel","HeroUIPanel")	
            HeroSellPanel_freshList(star_index) 
		else
		--出售失败			
			-- LayerManager.back("HeroSellPanel","HeroUIPanel")		
			if rc==2001 then
				Tips("出售失败，武将不存在！")
			elseif rc==2002 then
				Tips("无法出售上阵武将！")
			elseif rc==2003 then
				Tips("无法出售佩戴装备的武将！")
			elseif rc==2007 then
				Tips("无法出售被锁定的武将！")	
			else
				Tips("武将出售失败")
			end
			
		end
	end 
	
	--返回按钮
	function Back()
		LayerManager.back("HeroSellPanel","HeroUIPanel")	
	end

	--确定按钮
	function DoSelect()
		local tmpData = {}
		local j=1
		local showMsgType = 0		
		
		for i=1, #self.heroData do
			if self.heroData[i].isSelect==true then			
            	if self.heroData[i].level >= 10 then
				    showMsgType = 1
		    	end			
				tmpData[j] = self.heroData[i].userHeroId	
				j = j+1		
			end
		end
		
		if j > 1 then
			local msg="您选中了"..sellHeroNum.."个武将,将获得"..sellHeroGold.."银币您确定要出售吗?"
			if showMsgType== 1 then
				msg="您选中了"..sellHeroNum.."个武将,将获得"..sellHeroGold.."银币您确定要出售吗?其中包含10级以上的武将"
			end
			-- if showMsgType == 1 then
				DialogPanel.ShowMsg(msg,1, HeroSellPanel_BtnCallBack)
				-- return nil
			-- end				
			
			-- self:showWaiting()
			-- NetReq.Hero_sell(tmpData)
			
		else
			Tips("您还没有选择出售的武将")
		end		
	end
	--全选事件处理
	local function DoAllSelect()
		cclog("select all")
		sellHeroNum=0
		sellHeroGold=0
		items = self.panel.scroll_view.listview_items
		if self.isAllSelect then
			self.isAllSelect=false
			self.panel.all_cancel:setVisible(false)
			self.panel.all_select:setVisible(true)
			for k,v in pairs(items)do	
				items[k].data.isSelect=false
				items[k].select_btn:setVisible(false)
			end
			
			for i=1,#self.heroData do
				if self.heroData[i] then
					self.heroData[i].isSelect=false
				end
			end
		else
			self.isAllSelect=true
			self.panel.all_cancel:setVisible(true)
			self.panel.all_select:setVisible(false)
			for k,v in pairs(items)do	
				items[k].data.isSelect=true
				items[k].select_btn:setVisible(true)
			end
			for i=1,#self.heroData do
				if self.heroData[i] then
					-- cclog("self.heroData[i]:"..i)
					self.heroData[i].isSelect=true
					sellHeroNum = sellHeroNum + 1
					sellHeroGold = sellHeroGold + self.heroData[i].price
					sellHeroNum = sellHeroNum<0 and 0 or sellHeroNum
					sellHeroGold = sellHeroGold<0 and 0 or sellHeroGold
				end
			end
		end
		
		self.panel.sellInfoNum:setString(sellHeroNum)
		self.panel.sellInfoGold:setString(sellHeroGold)
	end
	
	--按钮绑定
	self.panel.cancel_btn_btn.item:registerScriptTapHandler(function() Back() BtnSoundEffect() end)
	self.panel.sure_btn_btn.item:registerScriptTapHandler(function() DoSelect() BtnSoundEffect() end)

	self.panel.all_select_btn.item:registerScriptTapHandler(function() DoAllSelect() BtnSoundEffect() end)
	local touch_pos = nil	
	function HeroSellPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end

function HeroSellPanel:RefreshSellData(uid,isSelect)
	local num=#self.heroData
	for i=1,#self.heroData do
		if self.heroData[i] then
			if self.heroData[i].userHeroId==uid then
				self.heroData[i].isSelect=isSelect
			end
			
			if self.heroData[i].isSelect==false then
				num=num-1
			end
		end
	end
	if num==#self.heroData then
		self.isAllSelect=true
		self.panel.all_cancel:setVisible(true)
		self.panel.all_select:setVisible(false)
	else
		self.isAllSelect=false
		self.panel.all_cancel:setVisible(false)
		self.panel.all_select:setVisible(true)
	end
end

--退出
function HeroSellPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroSellPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function HeroSellPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HeroSellPanel_Ontouch )
		self.panel.layer:setTouchEnabled(true)
	end
end

function HeroSellPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function HeroSellPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

