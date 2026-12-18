--消息提示框逻辑
--wurui
--

ErrorDialogPanel = {
panel = nil,
}

--显示提示框
function ErrorDialogPanel.ShowMsg(msg)
	local tmpErrorDialogPanel = ErrorDialogPanel:New()
	tmpErrorDialogPanel:Create(msg)	
end

function ErrorDialogPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function ErrorDialogPanel:Create(msg)
	local p_name = "ErrorDialogUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	if msg then
		self.panel.dialog_msg_txt:setString(msg)
	else
		self.panel.dialog_msg_txt:setString("服务器返回错误消息")
	end
	
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)

    local touch_pos
	function ErrorDialogPanel_Ontouch(e,x,y)
		if e == "began" then
			touch_pos={x=x,y=y}
		elseif e=="moved" then
			if touch_pos then
				if ((x-touch_pos.x)*(x-touch_pos.x) + (y-touch_pos.y)*(y-touch_pos.y)) > 100 then
					touch_pos = nil
				end
			end
		else 
			if touch_pos then
				if x < 320 and x > 160 and y <  340 and y > 260 then
					cclog("退出游戏") 
					CCDirector:sharedDirector():endToLua()
					self:Release()
				end
			end
			touch_pos = nil
		end
		
		return true
	end
	
	self:Show()
	local ErrorDialogPanel_mainScene = CurrentRunningScene()
	if ErrorDialogPanel_mainScene then
		cclog("ErrorDialogPanel_mainScene:addChild")
		ErrorDialogPanel_mainScene:addChild(self.panel.layer,9999)
	else
		cclog("ErrorDialogPanel_mainScene nil")
	end
	
    return self.panel
end

--退出
function ErrorDialogPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ErrorDialogPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ErrorDialogPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(ErrorDialogPanel_Ontouch,false,-129,true)
		self.panel.layer:setTouchEnabled(true)
	end
end