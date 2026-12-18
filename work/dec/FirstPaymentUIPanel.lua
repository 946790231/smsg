--Erica
--
require("LayerHelper")

FirstPaymentUIPanel = {
panel=nil,
}

function FirstPaymentUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FirstPaymentUIPanel:Create(para)
	local p_name = "FirstPaymentUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	function buy(money,title,id)
      self:showWaiting()
      NetHttpReq.getTradeOrder(money,title,id)
	end
	
	function FirstPaymentUIPanel_Ontouch()
		return true
	end
	
	--返回
	function back_btnClick()
		self.panel.layer:removeFromParentAndCleanup(true)
	end
	self.panel.btn_back_btn.item:registerScriptTapHandler(back_btnClick)
	
	--购买普通
	function com_buy_btnClick()
		buy(para.money,para.title,para.id)
		self.panel.layer:removeFromParentAndCleanup(true)
	end
	-- 充值按钮
	self.panel.btn_buy_com_btn.item:registerScriptTapHandler(com_buy_btnClick)
	
	--购买2000
	function most_buy_btnClick()
		if DataManager.getMaxPayment() and DataManager.getMaxPayment().money then
			buy(DataManager.getMaxPayment().money or 0,string.format("%d元宝",DataManager.getMaxPayment().gold or 0),DataManager.getMaxPayment().id)
		else
			buy(Config.max_payment_money,string.format("%d元宝",Config.max_payment_money*10),1)
		end
		self.panel.layer:removeFromParentAndCleanup(true)
	end
	self.panel.btn_buy_most_btn.item:registerScriptTapHandler(most_buy_btnClick)
	
	local gray_layer = createTranslucentLayer()
	self.panel.layer:addChild(gray_layer,-1)
	self.panel.double_txt:setScale(0.9)
	self.panel.com_txt:setString(string.format("充%d元",para.money))
	if DataManager.getMaxPayment() and DataManager.getMaxPayment().money then
		self.panel.most_txt:setString(string.format("充%d元",DataManager.getMaxPayment().money or 0))
		self.panel.double_txt:setString('首次充值'..(DataManager.getMaxPayment().money or 0)..'元，获得'..(DataManager.getMaxPayment().gold or 0)..'元宝')
	else
		self.panel.most_txt:setString(string.format("充%d元",Config.max_payment_money))
		self.panel.double_txt:setString('充'..(Config.max_payment_money)..'元,您将获得'..(Config.max_payment_money*10)..'元宝')
	end
	self.panel.layer:registerScriptTouchHandler(FirstPaymentUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel.layer
end

--退出
function FirstPaymentUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FirstPaymentUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FirstPaymentUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FirstPaymentUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end
