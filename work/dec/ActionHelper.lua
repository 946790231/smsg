require("FrameAnimConfig")
require("SoundEffect")
ActionHelper = {}


--闪一下 淡入淡出一次,默认淡入0.5秒，淡出0.5秒
function ActionHelper.createFadeInFadeOutOneTime(fadeInTime,fadeOutTime,delay)
    fadeInTime = fadeInTime or 0.5
    fadeOutTime = fadeOutTime or 0.5
    delay = delay or 0
    local arr = CCArray:create()
    arr:addObject(CCFadeOut:create(fadeOutTime))
    arr:addObject(CCFadeIn:create(fadeInTime))
    if delay > 0 then
        arr:addObject(CCDelayTime:create(delay))
    end
    return CCSequence:create(arr)
end

--闪动 循环淡入淡出
function ActionHelper.createFadeInFadeOutForever(fadeInTime,fadeOutTime)
    return CCRepeatForever:create(ActionHelper.createFadeInFadeOutOneTime(fadeInTime,fadeOutTime))
end

--闪动 循环淡入淡出
function ActionHelper.createFadeInFadeOutDealyForever(fadeInTime,fadeOutTime,delay)
    return CCRepeatForever:create(ActionHelper.createFadeInFadeOutOneTime(fadeInTime,fadeOutTime,delay))
end

--闪一下 淡入淡出一次,默认淡入0.5秒，淡出0.5秒
function ActionHelper.createCardShine(fadeInTime,fadeOutTime,delay)
    local arr = CCArray:create()
    arr:addObject(CCFadeOut:create(fadeOutTime))
	arr:addObject(CCDelayTime:create(delay))
    arr:addObject(CCFadeIn:create(fadeInTime))
	arr:addObject(CCDelayTime:create(delay))
	
    return CCSequence:create(arr)
end

--闪动 循环淡入淡出
function ActionHelper.createCardShineForever(fadeInTime,fadeOutTime,delay)
    return CCRepeatForever:create(ActionHelper.createCardShine(fadeInTime,fadeOutTime,delay))
end


--飞跃跳动
function ActionHelper.createLeapJump()
	local actionMove = CCMoveBy:create(0.2,ccp(0,4))
	local actionScale = CCScaleBy:create(0.2,1.03)
	
    local arr = CCArray:create()
    arr:addObject(CCSpawn:createWithTwoActions(actionMove,actionScale))
	arr:addObject(CCSpawn:createWithTwoActions(actionMove:reverse(),actionScale:reverse()))
	
    return CCSequence:create(arr)
end

--飞跃跳动
function ActionHelper.createLeapJumpForever()
    return CCRepeatForever:create(ActionHelper.createLeapJump())
end


--总共2秒，0.3秒动画，1.7秒停留后循环。1.旋转角度45° 2.透明度为0
function ActionHelper.createBlingRotate()		
	local actionRotate = CCRotateBy:create(0.3, 45)
	local arr = CCArray:create()
	arr:addObject(actionRotate)
	arr:addObject(actionRotate:reverse())
    arr:addObject(CCDelayTime:create(1.7))

	local sequence = CCSequence:create(arr)
	local actionFadeout = CCFadeOut:create(0.3)
	local spawn = CCSpawn:createWithTwoActions(actionFadeout,sequence)
	return spawn
end

--闪烁无极限
function ActionHelper.createBlingRotateForever()
    return CCRepeatForever:create(ActionHelper.createBlingRotate())
end

--总共1秒，旋转 透明 放大
function ActionHelper.createRotateFade()		
	local actionRotate = CCRotateBy:create(0.5, 90)
	local actionScale = CCScaleBy:create(0.5,1.08)
	
	local spawnin_1 = CCSpawn:createWithTwoActions(actionRotate,actionScale)
	local spawnin_2 = CCSpawn:createWithTwoActions(actionRotate,actionScale:reverse())
	
	local arr = CCArray:create()
	arr:addObject(spawnin_1)
	arr:addObject(spawnin_2)
	
	local sequence_1 = CCSequence:create(arr)
	local actionFadeout = CCFadeOut:create(1.2)

	local spawn = CCSpawn:createWithTwoActions(actionFadeout,sequence_1)
	local spawn_3 = CCSpawn:createWithTwoActions(actionFadeout:reverse(),sequence_1)
	
	local arr_all = CCArray:create()
    arr_all:addObject(spawn)
    arr_all:addObject(spawn_3)
	
    local sequence = CCSequence:create(arr_all)
	
	return spawn
