--战斗层包装
--looming

require("DevilFightLogic")

DevilFightPanel = {}

function DevilFightPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function DevilFightPanel:Create(para)
    local panel = Panel:New()
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local fightLogic = DevilFightLogic:New()
    fightLogic:init(layer,para.fightResult)
    
    return panel
end


--退出
function DevilFightPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function DevilFightPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function DevilFightPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end


