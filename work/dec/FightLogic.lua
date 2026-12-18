--战斗逻辑控制
--looming

require("SoundEffect")
require("FightUILayer")
require("FightPlayer")
require("FightReport")

local winSize = DirectorGetWinSize()
FightLogic = {}

function FightLogic:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--播放速度增加
function FightLogic:setSpeed(speed)
    if speed~=Config.SPEED1 and speed~=Config.SPEED2 and speed~=Config.SPEED3 then
        speed = Config.SPEED1
    end
    self.speed = speed
    
    --将速率等级，转换为实际播放速度
    local function getRealSpeedRate(speed)
        if speed == Config.SPEED3 then
            return Config.fight_speed_2_rate
        elseif speed == Config.SPEED2 then
            return Config.fight_speed_1_rate
        else
            return Config.fight_speed_0_rate
        end
    end
    self.fightPlayer:setSpeed(getRealSpeedRate(self.speed)) 
end

--获取播放速度
function FightLogic:getSpeed()
    return self.speed or Config.SPEED1
end

--获取攻击方的总血量
function FightLogic:getAtkTotalHp()
    local l_c = 0
    for k,v in pairs(self.fightPlayer:getAtkCardsList()) do 
        if v.hp>0 then
            l_c = l_c +1
        end
    end
    return l_c
end

--获取防守方的总血量
function FightLogic:getDefTotalHp()
    local r_c = 0
    for k,v in pairs(self.fightPlayer:getDefCardsList()) do 
        if v.hp>0 then
            r_c = r_c +1
        end
    end
    return r_c
end


--战斗结束回调
function FightLogic:onFightFinished(isSkip)
    self.is_fight_finished = true
    
    if isSkip then
        self.fight_ui_layer_control:ShowFightResultPanel()--显示战斗结算页面
    else
        --显示战斗结果动画
        self.fight_ui_layer_control:ShowFightResultAnim(
            function()
                self.fight_ui_layer_control:ShowFightResultPanel()
            end
        )
    end
end

--新一回合开始回调
function FightLogic:onNewRound()
    self.fight_ui_layer_control:increaseRoundCount()
end

--查询战斗是否已结束
function FightLogic:isFightFinished()
    return self.is_fight_finished
end

--跳过战斗
function FightLogic:skipFight()
    self.fightPlayer:stopFight()
end

--战斗是否已开始
function FightLogic:isFightStarted()
    return self.is_fight_started
end

--战斗进度更新
function FightLogic:onPKProcessChange()
    self.fight_ui_layer_control:updatePKProcess()
end

function FightLogic:startFight(root_layer,fightResult)
	cclog("fightResul------//")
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
			cclog("frame------------------//.."..framePath)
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

    local tfp = FightReport.getsTheFirstParty(fightResult and fightResult.reportData) --先手方
    
    --初始战斗特效播放器
    self.fightPlayer:init(self,FightReport.parseFightReport(fightResult and fightResult.reportData))
    self.fightPlayer:setOnFinishCallback(function(isSkip) self:onFightFinished(isSkip) end)
    self.fightPlayer:setOnNewRoundCallback(function() self:onNewRound() end)
	self.fightPlayer:setOnRefreshHpCallback(function() self:onPKProcessChange() end)

    --添加ui层
    local fight_ui_layer_control = FightUILayer:New()
    local fight_ui_layer_panel = fight_ui_layer_control:Create({fightLogic=self,fightResult=DeepCopy(fightResult),first = tfp})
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
function FightLogic:goToFightWithWhiteScreen(fightResult)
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
function FightLogic:init(root_layer,fightResult)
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
    local fightLogic = FightLogic:New()
    --进入战斗的音效
    SoundEffect.playSoundEffect("fight_go_in")
    fightLogic.root_layer = root_layer
    fightLogic:startFight(root_layer,fightResult)
end

