--道具详情页面
require("TouchButton")
GoodDetailUIPanel = {
panel=nil,
gold_num=nil,     --购买商品需要的总金额
good_num=1,     --要购买商品的数目
product=nil,
totalNum=1,     --当前银币（元宝）可以购买的商品总数
slide_bg=nil,    --滑动条背景
slider=nil,     --滑动条
}


function GoodDetailUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function GoodDetailUIPanel:Create(para)
    local p_name = "GoodDetailUI"
    local panel = Panel:New()
    local user_info = DataManager.getUserInfo()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    self.product = para.product
    --如果有折扣的情况下
    self.gold_num = para.product.discountsNum
    DataManager.savePanelName("GoodDetailUIPanel")

    --当前金币可以购买的最大数量
    self.totalNum = math.floor(DataManager.getUserInfo().gold/self.gold_num)
    --设置商品的文字描述(由外部传入)
    self.panel.txt_detail:setString(self.product.good_Desc)
    --设置总价
    self.panel.gold_num_txt:setString(self.gold_num)
    --初始设置商品数量
    self.panel.good_num_txt:setString(self.good_num)

    --设置货币类型  1: 金币 2: 银币
    if self.product.money_Type == 2 then
        local icon_money = CreateCCSprite("common/icon_coin_small.png") 
        self.panel.gold_pic:setTexture(icon_money:getTexture())
        --当前银币可以购买的最大数量
        self.totalNum = math.floor(DataManager.getUserInfo().copper/self.gold_num)
    end

    --对特殊商品上限做特殊处理
    if self.totalNum > 0 then
        if self.product.good_Id == Constant.heroBagId then
            --根据服务端的配置来设置最大值
            local curHeroBagNum = DataManager.getUserInfo().heroBagLimit--当前武将背包容量
            self.totalNum = (DataManager.getMaxBagNum()-curHeroBagNum)/5
        elseif self.product.good_Id == Constant.toolBagId then
            --根据服务端的配置来设置最大值
            local curToolBagNum = DataManager.getUserInfo().equipBagLimit--当前道具背包容量
            self.totalNum = (DataManager.getMaxBagNum()-curToolBagNum)/5
        end
    end
    
    --根据服务器数据设置最大购买数量
	if self.product.dailyRemainder < self.totalNum and self.product.dailyRemainder > 0 then
		self.totalNum = self.product.dailyRemainder
	end

    --设置商品大图
    local productImg = CreateCCSprite(self.product.bigIcon)
    self.panel.good_big_img:setVisible(false)
    productImg:setPosition(self.panel.good_big_img:getPosition())
    self.panel.layer:addChild(productImg)    

    function GoodDetailUIPanel_Ontouch(e,x,y)
        return true
    end
    
    --关闭按钮点击事件
    function button_close_click()
       self:Hide() 
       self:Release() 
    end

    --购买回调接口
    function GoodDetailUIPanel_buyGoodCallBack(msgObj)
        self:hideWaiting()  
        if msgObj.rc == 1000 then
            --背包扩展等不需要操作，后台会进行推送
            DataManager.insertHerosWithoutTranslate(msgObj.dt.dr.hls)
            DataManager.insertToolsWithoutTranslate(msgObj.dt.dr.tls)
            DataManager.insertEquipmentsWithoutTranslate(msgObj.dt.dr.eqs)
            --保存购买次数
            DataManager.updateDailyRemainder(self.product,self.good_num)
            --购买成功后关闭二级页面
            self:hideWaiting()
            self:Hide() 
            self:Release() 
            Tips("购买成功！")
            --刷新ScrollView数据
            para.refresh()
        elseif msgObj.rc == 2001 then
            Tips("主公，元宝不够了！")
	    elseif msgObj.rc == 2003 then
            Tips("主公，超出每日购买次数了！")
        elseif msgObj.rc == 2004 then
            Tips("请刷新界面重新购买")
        end 
    end
    
	function GoodDetailUIPanel_resumePowerCallBack(rc)
		self:hideWaiting()	
		if rc == 1000 then
            self:Hide() 
            self:Release() 
		elseif rc == 2001 then
			Tips("主公，元宝不够了！")
		elseif rc == 2003 then
			Tips("主公，体力已经是满的咯！")	
		elseif rc == 2004 then
			Tips("主公，够买体力次数已达上限！")	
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

    --初始化滑动条
    function initSlideBar()
        --滑动条
        self.slide_bg=CCSprite:create("common/sliderTrack_bg.png")
        self.panel.layer:addChild(self.slide_bg)
        self.slide_bg:setPosition(ccp(240,280))
        self.slider = CCControlSlider:create("common/sliderTrack.png","common/sliderTrack.png" ,"common/sliderThumb.png")
        self.slider:setAnchorPoint(ccp(0.5, 1))
        self.slider:setMinimumValue(1)
        self.slider:setMaximumValue(self.totalNum)
        self.panel.layer:addChild(self.slider)
        self.slider:setPosition(ccp(240,306))
        --购买数量默认为1，所以此时减少按钮默认为不可点
        self.panel.button_reduce_good_btn.item:setEnabled(false)

        local function valueChanged(strEventName,pSender)


            if nil == pSender then
                return
            end         
            local pControl = tolua.cast(pSender,"CCControlSlider")
            self.good_num=math.floor(pControl:getValue())
            self.panel.good_num_txt:setString(self.good_num)
            self.panel.gold_num_txt:setString(self.good_num * self.gold_num)
            updateAddReducePanel()
            if self.good_num==self.totalNum then
                self.panel.button_add_good_btn.item:setEnabled(false)
                if addPanel then
                    addPanel:setEnabled(false)
                end
            else
                self.panel.button_add_good_btn.item:setEnabled(true)
                
                if addPanel then
                    addPanel:setEnabled(true)
                end
            end
            
            if self.good_num==1 then
                self.panel.button_reduce_good_btn.item:setEnabled(false)
                
                if reducePanel then
                    reducePanel:setEnabled(false)
                end
            else
                self.panel.button_reduce_good_btn.item:setEnabled(true)
                if reducePanel then
                    reducePanel:setEnabled(true)
                end
            end
        end
        self.slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
        self.slider:setTouchPriority(-129)
    end
    

    --初始化滑动条
    initSlideBar() 


    --增加按钮
    local addPanel=nil
    local reducePanel=nil

    --更新加减按钮状态
    function updateAddReducePanel()
        if self.good_num>=self.totalNum then
            addPanel:setEnabled(false)
        else
            addPanel:setEnabled(true)
        end
        
        if self.good_num==1 then
            reducePanel:setEnabled(false)
        else
            reducePanel:setEnabled(true)
        end
    end

    

    --增加购买数量按钮点击事件
    function button_add_good()
        if self.product.dailyRemainder == 0 then
            Tips("已达最大购买次数！")
            return
        end
        self.good_num = self.good_num + 1
        self.panel.good_num_txt:setString(self.good_num)
        --self.gold_num = self.good_num * self.gold_num
        updateAddReducePanel()
        --更新商品总价
        self.panel.gold_num_txt:setString(self.good_num * self.gold_num)
		self.slider:setValue(self.good_num)
    end

    --减少购买数量按钮点击事件
    function button_reduce_good()
        self.good_num = self.good_num - 1
        if self.good_num <= 1 then 
            self.good_num = 1
        end
        self.panel.good_num_txt:setString(self.good_num)
        --self.gold_num =  self.good_num * self.gold_num
        updateAddReducePanel()
        --更新商品总价
        self.panel.gold_num_txt:setString(self.good_num * self.gold_num)
		self.slider:setValue(self.good_num)
    end
    
    --增加按钮初始化
    addPanel=TouchButton.Create("8.tavern/tools_num_add_nor.png","8.tavern/tools_num_add_pressed.png","8.tavern/tools_num_add_dis.png",button_add_good)
    self.panel.layer:addChild(addPanel.btnContainer)
    addPanel.btnContainer:setPosition(390,281)
    
    --减少按钮初始化
    reducePanel=TouchButton.Create("8.tavern/tools_reduce_nor.png","8.tavern/tools_reduce_pressed.png","8.tavern/tools_reduce_dis.png",button_reduce_good)
    self.panel.layer:addChild(reducePanel.btnContainer)
    reducePanel.btnContainer:setPosition(90,281)

    if reducePanel then
        reducePanel:setEnabled(false)
    end

    cclog("self.totalNum    "..self.totalNum)

    --如果金币不足，则所有的按钮都无法点击，并且将最大购买数设置为0
    if self.totalNum <= 0 then
        self.slider:setMinimumValue(0)
        self.slider:setValue(0)
        addPanel:setEnabled(false)
        reducePanel:setEnabled(false)
        self.slider:setEnabled(false)
        self.panel.button_txt_buy_btn.item:setEnabled(false)
        self.panel.gold_num_txt:setString(self.gold_num)
	elseif self.totalNum == 1 then
		addPanel:setEnabled(false)
		reducePanel:setEnabled(false)
		self.slider:setEnabled(false)
		self.panel.gold_num_txt:setString(self.gold_num)
    end 

    -- self.panel.button_add_good:setVisible(false)
    self.panel.button_add_good_btn:setVisible(false)
    self.panel.button_reduce_good_btn:setVisible(false)
    self.panel.button_add_good_btn.item:registerScriptTapHandler(button_add_good)       --增加
    self.panel.button_reduce_good_btn.item:registerScriptTapHandler(button_reduce_good) --减少
    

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

--特殊情况下隐藏增加和减少按钮
function GoodDetailUIPanel:invisibleBtn(  )
    self.panel.digital_bg_img:setVisible(true)  --替换数字背景
    self.panel.button_add_good_btn:setVisible(false)
    self.panel.button_reduce_good_btn:setVisible(false)
    -- self.panel.max_txt_btn:setVisible(false)
    -- self.panel.max_txt_btn.item:setVisible(false)
    -- self.panel.max_txt:setVisible(false)
    self.slide_bg:setVisible(false)
    self.slider:setVisible(false)
end

function GoodDetailUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function GoodDetailUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function GoodDetailUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function GoodDetailUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function GoodDetailUIPanel:Show()
	self.panel.layer:setVisible(true)
	self.panel.layer:setTouchEnabled(true)
end
