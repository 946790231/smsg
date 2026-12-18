--带倒计时功能的lable
TimerTickLable = {}

function TimerTickLable:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
--lable                     用于倒计时的标签
--end_server_system_time    倒计时结束时间
--step                      倒计时步长
function TimerTickLable:create(lable,end_server_system_time,step,stringMod)
    if not lable or not end_server_system_time then
        error("TimerTickLable para error")
    end
    self.lable = lable
    self.end_server_system_time = end_server_system_time
    self.step = step and step or 1
    self.stringMod = stringMod
    
    self:updateString()
end

function TimerTickLable:updateString()
    if not self.lable then return end
    
    local remainTime = self.end_server_system_time - DataManager.getServerSystemTimeNow()
    if self.stringMod == "MM:SS" then
        self.lable:setString(Utils.remainTimeToStringMMSS(remainTime))
    else
        self.lable:setString(Utils.remainTimeToStringHHMMSS(remainTime))
    end
end

--倒计时为零时的回调
function TimerTickLable:setOnEndCallback(callback)
    self.onEndCallback = callback
end

--每轮倒计时，刷新lable
function TimerTickLable:TimerTick()
    local remainTime = self.end_server_system_time - DataManager.getServerSystemTimeNow()
    self:updateString()
    
    if remainTime<=0 then 
        if self.onEndCallback then self.onEndCallback() end
        self:endTick()
    end
end

--刷新数值
function G_TimerTick(timerTickLable)
    timerTickLable:TimerTick()
end

--开始倒计时
function TimerTickLable:startTick()
    self.tickHandler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function() G_TimerTick(self) end, self.step, false)
end

--结束倒计时
function TimerTickLable:endTick()
    if self.tickHandler then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickHandler)
        self.tickHandler = nil
    end
end

function TimerTickLable:release()
    self.lable = nil
    self.onEndCallback = nil
end