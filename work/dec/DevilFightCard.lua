--封魔战斗卡牌
--Erica

require("CardManager")
require("ActionSprite")
require("ActionTableManager")

local winSize = DirectorGetWinSize()

--战阵中的位置
local fight_pos
local function getCardPos(pos)
    if not fight_pos then
        fight_pos ={}
        for k,v in pairs(DevilFightConfig.fight_pos_raw) do
            local x = v.x
            local y = v.y 
            fight_pos[k] ={x=winSize.width/2+x,y=winSize.height/2+y} 
        end
    end

    local t = fight_pos[pos] 
    if not t then cclog("getPos is nil pos"..pos) end
    local x = t.x 
    local y = t.y
    return x,y
end

DevilFightCard = {
fightPlayer,
}
function DevilFightCard:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--从左上角算
--阵营	    1	86,	111
--生命栏	2	64,	18
--士气栏	3	64,	19
--等级文本	4	15,	13
--人物图片	5	52,	76
--卡套	6	无	无

--阵营
--local function GetCardBgVia

--加载小卡元素布局
local fight_card_item_offset
local function getFightCardItemOffset(name)
    if not fight_card_item_offset then
		local small_card = CreateCCSprite("card/small/1.png")
		local small_card_c = small_card:getContentSize()
        fight_card_item_offset = {w_mid=small_card_c.width/2,h_mid=small_card_c.height/2}
        require("FightCardUI")
        local spriteList,txtList = FightCardUIPanelData()
        for k,v in ipairs(spriteList) do
            fight_card_item_offset[v.name] = v.offset
        end
        for k,v in ipairs(txtList) do
            fight_card_item_offset[v.name] = v.offset
        end
    end
    local t = fight_card_item_offset[name] or {x=0,y=0}
    local x = fight_card_item_offset.w_mid+t.x
    local y = fight_card_item_offset.h_mid+t.y
    return x,y
end

function DevilFightCard:Init(fightPlayer,info)
    self.fightPlayer = fightPlayer
    
    self.systemHeroId = info.systemHeroId   --系统武将id
    self.heroName = info.heroName           --武将名称
    self.level = info.level                 --武将等级
    self.imgId = info.imgId                 --武将图标ID
    self.bf = info.bf                       --兵符
    self.max_hp = info.max_hp               --最大血量
    self.hp = info.hp                       --血量
    self.morale = info.morale               --士气
    self.skill = info.skill                 --主动技能
    self.pos = info.pos                     --站位
	self.round = 0
    self.atk_type = info.atk_type           --攻击类型
    self.monster_type = info.monster_type   --怪物类型

    
    self.isDef = string.sub(self.pos,1,1)=="d"
    
	local hero_data = DataManager.getHeroBySystemHeroId(self.systemHeroId) 
    if not hero_data then cclog("not hero_data "..self.systemHeroId) end
    self.nation = hero_data.nation --DataManager.getHeroBySystemHeroId
    self.sex = hero_data.sex --1男0女
    self.isMan = hero_data.isMan
    self.career = hero_data.career
    self.is_doctor = self.career == 4
   
   
    
    --卡牌
    local color = (hero_data.color or 0)
     local card = CreateBlankCCSprite() 
    
    --卡牌阴影
	if self.pos == "d5" then
		local animSprite,animAction = ActionHelper.createFrameAnim("boss_bottom")
		animSprite:runAction(animAction)
		local bottom_x,bottom_y = getFightCardItemOffset("card")
		animSprite:setPosition(0,-25)
		card:addChild(animSprite)
		card.animSprite = animSprite
		if not card.boss_part_animSprite then
			local boss_part_animSprite,boss_part_animAction = ActionHelper.createFrameAnim("boss_part")
			boss_part_animSprite:runAction(boss_part_animAction)
			boss_part_animSprite:setPosition(0,250)
			card:addChild(boss_part_animSprite)
			card.boss_part_animSprite = boss_part_animSprite
			card.boss_part_animSprite:setVisible(false)
		end
	end
    local card_shadow = CreateCCSprite("card/small/card_shadow.png")
    local card_shadow_x,card_shadow_y = getCardPos(self.pos)
    card_shadow:setPosition(card_shadow_x+4,card_shadow_y-6)
    
    --英雄图片
    local hero = CreateCCSprite(ResourcesManager.getHero(hero_data.cardId))
    hero:setScale(DevilFightConfig.get_scale_by_pos(self.pos,1))
    
    
    --血量进度条
    local pg_blood = CCProgressTimer:create(CreateCCSprite("card/small/card_shadow.png"))
	pg_blood:setType(kCCProgressTimerTypeBar)
	pg_blood:setPosition(getFightCardItemOffset("pg_blood"))
    pg_blood:setMidpoint(ccp(0,1)) 
    pg_blood:setPercentage(0)
    pg_blood:setBarChangeRate(ccp(0,1))
    self.blood_sprite = pg_blood
	pg_blood:setVisible(false)
    card:addChild(pg_blood)
    
    
    --怒气进度条
    local pg_morale = CCProgressTimer:create(CreateCCSprite("card/small/morale_fg.png"))
	pg_morale:setType(kCCProgressTimerTypeRadial)
	pg_morale:setPosition(getFightCardItemOffset("morale_fg"))
	pg_morale:setPercentage(0)
    self.morale_sprite = pg_morale
	pg_morale:setVisible(false)
    card:addChild(pg_morale,3) 
    
    --在战斗系统中位置
    card:setPosition(getCardPos(self.pos))
        
    local x,y = DevilFightConfig.getHeroPos(self.pos,hero_data.cardId)
    hero:setPosition(x,y)
    
    --buff框
    local buff_frame = CreateBlankCCSprite()
    --buff_frame = CreateCCSprite("card/small/card_shadow.png")
    buff_frame:setAnchorPoint(ccp(0.5,0.5))
    buff_frame:setPosition(x,y)

    self.x = x
    self.y = y
    self.hero_data = hero_data    
    self.card = card
    self.card_shadow = card_shadow
    self.hero = hero
    self.buff_frame = buff_frame
	self.card_shadow:setVisible(false)
    self.my_buff = {}
