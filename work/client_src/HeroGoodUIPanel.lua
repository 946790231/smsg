-- 道具
-- ted
--
-- require("HeroInfoPanel")
require("CardManager")
require("MallCatalog")
require("GoodDetailUIPanel")


HeroGoodUIPanel = {
	panel = nil,
	data=nil,
	g_listView_offy = nil,
}

function HeroGoodUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end

--初始化入口
function HeroGoodUIPanel:Create(para)
    local p_name = "HeroGoodUI"
    self.panel = Panel:New()
	if not self.panel then
		return nil
	end
    self.panel:InitPanel(p_name)


    local idx = {
        item_good_name_txt="good_Name",		--商品名称
        item_gold_num="money_Num",			--商品价格
        item_good_icon="smallIcon"			--商品图标
    }

    --商品条目点击事件
    local function HeroGoodUIPanel_OnItemShowCallback(item,x,y)
        if item.data.catalog then MallCatalog.detail(item.data) return end
    	-- dailyRemainder 为0时说明不能购买，其他量可以直接购买
    	if item.data.dailyRemainder == 0 then
    		Tips("已达最大购买次数！")
    		return
    	end
		self.g_listView_offy = self.panel:getListViewOffY()
        --可以继续购买
		local rf = GoodDetailUIPanel:New()			
        local para={refresh=function() HeroGoodUIPanel_freshList() end, product=item.data}	
		local tempPanel=rf:Create(para)
        self.panel.layer:addChild(tempPanel.layer)  
        rf:Show()
	end	
	
	--列表刷新
	function HeroGoodUIPanel_freshList() 
		self:hideWaiting()
		self.data = MallCatalog.heroOffers(DataManager.getHeroGoodList())		--获取商品列表	
		if not self.data or #self.data ==0 then
			self.panel.show_none_txt:setVisible(true)
			return
		else
			self.panel.show_none_txt:setVisible(false)
		end
		--初始化列表		
		self.panel:InitListView(self.data,idx,nil,HeroGoodUIPanel_OnItemShowCallback,self.g_listView_offy)
		local items_h = self.panel.scroll_view.listview_items
		for i=1,#self.data do
			--设置商品图片
			local icon_sprite = CreateCCSprite(self.data[i].smallIcon) 
			items_h[i].good_icon:setTexture(icon_sprite:getTexture())	
			--设置商品金额
			items_h[i].gold_num:setString(self.data[i].money_Num)
            items_h[i].gold_icon:setVisible(not self.data[i].catalog)
            items_h[i].gold_num:setVisible(not self.data[i].catalog)
			--设置商品名称
			items_h[i].good_name_txt:setString(self.data[i].good_Name)
			--货币类型 1: 金币 2: 银币
			if self.data[i].money_Type == 2 then
				local icon_money = CreateCCSprite("common/icon_coin_small.png") 
				items_h[i].gold_icon:setTexture(icon_money:getTexture())
			end
			--屏蔽条目的点击事件
			items_h[i].good_bg_btn.item:setEnabled(false)
			
			
			--添加已购买图标
			if self.data[i].dailyRemainder == 0 then
				items_h[i].good_buy:setVisible(true)
			else
				items_h[i].good_buy:setVisible(false)
			end
			--cclog("............."..self.data[i].discountsNum.."................"..self.data[i].money_Num.."............"..self.data[i].discounts)
			if self.data[i].discounts and self.data[i].discounts ~= 100 and DataManager.getHeroGoodDiscountStatus() then
				items_h[i].discounts_num:setString(self.data[i].discountsNum)
				items_h[i].discounts_logo:setVisible(true)
				items_h[i].discounts_icon:setVisible(true)
				items_h[i].discounts_line:setVisible(true)
				items_h[i].discounts_num:setVisible(true)
				items_h[i].discounts_numble:setVisible(true)
				items_h[i].discounts_numble:setString(self.data[i].discounts/10)
				items_h[i].discounts_numble:setRotation(-30)
				if self.data[i].discounts%10 == 0 then
					items_h[i].discounts_numble:setScale(1.5)
				end
			else
				items_h[i].discounts_logo:setVisible(false)
				items_h[i].discounts_icon:setVisible(false)
				items_h[i].discounts_line:setVisible(false)
				items_h[i].discounts_num:setVisible(false)
				items_h[i].discounts_numble:setVisible(false)
			end

		end
	end

	HeroGoodUIPanel_freshList()

	local touch_pos = nil	
	function HeroGoodUIPanel_Ontouch(e,x,y)
		return true
	end

	self.parent = para.parent
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step18)
    return self.panel
end


--退出
function HeroGoodUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroGoodUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function HeroGoodUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HeroGoodUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

--出售按钮
function HeroGoodUIPanel:SellHero()
    LayerManager.jump("HeroGoodUIPanel","HeroSellPanel")
end

function HeroGoodUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function HeroGoodUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end