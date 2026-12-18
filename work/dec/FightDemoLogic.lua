--战斗逻辑控制
--looming

require("SoundEffect")
require("FightUILayer")
require("FightPlayer")
require("FightReport")

local winSize = DirectorGetWinSize()
FightDemoLogic = {}

function FightDemoLogic:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--播放速度增加
function FightDemoLogic:setSpeed(speed)
    self.speed = speed
end

--获取播放速度
function FightDemoLogic:getSpeed()
    return self.speed or 1
end

--音量增加
function FightDemoLogic:increaseSpeed()
    self.speed = (math.mod(self.speed+1,3)+1)
end

--获取攻击方的总血量
function FightDemoLogic:getAtkTotalHp()
    local l_c = 0
    for k,v in pairs(self.fightPlayer:getAtkCardsList()) do 
        if v.hp>0 then
            l_c = l_c +1
        end
    end
    return l_c
end

--获取防守方的总血量
function FightDemoLogic:getDefTotalHp()
    local r_c = 0
    for k,v in pairs(self.fightPlayer:getDefCardsList()) do 
        if v.hp>0 then
            r_c = r_c +1
        end
    end
    return r_c
end


--战斗结束回调
function FightDemoLogic:onFightFinished(isSkip)
    self.is_fight_finished = true
    PerformWithDelay(nil,2,function() self.fight_ui_layer_control:JumpToCampaignUIPanel() end)--跳转到出征页，继续新手引导
end

--新一回合开始回调
function FightDemoLogic:onNewRound()
    self.fight_ui_layer_control:increaseRoundCount()
end

--查询战斗是否已结束
function FightDemoLogic:isFightFinished()
    return self.is_fight_finished
end

--跳过战斗
function FightDemoLogic:skipFight()
    self.fightPlayer:stopFight()
end

--战斗是否已开始
function FightDemoLogic:isFightStarted()
    return self.is_fight_started
end

--战斗进度更新
function FightDemoLogic:onPKProcessChange()
    self.fight_ui_layer_control:updatePKProcess()
end

function FightDemoLogic:startFight(root_layer,fightResult)
    self.fightResult = fightResult
    self.fightPlayer = FightPlayer:New()

    --战斗元素的根layer
    self.root_layer = root_layer
    
    --添加背景层
    local bg_layer = CCLayer:create()
    local backgroundId = 1
    if fightResult and fightResult.backgroundId then backgroundId = fightResult.backgroundId end
    local bg = CreateCCSprite(ResourcesManager.getFightBg(backgroundId))
    bg:setAnchorPoint(ccp(0,0))
    bg:setPosition(0,0)
    bg_layer:addChild(bg)
    root_layer:addChild(bg_layer,1)

    if fightResult and not fightResult.isFightInNormalScene then--非普通副本战斗，不显示动态背景
    --添加背景层动画
    --左
        local BG_ANIM_DURATION = 1.3
        local FRAME_COUNT = 20
        local frame_time = BG_ANIM_DURATION/FRAME_COUNT
        
        
        local cache = CCSpriteFrameCache:sharedSpriteFrameCache()
        cache:addSpriteFramesWithFile("res/fight_bg/fight_bg.plist", "res/fight_bg/fight_bg.png")
        local animFrames = CCArray:createWithCapacity(FRAME_COUNT)
        for i=0,FRAME_COUNT-1 do 
            local framePath = string.format("fight_bg/"..backgroundId.."/%02d.png", i)
            local frame = cache:spriteFrameByName(framePath)
            animFrames:addObject(frame)
        end
        animation_left = CCAnimation:createWithSpriteFrames(animFrames, frame_time)
        
        action_left = CCRepeatForever:create(CCAnimate:create(animation_left))
        sprite_left = CreateBlankCCSprite()
        sprite_left:setScale(2)
        sprite_left:setAnchorPoint(ccp(0,1))
        sprite_left:setPosition(0,winSize.height)
        bg_layer:addChild(sprite_left)
        sprite_left:runAction(action_left)
        
        --右
        animFrames = CCArray:createWithCapacity(FRAME_COUNT)
        for i=0,FRAME_COUNT-1 do 
            local framePath = string.format("fight_bg/"..backgroundId.."/%02d.png", i)
            local frame = cache:spriteFrameByName(framePath)
            animFrames:addObject(frame)
        end
        animation_right = CCAnimation:createWithSpriteFrames(animFrames, frame_time)
        
        action_right = CCRepeatForever:create(CCAnimate:create(animation_right))
        sprite_right = CreateBlankCCSprite()
        sprite_right:setScale(2)
        sprite_right:setAnchorPoint(ccp(1,1))
        sprite_right:setPosition(winSize.width,winSize.height)
        bg_layer:addChild(sprite_right)
        sprite_right:setFlipX(true)
        sprite_right:runAction(action_right)
    
    end

    --初始战斗特效播放器
    self.fightPlayer:init(self,FightReport.parseFightReport(fightResult and fightResult.reportData))
    self.fightPlayer:setOnFinishCallback(function(isSkip) self:onFightFinished(isSkip) end)
    self.fightPlayer:setOnNewRoundCallback(function() self:onNewRound() end)

    --添加ui层
    local fight_ui_layer_control = FightUILayer:New()
    local fight_ui_layer_panel = fight_ui_layer_control:Create({fightLogic=self,fightResult=DeepCopy(fightResult)})
    local ex_layer = fight_ui_layer_panel.layer --除战斗Layer
    fight_ui_layer_control:Show()
    self.fight_ui_layer_control = fight_ui_layer_control
    self.ex_layer = ex_layer
    root_layer:addChild(ex_layer,4)
    
    --播放战斗背景音乐
    FightBGMusic()
    
    --开始战斗播放
    -- fight_ui_layer_control:ShowFightStartAnim(function() 
    --         self.fightPlayer:startFight()
    --     end)
    self.fightPlayer:showCards(function ()
        fight_ui_layer_control:ShowFightStartAnim(function() 
            self.fightPlayer:startFight()
        end)
    end)
    
    --置标识位，战斗已开始
    self.is_fight_started = true
end

--切白进入战斗
function FightDemoLogic:goToFightWithWhiteScreen(fightResult)
    local scene = CCDirector:sharedDirector():getRunningScene()
    --切白
    local white = CCLayerColor:create(ccc4(59,13,7,255))
    white:setContentSize(CCSize(winSize.width,winSize.height))
    --屏蔽所有事件
    white:registerScriptTouchHandler(function(e,x,y) return true end,false,-1024,true)
    white:setTouchEnabled(true)
    
    scene:addChild(white)
    
    local white_time = 1.2
    scene:runAction(CCScaleTo:create(white_time,1.2))
    ActionCallback(white,CCFadeIn:create(white_time),{
        time = white_time,
        onComplete = function()
            self:startFight(self.root_layer,fightResult)
            scene:setScale(1)
            white:setTouchEnabled(false)
            white:removeFromParentAndCleanup(true)  
        end
    })
end



--战斗画面入口
function FightDemoLogic:init(root_layer,fightResult)
    --进入战斗的音效
    SoundEffect.playSoundEffect("fight_go_in")
    self.root_layer = root_layer
    self:goToFightWithWhiteScreen(fightResult)
end

function TestFight()
    local scene = CCScene:create()
    local root_layer = CCLayer:create()
    scene:addChild(root_layer)
    RunWithScene(scene)
    local fightLogic = FightDemoLogic:New()
    --进入战斗的音效
    SoundEffect.playSoundEffect("fight_go_in")
    fightLogic.root_layer = root_layer
    fightLogic:startFight(root_layer,fightResult)
end