end

--闪避
function DevilFightCard:miss()
    local actionSpriteList = {}
    --闪避时武将闪烁及位置
    local miss_action_sprite
    if self.y>winSize.height/2 then
        miss_action_sprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Up_Miss")
    else
        miss_action_sprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Down_Miss")
    end
    table.insert(actionSpriteList,miss_action_sprite)
    
    --miss文字
    local actionSprite = ActionSprite:New()
    actionSprite:Init(self.fightPlayer,nil,10011)

    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    
    local sprite = actionSprite:getSprite()
    
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)
    
    --清理buff
    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)
    table.insert(actionSpriteList,actionSprite)
    
    return actionSpriteList
end

--暴击
function DevilFightCard:crit()
    local actionSpriteList = {}
    
    local actionSprite = ActionSprite:New()
	
    if self.is_doctor then
		actionSprite:Init(self.fightPlayer,nil,10013)
	else
		actionSprite:Init(self.fightPlayer,nil,10003)
    end
    
    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_of_card_in_perspective_scene(self.pos))
    
    local sprite = actionSprite:getSprite()
    if self.isDef and actionSprite:isFlipY() then
        sprite:setFlipY(true)
    end
    
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)

    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)--清理buff

    table.insert(actionSpriteList,actionSprite)
    return actionSpriteList
end

--格挡
function FightCard:block()
    local actionSpriteList = {}
    
    local actionSprite = ActionSprite:New()
    actionSprite:Init(self.fightPlayer,nil,10004)--写死
    
    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_of_card_in_perspective_scene(self.pos))
    
    local sprite = actionSprite:getSprite()
    if self.isDef and actionSprite:isFlipY() then
        sprite:setFlipY(true)
    end
            
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)

    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)--清理buff

    table.insert(actionSpriteList,actionSprite)
    return actionSpriteList
end


