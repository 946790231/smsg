--战斗逻辑控制
--looming

require("SoundEffect")
require("DevilFightUILayer")
require("FightPlayer")
require("FightReport")

local winSize = DirectorGetWinSize()
DevilFightLogic = {}

function DevilFightLogic:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--播放速度增加
function DevilFightLogic:setSpeed(speed)
    if speed~=1 and speed~=Config.fight_speed_1_rate and speed~=Config.fight_speed_2_rate then
        speed = 1
    end
    self.speed = speed
    self.fightPlayer:setSpeed(self.speed) 
end

--获取播放速度
function DevilFightLogic:getSpeed()
    return self.speed or 1
end


--获取攻击方的当前总血量
function DevilFightLogic:getAtkTotalHp()
    local atk_total_hp = 0
    for k,v in pairs(self.fightPlayer:getAtkCardsList()) do 
        if v.hp>0 then
            atk_total_hp = v.hp +atk_total_hp
        end
    end
    return atk_total_hp
end

--获取防守方的当前总血量
function DevilFightLogic:getDefTotalHp()
    local def_total_hp = 0
    for k,v in pairs(self.fightPlayer:getDefCardsList()) do 
        if v.hp>0 then
            def_total_hp = def_total_hp +v.hp
        end
    end
    return def_total_hp
end


--获取攻击方的最大总血量
function DevilFightLogic:getBossAtkTotalMaxHp()
    local atk_total_hp = 0
    for k,v in pairs(self.fightPlayer:getAtkCardsList()) do 
        if v.max_hp>0 then
            atk_total_hp = v.max_hp +atk_total_hp
        end
    end
    return atk_total_hp
end

--获取防守方的最大总血量
function DevilFightLogic:getBossDefTotalMaxHp()
    local def_total_hp = 0
    for k,v in pairs(self.fightPlayer:getDefCardsList()) do 
        if v.max_hp>0 then
            def_total_hp = def_total_hp +v.max_hp
        end
    end
    return def_total_hp
end


--战斗结束回调
function DevilFightLogic:onFightFinished()
    self.is_fight_finished = false
	--如果战报列表全部已打，则跳结果页面，并选择自己的结果页
	self.fightResult = nil
	if self.fightResultList then
		local currentItem
		for i=1,#self.fightResultList do
			if i == self.resultIndex then
				currentItem = self.fightResultList[i]
			end
		end
		
		if currentItem then
			currentItem.status = -1
		end
		for k,v in pairs(self.fightResultList) do
			if v.status == 0 then
				self.fightResult = v.fightresult 
				self.resultIndex = k
				v.status = 1
				break
			end
		end
	end
	if self.fightResult and self.fightResult.reportData then
        --播放后续战报前，清除上一次战斗界面上的元素
		self.fight_ui_layer_control:Release()
		self.fight_ui_layer_control = nil
        
        --清除背景
        self.bg_layer:removeFromParentAndCleanup(true)
        self.bg_layer = nil
        
        --重置战斗播放器
        self.fightPlayer:reset()
        self.fightPlayer = nil
        
		self:goToFightWithWhiteScreen(self.fightResult)
	else
		self.is_fight_finished = true
		--显示战斗结果动画
		self.fight_ui_layer_control:ShowFightResultAnim(
			function()
				self.fight_ui_layer_control:ShowFightResultPanel()
			end
		)
	end
	
end

--新一回合开始回调
function DevilFightLogic:onNewRound()
    self.fight_ui_layer_control:increaseRoundCount()
end

--更新总血条回调
function DevilFightLogic:onRefreshHp()
	self.fight_ui_layer_control:updatePKProcess()
end

--查询战斗是否已结束
function DevilFightLogic:isFightFinished()
    return self.is_fight_finished
end

--跳过战斗
function DevilFightLogic:skipFight()
    self.fightPlayer:stopFight()
end

--战斗是否已开始
function DevilFightLogic:isFightStarted()
    return self.is_fight_started
end

--战斗进度更新
function DevilFightLogic:onPKProcessChange()
    self.fight_ui_layer_control:updatePKProcess()
