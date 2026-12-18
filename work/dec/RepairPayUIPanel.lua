--消费提示框
--zhc(Gavin)
--点击第1个按钮函数回调的时候返回1
--点击第2个按钮函数回调的时候返回2
--点击关闭按钮的时候不回调函数
RepairPayUIPanel = {
	panel = nil,
}
function RepairPayUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--para msg(显示的消息) callback回调函数 icon1第一个按钮的文字 icon2第二个按钮的文字 parent添加该类的节点
--gold1 元宝1   gold2元宝2  min1分钟1  min2分钟2
--创建
function RepairPayUIPanel:Create(para)
	local p_name = "RepairPayUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    if para then
    	self.panel.dialog_msg_txt:setString(para.msg and para.msg or "")
    	if para.icon1 then
    		self.panel.pay_1:setVisible(false)
    		local x,y = self.panel.pay_1:getPosition()
    		local sprite1 = CreateCCSprite(para.icon1)
    		self.panel.layer:addChild(sprite1)
    		sprite1:setPosition(ccp(x,y))
    	else
    		self.panel.pay_1:setVisible(true)
    	end
    	if para.icon2 then
    		self.panel.pay_2:setVisible(false)
    		local x,y = self.panel.pay_2:getPosition()
    		local sprite1 = CreateCCSprite(para.icon2)
    		self.panel.layer:addChild(sprite1)
    		sprite1:setPosition(ccp(x,y))
    	else
    		self.panel.pay_2:setVisible(true)
    	end
        if para.gold1 then
            self.panel.txt_goldNum1:setString(para.gold1)
        end
        if para.gold2 then
            self.panel.txt_goldNum2:setString(para.gold2)
        end
        if para.min1 then
            self.panel.txt_min1:setString(para.min1)
        end
        if para.min2 then
            self.panel.txt_min2:setString(para.min2)
        end
    end
    function RepairPayUIPanel_Ontouch(e,x,y)
    	return true
    end
    self:Show()

    function RepairPayUIPanel_onClick(i)
    	if para and para.callback then
    		para.callback(i)
    	end
    	self:Hide()  self:Release()
    end
    self.panel.pay_2_btn.item:registerScriptTapHandler(function() RepairPayUIPanel_onClick(1)  end)
    self.panel.pay_1_btn.item:registerScriptTapHandler(function() RepairPayUIPanel_onClick(2)  end)
    self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(function() self:Hide()  self:Release() end)
    para.parent:addChild(self.panel.layer,999)

    -- CurrentRunningScene():addChild(tmpDialogPanel.panel.layer,9999)
    return self.panel
end

--退出
function RepairPayUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RepairPayUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RepairPayUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(RepairPayUIPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end