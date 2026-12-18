-- 国战报名界面
--
require("TheCountryWarUnit")
TheCountryWarSignUpUIPanel = {
panel = nil,
onlineTimerAnim = nil,--ccs  用来计时器
onlineTimerAction = nil,--ccaction 用来计时器的action
endTime = nil,--结束时间
cannotSignUpList = nil, --不能报名的国家
}

function TheCountryWarSignUpUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function TheCountryWarSignUpUIPanel:Create(para)
   	local p_name = "TheCountryWarSignUpUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)

	--结束时间
	self.endTime = para and para.endTime or 0
	--不能报名国家
	self.cannotSignUpList = para and para.cannotSignUpList or {}

	--刷新界面数据
	function TheCountryWarFightUIPanel_refleshUI(list)
		self.cannotSignUpList = list
		TheCountryWarSignUpUIPanel_deDisableButton()
		self:stopOnlineTimer()
	    self:startOnlineTimer()
	    TheCountryWarSignUpUIPanel_disableButoon(self.cannotSignUpList)
	end


	--调到国战界面
	function TheCountryWarSignUpUIPanel_jumpToTheCountryWarUIPanel()
		LayerManager.back("TheCountryWarSignUpUIPanel","TheCountryWarFightUIPanel")
	end

	--报名成功回调函数
	function TheCountryWarSignUpUIPanel_signUpNetCall(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 and msgObj.dt.crb.rf == 1000 then --报名成功
			Tips("选择国家成功")	
			TheCountryWarSignUpUIPanel_jumpToTheCountryWarUIPanel()
		elseif msgObj.rc == 1000 and msgObj.dt.crb.rf == 2002 then --所选国家人数已满
			Tips("所选国家人数已满")
			TheCountryWarFightUIPanel_refleshUI(msgObj.dt.crb.hl or {})
		else
			Tips("服务端返回：rc = "..msgObj.rc)
		end
	end

	--选择国家
	function TheCountryWarSignUpUIPanel_selectCountry(countryID)
		self:showWaiting()
		NetReq.War_choose({cid = countryID })
	end

	--屏蔽按钮事件
	function TheCountryWarSignUpUIPanel_embedButton(panelButtonName)
		self.panel[panelButtonName.."_btn"]:setEnabled(false)
		self.panel[panelButtonName.."_btn"].item:setEnabled(false)
	end

	--释放按钮事件
	function TheCountryWarSignUpUIPanel_deEmbedButton(panelButtonName)
		self.panel[panelButtonName.."_btn"]:setEnabled(true)
		self.panel[panelButtonName.."_btn"].item:setEnabled(true)
	end

	--屏蔽不能点击按钮
	function TheCountryWarSignUpUIPanel_disableButoon(list)
		for i,v in ipairs(list) do
			if list[i] ~= nil then
				if list[i] == TheCountryWarUnit_Qunxiong_ID then TheCountryWarSignUpUIPanel_embedButton("button_qunxiong") 
				elseif list[i] == TheCountryWarUnit_Weiguo_ID then TheCountryWarSignUpUIPanel_embedButton("button_weiguo") 
				elseif list[i] == TheCountryWarUnit_Shuguo_ID then TheCountryWarSignUpUIPanel_embedButton("button_shuguo") 
				elseif list[i] == TheCountryWarUnit_Wuguo_ID then TheCountryWarSignUpUIPanel_embedButton("button_wuguo") 
				end
			end
		end
	end

	--首先释放所有按钮的事件 后面进行屏蔽
	function TheCountryWarSignUpUIPanel_deDisableButton()
		TheCountryWarSignUpUIPanel_deEmbedButton("button_qunxiong")
		TheCountryWarSignUpUIPanel_deEmbedButton("button_weiguo")
		TheCountryWarSignUpUIPanel_deEmbedButton("button_shuguo")
		TheCountryWarSignUpUIPanel_deEmbedButton("button_wuguo")
	end

	function TheCountryWarSignUpUIPanel_Ontouch(e,x,y)
		return true
	end

	self.panel.button_weiguo_btn.item:registerScriptTapHandler(function() TheCountryWarSignUpUIPanel_selectCountry(TheCountryWarUnit_Weiguo_ID) end)
	self.panel.button_shuguo_btn.item:registerScriptTapHandler(function() TheCountryWarSignUpUIPanel_selectCountry(TheCountryWarUnit_Shuguo_ID) end)
	self.panel.button_wuguo_btn.item:registerScriptTapHandler(function() TheCountryWarSignUpUIPanel_selectCountry(TheCountryWarUnit_Wuguo_ID) end)
	self.panel.button_qunxiong_btn.item:registerScriptTapHandler(function() TheCountryWarSignUpUIPanel_selectCountry(TheCountryWarUnit_Qunxiong_ID) end)
    

	TheCountryWarSignUpUIPanel_deDisableButton()
    self:startOnlineTimer()
    TheCountryWarSignUpUIPanel_disableButoon(self.cannotSignUpList)
    return self.panel
end

--更新时间
function TheCountryWarSignUpUIPanel:updateTime()
  local needOnlineTime = self:calOnlineTimeReduce()
  self.panel.time_end_txt:setString(TheCountryWarSignUpUIPanel.time_tostring(needOnlineTime))
  if needOnlineTime <= 0 then
    self:stopOnlineTimer()
  end
end


--启动在线计时
function TheCountryWarSignUpUIPanel:startOnlineTimer()
    self.onlineTimerAnim = CreateBlankCCSprite()
    local animation = CCAnimation:createWithSpriteFrames(nil,1)
    local arr = CCArray:create()
    arr:addObject(CCAnimate:create(animation))
    arr:addObject(CCDelayTime:create(0.1))
    arr:addObject(CCCallFunc:create(function() self:updateTime() end))
    self.onlineTimerAction = CCRepeatForever:create(CCSequence:create(arr))
    self.panel.layer:addChild(self.onlineTimerAnim)
    self.onlineTimerAnim:runAction(self.onlineTimerAction)
end

--停止在线计时
function TheCountryWarSignUpUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

--计算时长（倒计时）
function TheCountryWarSignUpUIPanel:calOnlineTimeReduce()
    --使用当前的系统时间减去启动时的系统时间
    local currentTime = DataManager.getServerSystemTimeNow() / 1000
    local restTime = self.endTime / 1000
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--时间转换 remainTime为秒数
function TheCountryWarSignUpUIPanel.time_tostring(remainTime)
  local h = math.floor(remainTime/60/60)
  local m = math.floor(remainTime/60) % 60
  local s = math.floor(remainTime) % 60
  return string.format("%02d:%02d:%02d",h,m,s)
end

--退出
function TheCountryWarSignUpUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TheCountryWarSignUpUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function TheCountryWarSignUpUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function TheCountryWarSignUpUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function TheCountryWarSignUpUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end