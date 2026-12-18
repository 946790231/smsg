--------------------------------------------------------------------------
-- 版权所有:    (C)2013

-- 文件名称:    Director.lua
-- 文件标识:   
-- 内容摘要:    导演
-- 其它说明:
-- 当前版本:    0.1
-- 作    者:    AlohaWu
-- 完成日期:    
------------------------------------------
local director = CCDirector:sharedDirector()
function RunWithScene(scene)
	local runingScene = director:getRunningScene()
	if not runingScene then cclog("runningScene is nil")
		director:runWithScene(scene)
	else
--        director:pushScene(CCTransitionProgressOutIn:create(0.6,scene))
        director:pushScene(scene)
	end
end

function PushScene(scene)
--    director:pushScene(CCTransitionProgressInOut:create(0.6,scene))
    director:pushScene(scene)
end

function ReplaceScene(scene)
--    director:replaceScene(CCTransitionProgressOutIn:create(0.6,scene))
    director:replaceScene(scene)
end

function CurrentRunningScene()
    return director:getRunningScene()
end

function PopScene()
    director:popScene()
end

function DirectorGetWinSize()
	local size = director:getWinSize()
	return size
end