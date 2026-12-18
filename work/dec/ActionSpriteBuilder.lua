ActionSpriteBuilder = {}

--根据特效ID，创建用于播放特效的sprite及action
--支持序列帧及粒子特效
function ActionSpriteBuilder.build(fightPlayer,spirte,action_id)
    --cclog("ActionSpriteBuilder.build----------->"..action_id)
    --error("action_id is 0") 
    --if action_id==0 then action_id=10001 end
    local fight_effect = DataManager.getFightEffect(action_id)
    
    --动画配置
    local config = {}
    config.delay = fight_effect.delay
    config.speed = fight_effect.speed*fightPlayer:getSpeed()
    config.duration = fight_effect.duration/config.speed
    config.duration_consume = fight_effect.duration_consume/config.speed
    config.comment = fight_effect.comment
    config.is_particle = fight_effect.particle==1
    config.offset_x = fight_effect.offset_x
    config.offset_y = fight_effect.offset_y
    config.flip_y = fight_effect.flip_y == 1
    config.sound = fight_effect.sound
    config.scale = fight_effect.scale
    config.ext_action = fight_effect.ext_action

    
    local action
    local sprite 
    
    local frame_count = fight_effect.frame_count
    if frame_count > 0 then
        local duration = config.duration
        
        local frame_time = duration/frame_count
        
        --创建特效依附的sprite和相应的action
        local function createSpriteAndAction()
            local animation
            if file_exists("res/fight_effect/fight_effect_"..action_id..".plist") then--使用plist
                local cache = CCSpriteFrameCache:sharedSpriteFrameCache()
                cache:addSpriteFramesWithFile("res/fight_effect/fight_effect_"..action_id..".plist","res/fight_effect/fight_effect_"..action_id..".png")
                local animFrames = CCArray:createWithCapacity(frame_count)
                for i=1,frame_count do 
                    local framePath = string.format("fight_effect_"..action_id.."/%02d.png", i)
                    local frame = cache:spriteFrameByName(framePath)
                    animFrames:addObject(frame)
                end
                animation = CCAnimation:createWithSpriteFrames(animFrames, 0.04)
                
            else--使用碎图
                animation = CCAnimation:create()
                for i=1,frame_count do 
                    local frameName = string.format("%02d", i)
            	    animation:addSpriteFrameWithFileName(ResourcesManager.getFightEffectFrame(action_id,frameName))
                end
            end
            
            animation:setDelayPerUnit(frame_time)
            local a = CCAnimate:create(animation)   
            local s = CreateBlankCCSprite()
            s:setAnchorPoint(ccp(0.5,0.5))
            return s,a
        end
        
        
        local copy_list = fight_effect.copy_list

        if copy_list then
            sprite = CreateBlankCCSprite()
            sprite.copy_list = copy_list
            local arr = CCArray:create()
            --创建每个单独的sprite及action
            local max_delay = 0

            for i=1,#copy_list do
                local copyItem = copy_list[i]
                local s,a = createSpriteAndAction()
                s:setScale(copyItem.scale)
                s:setPosition(copyItem.offset_x,copyItem.offset_y)
                sprite:addChild(s)
                arr:addObject(CCCallFunc:create(function()
                    s:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(copyItem.delay),a)) 
                    s:runAction(a)
                end))

                if copyItem.delay > max_delay then
                    max_delay = copyItem.delay
                end
            end
            arr:addObject(CCCallFunc:create(function()
                --s:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(v.delay),a)) 
                cclog("s:runAction()========-===================================end") 
            end))
            --创建总的action
--          action = CCSpawn:create(arr)
            action = CCSequence:create(arr)
        else
            sprite,action = createSpriteAndAction()
        end
        
    elseif config.is_particle then
        sprite = CreateBlankCCSprite()
        action = CCCallFunc:create(function() 
            local particle_sprite = CCParticleSystemQuad:create(ResourcesManager.getFightEffectParticle(action_id))
            particle_sprite:setAnchorPoint(ccp(0.5,0.5))
            particle_sprite:setPosition(0,0)
            sprite:addChild(particle_sprite)
        end)
    else 
        error("Effect: "..action_id.." is not frame animation or particle")
    end

    --缩放
    sprite:setScale(config.scale)
    sprite:setAnchorPoint(ccp(0.5,0.5))

    return sprite,action,config
end


--根据动画描述数据，及指定sprite，创建ActionSprite
--支持原生动画
function ActionSpriteBuilder.buildFromActionData(fightPlayer,sprite,aciton_data_tag,action_table)
    local action_table = action_table or ActionTableManager.getActionTable(aciton_data_tag)
    local config = action_table.config
    
    config.speed = (action_table.config.speed or 1) * fightPlayer:getSpeed()--动画加速
    
    --根据播放速度，计算动画所占用的流程时间，播放时长，及延迟时长
    config.duration = config.duration / config.speed
    config.duration_consume = config.duration_consume / config.speed
    config.delay = config.delay / config.speed
    local action = ActionSpriteBuilder.parserActionData(config,action_table.action_data)
    local config = action_table.config
    local actionSprite = ActionSprite:New()
    actionSprite:InitWithAction(fightPlayer,sprite,action,config)
    return actionSprite
end



function ActionSpriteBuilder.parserActionData(config,action_data)
    if not action_data then cclog("=================action_data is nil") return nil end
    
    if action_data.CCSequence then--顺序动画
        local arr = CCArray:create()
        for k,v in pairs(action_data.CCSequence) do
            local t = ActionSpriteBuilder.parserActionData(config,v)
            if t then arr:addObject(t) end
        end
        return CCSequence:create(arr)
        
    elseif action_data.CCSpawn then--并行动画
        local arr = CCArray:create()
        for k,v in pairs(action_data.CCSpawn) do
            local t = ActionSpriteBuilder.parserActionData(config,v)
            if t then arr:addObject(t) end
        end
        return CCSpawn:create(arr)
        
    elseif action_data.CCFadeOut then--淡出
        return CCFadeOut:create(action_data.CCFadeOut/config.speed)
        
    elseif action_data.CCFadeIn then--淡入
        return CCFadeIn:create(action_data.CCFadeIn/config.speed)
        
    elseif action_data.CCMoveBy then--位移
        local t = action_data.CCMoveBy
        return CCMoveBy:create(t.time/config.speed,ccp(t.x,t.y))
        
    elseif action_data.CCScaleTo then--缩放
        local t = action_data.CCScaleTo
        return CCScaleTo:create(t.time/config.speed,t.scale * config.scale)
        
    elseif action_data.CCScaleBy then--缩放
        local t = action_data.CCScaleBy
        return CCScaleBy:create(t.time/config.speed,t.scaleby * config.scale)
        
    elseif action_data.CCDelayTime then--延迟
        return CCDelayTime:create(action_data.CCDelayTime/config.speed)
        
    elseif action_data.CCRotateTo then--旋转到
        local t = action_data.CCRotateTo
        return CCRotateTo:create(t.time/config.speed,t.rotate)
        
    elseif action_data.CCRotateBy then--旋转by
        local t = action_data.CCRotateBy
        return CCRotateBy:create(t.time/config.speed,t.rotate)
        
    elseif action_data.CCOrbitCamera then--3D旋转
        local t = action_data.CCOrbitCamera
        return CCOrbitCamera:create(t.time/config.speed,t.radius,t.deltaRadius,t.angleZ,t.deltaAngleZ,t.angleX,t.deltaAngleX)
    elseif action_data.CCProgressFromTo then--进度条动画
        local t = action_data.CCProgressFromTo
        return CCProgressFromTo:create(t.time/config.speed,t.from,t.to)
    end
end