end

function DevilFightLogic:startFight(root_layer,fightResult)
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
    -- self.root_layer:addChild(bg_layer,1)
    root_layer:addChild(bg_layer,1)
    self.bg_layer = bg_layer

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
    local tfp = FightReport.getsTheFirstParty(fightResult and fightResult.reportData) --先手方

    --初始战斗特效播放器
    self.fightPlayer:init(self,FightReport.parseFightReport(fightResult and fightResult.reportData),true)
    self.fightPlayer:setOnFinishCallback(function() self:onFightFinished() end)
    self.fightPlayer:setOnNewRoundCallback(function() self:onNewRound() end)
	self.fightPlayer:setOnRefreshHpCallback(function() self:onRefreshHp() end)

    --添加ui层
    local fight_ui_layer_control = DevilFightUILayer:New()
    local fight_ui_layer_panel = fight_ui_layer_control:Create({fightLogic=self,bossResultList=DeepCopy(self.bossResult),fightIndex = self.resultIndex,first = tfp})
    local ex_layer = fight_ui_layer_panel.layer --除战斗Layer
    fight_ui_layer_control:Show()
    self.fight_ui_layer_control = fight_ui_layer_control
    self.ex_layer = ex_layer
    self.root_layer:addChild(ex_layer,4)
    local action_delay = 1
	local function _runAction(sprite)
		sprite:setOpacity(0)
        local action = CCSpawn:createWithTwoActions(CCFadeIn:create(0.3),CCOrbitCamera:create(0.3,1,0,0,360,0,0))
        action = CCSequence:createWithTwoActions(CCDelayTime:create(action_delay),action)
		local action_sq = CCSequence:createWithTwoActions(action,CCCallFunc:create(function()  end))
        sprite:runAction(action)
		
        action_delay = action_delay + 0.3
    end

	self.defList = self.fightPlayer:getDefCardsList()
	for k,v in pairs(self.defList) do--攻方将领信息
		_runAction(v.hero)
	end
	
    --播放战斗背景音乐
    FightBGMusic()
    self.atkList = self.fightPlayer:getAtkCardsList()
	for k,v in pairs(self.atkList) do--攻方将领信息
		_runAction(v.hero)
	end

	
	PerformWithDelay(nil,action_delay,function()--开始战斗播放
    fight_ui_layer_control:ShowFightStartAnim(function() 
            self.fightPlayer:startFight()
        end)
    --置标识位，战斗已开始
    self.is_fight_started = true end)
end

--切白进入战斗
function DevilFightLogic:goToFightWithWhiteScreen(fightResult)
    local scene = CCDirector:sharedDirector():getRunningScene()
    --切白
    local white = CCLayerColor:create(ccc4(59,13,7,255))
    white:setContentSize(CCSize(winSize.width,winSize.height))
    --屏蔽所有事件
    white:registerScriptTouchHandler(function(e,x,y) return true end,false,-1024,true)
    white:setTouchEnabled(true)
    
    scene:addChild(white)
    
    local white_time = 0.8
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
function DevilFightLogic:init(root_layer,bossResultList)
    --进入战斗的音效
    if not bossResultList then return end 
    SoundEffect.playSoundEffect("fight_go_in")
    self.root_layer = root_layer
	self.bossResult = bossResultList
	self.fightResultList = bossResultList.fightResultList
	for k,v in pairs(self.fightResultList) do
		if v.status == 1 then
			self.fightResult = v.fightresult 
			self.resultIndex = k
			break
		end
	end
    self:goToFightWithWhiteScreen(self.fightResult)
end

function TestFight()
    local scene = CCScene:create()
    local root_layer = CCLayer:create()
    scene:addChild(root_layer)
    RunWithScene(scene)
    local fightLogic = DevilFightLogic:New()
    --进入战斗的音效
    SoundEffect.playSoundEffect("fight_go_in")
    fightLogic.root_layer = root_layer
    fightLogic:startFight(root_layer,self.fightResult)
end

