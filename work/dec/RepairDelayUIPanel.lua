RepairDelayUIPanel = {
	panel = nil,
}
function RepairDelayUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function RepairDelayUIPanel:Create(para)
	local p_name = "RepairDelayUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    if para then
        if para.gold1 then
            self.panel.txt_goldNum1:setString(para.gold1)
        end
        if para.gold2 then
            self.panel.txt_goldNum2:setString(para.gold2)
        end
    end
    function RepairDelayUIPanel_Ontouch(e,x,y)
    	return true
    end
    self:Show()

    function RepairDelayUIPanel_onClick(i)
    	if para and para.callback then
    		para.callback(i)
    	end
    	self:Hide()  self:Release()
    end
    self.panel.pay_2_btn.item:registerScriptTapHandler(function() RepairDelayUIPanel_onClick(1)  end)
    self.panel.pay_1_btn.item:registerScriptTapHandler(function() RepairDelayUIPanel_onClick(2)  end)
    self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(function() self:Hide()  self:Release() end)
    para.parent:addChild(self.panel.layer,999)
    return self.panel
end

--退出
function RepairDelayUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RepairDelayUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RepairDelayUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(RepairDelayUIPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end