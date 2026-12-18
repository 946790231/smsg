--战斗演示
--looming

require("FightDemoLogic")

FightDemoPanel = {}

function FightDemoPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FightDemoPanel:Create(para)
    local panel = Panel:New()
    local layer = CCLayer:create()
	self.panel = panel
    panel.layer = layer
    
    local fightDemoLogic = FightDemoLogic:New()
    local fightReport = DataManager.getDemoFightReport()
    local fightResult = {}
    fightResult.reportData=fightReport
    fightResult.is_demo = true
    fightResult.defUsername = "魔•吕布"      --被挑战玩家名称或怪物部队名称
    fightResult.atkUsername = "诸葛亮"      --挑战玩家名称或怪物部队名称
    fightResult.type = -1                   --demo
    fightResult.backgroundId=1
    fightResult.isFightInNormalScene = false
    fightDemoLogic:init(layer,fightResult)
    
    return panel
end


--退出
function FightDemoPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FightDemoPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
        MainBGMusic()
	end	
end

--显示
function FightDemoPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end


