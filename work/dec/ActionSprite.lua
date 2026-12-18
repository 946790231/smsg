--动画播放细节及时序信息
--looming

require("ActionSpriteBuilder")

ActionSprite = {
_sprite,
_action_id,
_action,
_onFinishedCallback,
_onStartCallback,
_delay,
_duration,
_duration_consume,
_type,
_speed,
_offset_x,
_offset_y,
_sound,
_scale,
_config,
}

function ActionSprite:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建动画
function ActionSprite:Init(fightPlayer,sprite,action_id)

    self._action_id = action_id
    self._sprite,self._action,config = ActionSpriteBuilder.build(fightPlayer,sprite,action_id)
    self._delay = config.delay
    self._duration = config.duration
    self._duration_consume = config.duration_consume
    self._speed = config.speed
    self._offset_x = config.offset_x or 0
    self._offset_y = config.offset_y or 0
    self._flip_y = config.flip_y
    self._sound = config.sound
    self._scale = config.scale
    self._config = config
	self._fightPlayer = fightPlayer
end

--获取动画配置
function ActionSprite:getConfig()
    return self._config
end

function ActionSprite:setOnFinishedCallback(onFinishedCallback)
    self._onFinishedCallback = onFinishedCallback
end

function ActionSprite:setOnStartCallback(onStartCallback)
    self._onStartCallback = onStartCallback
end

function ActionSprite:InitWithAction(fightPlayer,sprite,action,config)
    self._action_id = -1
    self._sprite = sprite
    self._action = action
    self._delay = config.delay
    self._duration = config.duration
    self._duration_consume = config.duration_consume
    self._speed = config.speed
    self._offset_x = config.offset_x or 0
    self._offset_y = config.offset_y or 0
    self._sound = config.sound
    self._scale = config.scale
    self._config = config
end

--在透视场景中，根据透视调整 y轴坐标偏移
function ActionSprite:scaleOffsetY(scale)
    self._offset_y = self._offset_y * scale
end

function ActionSprite:getOffset()
    return self._offset_x,self._offset_y
end

--将y轴坐标剩-1
function ActionSprite:flipOffsetY()
    self._offset_y = -self._offset_y
end

--动画作用的sprite
function ActionSprite:getSprite() 
    return self._sprite
end

--cocos2d中的action
function ActionSprite:getAction() 
    return self._action
end

--动画播放完之后的回调，主要用于sprite销毁及资源回收
function ActionSprite.getOnFinishedCallback()
    return self._onFinishedCallback
end


--【从动画配置中读取】动画播放延迟
function ActionSprite:getDelay()
    return self._delay
end

--增加动画延迟
function ActionSprite:addDelay(addCount)
   self._delay = self._delay + addCount
end


--【从动画配置中读取】动画持续时间
function ActionSprite:getDuration()
    return self._duration
end

--【从动画配置中读取】此动画在战斗流程中实际占用的时间
function ActionSprite:getDurationConsume()
    return self._duration_consume
end

--是否Y轴方向翻转
function ActionSprite:isFlipY()
    return self._flip_y
end

--是否循环播放
function ActionSprite:setRepeatForever(is_repeat_forever)
    self._is_repeat_forever = is_repeat_forever
end

--运行动画
function ActionSprite:run(delay)
    --cclog("ActionSprite:run("..delay..")--->"..self._action_id..(self:isFlipY() and "-----isFlipY" or "not isFlipY"))

    local action = self._action
    if self._is_repeat_forever then
        action = CCRepeatForever:create(self._action)
    end
    
    if self._onStartCallback then
        action = CCSequence:createWithTwoActions(CCCallFunc:create(self._onStartCallback),action)
    end
    
    --播放声音
    if self._sound and string.len(self._sound) > 0 then
        local sound = self._sound
        if string.find(sound,",") then--如果有多个声音，随机取一个播放
            sound = Split(sound,",")[math.random(3)]
        end
        action = CCSequence:createWithTwoActions(CCCallFunc:create(function() SoundEffect.playSoundEffect(sound) end),action)
    end
    
    
    --偏移
    local x,y = self._sprite:getPosition()
    local winSize = DirectorGetWinSize()

    if y > winSize.height/2 and self:isFlipY() then
        self._sprite:setFlipY(true)
        self._sprite:setPosition(x+self._offset_x,y-self._offset_y)
    else
        self._sprite:setPosition(x+self._offset_x,y+self._offset_y)      
    end
    
    
    --动画播放完成后的回调
    if self._onFinishedCallback then
        action = CCSequence:createWithTwoActions(action,CCCallFunc:create(function() self._onFinishedCallback() end))
    end
    
    --延迟显示动画
    ActionCallback(self._sprite,action,{
            time = self._duration,
            delay = delay + self._delay,
            onComplete=nil,
        })
end

