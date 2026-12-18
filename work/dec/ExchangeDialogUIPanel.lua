--兑奖页逻辑
--looming
--
require("TouchButton")
ExchangeDialogUIPanel = {
panel = nil,
waitingUIPanle,
good_num=1,
product=nil,
}

function ExchangeDialogUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ExchangeDialogUIPanel:Create(para)
    local p_name = "ExchangeDialogUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local panel = self.panel
    local layer = self.panel.layer
	self.product = para.product
	self.panel.button_reduce_good_btn.item:setEnabled(false)
	
	local totalScore=DataManager.getScore()
	local totalNum=math.floor(totalScore/self.product.score)
	
	--设置商品图标
	local tmpCard = IdTypeCard:New()
	tmpCard:Init(self.product.toolId,self.product.type)
	tmpCard.card:setPosition(self.panel.good_big_img:getPosition())
	self.panel.layer:addChild(tmpCard.card)

	--描述
	self.panel.txt_detail:setString(self.product.desc)
	
	--设置积分，数量
	self.panel.good_num_txt:setString(self.good_num)
	self.panel.score_txt:setString(self.product.score*self.good_num)
	
	
	
	--滑动条
	local bg=CCSprite:create("common/sliderTrack_bg.png")
	self.panel.layer:addChild(bg)
	bg:setPosition(ccp(240,280))
	
	local slider = CCControlSlider:create("common/sliderTrack.png","common/sliderTrack.png" ,"common/sliderThumb.png")
    slider:setAnchorPoint(ccp(0.5, 1))
    slider:setMinimumValue(1)
    slider:setMaximumValue(totalNum)
	self.panel.layer:addChild(slider)
	slider:setPosition(ccp(240,306))
	-- slider:setVisible(false)
	
	
	--增加按钮
	local addPanel=nil
	local reducePanel=nil
	
	
	 --增加购买数量按钮点击事件
   local function button_add_good()
        if self.good_num >= totalNum then
            -- Tips("积分不够了！")
			if addPanel then
				addPanel:setEnabled(false)
			end
			return
        end
        self.good_num = self.good_num + 1
		slider:setValue(self.good_num)
		self.panel.good_num_txt:setString(self.good_num)
		self.panel.score_txt:setString(self.product.score*self.good_num)
    end

    --减少购买数量按钮点击事件
   local function button_reduce_good()
        self.good_num = self.good_num - 1
        if self.good_num <= 1 then 
            self.good_num = 1
        end
		slider:setValue(self.good_num)
		self.panel.good_num_txt:setString(self.good_num)
		self.panel.score_txt:setString(self.product.score*self.good_num)
    end
	
	
	function ExchangeDialogUIPanel_exchangeRq()
		
		if self and self.panel then
			self:hideWaiting()
			self:Release()
		end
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
	
	
	-- self.panel.button_add_good:setVisible(false)
	self.panel.button_add_good_btn:setVisible(false)
	self.panel.button_reduce_good_btn:setVisible(false)
	
	self.panel.button_add_good_btn.item:registerScriptTapHandler(button_add_good)       --增加
    self.panel.button_reduce_good_btn.item:registerScriptTapHandler(button_reduce_good) --减少
	
	-- self.panel.max_txt_btn.item:registerScriptTapHandler(function()
		-- self.good_num=totalNum
		-- self.panel.good_num_txt:setString(self.good_num)
		-- self.panel.score_txt:setString(self.product.score*self.good_num)
		-- slider:setValue(self.good_num)
		-- self.panel.button_add_good_btn.item:setEnabled(false)
		-- self.panel.max_txt_btn.item:setEnabled(false)
	-- end)
	
	
    self.panel.sure_txt_btn.item:registerScriptTapHandler(function()
		self:showWaiting()
		NetReq.Pk_batchExchange(self.product.awardId,self.good_num)
	end)
	self.panel.button_txt_close_btn.item:registerScriptTapHandler(function() self:Release() end)
   
    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
	
	local function valueChanged(strEventName,pSender)
		if nil == pSender then
        	return
        end       	
		local pControl = tolua.cast(pSender,"CCControlSlider")
		self.good_num=math.floor(pControl:getValue())
		self.panel.good_num_txt:setString(self.good_num)
		self.panel.score_txt:setString(self.product.score*self.good_num)
		if self.good_num==totalNum then
			self.panel.button_add_good_btn.item:setEnabled(false)
			-- self.panel.max_txt_btn.item:setEnabled(false)
			
			if addPanel then
				addPanel:setEnabled(false)
			end
		else
			-- self.panel.max_txt_btn.item:setEnabled(true)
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
	slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
	slider:setTouchPriority(-129)
	-- slider:setTouchEnabled(true)
	-- slider:registerScriptTouchHandler(function(e,x,y) return true end,false,-129,false)
	
    return self.panel
end


--兑奖
function ExchangeDialogUIPanel:Pk_exchange(awardId)
    self:showWaiting()
	NetReq.Pk_exchange(awardId)
end


--退出
function ExchangeDialogUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ExchangeDialogUIPanel:Hide()
	if self.panel then
		cclog("ExchangeDialogUIPanel Hide")
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ExchangeDialogUIPanel:Show()
	if self.panel then
		cclog("ExchangeDialogUIPanel Show")
		self.panel.layer:setVisible(true)
	end
end

function ExchangeDialogUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ExchangeDialogUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end