--effect_num  攻击特效中，显示伤害值。此值用于界面显示，可能比剩于血量多
function DevilFightCard:updateHp(effect_num,hp) 
    --判断是否是秒杀
    if self.hp == self.max_hp and hp <=0 then
        self.is_second_killed = true
    else
        self.is_second_killed = false
    end

    --cclog("FightCard:updateHp effect_num="..effect_num.."  hp="..hp.."   maxHp"..self.max_hp)
    local is_add_hp = effect_num > 0
    self.hp = hp
    local actionSpriteList = {}
    
    --血量条变化
    local blood_to = CCProgressTo:create(0.1, 100-self.hp/self.max_hp*100)

    local actionSprite = ActionSprite:New()
    local config = {}
    config.delay = 0
    config.duration = 0.1
    config.duration_consume = 0
    config.speed = 1
    actionSprite:InitWithAction(self.fightPlayer,self.blood_sprite,blood_to,config)
    table.insert(actionSpriteList,actionSprite)
    
    
    --飘血量变化数字
    local hp_txt_actionSprite = ActionSprite:New()
    local hp_txt
    if is_add_hp then--如果是掉血，还需有后退动画
        hp_txt = CCLabelAtlas:create("+"..effect_num,"fight/font/num_green.png",30,38,43)
    else
        hp_txt = CCLabelAtlas:create(effect_num,"fight/font/num_red.png",30,38,43)
    end
    
    local contentSize = self.buff_frame:getContentSize()
    hp_txt:setPosition(contentSize.width/2,contentSize.height/2)
    hp_txt:setAnchorPoint(ccp(0.5,0.5))
    self.buff_frame:addChild(hp_txt,2)
    
    hp_txt:setVisible(false)
    
    local hp_txt_actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,hp_txt,"Blood_Num_Flash")
    hp_txt_actionSprite:setOnStartCallback(function() hp_txt:setVisible(true) end)
    hp_txt_actionSprite:setOnFinishedCallback(function() hp_txt:removeFromParentAndCleanup(true) end)--清理buff
    table.insert(actionSpriteList,hp_txt_actionSprite)

    if not is_add_hp then--如果是掉血，还需有受击晃动动画
        local fore_back_actionSprite 
        if self.y>winSize.height/2 then
            fore_back_actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Up_Blood_Drop_Move")
        else
            fore_back_actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Down_Blood_Drop_Move")
        end

        fore_back_actionSprite:setOnStartCallback(function() self.hero:setColor(ccc3(128,0,0))  end)
        fore_back_actionSprite:setOnFinishedCallback(function() self.hero:setColor(ccc3(255,255,255))  end)
        table.insert(actionSpriteList,fore_back_actionSprite)
    end 
    
    return actionSpriteList
end

--检测是否死亡，并播放死亡动画
function DevilFightCard:checkDead()
    if self.hp<=0 then--血量为零，表示死亡
        return self:onDead()
    end
    return {}
end

--战死
function DevilFightCard:onDead()
    local actionSpriteList = {}
    local deadDelay = 0
    if self.is_second_killed then--如果是被秒杀了
        local actionSprite = ActionSprite:New()
        actionSprite:Init(self.fightPlayer,nil,10008)--写死
        
        --在透视场景中，根据透视调整 y轴坐标偏移
        actionSprite:scaleOffsetY(DevilFightConfig.get_scale_of_card_in_perspective_scene(self.pos))
        
        local sprite = actionSprite:getSprite()
        if self.isDef and actionSprite:isFlipY() then
            sprite:setFlipY(true)
        end
                
        local contentSize = self.buff_frame:getContentSize()
        sprite:setPosition(contentSize.width/2,contentSize.height/2)
        self.buff_frame:addChild(sprite)

        actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)--清理buff
        
        deadDelay = actionSprite:getDurationConsume()
        table.insert(actionSpriteList,actionSprite)
    end

    local blink_time = 0.5
    local blink = CCBlink:create(blink_time,2)
    local arr = CCArray:create()
    arr:addObject(CCCallFunc:create(function() 
        if self.isMan then
            SoundEffect.playSoundEffect(string.format("man_die_%02d", math.random(3)))
        else
            SoundEffect.playSoundEffect(string.format("woman_die_%02d", math.random(3)))
        end    
    end))
    arr:addObject(blink)
    arr:addObject(CCCallFunc:create(function() self.hero:setVisible(false) self.card:setVisible(false) self.card_shadow:setVisible(false) self.buff_frame:setVisible(false) end))
    
    local config = {}
    config.delay = deadDelay--秒杀动画，与死亡动画串行播放
    config.duration = 5.0
    config.duration_consume = 0.6
    config.speed = 1
    
    local actionSprite = ActionSprite:New()
    actionSprite:InitWithAction(self.fightPlayer,self.hero,CCSequence:create(arr),config)
    actionSprite:setOnFinishedCallback(function() 
        --移除所有buff
        if self.my_buff then
            for k,v in pairs(self.my_buff) do
                v:removeFromParentAndCleanup(true)
                self.my_buff[k] = nil
            end
        end    
    end)
    table.insert(actionSpriteList,actionSprite)
    return actionSpriteList
