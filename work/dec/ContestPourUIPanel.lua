--下注界面
ContestPourUIPanel = {
	panel = nil,
	height = 0,
	isOpen = false,
}
function ContestPourUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
function ContestPourUIPanel:Create(para)
	local p_name = "ContestPourUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    function ContestPourUIPanel_initUI()
    	-- body
    end
    

    return self.panel
end


function ContestPourUIPanel:getContent()
	if isOpen then
		height = 70 + 62 * 8
	else
		height = 70
	end
	return height
end

--退出
function ContestPourUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ContestPourUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function ContestPourUIPanel:Show()
	self.panel.layer:setVisible(true)
end