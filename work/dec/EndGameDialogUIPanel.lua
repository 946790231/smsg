--消息提示框逻辑
--wurui
--

EndGameDialogUIPanel = {
panel = nil,
}

--显示提示框
function EndGameDialogUIPanel.ShowMsg(callBackFun)
	local tmpEndGameDialogUIPanel = EndGameDialogUIPanel:New()
	tmpEndGameDialogUIPanel:Create(callBackFun)	
end

function EndGameDialogUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function EndGameDialogUIPanel:Create(callBackFun)
	local p_name = "EndGameDialogUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)

	local function callBack(i)
        BtnSoundEffect()
		if callBackFun then
			self:Release()
			callBackFun(i)
		end
	end
	
    local touch_pos
	function EndGameDialogUIPanel_Ontouch(e,x,y)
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
				if x < 238 and x > 62 and y <  340 and y > 280 then
					cclog("退出游戏") 
					callBack(2)
				end	
				if x < 418 and x > 242 and y <  340 and y > 280 then
					cclog("继续游戏") 
					callBack(1)
				end
			end
			touch_pos = nil
		end
		
		return true
	end

	self.panel.dialog_close_btn_btn.item:registerScriptTapHandler(function() callBack(1) end)
	self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(function() callBack(2) end)
	
	self:Show()
	local EndGameDialogUIPanel_mainScene = CurrentRunningScene()
	if EndGameDialogUIPanel_mainScene then
		cclog("EndGameDialogUIPanel_mainScene:addChild")
		EndGameDialogUIPanel_mainScene:addChild(self.panel.layer,9999)
	else
		cclog("EndGameDialogUIPanel_mainScene nil")
	end
	
    return self.panel
end

--退出
function EndGameDialogUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EndGameDialogUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EndGameDialogUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(EndGameDialogUIPanel_Ontouch,false,-129,true)
		self.panel.layer:setTouchEnabled(true)
	end
end