end


--无限转
function ActionHelper.createRotateFadeForever()
    return CCRepeatForever:create(ActionHelper.createRotateFade())
end

--总共0.4秒，0.2 放大 ，0.2恢复
function ActionHelper.createScaleAction(n,runtime)
	n = n or 1
	runtime = runtime or 0.2
	local actionScale = CCScaleTo:create(runtime,1.2*n)
	local actionScale_back = CCScaleTo:create(runtime,1*n)
	local arr = CCArray:create()
	arr:addObject(actionScale)
	arr:addObject(actionScale_back)

	local sequence = CCSequence:create(arr)
	return sequence
end

--闪烁无极限
function ActionHelper.createScaleActionForever(n)
    return CCRepeatForever:create(ActionHelper.createScaleAction(n))
end

--总共0.4秒，0.5 移动 ，0.5恢复
function ActionHelper.createMoveAction(startX,startY,time)		
	local actionMove = CCMoveBy:create(time or 0.2,ccp(startX, startY))
	local arr = CCArray:create()
	arr:addObject(actionMove)
	arr:addObject(actionMove:reverse())

	local sequence = CCSequence:create(arr)
	return sequence
end

--总共跳步次数
function ActionHelper.createMoveActionOneTime(startX,startY,times,move)		
	
	local arr = CCArray:create()
	for i=1,times do
		local actionMove = CCMoveBy:create(move,ccp(startX, startY))
		arr:addObject(actionMove)
		arr:addObject(CCDelayTime:create(0.05))
	end
	local sequence = CCSequence:create(arr)
	return sequence
end