end

--震屏
function DevilFightCard.ShakeWholeScreen(fightLogic,delay)
    local arr = CCArray:create()
    if delay and delay>0 then
        local delay = CCDelayTime:create(delay)
        arr:addObject(delay)
    end
    local _n = 3
    for i=1,_n do
        local s_up = CCScaleTo:create(0.05,1.2)
        local s_down = CCScaleTo:create(0.05,1)
        arr:addObject(s_up)
        arr:addObject(s_down)
    end
    
   local sq  = CCSequence:create(arr)
    ActionCallback(fightLogic.root_layer,sq,{
        time = 0.1*_n,
        onComplete = function()
            
        end
    })
end

--增加士气
function DevilFightCard:UpdateMorale(morale,isNewRound)
	local actionSpriteList = {}
	if isNewRound then
		self.round = self.round +1
		if self.pos == "d5" then
			DevilFightCard.ShakeWholeScreen(self.fightPlayer)  --震屏
			local animSprite,animAction = ActionHelper.createFrameAnim("boss_bomb")
			animSprite:runAction(animAction)
			local bottom_x,bottom_y = getFightCardItemOffset("card")
			animSprite:setPosition(0,-20)
			self.card:addChild(animSprite)
			if self.round <=3 then
				local action  = ActionHelper.createScaleAction(0.7+(self.round-1)*0.08,0.1)
				self.hero:runAction(action)
				self:PositionReplaceY(self.round)
			else
				local action  = ActionHelper.createScaleAction(0.7+2*0.08,0.1)
				self.hero:runAction(action)
				if self.round == 4 then
					self.hero:runAction(self:heroTingle())		
					self.card.boss_part_animSprite:setVisible(true)
				end
			end
			
		end
	elseif self.round >= 6 then
		if self.card.boss_part_animSprite then
			self.card.boss_part_animSprite:setVisible(false)
			self.card.boss_part_animSprite = nil
			self.card:runAction(CCMoveBy:create(1, ccp(0, 4*(self.round-1))))
			local arr = CCArray:create()
			arr:addObject(CCDelayTime:create(1.5))
			arr:addObject(CCMoveBy:create(0.01, ccp(0, 2*(self.round-1))))
			self.card.animSprite:runAction(CCSequence:create(arr))
		end
	end
	
	if self.morale==morale then return end
    local action = CCProgressFromTo:create(0.3,self.morale,morale)
    self.morale = morale
    if self.morale >= 100 then--士气槽发光
        if not self.light_sprite then
            local animation = CCAnimation:create()
            animation:addSpriteFrameWithFileName("card/small/morale_light1.png")
            animation:addSpriteFrameWithFileName("card/small/morale_light2.png")
            animation:setDelayPerUnit(0.08)
            local light_action = CCRepeatForever:create(CCAnimate:create(animation))
            local light_sprite = CreateBlankCCSprite()
            light_sprite:setAnchorPoint(ccp(0.5,0.5))
            local contentSize = self.morale_sprite:getContentSize()
            light_sprite:setPosition(contentSize.width/2,contentSize.height/2)
            
            self.morale_sprite:addChild(light_sprite)
            light_action:retain()
            light_sprite:retain()
            
            action = CCSequence:createWithTwoActions(action,CCCallFunc:create(function() 
                light_sprite:runAction(light_action) 
                light_sprite:release() 
                light_action:release() 
            end))
            
            self.light_sprite = light_sprite
        end
    else--去除士气槽发光
        if self.light_sprite then
            action = CCSequence:createWithTwoActions(action,CCCallFunc:create(function() 
                if self.morale < 100 then
                    if self.light_sprite then 
                        self.light_sprite:removeFromParentAndCleanup(true)  
                    end 
                end
                self.light_sprite = nil 
            end))
            
        end
    end
    
    local actionSprite = ActionSprite:New()
    local config = {}
    config.delay = 0
    config.duration = 0.5
    config.duration_consume = 0
    config.speed = 1
    actionSprite:InitWithAction(self.fightPlayer,self.morale_sprite,action,config)
    
    return actionSprite
end 



--武将形象晃动
function DevilFightCard:heroShake()
    local actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Normal_Attack_Jump")   
