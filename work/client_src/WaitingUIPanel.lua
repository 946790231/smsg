-- 充值逻辑文件
--
require("DialogPanel")

local _WaitingUIPanel

WaitingUIPanel = {
panel = nil,
}

--是否正在显示网络请求中，请等待
function WaitingUIPanel_isShowing()
    return _WaitingUIPanel and true or false
end

--显示等待界面
function WaitingUIPanel_Show(msg)
    if _WaitingUIPanel then
        WaitingUIPanel_Hide()
    end

    _WaitingUIPanel = WaitingUIPanel:New()
    _WaitingUIPanel:Create(msg)
    _WaitingUIPanel:Show()
    _WaitingUIPanel:StartTimer()--取消30秒倒计时
    CurrentRunningScene():addChild(_WaitingUIPanel.panel.layer,1023)    
end

--隐藏等待界面
function WaitingUIPanel_Hide()
    if _WaitingUIPanel then
        _WaitingUIPanel:StopTimer()--取消30秒倒计时
        _WaitingUIPanel:Hide()
        _WaitingUIPanel:Release()
        _WaitingUIPanel = nil
     end
end

--timer更新界面回调
function WaitingUIPanel_Update(self,dt)
    if not self or not self.panel then return end
    --更新倒计时数值
    local point
    if math.mod(self.timer_count,4)==0 then
        point = ""
    elseif math.mod(self.timer_count,4)==1 then
        point = "..."
    elseif math.mod(self.timer_count,4)==2 then
        point = ".."
    elseif math.mod(self.timer_count,4)==3 then
        point = "."
    end
    self.timer_count = self.timer_count - 1

    
    self.panel.txt_msg:setString(self.msg..point)
    
    if self.timer_count <=0 then
        local timedOutId = NetLastReqId
        local timedOutAct = NetLastReqAct
        WaitingUIPanel_Hide()
        if timedOutId then
            WaitingUIPanel_timeoutReqId = timedOutId
        end
        local ok, err = pcall(function()
            if NetReq and NetReq.User_reLogin then
                NetReq.User_reLogin()
            end
        end)
        if not ok then
            cclog("waiting timeout auto sync failed: "..tostring(err))
        else
            cclog("waiting timeout auto sync state, act="..tostring(timedOutAct))
        end
        DialogPanel.ShowMsg("网络请求超时，已自动同步进度，请重试", 1, function() end)
        return
    end
end

function WaitingUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--开始秒倒计时
function WaitingUIPanel:StartTimer()
    self.tick_handler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function(dt) WaitingUIPanel_Update(self,dt) end, 1, false)
end

--结束秒倒计时
function WaitingUIPanel:StopTimer()
    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tick_handler)
end

--显示网络错误对话框
function WaitingUIPanel:showNetworkErrorDialog()
    DialogPanel.ShowMsg("网络请求超时，请重试", 1, function() end)
end

--初始化入口
function WaitingUIPanel:Create(para)
   	local p_name = "WaitingUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
    self.timer_count = 3
    self.msg = para
    
    if not self.msg then
        self.msg = "网络请求中，请稍候"
    end
    self.panel.txt_msg:setString(self.msg)
    
    
    local tmpLayer = CCLayerColor:create(ccc4(0,0,0,0))
	tmpLayer:setContentSize(CCSize(480,800))

	self.panel.layer:addChild(tmpLayer,-1)
    	
	function WaitingUIPanel_Ontouch(e,x,y)
		return true
	end

	self.panel.layer:registerScriptTouchHandler(WaitingUIPanel_Ontouch,false,-129,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end


--退出
function WaitingUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
        self = nil
	end
end

--隐藏
function WaitingUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function WaitingUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end