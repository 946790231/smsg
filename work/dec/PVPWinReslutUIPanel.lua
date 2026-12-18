--百人斩
--Terry
--
PVPWinReslutUIPanel = {
panel=nil,
}

function PVPWinReslutUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function PVPWinReslutUIPanel:Create(para)
	local p_name = "PVPWinReslutUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	self.panel.win_num:setString(para.coin)
	--退出
	local function exit_btnCallBakc()
		LayerManager.back("FightPanel","PVPUIPanel")
	end
	self.panel.exit_btn.item:registerScriptTapHandler(exit_btnCallBakc)
	self.panel.sure_btn.item:registerScriptTapHandler(exit_btnCallBakc)
	
	local function PVPWinReslutUIPanel_Ontouch()
		return true
	end
	    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(PVPWinReslutUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function PVPWinReslutUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function PVPWinReslutUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function PVPWinReslutUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end