--    actionSprite:setOnStartCallback(function() self.hero:setAnchorPoint(ccp(0.5,0.4)) end)
--    actionSprite:setOnFinishedCallback(function() self.hero:setAnchorPoint(ccp(0.5,0.5)) end)
    return actionSprite
end

--医都攻击跳动
function DevilFightCard:heroDoctorShake()
    local actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Doctor_Normal_Attack_Jump")   
    actionSprite:setOnStartCallback(function() self.hero:setAnchorPoint(ccp(0.5,0.4)) end)
    actionSprite:setOnFinishedCallback(function() self.hero:setAnchorPoint(ccp(0.5,0.5)) end)
    return actionSprite
end

--武将挥刀的动画
function DevilFightCard:swayingSword()
    local actionSprite = ActionSprite:New()
    if self.isDef then
        actionSprite:Init(self.fightPlayer,nil,10007)--写死,守方挥刀
    else
        actionSprite:Init(self.fightPlayer,nil,10006)--写死，攻方挥刀
    end
    local sprite = actionSprite:getSprite()
    
    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)

    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)--清理buff
    return actionSprite
end


--普通攻击
function DevilFightCard:normalAttack()
    local actionSpriteList = {}
    

   if self.is_doctor then --医者普通攻击
        --武将形象晃动
        table.insert(actionSpriteList,self:heroDoctorShake())
    else
        --武将形象晃动
        table.insert(actionSpriteList,self:heroShake())
        --显示挥刀的动画
        table.insert(actionSpriteList,self:swayingSword())
    end

    return actionSpriteList
end


--集气
function DevilFightCard:heroBuildup()
    local actionSprite = ActionSprite:New()
    actionSprite:Init(self.fightPlayer,nil,10014)
    
    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    
    local sprite = actionSprite:getSprite()
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    
    self.buff_frame:addChild(sprite)
    
    
    actionSprite:setOnStartCallback(function() self.hero.reorderToTop() end)
    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) self.hero.reorderToOriginal() end)--清理buff
    return actionSprite
end

--配合集气物效，武将缩小放大
function DevilFightCard:heroScaleLargeAndSmall()
    local action_table = ActionTableManager.getActionTable("FightCard_Hero_Scale_Big_Small")
    action_table.config.scale = action_table.config.scale * DevilFightConfig.get_scale_by_pos(self.pos)
    local actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Scale_Big_Small",action_table)
    actionSprite:setOnFinishedCallback(function() self:ScaleReset() end)--清理buff
    return actionSprite
end

--震屏
function DevilFightCard:shakeScreen()

    local actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.fightPlayer.root_layer,"Shake_Screen")
    return actionSprite
end

--技能攻击--集气 震屏
function DevilFightCard:skillAttack(act)
    local actionSpriteList = {}
    --集气
    table.insert(actionSpriteList,self:heroBuildup())
    
    --配合集气物效，武将缩小放大
    table.insert(actionSpriteList,self:heroScaleLargeAndSmall())

    --震屏
    if self.hero_data.heroStar >= 4 then
        table.insert(actionSpriteList,self:shakeScreen())
    end

    return actionSpriteList
end

--攻击
function DevilFightCard:attack(act)
    local actionSpriteList = {}
    if act.atk_is_giddiness then--如果眩晕
        cclog("atk_is_giddiness")
    else
        --正常攻击
        if act.atk_is_normal_atk then
            local list = self:normalAttack()
            for i=1,#list do
                table.insert(actionSpriteList,list[i])
            end
        else
            local list = self:skillAttack(act)
            for i=1,#list do
                table.insert(actionSpriteList,list[i])
            end
        end
    end
    return actionSpriteList
end

--反击
function DevilFightCard:counterattack()
    local actionSpriteList = {}
    --普通攻击动画
    local list = self:normalAttack()
    for i=1,#list do
        list[i]:addDelay(1)
        table.insert(actionSpriteList,list[i])
    end
    
    --反击飘字
    local actionSprite = ActionSprite:New()
    actionSprite:Init(self.fightPlayer,nil,10012)

    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    
    local sprite = actionSprite:getSprite()
    
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)
    
    --清理buff
    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)
    table.insert(actionSpriteList,actionSprite)

    
    return actionSpriteList
end

--受反击
function DevilFightCard:beCounterattacked(hp_droped,hp)
    --普通受击
    --掉血
    return self:beNormalAattacked(),self:updateHp(-hp_droped,hp)
