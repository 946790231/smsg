-- 兑换武将碎片列表逻辑文件
-- van
--
require("HeroInfoPanel")
require("CardManager")

ExchangeHeroFragmentsUIPanel = {
	panel = nil,
	g_listView_offy = nil,
}

function ExchangeHeroFragmentsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end

--初始化入口
function ExchangeHeroFragmentsUIPanel:Create()
    local p_name = "ExchangeHeroFragmentsUI"
    self.panel = Panel:New()
	if not self.panel then
		return nil
	end
    self.panel:InitPanel(p_name)

    local idx = {
        item_item_name="heroName",		
        item_fragments_value="shardNum",
		item_level_info_value="level"
    }
	
	--列表item点击回调
	function ExchangeHeroFragmentsUIPanel_ItemCall(item,x,y)
		if x > 6 and x < 92 then
			--如果点击的是头像
           local tmpHeroInfo = HeroInfoPanel3:New()
			local para = {}
			para.heroBean = item.data
			para.onlyShowCloseButton = true
			local tmppanel = tmpHeroInfo:Create(para)
			tmpHeroInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)		
		elseif x>320 and x<420  and y>8 and y< 53 then
			ExchangeHeroFragmentsUIPanel_ExchangeBtnCall(item.data.userHeroId)
		end
	end
	--兑换的ID
	local itemId
	
	--二次弹框中按钮回调函数
	function  ExchangeHeroCallBack(buttonOrder)
	 -- cclog("对话框回调:"..buttonOrder)
    	if buttonOrder==1 then --确定
			self:showWaiting()
			-- cclog("heroId:"..itemId)
			NetReq.Hero_exchangeShard(itemId)
			-- NetReq.Activity_exchangeHeroFragmentsRq(itemId)
        end
	end
	
	--兑换按钮二次弹出框
	function ExchangeHeroDialog()
    	DialogPanel.ShowMsg("您确认将此武将兑换为碎片吗？",1, ExchangeHeroCallBack,nil,nil,"9.13.ExchangeHeroFragments/dialog_title.png")
	end
	
	--兑换按钮回调函数
	function ExchangeHeroFragmentsUIPanel_ExchangeBtnCall(id)
		
		itemId=id
		ExchangeHeroDialog()
	end
	
	--兑换网络回调
	function ExchangeHeroFragmentsUIPanel_ExchangeHeroFragmentsRq(rc,dt)
		self:hideWaiting()
		if rc==1000 then
			--删除武将
			-- cclog("dt.uhid:"..dt.uhid)
			DataManager.RemoveHeroById(itemId)
			--添加碎片数目
			-- DataManager.addCusToolNum(dt.ncm)
			ExchangeHeroFragmentsUIPanel_freshList()
			Tips("兑换成功")
		elseif rc==2007 then
			Tips("被锁定武将不能兑换")	
		else
			Tips("兑换失败")
		end
		
	end
	
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		hero:setPosition(item.head_icon:getPosition())
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero
		
		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
			item["star_"..j.."fg"] = star
		end
		
		item.level_info_value:setString("Lv."..data.level)
		
		local ratio = data.stage + 1 --系数
		item.fragments_value:setString("可获得"..(data.shardNum * ratio).."个契约碎片")

		--显示星数
		if data.stage and data.stage ~= 0 then
			local x,y = item.head_icon:getPosition()
			local stageLabel = CCLabelBMFont:create('+'..data.stage,"fnt/num16_img.fnt")
	        stageLabel:setPosition(x+150,y+26)
	        item.itemLayer:addChild(stageLabel)
		end
		-- item.exchange_hero_btn.item:registerScriptTapHandler(function() ExchangeHeroFragmentsUIPanel_ExchangeBtnCall(data.userHeroId) end)	
	end	
	
	--列表刷新
	function ExchangeHeroFragmentsUIPanel_freshList(t) 
		data = DataManager.getExchangeHeroFragmentsList() or {}	
		--按上阵武将 | 等级、星级、品质降序 | 大财主 | 沙场兵
		HeroListSorter.PositionLevelStarColorDescRichSoldier(data)	
		
		if #data ==0 then
			self.panel.show_none_txt:setVisible(true)
			-- self.panel.no_item_bg_1:setVisible(true)
			-- self.panel.no_item_bg_2:setVisible(true)
			self.panel.show_none_txt:setString("没有可选择的武将")
		else
			self.panel.show_none_txt:setVisible(false)
			-- self.panel.no_item_bg_1:setVisible(false)
			-- self.panel.no_item_bg_2:setVisible(false)
		end
		self.g_listView_offy = self.panel:getListViewOffY()
		self.panel:InitListView(data,idx,OnItemShowCallback,ExchangeHeroFragmentsUIPanel_ItemCall,self.g_listView_offy)
		
		
		local num_top = DataManager.getHeroBagLimit()
		local tol_num = DataManager.getHeroBagNum()
		self.panel.info_value:setString(tol_num.."/"..num_top)
	end

    ExchangeHeroFragmentsUIPanel_freshList()
	
	--按钮绑定
	-- self.panel.sell_btn_btn.item:registerScriptTapHandler(function() self.SellHero() BtnSoundEffect() end)
	
	
	self.panel.back_btn.item:registerScriptTapHandler(function() self:Back() BtnSoundEffect() end)
	
	local touch_pos = nil	
	function ExchangeHeroFragmentsUIPanel_Ontouch(e,x,y)
		return true
	end
	
	-- local num_top = DataManager.getHeroBagLimit()
	-- local tol_num = DataManager.getHeroBagNum()
	-- self.panel.info_value:setString(tol_num.."/"..num_top)
	
    return self.panel
end

--退出
function ExchangeHeroFragmentsUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ExchangeHeroFragmentsUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ExchangeHeroFragmentsUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(ExchangeHeroFragmentsUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function ExchangeHeroFragmentsUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function ExchangeHeroFragmentsUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--返回按钮
function ExchangeHeroFragmentsUIPanel:Back()
    LayerManager.back("ExchangeHeroFragmentsUIPanel","HeroUIPanel")
end