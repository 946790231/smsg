-- 道具
-- ted
--
-- require("HeroInfoPanel")
require("CardManager")
require("MallCatalog")
require("GoodDetailUIPanel")
require("SpecialGoodDetailUIPanel")



ToolGoodUIPanel = {
	panel = nil,
	data=nil,
	g_listView_offy = nil,
}

function ToolGoodUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end

--初始化入口
function ToolGoodUIPanel:Create(para)
    local p_name = "ToolGoodUI"
    self.panel = Panel:New()
	if not self.panel then
		return nil
	end
    self.panel:InitPanel(p_name)

  	

    MallCatalog.init(self)
    local idx = {
        item_good_name_txt="good_Name",		--商品名称
        item_gold_num="money_Num",			--商品价格
        item_good_icon="smallIcon"			--商品图标
    }

    --商品条目点击事件
    local function ToolGoodUIPanel_OnItemShowCallback(item,x,y)
        if item.data.catalog then MallCatalog.detail(item.data) return end
    	-- dailyRemainder 为0时说明不能购买，其他量可以直接购买
    	if item.data.dailyRemainder == 0 then
    		Tips("已达最大购买次数！")
    		return
    	end
	
		--处理背包上限问题
		if item.data.good_Id == Constant.heroBagId then
			--判断当前用户的武将背包容量是否为最大背包容量
			local curHeroBagMaxNum = DataManager.getUserInfo().heroBagLimit
			if curHeroBagMaxNum >= DataManager.getMaxBagNum() then 
				Tips("您的背包容量已经达到上限！")
				return
			end
		elseif item.data.good_Id == Constant.toolBagId then
			--判断当前用户的道具背包容量是否为最大背包容量
			local curToolBagMaxNum = DataManager.getUserInfo().equipBagLimit
			if curToolBagMaxNum >= DataManager.getMaxBagNum() then 
				Tips("您的背包容量已经达到上限！")
				return
			end
		end

		--处理背包已满的操作
		if item.data.good_Id ~= -1 and DataManager.isReachEquipBagLimit() and item.data.tool_Type == 2001 then
			Tips("装备背包已满！")
			return
		end

    	local rf 
    	--恢复体力的框
    	if item.data.good_Id == -1 or item.data.good_Id == 50 then
    		rf = SpecialGoodDetailUIPanel:New()
    	else
    		rf = GoodDetailUIPanel:New()
    	end
		
		self.g_listView_offy = self.panel:getListViewOffY()
        --可以继续购买	
        local para={refresh=function () ToolGoodUIPanel_freshList() end, product=item.data}	
		local tempPanel=rf:Create(para)
        self.panel.layer:addChild(tempPanel.layer)  
        rf:Show()
	end	
	
	--列表刷新(商品数据网络回调接口)
	function ToolGoodUIPanel_freshList() 
		self:hideWaiting()
		self.data = DeepCopy(DataManager.getGoodList())		--获取商品列表	
        --在列表第一个位置显示补充体力
        local product = {}
        product.good_Id= -1                 --商品ID
        product.good_Name= "恢复体力"   --名称
        product.good_Desc = "将体力恢复满"  --商品描述
        product.tool_Type =  -1               --道具类型
        product.tool_Id = -1
        product.tool_Num = 1
        product.img = 400008
        product.money_Type = 1              --货币类型 1: 金币 2: 银币
        product.money_Num = DataManager.getNextBuyPowerCostMoney() or "0" --商品价格
        product.tag = 2                     --商品种类 1：武将道具  2: 道具
        product.bigIcon = ResourcesManager.getProductBigIcon(product.img)--大图标
        product.smallIcon = ResourcesManager.getProductSmallIcon(product.img) --小图标
        product.discounts = 100 --折扣
        product.discountsNum = DataManager.getNextBuyPowerCostMoney() or "0" --折扣后的价格
        table.insert(self.data,1,product)
        --END--
        
		self.data = MallCatalog.page(self, self.data)
		cclog("data  "..#self.data)
		if not self.data or #self.data ==0 then
			self.panel.show_none_txt:setVisible(true)
			return
		else
			self.panel.show_none_txt:setVisible(false)
		end
		--初始化列表		
		self.panel:InitListView(self.data,idx,nil,ToolGoodUIPanel_OnItemShowCallback,self.g_listView_offy)
		local items_h = self.panel.scroll_view.listview_items
		for i=1,#self.data do
			--设置商品图片
			local icon_sprite = CreateCCSprite(self.data[i].smallIcon)
			items_h[i].good_icon:setTexture(icon_sprite:getTexture())	
			--设置商品金额
			items_h[i].gold_num:setString(self.data[i].money_Num or '')
            if self.data[i].catalog then
                items_h[i].gold_icon:setVisible(false)
                items_h[i].gold_num:setVisible(false)
            end
			--设置商品名称
			items_h[i].good_name_txt:setString(self.data[i].good_Name)
			--货币类型 1: 金币 2: 银币
			if self.data[i].money_Type == 2 then
				local icon_money = CreateCCSprite("common/icon_coin_small.png") 
				items_h[i].gold_icon:setTexture(icon_money:getTexture())
			end

			--添加已购买图标
			if self.data[i].dailyRemainder == 0 then
				items_h[i].good_buy:setVisible(true)
			else
				items_h[i].good_buy:setVisible(false)
			end
			--屏蔽条目的点击事件
			items_h[i].good_bg_btn.item:setEnabled(false)
			--该商品有没有折扣
			--cclog("............."..self.data[i].discountsNum.."................"..self.data[i].money_Num.."............"..self.data[i].discounts)
			if self.data[i].discounts and self.data[i].discounts ~= 100 and DataManager.getToolGoodDiscountStatus() then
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

			--else
			--	items_h[i].gold_dc:setVisible(false)
			--end
			
			
		end
	end

	ToolGoodUIPanel_freshList()

	local touch_pos = nil	
	function ToolGoodUIPanel_Ontouch(e,x,y)
		return true
	end
	
    self.parent = para.parent
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step11)
	
    return self.panel
end

function ToolGoodUIPanel:AddGoods(  )
	--在列表第一个位置显示补充体力
    local product = {}
    product.good_Id= -1                 --商品ID
    product.good_Name= "恢复体力"   --名称
    product.good_Desc = "将体力恢复满"  --商品描述
    product.tool_Type =  -1               --道具类型
    product.tool_Id = -1
    product.tool_Num = 1
    product.img = 400008
    product.money_Type = 1              --货币类型 1: 金币 2: 银币
    product.money_Num = DataManager.getNextBuyPowerCostMoney() or "0" --商品价格
    product.tag = 2                     --商品种类 1：武将道具  2: 道具
    product.bigIcon = ResourcesManager.getProductBigIcon(product.img)--大图标
    product.smallIcon = ResourcesManager.getProductSmallIcon(product.img) --小图标
    product.discounts = 100 --折扣
    product.discountsNum = DataManager.getNextBuyPowerCostMoney() or "0" --折扣后的价格
    table.insert(self.data,1,product)
    --END--
end

--毫秒数转时分数
function ToolGoodUIPanel:transTime(time)
    local h = math.floor((time % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60)) + 8; -- +8是因为时区问题 
    local m = math.floor((time % (1000 * 60 * 60 )) / (1000 * 60));  
    return string.format("%02d:%02d",h,m)
end



--退出
function ToolGoodUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ToolGoodUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ToolGoodUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(ToolGoodUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

--出售按钮
function ToolGoodUIPanel:SellHero()
    LayerManager.jump("ToolGoodUIPanel","HeroSellPanel")
end

function ToolGoodUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function ToolGoodUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end