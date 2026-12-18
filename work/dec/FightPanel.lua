--战斗层包装
--looming

require("FightLogic")

FightPanel = {}

function FightPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FightPanel:Create(para)
    local panel = Panel:New()
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local fightLogic = FightLogic:New()
    fightLogic:init(layer,para.fightResult)
    
    return panel
end


--退出
function FightPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FightPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function FightPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end


