-- 充值逻辑文件
--
require("DialogPanel")

local _WaitingUIPanel

local WAITING_TIMEOUT_SECONDS = 10
local RECOVER_FALLBACK_SECONDS = 1.5
local recover_fallback_handler = nil

WaitingUIPanel = {
    panel = nil,
}

-- 最近一次超时请求的 reqId，用于忽略该请求迟到的回包
WaitingUIPanel_timeoutReqId = nil
-- 进度重新同步状态
WaitingUIPanel_resyncToken = 0
WaitingUIPanel_resyncPending = false
WaitingUIPanel_recoverDone = true
WaitingUIPanel_fallbackUsed = false

local function cancelRecoverFallback()
    if recover_fallback_handler then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(recover_fallback_handler)
        recover_fallback_handler = nil
    end
end

-- 从本地缓存重建当前页面，保证超时确认后即使服务端回包很慢，界面也不是空白/卡死状态
function WaitingUIPanel_RestoreUI(reason)
    cclog("waiting restore ui: "..tostring(reason))
    if LayerManager and LayerManager.refreshCurrentPanel then
        local ok, err = pcall(LayerManager.refreshCurrentPanel, true)
        if not ok then
            cclog("waiting restore ui error: "..tostring(err))
        end
    end
    if Main_freshUserInfo then
        pcall(Main_freshUserInfo)
    end
end

local function startRecoverFallback(token)
    cancelRecoverFallback()
    recover_fallback_handler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function()
        if recover_fallback_handler then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(recover_fallback_handler)
            recover_fallback_handler = nil
        end
        if WaitingUIPanel_resyncToken ~= token or not WaitingUIPanel_resyncPending then
            return
        end
        WaitingUIPanel_resyncPending = false
        WaitingUIPanel_fallbackUsed = true
        WaitingUIPanel_Hide()
        cclog("waiting resync no reply, fallback local ui")
        WaitingUIPanel_RestoreUI("resync-fallback")
    end, RECOVER_FALLBACK_SECONDS, false)
end

-- 发送重新登录请求同步服务端最新状态
function WaitingUIPanel_RequestResync()
    WaitingUIPanel_resyncToken = (WaitingUIPanel_resyncToken or 0) + 1
    local token = WaitingUIPanel_resyncToken
    WaitingUIPanel_resyncPending = true
    WaitingUIPanel_recoverDone = false
    WaitingUIPanel_fallbackUsed = false
    WaitingUIPanel_Show("正在重新同步进度，请稍后")
    local ok, err = pcall(function()
        if NetReq and NetReq.User_reLogin then
            NetReq.User_reLogin()
        else
            error("NetReq.User_reLogin unavailable")
        end
    end)
    if not ok then
        if WaitingUIPanel_resyncToken == token then
            WaitingUIPanel_resyncPending = false
            WaitingUIPanel_Hide()
            cclog("waiting resync request failed: "..tostring(err))
            WaitingUIPanel_RestoreUI("resync-request-failed")
        end
        return false
    end
    cclog("waiting resync requested token="..tostring(token))
    startRecoverFallback(token)
    return true
end

-- 服务端返回 User.reLoginRq 时由 NetResponseHelper 调用；返回是否已走过本地兜底恢复
function WaitingUIPanel_OnRecoverReply(rc)
    local usedFallback = WaitingUIPanel_fallbackUsed
    cancelRecoverFallback()
    WaitingUIPanel_resyncPending = false
    WaitingUIPanel_resyncToken = (WaitingUIPanel_resyncToken or 0) + 1
    WaitingUIPanel_recoverDone = (rc == 1000 or rc == 2001)
    WaitingUIPanel_fallbackUsed = false
    return usedFallback
end

-- 超时弹框点击确定：关闭弹框后确保完成重新同步并刷新当前页面
function WaitingUIPanel_OnTimeoutConfirm()
    if WaitingUIPanel_resyncPending then
        if not WaitingUIPanel_isShowing() then
            WaitingUIPanel_Show("正在重新同步进度，请稍后")
        end
        startRecoverFallback(WaitingUIPanel_resyncToken)
        return
    end
    WaitingUIPanel_Hide()
    if WaitingUIPanel_recoverDone or WaitingUIPanel_fallbackUsed then
        -- 已同步成功或本地兜底已重建过界面：不再重复发送同步请求，避免再次卡在同步提示
        if Main_freshUserInfo then
            pcall(Main_freshUserInfo)
        end
        return
    end
    WaitingUIPanel_RequestResync()
end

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
    _WaitingUIPanel:StartTimer()--开始超时倒计时
    CurrentRunningScene():addChild(_WaitingUIPanel.panel.layer,1023)
end

--隐藏等待界面
function WaitingUIPanel_Hide()
    if _WaitingUIPanel then
        _WaitingUIPanel:StopTimer()--取消超时倒计时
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
        cancelRecoverFallback()
        WaitingUIPanel_resyncToken = (WaitingUIPanel_resyncToken or 0) + 1
        WaitingUIPanel_resyncPending = false
        WaitingUIPanel_fallbackUsed = false
        WaitingUIPanel_recoverDone = false
        if timedOutId then
            WaitingUIPanel_timeoutReqId = timedOutId
        end
        cclog("waiting timeout act="..tostring(timedOutAct).." reqId="..tostring(timedOutId))
        -- 超时后立即尝试同步一次；确认按钮会确保同步/界面恢复完成
        WaitingUIPanel_RequestResync()
        DialogPanel.ShowMsg("网络请求超时，请点击确定同步进度", 1, function()
            WaitingUIPanel_OnTimeoutConfirm()
        end)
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
    DialogPanel.ShowMsg("网络请求超时，请点击确定同步进度", 1, function()
        WaitingUIPanel_OnTimeoutConfirm()
    end)
end

--初始化入口
function WaitingUIPanel:Create(para)
   	local p_name = "WaitingUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
    self.timer_count = WAITING_TIMEOUT_SECONDS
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
