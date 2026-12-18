--道具详情页面

SpecialGoodDetailUIPanel = {
panel=nil,
gold_num=nil,     --购买商品需要的总金额
good_num=1,     --要购买商品的数目
product=nil,
totalNum=1,     --当前银币（元宝）可以购买的商品总数
}


function SpecialGoodDetailUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function SpecialGoodDetailUIPanel:Create(para)
    local p_name = "SpecialGoodDetailUI"
    local panel = Panel:New()
    local user_info = DataManager.getUserInfo()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    self.product = para.product
    --如果有折扣的情况下
    self.gold_num = para.product.discountsNum
    DataManager.savePanelName("SpecialGoodDetailUIPanel")
    --设置商品的文字描述(由外部传入)
    self.panel.txt_detail:setString(self.product.good_Desc)
    --设置总价
    self.panel.gold_num_txt:setString(self.gold_num)
    --初始设置商品数量
    self.panel.good_num_txt:setString(self.good_num)

    --设置货币类型  1: 金币 2: 银币 3:契约碎片
    if self.product.money_Type == 2 then
        local icon_money = CreateCCSprite("common/icon_coin_small.png") 
        self.panel.gold_pic:setTexture(icon_money:getTexture())
        --当前银币可以购买的最大数量
        -- self.totalNum = math.floor(DataManager.getUserInfo().copper/self.gold_num)
    elseif self.product.money_Type == 3 then
        local icon_money = CreateCCSprite("events/active_icon_50.png") 
       self.panel.gold_pic:setTexture(icon_money:getTexture())
    end

    --设置商品大图
    local productImg = nil
    productImg = CreateCCSprite(self.product.bigIcon)
    productImg:setPosition(self.panel.good_big_img:getPosition())
    if self.product.tool_Type == 3001 then
        local heroBean = DataManager.getHeroBySystemHeroId(self.product.tool_Id)
        local tmpCard = HeroCard:New()  --取卡牌
        tmpCard:Init(heroBean)
        productImg = tmpCard.card
        self.panel.img_good_bg:setVisible(false)
        productImg:setPosition(self.panel.img_good_bg:getPosition())      
    end    
    self.panel.good_big_img:setVisible(false)
    self.panel.layer:addChild(productImg)

    --设置购买按钮是否可见
    local vipLevel = DataManager.getVipLevel()

    if self.product.need_VipLevel and vipLevel < self.product.need_VipLevel then 
       self.panel.button_txt_buy_btn:setVisible(false)
       self.panel.button_txt_buy:setVisible(false)
       self.panel.buy_level:setVisible(true)
       self.panel.buy_level_value:setVisible(true)
       self.panel.buy_level_value:setString(self.product.need_VipLevel)
   else
       self.panel.button_txt_buy_btn:setVisible(true)
       self.panel.button_txt_buy:setVisible(true)
       self.panel.buy_level:setVisible(false)
       self.panel.buy_level_value:setVisible(false)
   end   

    function SpecialGoodDetailUIPanel_Ontouch(e,x,y)
        return true
    end
    
    --关闭按钮点击事件
    function button_close_click()
       self:Hide() 
       self:Release() 
    end

    --购买回调接口
    function SpecialGoodDetailUIPanel_buyGoodCallBack(msgObj)
        self:hideWaiting()  
        if msgObj.rc == 1000 then
            --背包扩展等不需要操作，后台会进行推送
            DataManager.insertHerosWithoutTranslate(msgObj.dt.dr.hls)
            DataManager.insertToolsWithoutTranslate(msgObj.dt.dr.tls)
            DataManager.insertEquipmentsWithoutTranslate(msgObj.dt.dr.eqs)
            --保存今日购买次数
            DataManager.updateDailyRemainder(self.product,self.good_num)
            --保存总购买次数
            DataManager.updateTotalRemainder(self.product,self.good_num)
            --更新契约碎片数量
            if self.product.money_Type == 3 then
                DataManager.removeCusToolAfterMerge(self.product.money_Num)
            end    
            --购买成功后关闭二级页面
            self:hideWaiting()
            self:Hide() 
            self:Release() 
            Tips("购买成功！")
            --刷新ScrollView数据
            para.refresh()
        elseif msgObj.rc == 2001 then
            Tips("主公，元宝不够了！")
            self:Hide() 
            self:Release() 
        elseif msgObj.rc == 2002 then
            Tips("主公，银币不够了！")
            self:Hide() 
            self:Release()
        elseif msgObj.rc == 2003 then
            Tips("主公，已经超出当日可购买数量！")
            self:Hide() 
            self:Release()       
        elseif msgObj.rc == 2004 then
            Tips("请刷新界面重新购买")
        elseif msgObj.rc == 2005 then
            Tips("主公，您的VIP等级不足")  
        elseif msgObj.rc == 2006 then
            Tips("主公，总购买次数超过限制")
        elseif msgObj.rc == 2006 then
            Tips("主公，契约碎片不够了")  
            self:Hide() 
            self:Release()        
        end 
    end
    
	function SpecialGoodDetailUIPanel_resumePowerCallBack(rc)
		self:hideWaiting()	
		if rc == 1000 then
            Tips("购买成功！")
            --刷新ScrollView数据
            para.refresh()
		elseif rc == 2001 then
			Tips("主公，元宝不够了！")
		elseif rc == 2003 then
			Tips("主公，体力已经是满的咯！")	
		elseif rc == 2004 then
			Tips("主公，够买体力次数已达上限！")	
		end
        if self.panel then
            self:Hide() 
            self:Release() 
        end    
	end
    
    --购买按钮点击事件
    function button_buy_click()
        --如果是购买体力
        if self.product.good_Id == -1 then
            if self.gold_num > user_info.gold then
                Tips("主公，元宝不够了！")--有待完善
                return
            end
            self:showWaiting()
	        NetReq.User_resumePower()
            return
        end
    
        --判断金币或者银币的数量是否足够，如果足够则进行支付，否则提示充值
        if self.product.money_Type == 1 then
            if self.gold_num > user_info.gold then
                Tips("主公，元宝不够了！")--有待完善
            else
                --进行购买
                self:showWaiting()
                NetReq.MailBuy(self.product.good_Id,self.good_num,self.product.discounts)
            end
        elseif self.product.money_Type == 3 then --契约购买
            if self.gold_num > DataManager.getCusToolNum() then
                Tips("主公，契约碎片不够了！")--有待完善
            else
                --进行购买
                self:showWaiting()
                NetReq.MailBuy(self.product.good_Id,self.good_num,self.product.discounts)
            end
        else
            if self.gold_num > user_info.copper then
                Tips("主公，银币不够了！")--有待完善
            else
                --进行购买
                self:showWaiting()
                NetReq.MailBuy(self.product.good_Id,self.good_num,self.product.discounts)
            end
        end
    end

    --更新加减按钮状态
    -- function updateAddReduceBtn()

    --     if self.good_num>=self.totalNum then
    --         self.panel.button_add_good_btn.item:setEnabled(false)
    --         -- self.panel.max_txt_btn.item:setEnabled(false)
    --     else
    --         -- self.panel.max_txt_btn.item:setEnabled(true)
    --         self.panel.button_add_good_btn.item:setEnabled(true)
    --     end
        
    --     if self.good_num==1 then
    --         self.panel.button_reduce_good_btn.item:setEnabled(false)
    --     else
    --         self.panel.button_reduce_good_btn.item:setEnabled(true)
    --     end
    -- end
    
    self.panel.button_txt_buy_btn.item:registerScriptTapHandler(button_buy_click)       --购买
    self.panel.button_txt_close_btn.item:registerScriptTapHandler(button_close_click)   --关闭
   
    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end

function SpecialGoodDetailUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function SpecialGoodDetailUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function SpecialGoodDetailUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SpecialGoodDetailUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function SpecialGoodDetailUIPanel:Show()
	self.panel.layer:setVisible(true)
	self.panel.layer:setTouchEnabled(true)
end
