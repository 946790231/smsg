
--创建帮派页
FactionCreateUIPanel = {}
function FactionCreateUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionCreateUIPanel:Create(para)
	local p_name = "FactionCreateUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)

    local callbackFunc = para.callbackFunc --回调函数
    local function FactionCreateUIPanel_enterOk()
    	local facName = self.panel.input_txt:getText()
		if facName and facName == "" then
			Tips("请输入帮派名")
		else
			if callbackFunc then
				callbackFunc(facName)
			end
			self:Release()
		end
    end

     --加黑色半透明层
	local tmpLayer = createTranslucentLayerByValue(200)
	self.panel.layer:addChild(tmpLayer,-1)
    self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(function() self:Release() end)
    self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(function() FactionCreateUIPanel_enterOk()  end)
    return panel
end

--退出
function FactionCreateUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionCreateUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionCreateUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionCreateUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionCreateUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end