--百人斩
--Terry
--
FZanUIPanel = {
  content=nil,
  channel = nil,
  url=nil,
  head=nil,
}

function FZanUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function FZanUIPanel:Create(para)
	local p_name = "FZanUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
    local function btnClick()
       share(5,'')
       local value = ConfigManager.getLocalValueByKey("fzan") or 0
       local count = tonumber(value)
       count = count +1
       ConfigManager.saveLocal("fzan",count)
       NetReq.Activity_comment()
       Tips('評價成功')
       self:Release()
    end

    local btn = createMenuItem("zan/fzan_normal.png","zan/fzan_press.png",0,0,btnClick)
	  
    function FZanUIPanel_Callback_on_button_sure_clicked()
        self:Release()
    end

    self.panel.button_close_btn.item:registerScriptTapHandler(FZanUIPanel_Callback_on_button_sure_clicked)
    self.panel.button_close_btn:setHandlerPriority(-130)

    self.panel.layer:addChild(btn)

    btn:setPosition(243,337)

    return self.panel
end

--退出
function FZanUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FZanUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FZanUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function FZanUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FZanUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
