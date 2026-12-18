--------------------------------------------------------------------------
-- 版权所有:    (C)2012, Spirit Game

-- 文件名称:    Scheduler.lua
-- 文件标识:   
-- 内容摘要:    调度
-- 其它说明:
-- 当前版本:    0.1
-- 作    者:    AlohaWu
-- 完成日期:    2012-07-27 18:36
------------------------------------------
require("Debug")
local director	= CCDirector:sharedDirector()
local scheduler	= director:getScheduler()

local script = {} --记录各脚本函数名及对应的函数指针
local function push(handle)
	table.insert(script,handle)
end

local function pop(handle)
	for k,v in pairs(script) do
		if v == handle then
			table.remove(script,k)
			return
		end
	end
end

-- 设置Upate If paused is YES, then it won't be called until it is resumed.If 'interval' is 0, it will be called every frame
function ScheduleScriptFunc(update,fInterval,bPaused)
	if not fInterval then fInterval = 1/30.0 end
	local handle = scheduler:scheduleScriptFunc(update,fInterval,bPaused)
	push(handle)
	return handle
end

function UnscheduleScriptEntry(handle)
    pop(handle)
    scheduler:unscheduleScriptEntry(handle)
end


function PerformWithDelay(node,time, update,isRepeat)
    if node then
        local delay = CCDelayTime:create(time)
        local callfunc = CCCallFunc:create(update)
        local sequence = CCSequence:createWithTwoActions(delay, callfunc)
       
		if isRepeat then
			 node:runAction(CCRepeatForever:create(sequence))
		else
			 node:runAction(sequence)
		end
    else 
        local handle 
        handle=  ScheduleScriptFunc(function()
            scheduler:unscheduleScriptEntry(handle)
            update()
            end, time, false)
    end
end



--function schedule(node, callback, delay)
--    local delay = CCDelayTime:create(delay)
--    local callfunc = CCCallFunc:create(callback)
--    local sequence = CCSequence:createWithTwoActions(delay, callfunc)
--    local action = CCRepeatForever:create(sequence)
--    node:runAction(action)
--    return action
--end
--
--function performWithDelay(node, callback, delay)
--    local delay = CCDelayTime:create(delay)
--    local callfunc = CCCallFunc:create(callback)
--    local sequence = CCSequence:createWithTwoActions(delay, callfunc)
--    node:runAction(sequence)
--    return sequence
--end
--[[ args={
--delay   		延迟 
--time    		动作执行时间 
--onComplete	执行完动作回调
--}
--]] 
function ActionCallback(target, action, args,delayFunc)
    local delay = tonumber(args.delay)
    if type(delay) ~= "number" then delay = 0 end

    local time = tonumber(args.time)
    if type(time) ~= "number" then time = 0 end 

    local onComplete = args.onComplete
    if type(onComplete) ~= "function" then onComplete = nil end

    if action then
        if delay >0 then
            target:retain()
            action:retain()
            local handle 
            
            handle=  ScheduleScriptFunc(function()
                scheduler:unscheduleScriptEntry(handle)
                
                target:runAction(action)
                target:release()
                action:release()
                if delayFunc then delayFunc() end
                end, delay, false)
        else
            target:runAction(action)
        end
    else
        cclog("ActionCallback: action is nil")
    end
    
    if onComplete then
        local onCompleteHandle = PerformWithDelay(target,delay + time, function()
            onCompleteHandle = nil
            onComplete()
        end)
    end
end



