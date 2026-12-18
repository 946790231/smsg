SelectTheCreateUIPanel = {
	panel,
}

function SelectTheCreateUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function SelectTheCreateUIPanel:Create(para)
    local p_name = "SelectTheCreateUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    
    return self.panel
end

--退出
function SelectTheCreateUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SelectTheCreateUIPanel:Hide()
	self.panel.layer:setVisible(false)
	
end

--显示
function SelectTheCreateUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function SelectTheCreateUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SelectTheCreateUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end