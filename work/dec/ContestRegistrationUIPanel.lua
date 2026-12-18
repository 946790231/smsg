--报名界面
require("ContestUnit")
ContestRegistrationUIPanel = {
	panel,
	rootLayer,
	onlineTimerAnim,
	onlineTimerAction,
	data,
    onlineTime,
}
function ContestRegistrationUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ContestRegistrationUIPanel:Create(para)
	local p_name = "ContestRegistrationUI"
    local panel = Panel:New()
    self.panel = panel
    self.panel:InitPanel(p_name)

    function ContestRegistrationUIPanel_createTitle(num)--创建title并且添加到当前页面上排好位置
    	  local rootLayer = CCLayer:create()
		  self.rootLayer = rootLayer
		  local txt = CCLabelBMFont:create(num or 0,"fnt/num_24.fnt")
		  local cc1 = CreateCCSprite("contest/di.png") 
		  local cc2 = CreateCCSprite("contest/jie.png")
		  local cc3 = CreateCCSprite("contest/hehuoren.png")
		  self.rootLayer:addChild(txt)
		  self.rootLayer:addChild(cc1)
		  self.rootLayer:addChild(cc2)
		  self.rootLayer:addChild(cc3)
		  cc1:setPosition(ccp(cc1:getContentSize().width/2 , 0))
		  txt:setPosition(ccp(txt:getContentSize().width/2 + cc1:getContentSize().width ,0))
		  cc2:setPosition(ccp(cc2:getContentSize().width/2 + txt:getContentSize().width + cc1:getContentSize().width,0))
		  cc3:setPosition(ccp(cc1:getContentSize().width + cc2:getContentSize().width + txt:getContentSize().width + cc3:getContentSize().width/2 ,0))
		  self.panel.layer:addChild(self.rootLayer)
		  self.rootLayer:setPosition(ccp((self.panel.layer:getContentSize().width - txt:getContentSize().width - cc1:getContentSize().width - cc2:getContentSize().width - cc3:getContentSize().width)/2  , 565))
    end

    function ContestRegistrationUIPanel_registrationFunc()
    	self:showWaiting()
    	NetReq.Contest_register()
    end

    --报名回调
    function ContestRegistrationUIPanel_registrationCallback(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		Tips("报名成功")
    	elseif msgObj.rc == 2001 then
    		Tips("报名失败，报名人数已满")
        elseif msgObj.rc == 2002 then
            Tips("您已经报名")
    	end
    end
    
    --设置青龙组人数
    function setQingLongGroupNum(hasNum,maxNum)
    	if hasNum == maxNum then
    		self.panel.qinglong_txt:setString(hasNum.."/"..maxNum)
    		self.panel.qinglong_over:setVisible(true)
    	else
    		self.panel.qinglong_txt:setString(hasNum.."/"..maxNum)
    	end
    end

    --设置白虎组人数
    function setBaiHuGroupNum(hasNum,maxNum)
    	if hasNum == maxNum then
    		self.panel.baihu_txt:setString(hasNum.."/"..maxNum)
    		self.panel.baihu_over:setVisible(true)
    	else
    		self.panel.baihu_txt:setString(hasNum.."/"..maxNum)
    	end
    end

    --设置朱雀组人数
    function setZhuQueGroupNum(hasNum,maxNum)
    	if hasNum == maxNum then
    		self.panel.zhuque_txt:setString(hasNum.."/"..maxNum)
    		self.panel.zhuque_over:setVisible(true)
    	else
    		self.panel.zhuque_txt:setString(hasNum.."/"..maxNum)
    	end
    end

    --设置玄武组人数
    function setXuanWuGroupNum(hasNum,maxNum)
    	if hasNum == maxNum then
    		self.panel.xuanwu_txt:setString(hasNum.."/"..maxNum)
    		self.panel.xuanwu_over:setVisible(true)
    	else
    		self.panel.xuanwu_txt:setString(hasNum.."/"..maxNum)
    	end
    end

    --根据服务端数据刷新人数界面
    function ContestRegistrationUIPanel_setPersonNumber(list)
        if not list then return cclog("has not list value") end
    	for i,v in ipairs(list) do
    		if v.id == QINGLONG_ID then
    			setQingLongGroupNum(v.mc , v.cp)
    		elseif v.id == BAIHU_ID then
    			setBaiHuGroupNum(v.mc , v.cp)
    		elseif v.id == ZHUQUE_ID then
    			setZhuQueGroupNum(v.mc , v.cp)
    		elseif v.id == XUANWU_ID then
    			setXuanWuGroupNum(v.mc, v.cp)
    		else
    			--donothing
    		end
    	end
    end

    --开始计时
    function ContestRegistrationUIPanel_starTimer()
        self:stopOnlineTimer()
    	self:startAction()
    end

    function ContestRegistrationUIPanel_refleshUI(data)
    	self:hideWaiting()
    	self.data = data.dt
        self.onlineTime  = self.data.ct or 0
    	ContestRegistrationUIPanel_starTimer()--界面开始倒计时
        ContestRegistrationUIPanel_createTitle(self.data.se)
        -- self.panel.lun_num_txt:setString(self.data.se)
        ContestRegistrationUIPanel_refleshNum(self.data.tl)
    end

    function ContestRegistrationUIPanel_refleshNum(value)
        ContestRegistrationUIPanel_setPersonNumber(value)--界面内容改变
    end
    local helper = WidgetHelper.createRaiders(14,50,150) --添加帮助按钮 帮助信息需要修改JSON文件
    self.panel.layer:addChild(helper)
    self:showWaiting()
    NetReq.Contest_enterReg()--请求报名数据
    self.panel.button_registration_btn.item:registerScriptTapHandler(ContestRegistrationUIPanel_registrationFunc)
    return self.panel
end

--开始播放时间倒转
function ContestRegistrationUIPanel:startAction()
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
function ContestRegistrationUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

function ContestRegistrationUIPanel:updateTime()
	local time = self:callStartTime()
	local time_str = self:time_tostring(time)
	self.panel.time_txt:setString(time_str)
	--后续进行设置
end

--计算在线时间
function ContestRegistrationUIPanel:callStartTime()
	local currentTime = DataManager.getServerSystemTimeNow() / 1000 --（当前时间 - 登陆时间）
	local restTime  = self.onlineTime / 1000
	local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

function ContestRegistrationUIPanel:time_tostring(remainTime)--时间转换 remainTime为秒数
	local h = math.floor(remainTime/60/60)
	local m = math.floor(remainTime/60) % 60
	local s = math.floor(remainTime) % 60
	return string.format("%02d %02d %02d",h,m,s)
end

--退出
function ContestRegistrationUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ContestRegistrationUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function ContestRegistrationUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function ContestRegistrationUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ContestRegistrationUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end