--进度条跳步
function ActionHelper.createProStepAction(hero_exp_progress_frontground,from,top,max_value,isShowAnim)	
	local arr = CCArray:create()
	local from_temp = from 
	local act_hero_exp_progress = nil
	local blood_anim
	local blood_sprite=nil
	local content_size = hero_exp_progress_frontground:getContentSize()
	local x,y = hero_exp_progress_frontground:getPosition()
	
	local function removeCurrent()
		if blood_sprite then
			blood_sprite:removeFromParentAndCleanup(true)
			blood_sprite=nil
		end
	end
	
	local function addBloodCurrent()
		removeCurrent()
		if not blood_sprite then
			if isShowAnim == 1 then
				blood_sprite,blood_anim = ActionHelper.createFrameAnim("red_blood")
				blood_sprite:setPosition(0,content_size.height)--content_size.width*((max_value-from)/max_value) (-
			else
				blood_sprite,blood_anim = ActionHelper.createFrameAnim("blue_blood")
				blood_sprite:setPosition(content_size.width*(1-((max_value-from)/max_value)),content_size.height/2)
			end
			blood_sprite:runAction(blood_anim)
			hero_exp_progress_frontground:addChild(blood_sprite)
			blood_sprite:setVisible(false)
		end
	end
	
	local function setBloodX(x)
		if blood_sprite then
			blood_sprite:setPositionX(x)
			blood_sprite:setVisible(true)
		end
	end
	
	if isShowAnim then
		if top < max_value then
			addBloodCurrent()
		end
	end
	arr:addObject(CCDelayTime:create(0.01))
	arr:addObject(CCCallFuncN:create(function()
			if top >= max_value then
				hero_exp_progress_frontground:setPercentage(max_value*100/max_value)
				hero_exp_progress_frontground:stopAction(act_hero_exp_progress)
			else
				if top - from < 0 then
					from_temp = from_temp - 1
					
					if from_temp >= top then 
						hero_exp_progress_frontground:setPercentage(from_temp)
						-- cclog("from_temp:"..from_temp.."  x:"..(from_temp/from*(content_size.width*from/100)))
						setBloodX(from_temp/from*(content_size.width*from/100))
					else
						hero_exp_progress_frontground:stopAction(act_hero_exp_progress)
						if isShowAnim then
							removeCurrent()
						end
					end
					
				else
					from_temp = from_temp + 1
					
					if from_temp <= top then 
						hero_exp_progress_frontground:setPercentage(from_temp)
						setBloodX(from_temp/top*(content_size.width*top/100))
					else
						hero_exp_progress_frontground:stopAction(act_hero_exp_progress)
						if isShowAnim then
							removeCurrent()
						end
					end
					
				end
			end
		end))
	act_hero_exp_progress = CCRepeatForever:create(CCSequence:create(arr))	
	
	return act_hero_exp_progress
end

--进度条跳步
function ActionHelper.createBossProStepAction(hero_exp_progress_frontground,from,top,max_value,isShowAnim)	
	local arr = CCArray:create()
	local from_temp = from 
	local act_hero_exp_progress = nil
	local blood_anim
	local blood_sprite=nil
	local content_size = hero_exp_progress_frontground:getContentSize()
	local x,y = hero_exp_progress_frontground:getPosition()
	
	local function removeCurrent()
		if blood_sprite then
			blood_sprite:removeFromParentAndCleanup(true)
			blood_sprite=nil
		end
	end
	
	local function addBloodCurrent()
		removeCurrent()
		if not blood_sprite then
			if isShowAnim == 1 then
				blood_sprite,blood_anim = ActionHelper.createFrameAnim("red_blood")
				blood_sprite:setPosition(0,content_size.height)--content_size.width*((max_value-from)/max_value) (-
			else
				blood_sprite,blood_anim = ActionHelper.createFrameAnim("blue_blood")
				blood_sprite:setPosition(content_size.width*(1-((max_value-from)/max_value)),content_size.height/2)
			end
			blood_sprite:runAction(blood_anim)
			hero_exp_progress_frontground:addChild(blood_sprite)
			blood_sprite:setVisible(false)
		end
	end
	
	local function setBloodX(x)
		if blood_sprite then
			blood_sprite:setPositionX(x)
			blood_sprite:setVisible(true)
		end
	end
	
	if isShowAnim then
		if top < max_value then
			addBloodCurrent()
		end
	end
	arr:addObject(CCDelayTime:create(0.01))
	arr:addObject(CCCallFuncN:create(function()
			if top >= max_value then
				hero_exp_progress_frontground:setPercentage(max_value*100/max_value)
				hero_exp_progress_frontground:stopAction(act_hero_exp_progress)
			else
				if top - from < 0 then
					from_temp = from_temp - 1
					
					if from_temp >= top then 
						hero_exp_progress_frontground:setPercentage(from_temp)
						-- cclog("from_temp:"..from_temp.."  x:"..(from_temp/from*(content_size.width*from/100)))
						setBloodX(from_temp/from*(content_size.width*from/100))
					else
						hero_exp_progress_frontground:stopAction(act_hero_exp_progress)
						if isShowAnim then
							removeCurrent()
						end
					end
					
				else
					from_temp = from_temp + 1
					
					if from_temp <= top then 
						hero_exp_progress_frontground:setPercentage(from_temp)
						setBloodX(from_temp/top*(content_size.width*top/100))
					else
						hero_exp_progress_frontground:stopAction(act_hero_exp_progress)
						if isShowAnim then
							removeCurrent()
						end
					end
					
				end
			end
		end))
	act_hero_exp_progress = CCRepeatForever:create(CCSequence:create(arr))	
	
	return act_hero_exp_progress,blood_sprite
end

--数据跳步
function ActionHelper.createDataStepAction(hero_txt,from,top)	
	local arr = CCArray:create()
	local from_temp = from 
	local step = top - from
	local act_hero_exp_progress = nil	

	if step >= 0 then
		if step > 100000 then
		   step = 11111
		elseif step > 10000 then
		   step = 1111
		elseif step > 1000 then
		   step = 111
		elseif step > 100 then
		   step = 11
		else
			step = 1
		end
		
		step= 10000000
	else
		if step < -100000 then
		   step = -11111
		elseif step < -10000 then
		   step = -1111
		elseif step < -1000 then
		   step = -111
		elseif step < -100 then
		   step = -11
		else
			step = -1
		end
	end
	
	arr:addObject(CCCallFuncN:create(function()
		from_temp = from_temp + step
		if step > 0 then 
			if from_temp <= top then 
				hero_txt:setString(from_temp)
			else
				hero_txt:setString(top)
				hero_txt:stopAction(act_hero_exp_progress)
			end
		else
			if from_temp >= top then 
				hero_txt:setString(from_temp)
			else
				hero_txt:setString(top)
				hero_txt:stopAction(act_hero_exp_progress)
			end
		end
		
		end))
	act_hero_exp_progress = CCRepeatForever:create(CCSequence:create(arr))
	
	return act_hero_exp_progress
end

--移动无极限
function ActionHelper.createMoveActionForever(startX,startY,time)
    return CCRepeatForever:create(ActionHelper.createMoveAction(startX,startY,time))
end


-- 适用于武将升级成功，或进阶成功动画
function ActionHelper.createFadeInMoveUpOneTime(animCallback)
    local actionFadeIn = CCFadeIn:create(1)
    local actionFadeInBack = actionFadeIn:reverse()
    local actionUp = CCMoveBy:create(0.3, ccp(0, 50))
    
    local arr = CCArray:create()
    arr:addObject(actionFadeIn)
    arr:addObject(CCDelayTime:create(0.6))
    arr:addObject(actionFadeInBack)
    arr:addObject(CCCallFunc:create(animCallback))
    
    local sequence = CCSequence:create(arr)
    local spawn = CCSpawn:createWithTwoActions(actionUp,sequence)
    local delay = CCDelayTime:create(0.3)
    
    return CCSequence:createWithTwoActions(delay,spawn)
end

--创建序列帧动画
function ActionHelper.createFrameAnim(frame_anim_name)
    local config = FrameAnimConfig.getConfig(frame_anim_name)
    if not config then error("ActionHelper.createFrameAnim -> cannot find frame_anim_name:"..frame_anim_name) return end

    local cache = CCSpriteFrameCache:sharedSpriteFrameCache()
    cache:addSpriteFramesWithFile("frame_anim/"..config.plist, "frame_anim/"..config.pic)
    local animFrames = CCArray:createWithCapacity(config.frame_count)
    for i = 1,config.frame_count do
        local framePath = string.format(config.frame_path.."/%02d.png", i)
        local frame = cache:spriteFrameByName(framePath)
        animFrames:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(animFrames, config.duration/config.frame_count)
    local animSprite = CreateBlankCCSprite()
    
    animSprite:setScale(config.scale)
    
    local action = CCAnimate:create(animation)
    if config.is_repeat_forever then
        action = CCRepeatForever:create(action)
    else
        action = CCSequence:createWithTwoActions(action,CCCallFunc:create(function() animSprite:removeFromParentAndCleanup(true) end))
    end
    if config.sound then
        SoundEffect.playSoundEffect(config.sound)
    end
    
    return animSprite,action
end

--技能升级的动画
function ActionHelper.createInOutAnim(times)
	local arr = CCArray:create()
	arr:addObject(CCFadeIn:create(times))
	arr:addObject(CCDelayTime:create(times))
	arr:addObject(CCFadeOut:create(times))
	return CCSequence:create(arr)
end

--技能升级的动画
function ActionHelper.createMoveScaleAnim(sprite,pm)
	
	local cardArray2 = CCArray:create()
	
	local action1 = CCScaleBy:create(0.4, 0.92)
    local action1Back = action1:reverse()

	cardArray2:addObject(action1)
	cardArray2:addObject(action1Back)
	local cardAction2 = CCRepeatForever:create(CCSequence:create(cardArray2))

	local cardArray3 = CCArray:create()
	local action2 = CCMoveBy:create(0.4, ccp(0, pm))
    local action2Back = action2:reverse()
	cardArray3:addObject(action2)
	cardArray3:addObject(action2Back)
	local cardAction3 = CCRepeatForever:create(CCSequence:create(cardArray3))
	
	sprite:runAction(cardAction2)
	sprite:runAction(cardAction3)
end

--pvp背景的动画
function ActionHelper.createFadeOutAnim()
	local arr = CCArray:create()
    arr:addObject(CCFadeTo:create(2,85))
    arr:addObject(CCFadeTo:create(1,-15))
	return CCRepeatForever:create(CCSequence:create(arr))
end

-- 适用于武将传承成功,
-- 效果：淡入、移动、淡出
-- fadeInTime,fadeOutTime,startX,startY
function ActionHelper.createFadeInMoveFadeOutOneTime(fadeInTime,fadeOutTime,startX,startY)
	fadeInTime = fadeInTime or 0.5
    fadeOutTime = fadeOutTime or 0.5

    local actionFadeIn = CCFadeIn:create(fadeInTime)
    local actionFadeOut= CCFadeOut:create(fadeInTime)
    local actionMove= CCMoveBy:create(0.5, ccp(startX, startY))
    
    local arr = CCArray:create()
    arr:addObject(actionFadeIn)
    arr:addObject(actionFadeOut)
    
    local sequence = CCSequence:create(arr)
    local spawn = CCSpawn:createWithTwoActions(actionMove,sequence)
    return spawn

end
