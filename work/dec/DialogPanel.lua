--消息提示框逻辑
--wurui
--

DialogPanel = {
panel = nil,
}

--显示提示框
--btnNum:按钮数量(支持1个或2个按钮) callBackFun按钮回调函数
--callBackFun回调参数 1个 para:点击的按钮值
--按钮值（确定：1，关闭：2）
--如果 btnNum, callBackFun 为nil 这默认只有确定按钮 并且无回调
--iconPathPositive 确定按钮文字
--iconPathNegative 取消按钮文字
--titleImgPath标题文字
function DialogPanel.ShowMsg(msg, btnNum, callBackFun,iconPathPositive,iconPathNegative,titleImgPath)
	local tmpDialogPanel = DialogPanel:New()
	local tmpbtnNum = btnNum and btnNum or 1
	tmpDialogPanel:Create(msg, tmpbtnNum, callBackFun,iconPathPositive,iconPathNegative,titleImgPath)	

    
    tmpDialogPanel:Show()
	CurrentRunningScene():addChild(tmpDialogPanel.panel.layer,9999)
	return tmpDialogPanel
end

function DialogPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function DialogPanel:Create(msg, btnNum, callBackFun,iconPathPositive,iconPathNegative,titleImgPath)
	local p_name = "DialogUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	if msg then
		self.panel.dialog_msg_txt:setString(msg)
	end
	if titleImgPath then 
		local x,y = self.panel.title:getPosition()
		local sprite = CreateCCSprite(titleImgPath) 
		sprite:setPosition(ccp(x,y))
		self.panel.layer:addChild(sprite)
		self.panel.title:setVisible(false)
	else
		self.panel.title:setVisible(true)
	end

	local path = ""
	if iconPathPositive and iconPathPositive ~= "" then
		path = iconPathPositive
	else
		path = "common/button_txt_sure.png"
	end
	local x,y = self.panel.dialog_ok_btn_btn:getPosition()
	local sprite_btn = CreateCCSprite(path) 
	sprite_btn:setPosition(ccp(x,y))
	self.panel.layer:addChild(sprite_btn)
	sprite_btn:setVisible(false)
	
	
	if iconPathNegative then
		local x,y = self.panel.dialog_close_btn_btn:getPosition()
		local sprite_btn = CreateCCSprite(iconPathNegative) 
		sprite_btn:setPosition(ccp(x,y))
		self.panel.layer:addChild(sprite_btn)
	else
		
	end
	
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
	
    local touch_pos
	function DialogPanel_Ontouch(e,x,y)
		return true
	end
	
	local function callBack(i)
        BtnSoundEffect()
		if callBackFun then
			self:Release()
			callBackFun(i)
		end
	end
	
	if callBackFun then
		cclog("callBackFun:"..btnNum)
		if btnNum > 1 then
            -- local hx,hy = self.panel.dialog_ok_btn:getPosition()
			self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(function() callBack(1) end)
			-- self.panel.dialog_close_btn_btn.item:registerScriptTapHandler(function() callBack(2) end)
			-- self.panel.dialog_ok_btn:setPosition(330,hy)
			-- self.panel.dialog_ok_btn_btn:setPosition(330,hy)
			-- self.panel.dialog_close_btn:setPosition(150,hy)
			-- self.panel.dialog_close_btn_btn:setPosition(150,hy)
			-- self.panel.dialog_ok_btn:setVisible(true)
            self.panel.dialog_ok_btn_btn:setVisible(true)
            sprite_btn:setVisible(true)
			-- self.panel.dialog_close_btn:setVisible(true)
			-- self.panel.dialog_close_btn_btn:setVisible(true)
		else
			self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(function() callBack(1) end)
            -- self.panel.dialog_ok_btn:setVisible(true)
            self.panel.dialog_ok_btn_btn:setVisible(true)
            sprite_btn:setVisible(true)
			-- self.panel.dialog_close_btn:setVisible(false)
			-- self.panel.dialog_close_btn_btn:setVisible(false)
		end		
	else
		-- if callBack then
			-- self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(function() callBack(1) end)
		-- else
			-- self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(function() self:Release() end)
		-- end
		-- self.panel.dialog_ok_btn:setVisible(false)
		self.panel.dialog_ok_btn_btn:setVisible(false)
		sprite_btn:setVisible(false)
	end
	function DialogPanel_closeBtn()
		if btnNum > 1 then 
			callBack(2) 	
		end
		self:Release() 
	end
	self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(function() DialogPanel_closeBtn() end)
    return self.panel
end

--退出
function DialogPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function DialogPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function DialogPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(DialogPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end