-- 体力逻辑文件
--
--
require("AnalyticsUmeng")
require("RecruitHeroUIPanel")
require("MaskHeroCard")
require("SelectButton")
-- require("HeroInfoPanel")
require("List3DView2")
require('GoldConsumerTipsUIPanel')
IndentureUIPanel = {
panel = nil,
needGoldNum=0,
}

function IndentureUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function IndentureUIPanel:Create(para)
   	local p_name = "IndentureUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	
	local heroBean
	local data = nil
	--对话框回调
	local function ShowHeroCallBack(buttonOrder)
    	if buttonOrder==1 then --确定
			self:showWaiting()
			IndentureUIPanel_ExchangeHero()
        end
    end
    
    --二次确认框
    local function ShowHeroDialog()
		local num = DataManager.getCusToolNum()
		local hero = self.cardList[self.cur_index]  
		local systemHeroId = hero.systemHeroId
        local heroBean = DataManager.getHeroWithSkillBySystemHeroId(systemHeroId)
		local needNum = self:GetNeedToolNum(systemHeroId)
    	DialogPanel.ShowMsg("您确定要用"..needNum.."碎片来兑换"..heroBean.heroName.."武将吗？", 1, ShowHeroCallBack,nil,nil,"pk/title_txt_exchange.png")
    end
	
    --进行网络请求获取数据

	--Response响应回调函数  武将兑换列表
    function IndentureUIPanel_heroExchangeListRq(msgObj)
        self:hideWaiting()	
        if msgObj.rc==1000 then
            DataManager.saveNextRefreshHeroCostMoney(msgObj.dt.ncm)--设置刷新元宝数
            ShowHeroExchangeList()
		else
			Tips("读取列表失败！")
		end
       
    end
	--元宝刷新武将兑换列表
	function IndentureUIPanel_refreshHeroListRq(msgObj)
		cclog("兑换刷新回调")
        self:hideWaiting()	
		if self.panel then
			if msgObj.rc==1000 then
				DataManager.saveNextRefreshHeroCostMoney(msgObj.dt.ncm)
				ShowHeroExchangeList()
			elseif msgObj.rc==2001 then
				Tips("元宝不够啦，请充值！")
			else
				Tips("读取列表失败！")
			end
		end
	end

    function IndentureUIPanel_exchangeHeroRq(msgObj)
		self:hideWaiting() 

		 if msgObj.rc==2001 then
			Tips("材料不足")
		   return 
		 end
		 local hero = msgObj.dt.hero
		 
		 local needNum = self:GetNeedToolNum(hero.shid)
		 --去掉花费
		 DataManager.removeCusToolAfterMerge(needNum)

		 local num = DataManager.getCusToolNum()
		--设置当前契约数
		 self.panel.own_num:setString(num)

		local heroInfoUI = RecruitHeroUIPanel:New()
		--获取hero
		local uhero = DataManager.getHeroById(hero.uhid)
		-- heroBean=uhero
		local heroInfoPanel = heroInfoUI:Create(uhero)
		heroInfoUI:Show()
		self.panel.layer:addChild(heroInfoPanel.layer,5)
	end
	
	function alertHeroInfo(index)
		local hero = self.cardList[index] 
		local heroBean = DataManager.getHeroWithSkillBySystemHeroId(hero.systemHeroId)
		local heroExchangeList = DataManager.getHeroExchangeList()
		if heroExchangeList then
			for i=1,#heroExchangeList do
				if heroExchangeList[i].systemHeroId==heroBean.systemHeroId then
					heroBean.life=heroExchangeList[i].life
					heroBean.physicalAttack=heroExchangeList[i].physicalAttack
					heroBean.physicalDefense=heroExchangeList[i].physicalDefense
				end
			end
		end
		
		local tmpHeroInfo = HeroInfoPanel3:New()
		local para = {}
		para.heroBean = heroBean
		para.showZhaomu=true
		local tmppanel = tmpHeroInfo:Create(para)
	
		tmpHeroInfo:Show()
		self.panel.layer:addChild(tmppanel.layer)
    end

    -- 按钮点击开始兑换
    function IndentureUIPanel_ExchangeHero()
          local num = DataManager.getCusToolNum()
		  local hero = self.cardList[self.cur_index]  
		  local needNum = self:GetNeedToolNum(hero.systemHeroId)
           -- 判断是否足够
          if not hero and needNum > num then 
            Tips("材料不足！")
            return
          end 

          self:showWaiting()
          NetReq.Activity_heroExchange(hero.heroExchangeId)
	end
	
	function RefreshButtonAndData(index)
		local hero = self.cardList[index] 
		if hero then
			local needNum = self:GetNeedToolNum(hero.systemHeroId)
			local num = DataManager.getCusToolNum()
			if self.panel then
				self.panel.need_num:setString(needNum)
				if needNum > num then 
				  self.panel.go_zm_btn:setTouchEnabled(false)
				  self.panel.go_zm_btn.item:setEnabled(false)
				else
				  self.panel.go_zm_btn:setTouchEnabled(true)
				  self.panel.go_zm_btn.item:setEnabled(true)
				end
			end
		end
	end
  
	---刷新兑换列表
	function RefreshExchangeList(heroExchangeList)
        if not self.panel then return end
		-- UI的处理 清空原先的显示图
		self.cardList={}

		-- 初始化cardList
		for i=1,#heroExchangeList do
		   table.insert(self.cardList,heroExchangeList[i])
		end
	
		self.cur_index = math.ceil(#heroExchangeList/2)

		local function List3DView_CallBack(index)
			self.cur_index = index
			RefreshButtonAndData(self.cur_index)
		end
		
		local function List3DView_ClickBack(index)
			alertHeroInfo(index)
		end
		
		--3D的滑动武将
		local cardArray = {} 
	
		 -- 初始化showList 显示列表
		for i=1,5 do
		  local hero  = heroExchangeList[i]
		  local card = self:CreateHeroCard(hero.systemHeroId)
		  cardArray[i] = card
		end
		
		local cardPara={
			data=cardArray,--精灵列表
			pos={x=240,y=185},--左下角坐标
			size={width=480,height=270},--大小
			bottomY=-100,--下标显示的位置
			ChangeCallBack=List3DView_CallBack,--切换回调
			ClickCallBack=List3DView_ClickBack,--点击回调
			index = self.cur_index,--标签
		}
		local cardView = List3DView2:New()
		local cardLayer = cardView:Create(cardPara)
		self.cardView = cardView
		self.panel.layer:addChild(cardLayer)

		--刷新元宝数
		self.needGoldNum=DataManager.getNextRefreshHeroCostMoney()
		self.panel.need_gold:setString(self.needGoldNum)
	end
  
	function ShowHeroExchangeList()
        if not self.panel then return end
		local heroExchangeList = DataManager.getHeroExchangeList()
		--判断是否存在  

		if not heroExchangeList or #heroExchangeList<5 then 
			self:showWaiting()
			NetReq.Activity_getHeroExchangeList()
		else
			RefreshExchangeList(heroExchangeList)
		end

		self.panel.no_item_bg_1:setVisible(true)
		self.panel.need_num:setVisible(true)
		self.panel.go_zm:setVisible(true)
		self.panel.go_zm_btn:setVisible(true)
	end
  
    local num = DataManager.getCusToolNum()
    --设置当前契约数
    self.panel.own_num:setString(num)
    --显示武将
    ShowHeroExchangeList()

    local function button_zm_click() 
		ShowHeroDialog()
    end
  
    self.panel.go_zm_btn.item:registerScriptTapHandler(button_zm_click)
	
	-- 确定花费金币刷新
	local function sure_refresh()
		self:showWaiting()
		self:HideHeroExchangeList()
		NetReq.Activity_refreshHeroList()
	end

	local function button_refresh_click()
		local userGold=DataManager.getUserInfoGold()
		self.needGoldNum=DataManager.getNextRefreshHeroCostMoney()
		if userGold<self.needGoldNum then
			Tips("元宝不够啦，请充值！")
		else
			local rf = GoldConsumerTipsUIPanel:New()
			local para={gold_num=self.needGoldNum,btnCallback=sure_refresh,hero_detail="主公，您确定消费？"}
			local tempPanel=rf:Create(para)
        	rf:Show()
        	self.panel.layer:addChild(tempPanel.layer)
		end
	end
	
	self.panel.refresh_hero_btn.item:registerScriptTapHandler(button_refresh_click)

    return self.panel
end

function IndentureUIPanel:HideHeroExchangeList()
	if self.cardView then
		self.cardView:Release()
		self.cardView = nil
	end
	--移除选择位置的显示标示
	self.panel.no_item_bg_1:setVisible(false)
	self.panel.need_num:setVisible(false)
	self.panel.go_zm:setVisible(false)
	self.panel.go_zm_btn:setVisible(false)
end

function IndentureUIPanel:CreateHeroCard(systemHeroId)
   local tmpCard = HeroCard:New() --取卡牌
   heroBean = DataManager.getHeroBySystemHeroId(systemHeroId)
   tmpCard:Init(heroBean)
   return tmpCard.card
end

function IndentureUIPanel:GetNeedToolNum(systemHeroId)
   local heroExchangeList = DataManager.getHeroExchangeList()
   for i=1,#heroExchangeList do
      if heroExchangeList[i].systemHeroId == systemHeroId then

      return heroExchangeList[i].toolNum
      end
   end
   return 0
end

--退出
function IndentureUIPanel:Release()
	if self.panel then
		if self.cardView then
			self.cardView:Release()
			self.cardView = nil
		end
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function IndentureUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function IndentureUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function IndentureUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function IndentureUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
