require("FactionOwnUIPanel")
require("FactionListUIPanel")
--帮派界面
FactionUIPanel = {
	panel,
	root_layer,
}
function FactionUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionUIPanel:Create(para)
	local p_name = "FactionUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
    DataManager.saveFunctionTips(false)
    Main_freshMenuData()
    self.root_layer = CCLayer:create()
    self.panel.layer:addChild(self.root_layer)
    function FactionUIPanel_initPanel()
    	self.root_layer:removeAllChildrenWithCleanup(true)
	   	local userFactionInfo = DataManager.getUserFactionInfo()
	   	if userFactionInfo then
	   		local factionOwnUIPanel = FactionOwnUIPanel:New()
	   		local rootPanel = factionOwnUIPanel:Create()
	   		self.root_layer:addChild(rootPanel.layer)
	   	else
	   		local factionListUIPanel = FactionListUIPanel:New()
	   		local rootPanel = factionListUIPanel:Create()
	   		self.root_layer:addChild(rootPanel.layer)
	   	end
	end

	--网络请求回调
	function FactionUIPanel_getFactionCallback()
		self:hideWaiting()
		FactionUIPanel_initPanel()
		ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step23)
	end
	self:showWaiting()
	NetReq.Faction_enterFaction()

	function FactionUIPanel_disposeFaction()
		self:showWaiting()
		NetReq.Faction_enterFaction()
	end

    --事件注册
    self.panel.button_back_btn.item:registerScriptTapHandler(function()
    	LayerManager.back("FactionUIPanel","HomePanel")
    end)
    return panel
end

--退出
function FactionUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end