end

--普通受击
function DevilFightCard:beNormalAattacked()
    local actionSpriteList = {}
    
    local actionSprite = ActionSprite:New()
    if self.isDef then 
        actionSprite:Init(self.fightPlayer,nil,10001)--写死，普通受击特效
    else
        actionSprite:Init(self.fightPlayer,nil,10000)--攻击方的普通受击动画水平翻转
    end
    
    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    local sprite = actionSprite:getSprite()
    
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)
    
    --清理buff
    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)
    
    table.insert(actionSpriteList,actionSprite)
    
    return actionSpriteList
end

--被单体攻击
function DevilFightCard:beAattackedSingle(act)
    local actionSpriteList = {}
    
    local actionSprite = ActionSprite:New()
    actionSprite:Init(self.fightPlayer,nil,act.atk_effect_res_id)
    
    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    
    local sprite = actionSprite:getSprite()
    
--    --我方受普通攻击时，特效反转
--    if act.atk_effect_res_id == 10001 and not self.isDef then
--        sprite:setFlipX(true)
--    end
    
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)
    
    --清理buff
    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)
    
    table.insert(actionSpriteList,actionSprite)
    
    return actionSpriteList
end

--被群体攻击
function DevilFightCard:beAattackedGroup(act)
    local actionSpriteList = {}
    
    local actionSprite = ActionSprite:New()
    actionSprite:Init(self.fightPlayer,nil,act.atk_effect_res_id)
    
    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    
    local sprite = actionSprite:getSprite()
    self.fightPlayer:AddToEffectLayer(sprite)
    
    --群攻
    if act.atk_is_swarm then
        local contentSize = winSize
        if self.isDef then
            sprite:setPosition(contentSize.width/2,contentSize.height*3/4)
        else
            sprite:setPosition(contentSize.width/2,contentSize.height*1/4)
        end
    end
    
    --横排
    if act.atk_is_horizontal then
        local contentSize = winSize
        if self.isDef then
            sprite:setPosition(contentSize.width/2,self.y)
        else
            sprite:setPosition(contentSize.width/2,self.y)
        end
    end
    
    --一列
    if act.atk_is_vertical then
        local contentSize = winSize
        if self.isDef then
            sprite:setPosition(self.x,contentSize.height*3/4)
        else
            sprite:setPosition(self.x,contentSize.height*1/4)
        end
    end
    
    --清理buff
    actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)
    table.insert(actionSpriteList,actionSprite)
    return actionSpriteList
end



--处理buff
function DevilFightCard:dealBuff(buff)
    local actionSpriteList = {}
    --移除buff
    if buff.is_remove then
        if self.my_buff[buff.buff_id] then
            self.my_buff[buff.buff_id]:removeFromParentAndCleanup(true)
            self.my_buff[buff.buff_id] = nil
        end
        return
    end
    
    --添加buff
    if buff.is_add then
        if not self.my_buff[buff.buff_id] then
            local actionSprite = ActionSprite:New()
            actionSprite:Init(self.fightPlayer,nil,buff.buff_id)
    
            --在透视场景中，根据透视调整 y轴坐标偏移
            actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
            
            actionSprite:setRepeatForever(true)
            
            local sprite = actionSprite:getSprite()
            
            local contentSize = self.buff_frame:getContentSize()
            sprite:setAnchorPoint(ccp(0.5,0.5))
            sprite:setPosition(contentSize.width/2,contentSize.height/2)

            self.buff_frame:addChild(sprite)
            self.buff_frame:reorderChild(sprite,128)
            self.my_buff[buff.buff_id] = sprite
            
            table.insert(actionSpriteList,actionSprite)
        end
    end
    
