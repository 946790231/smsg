--百人斩
--Terry
--
PVPFailReslutUIPanel = {
panel=nil,
}

function PVPFailReslutUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function PVPFailReslutUIPanel:Create(para)
	local p_name = "PVPFailReslutUI"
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
	
	local function PVPFailReslutUIPanel_Ontouch()
		return true
	end
	    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(PVPFailReslutUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function PVPFailReslutUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function PVPFailReslutUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function PVPFailReslutUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end