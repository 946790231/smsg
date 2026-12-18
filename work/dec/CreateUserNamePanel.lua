--输入昵称页逻辑
--wurui
--
require("WaitingUIPanel")

CreateUserNamePanel = {
panel = nil,
waitingUIPanle,
}


function CreateUserNamePanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function CreateUserNamePanel:Create()
	local p_name = "CreateUserNameUI"
    local panel = Panel:New()
	self.panel = panel
    self.panel:InitPanel(p_name)

	
	function CreateUserNamePanel_Ontouch(e,x,y) cclog("CreateUserNamePanel_Ontouch touch",e,x,y)
		if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(x-touch_pos.x)> 10 or math.abs(y-touch_pos.y)>10 then
                    touch_pos = nil
                end
            end
        else cclogtab{x=x,y=y}
    		if touch_pos then
    		end
        end
		return true
	
	end
	
	function CreateUserNamePane_CallBack(rc)
		self:hideWaiting()
		rc = rc and rc or 0
		--TODO 错误处理
		if rc == 1000 then
			NetHttpReq.sendDot(11) -- 取名成功
			local ac_code = ""
			-- local ac_code = self.panel.activation_code:getText()
			-- cclog("self.panel.activation_code:getText()",ac_code)
			if ac_code and ac_code == "" then
				enterNext()
			else
				local ac_codeValue = tonumber(ac_code) or 0
				if ac_codeValue ~= 0 then
					self:showWaiting()
					NetReq.User_checkCode(ac_codeValue)
				else
					Tips("请输入正确的邀请码")
				end

			end
		else
			if rc == 2001 then
				Tips("主公，名字太长啦！")
			elseif rc == 2002 then
				Tips("主公，要取个正常的名字噢！")
			elseif rc == 2003 then
				Tips("主公，给自己取个名字吧！")	
			elseif rc == 2004 then
				Tips("主公,换个名字吧，重名了！")
			else
				Tips("检测失败 rc="..rc)					
			end
		end
	end

	function enterNext(para)
		--成功 进入选角色界面
        require("CreateUserGuideUIPanel")
		local para = {}
		para.id = 2
		para.name = self.panel.pop_bg:getText()
		-- para.code = tonumber(self.panel.activation_code:getText()) or 0
		para.code = 0
		cclog("Main_CreateUserGuide")
		
		cclog("createUser11111111111111111111")
		
		Main_CreateUserGuide(para)
		self:Release()	
	end

	--检测用户输入的激活码是否是正确的
	function CheckUserActivation_Callback(rc)
		self:hideWaiting()
		rc = rc and rc or 0
		if rc == 1000 then
			enterNext()
		else
			if rc == 2004 then
				Tips("邀请码不存在")
			else
				Tips("检测失败 rc="..rc)
			end
		end
	end
	
	function CreateUserNamePanel_Next()				
		--先检测，再跳转
		local name = self.panel.pop_bg:getText()
		if name and name == "" then 
			Tips("主公，给自己取个名字吧！")	
		else
			self:showWaiting()
			NetReq.Username_check(name)
		end
	end
	
	function CreateUserNamePanel_Rand()
		--随机昵称
        UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"CreateUserNamePanel_Rand")
		self.panel.pop_bg:setText(DataManager.getRandomName())
	end
	
	
	self.panel.button_next_btn.item:registerScriptTapHandler(function() CreateUserNamePanel_Next() BtnSoundEffect() end)
	self.panel.button_next_btn:setHandlerPriority(-130)
	
	self.panel.button_rand_btn.item:registerScriptTapHandler(function() CreateUserNamePanel_Rand() end)
	self.panel.button_rand_btn:setHandlerPriority(-130)
	 --一进来随机名字
	CreateUserNamePanel_Rand()
    return self.panel
end

--退出
function CreateUserNamePanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CreateUserNamePanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CreateUserNamePanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(CreateUserNamePanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function CreateUserNamePanel:showWaiting(msg)
	local waitingUIPanle = WaitingUIPanel:New()
    self.waitingUIPanle = waitingUIPanle
	local p = self.waitingUIPanle:Create("网络请求中，请稍后...")
	self.waitingUIPanle:Show()
	self.panel.layer:addChild(p.layer)	
end

function CreateUserNamePanel:hideWaiting()
    self.waitingUIPanle:Hide()
    self.waitingUIPanle:Release()
end