--    buff.is_show_text = true
--    buff.text = "烈火烈火"
    
    --飘字
    if buff.is_show_text then
        local list = self:txtFlash(buff)
        for k,v in ipairs(list) do
            table.insert(actionSpriteList,v)
        end
    end

    
    --飘数字(飘数字，就是飘加血或减血)
    if buff.is_show_num then
        if buff.effect_num and  effect_num ~= 0 then
            --cclog("buff.effect_num-->"..buff.effect_num.."   buff.target_hero_blood-->"..buff.target_hero_blood)
            local list = self:updateHp(buff.effect_num,buff.target_hero_blood)
            for i=1,#list do
                table.insert(actionSpriteList,list[i])
            end
        end
    end
    
    --显示一次性buff
    if buff.is_show_once then
        if buff.buff_id and buff.buff_id ~= 0 then
            local actionSprite = ActionSprite:New()
            actionSprite:Init(self.fightPlayer,nil,buff.buff_id)
    
            --在透视场景中，根据透视调整 y轴坐标偏移
            actionSprite:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
            
            local sprite = actionSprite:getSprite()
            
            local contentSize = self.buff_frame:getContentSize()
            sprite:setAnchorPoint(ccp(0.5,0.5))
            sprite:setPosition(contentSize.width/2,contentSize.height/2)
            self.buff_frame:addChild(sprite)
            
            --清理buff
            actionSprite:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)
            table.insert(actionSpriteList,actionSprite)
       end
    end
    
    return actionSpriteList
end


--文字特效
function DevilFightCard:txtFlash(buff)
    local actionSpriteList = {}
    local txt = buff.text
    local txt_sprite
    
    local actionSprite

    --飘字
    if buff.is_good_for_me then
        txt_sprite = CCLabelBMFont:create(txt,"fight/font/good.fnt")
        actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,txt_sprite,"Word_Flash_Good")
    elseif buff.is_bad_for_me then
        txt_sprite = CCLabelBMFont:create(txt,"fight/font/bad.fnt")
        actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,txt_sprite,"Word_Flash_Bad")
    else
        txt_sprite = CCLabelBMFont:create(txt,"fight/font/good.fnt")
        actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,txt_sprite,"Word_Flash_Good")
    end
    
    local contentSize = self.buff_frame:getContentSize()
    txt_sprite:setPosition(contentSize.width/2,contentSize.height/2)
    txt_sprite:setAnchorPoint(ccp(0.5,0.5))
    txt_sprite:setScale(0.8)
    txt_sprite:setVisible(false)
    self.buff_frame:addChild(txt_sprite,2)
 
    actionSprite:setOnStartCallback(function() txt_sprite:setVisible(true) end)
    actionSprite:setOnFinishedCallback(function() self.fightPlayer:RemoveFromEffectLayer(txt_sprite) end)--清理buff
    table.insert(actionSpriteList,actionSprite)
    
    
    
    local actionSprite_buff = ActionSprite:New()
    --增益特效
    if buff.is_good_for_me then
        actionSprite_buff:Init(self.fightPlayer,nil,10010)--写死
    end
    
    --减损特效
    if buff.is_bad_for_me then
        actionSprite_buff:Init(self.fightPlayer,nil,10009)--写死
    end

    --在透视场景中，根据透视调整 y轴坐标偏移
    actionSprite_buff:scaleOffsetY(DevilFightConfig.get_scale_by_pos(self.pos))
    local sprite = actionSprite_buff:getSprite()
    
    local contentSize = self.buff_frame:getContentSize()
    sprite:setPosition(contentSize.width/2,contentSize.height/2)
    self.buff_frame:addChild(sprite)
    
    --清理buff
    actionSprite_buff:setOnFinishedCallback(function() sprite:removeFromParentAndCleanup(true) end)
    
    table.insert(actionSpriteList,actionSprite_buff)

    return actionSpriteList
end

--等待，用于动作与动作之间的间隔
function DevilFightCard:actWait(duration)
    local actionSprite = ActionSprite:New()
    local config = {}
    config.delay = 0
    config.duration = duration
    config.duration_consume = duration
    config.speed = 1
    actionSprite:InitWithAction(self.fightPlayer,self.hero,CCDelayTime:create(duration),config)
    return actionSprite
end

function DevilFightCard:comboSkill(combo_skill)
    local actionSpriteList = {}
    --播放“组合技触发”文字特效
    local arr = CCArray:create()

    local combo_skill_begin_sprite = CCLabelBMFont:create(combo_skill.skill_name,"fight/font/combo_skill.fnt")--组合技名称
    local bg = CCLayerColor:create(ccc4(0,0,0,192)) --半透明层
	bg:setContentSize(CCSize(480,800))
    bg:setVisible(false)
    
    self.fightPlayer:AddToEffectLayer(bg,20)
    self.fightPlayer:AddToEffectLayer(combo_skill_begin_sprite,130)
    
    
    bg:setAnchorPoint(ccp(0.5,0.5))
    combo_skill_begin_sprite:setAnchorPoint(ccp(0.5,0.5))
    bg:setPosition(0,0)
    
    local contentSize = DirectorGetWinSize()
    local actionSprite
    if self.isDef then
        combo_skill_begin_sprite:setPosition(-190,contentSize.height*3/4)
        combo_skill_begin_sprite:setScale(0.8)
        actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,combo_skill_begin_sprite,"Combo_Skill_Up_Move")
    else
        combo_skill_begin_sprite:setPosition(670,contentSize.height*1/4)
        actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,combo_skill_begin_sprite,"Combo_Skill_Down_Move")
    end
    

    
    --将武将叠层到最顶层
    local function reorderComboHerosToTop()
        self.hero.reorderToTop()--组合发起武将
        for i=1,#combo_skill.combos do --其它组合武将
            local pos = combo_skill.combos[i]
            local card = self.fightPlayer:getFightCard(pos)
            if card then card.hero.reorderToTop() end
        end
    end
    
    --将武将叠层恢复到原始层次
    local function reorderComboHerosToOriginal()
        actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,combo_skill_begin_sprite,"Combo_Skill_Down_Move")
        self.hero.reorderToOriginal()--组合发起武将
        for i=1,#combo_skill.combos do--其它组合武将
            local pos = combo_skill.combos[i]
            local card = self.fightPlayer:getFightCard(pos)
            if card then card.hero.reorderToOriginal() end
        end
    end
    
    actionSprite:setOnStartCallback(function() bg:setVisible(true)  reorderComboHerosToTop() end)
    actionSprite:setOnFinishedCallback(function() bg:removeFromParentAndCleanup(true) combo_skill_begin_sprite:removeFromParentAndCleanup(true) reorderComboHerosToOriginal() end)
    
    
    table.insert(actionSpriteList,actionSprite)
    
    
    
    --武将放大动画
    table.insert(actionSpriteList,self:heroScaleBig())
    for i=1,#combo_skill.combos do --其它组合武将
        table.insert(actionSpriteList,self.fightPlayer:getFightCard(combo_skill.combos[i]):heroScaleBig())
    end

    return actionSpriteList
end

--人物放大
function DevilFightCard:heroScaleBig()
    local action_table = ActionTableManager.getActionTable("FightCard_Hero_Scale_Big")
    action_table.config.scale = action_table.config.scale * DevilFightConfig.get_scale_by_pos(self.pos)
    local actionSprite = ActionSpriteBuilder.buildFromActionData(self.fightPlayer,self.hero,"FightCard_Hero_Scale_Big",action_table)
    actionSprite:setOnFinishedCallback(function() self:ScaleReset() end)--清理buff
    return actionSprite
end

--武将形象晃动
function DevilFightCard:heroTingle()
    local arr = CCArray:create()
	local move = 0.01
	local up_value = 2
	local down_value = -2
	arr:addObject(CCMoveBy:create(move,ccp(up_value, up_value)))
	arr:addObject(CCMoveBy:create(move,ccp(down_value, down_value)))
	arr:addObject(CCMoveBy:create(move,ccp(down_value, up_value)))
	arr:addObject(CCMoveBy:create(move,ccp(up_value, down_value)))
	arr:addObject(CCMoveBy:create(move,ccp(up_value, down_value)))
	arr:addObject(CCMoveBy:create(move,ccp(down_value, up_value)))
	arr:addObject(CCMoveBy:create(move,ccp(down_value, down_value)))
	arr:addObject(CCMoveBy:create(move,ccp(up_value, up_value)))
	
    local sequence = CCSequence:create(arr)
	local act_hero_tingle = CCRepeatForever:create(sequence)	
	return act_hero_tingle
end

--将卡牌缩放至初始大小
function DevilFightCard:ScaleReset()
    PerformWithDelay(self.hero,DevilFightConfig.scale_time,function() self.hero:setScale(DevilFightConfig.get_scale_by_pos(self.pos,1)) end)
end

function DevilFightCard:PositionReset()
    self.hero:setPosition(self.x,self.y)
end

function DevilFightCard:PositionReplaceY(index)
    self.hero:runAction(CCMoveBy:create(0.1, ccp(0, -0.1*index)))
	self.card:runAction(CCMoveBy:create(0.1, ccp(0, -4*(index-1))))
	self.card.animSprite:runAction(CCMoveBy:create(0.1, ccp(0, -4*(index-1))))
end