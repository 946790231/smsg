--战斗播放器
--looming
require("FightConfig")
require("FightCard")
require("DevilFightCard")
require("DevilFightConfig")
require("FightEffectLayer")
require("FightActionSegment")


FightPlayer = {
root_layer,
atk_cards_list,
def_cards_list,
onFinishCallback,
update_func,
cur_act,
cur_round,
fight_report,
is_order_to_skip,
speed,
}

function FightPlayer:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FightPlayer:init(fightLogic,fight_report,isDevilFrom)

    --解析战斗分块数据
    self.fight_report = fight_report --战报
    self.atk_cards_list = {}
    self.def_cards_list= {}
    self.root_layer = fightLogic.root_layer
	self.fightLogic = fightLogic
    self.act_count = 0
	if isDevilFrom then
		--初始化战斗卡牌
		for k,v in ipairs(self.fight_report.atks) do--攻方将领信息
			local card = FightCard:New()
			card:Init(self,v)
			self.atk_cards_list[card.pos] = card
            card.card_hero:setVisible(false)
		end
		
		for k,v in ipairs(self.fight_report.defs) do--守方将领信息
			local card = DevilFightCard:New()
			card:Init(self,v)
			self.def_cards_list[card.pos] = card
		end
	else
		--初始化战斗卡牌
		for k,v in ipairs(self.fight_report.atks) do--攻方将领信息
			local card = FightCard:New()
			card:Init(self,v)
			self.atk_cards_list[card.pos] = card
            card.hero:setVisible(false)
            card.card:setVisible(false)
            card.card_shadow:setVisible(false)
		end
		
		for k,v in ipairs(self.fight_report.defs) do--守方将领信息
			local card = FightCard:New()
			card:Init(self,v)
			self.def_cards_list[card.pos] = card
            card.hero:setVisible(false)
            card.card:setVisible(false)
            card.card_shadow:setVisible(false)
		end
	end

    --添加战斗动画特效层
    local fight_effect_layer_control = FightEffectLayer:New()
    self.fight_effect_layer_control = fight_effect_layer_control
    local fight_effect_layer_panel = fight_effect_layer_control:Create({fightLogic=self})
    
    local effect_layer = fight_effect_layer_panel.layer --武将卡牌人物及特效层
    self.effect_layer = effect_layer
    self.root_layer:addChild(effect_layer,3)
    
    local card_frame_layer = fight_effect_layer_panel.card_frame_layer --武将卡套层
    self.card_frame_layer = card_frame_layer
    self.root_layer:addChild(card_frame_layer,2)
end

-- 获取卡片文字
local function getCardPos(pos)
    local winSize = DirectorGetWinSize()
    if not fight_pos then
        fight_pos ={}
        for k,v in pairs(FightConfig.fight_pos_raw) do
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

-- 卡片进场动画
function FightPlayer:showCards(callback)
    for i=1,3 do
        if self.atk_cards_list["a"..i] then --攻方
            local pos = "a"..i
            cardAction(self.atk_cards_list["a"..i],pos,0,-343)
        end

        if self.def_cards_list["d"..i] then --防守
            local pos = "d"..i
            cardAction(self.def_cards_list["d"..i],pos,0,343)
        end    
    end 
    -- 第二排卡出现的时间
    PerformWithDelay(nil,0.3,function()
        for j=4,6 do
            if self.atk_cards_list["a"..j] then --攻方
                local pos = "a"..j
                cardAction(self.atk_cards_list["a"..j],pos,0,-343)
            end

            if self.def_cards_list["d"..j] then --防守
                local pos = "d"..j
                cardAction(self.def_cards_list["d"..j],pos,0,343)
            end   
        end
    end) 
    -- 开始战斗的回调
    if callback then 
        PerformWithDelay(nil,1.7,function() callback() end) 
    end  
end

-- 卡牌动画
function cardAction(cardData,pos,offsetX,offsetY)
    local cardId = cardData.hero_data.cardId
    local card = cardData.card
    local shadow = cardData.card_shadow
    local hero = cardData.hero
    local x,y = getCardPos(pos)

    card:setVisible(true)
    card:setPosition(x+offsetX,y+offsetY)
    if string.sub(pos,1,1) == "a" then
        card:setScaleX(1.2)
        card:setScaleY(1.2)
     else
        card:setScaleX(0.8)
        card:setScaleY(0.8)  
    end
    
    s = FightConfig.get_scale_of_card_in_perspective_scene(pos)
    --卡牌移动放缩
    local actionMove = CCMoveTo:create(0.5,ccp(x,y))
    local actionScale = CCScaleTo:create(0.5,1,s)
    local move_ease_in = CCEaseExponentialIn:create(actionScale)
    local spawn = CCSpawn:createWithTwoActions(actionMove,move_ease_in)
    card:runAction(spawn)
    -- 卡牌遮罩动画
    shadow:setVisible(false)
    local mask = CreateCCSprite("card/small/shine.png")
    mask:setOpacity(0)
    mask:setPosition(mask:getContentSize().width/2-4,mask:getContentSize().height/2-4)
    card:addChild(mask,10)
    local arr = CCArray:create()
    arr:addObject(CCFadeIn:create(0.5))
    arr:addObject(CCCallFunc:create(function()
        cardData.card_hero:setVisible(false)
    end)) 
    arr:addObject(CCFadeTo:create(0.25,0))
    arr:addObject(CCCallFunc:create(function() 
        mask:removeFromParentAndCleanup(true) 
        shadow:setVisible(true)
        heroAction(hero,pos,cardId)--英雄动画
    end))
    mask:runAction(CCSequence:create(arr))
end    

-- 武将动画
function heroAction(hero,pos,cardId)
    -- 英雄从小变大再变小还原
    local curHero = hero
    local heroScale = FightConfig.get_scale_by_pos(pos,1)

    curHero:setScaleX(0.155*heroScale)
    curHero:setScaleY(0.187*heroScale)
    curHero:setVisible(true)
    
    local scaleArr = CCArray:create()
    scaleArr:addObject(CCScaleTo:create(0.1,0.155*heroScale,0.727*heroScale))--X轴变小Y轴变大
    scaleArr:addObject(CCScaleTo:create(0.1,0.155*heroScale,1.272*heroScale))--X轴不变Y轴继续变大
    scaleArr:addObject(CCScaleTo:create(0.1,0.644*heroScale,1.07*heroScale))--X轴变大Y轴变小
    scaleArr:addObject(CCScaleTo:create(0.1,1.111*heroScale,0.873*heroScale))--X轴继续变大Y轴继续变小
    scaleArr:addObject(CCScaleTo:create(0.1,(1.06-0.04)*heroScale,(0.945+0.1)*heroScale))--X，Y开始还原
    scaleArr:addObject(CCScaleTo:create(0.1,heroScale,heroScale))--还原
    local fx,fy = FightConfig.getHeroPos(pos,cardId)
    curHero:setPosition(fx,fy-15-13)
    local MoveArr = CCArray:create()
    MoveArr:addObject(CCMoveBy:create(0.1,ccp(0,60)))
    MoveArr:addObject(CCMoveBy:create(0.1,ccp(0,50)))
    MoveArr:addObject(CCMoveTo:create(0.1,ccp(fx,fy)))
    MoveArr:addObject(CCMoveBy:create(0.1,ccp(0,-10)))
    MoveArr:addObject(CCMoveBy:create(0.1,ccp(0,10)))
    
    curHero:runAction(CCSpawn:createWithTwoActions(CCSequence:create(scaleArr),CCSequence:create(MoveArr)))
end 

--重置，清空战斗播放器中的界面元素
function FightPlayer:reset()
    if self.fight_effect_layer_control then
		self.card_frame_layer:removeFromParentAndCleanup(true)
		self.def_cards_list = nil
		self.atk_cards_list = nil
		self.fight_effect_layer_control:Hide()
        self.fight_effect_layer_control:Release()
    end
end

--战斗结束后的
function FightPlayer:setOnFinishCallback(callback)  self.onFinishCallback = callback end

--战斗结束后的
function FightPlayer:setOnNewRoundCallback(callback)  self.onNewRoundCallback = callback end

--战斗中更新血条的
function FightPlayer:setOnRefreshHpCallback(callback)  self.onRefreshHpCallback = callback end

--提前结束战斗
function FightPlayer:stopFight() self.is_order_to_skip = true end


--开始战斗
function FightPlayer:startFight()
    self.update_func = ScheduleScriptFunc(function(duration) Update(self,duration) end,0,false) 
end


function FightPlayer:onFinish(isSkip)
    if self.update_func then
        UnscheduleScriptEntry(self.update_func)
        self.update_func = nil
    end
    
    if self.onFinishCallback then
        self.onFinishCallback(isSkip)
    end
end

function FightPlayer:onNewRound()
    if self.onNewRoundCallback then
        self.onNewRoundCallback()
    end
end

function FightPlayer:onRefreshHp()
    if self.onRefreshHpCallback then
        self.onRefreshHpCallback()
    end
end

function Update(self,duration)
    --没播过了战斗前动画
    if not self:isPlayedAnimBeforeRound() then
        if not self:isPlayingAnimBeforeRound() then--不处于正在播放战斗前动画中
            self:playAnimBeforeRound(self.fight_report.getComboSkills())
        end
        return
    end

    if self:isCurrentActEnd() then
        if self.is_order_to_skip then
            --跳过战斗
            self:onFinish(true)
            return
        end

        if not self.cur_round then 
            self.cur_round = self.fight_report.getNextRoundReport() 
            if self.cur_round then
                self:onNewRound()
            end
        end
        if self.cur_round then
            local act = self.cur_round.getNextAct()
            if act then
                self.act_count = self.act_count +1
                self:playNextAct(act)
            else
                self.cur_round = nil
            end
        else
            --正常播完
            self:onFinish(false)
        end
    end
end

function FightPlayer:getFightCard(pos)
    local card = self.atk_cards_list[pos]
    if not card then card = self.def_cards_list[pos] end
    return card
end

function FightPlayer:getAtkCardsList()
    return self.atk_cards_list
end

function FightPlayer:getDefCardsList()
    return self.def_cards_list
end


--将精灵添加到特效层,并放置在12个阵位中的某个阵位上
function FightPlayer:AddToEffectLayerWithPos(pos,sprite,zorder)
    local x,y,scale = FightConfig.getHeroPos(pos)
    sprite:setScale(scale)
    self.effect_layer:addChild(sprite,zorder or 128)
end

--将精灵添加到特效层
function FightPlayer:AddToEffectLayer(sprite,zorder)
   self.effect_layer:addChild(sprite,zorder or 128)
end

--将精灵从特效层中移除
function FightPlayer:RemoveFromEffectLayer(sprite)
    if sprite then sprite:removeFromParentAndCleanup(true) end
end
--当前行动动画是否播放完成
function FightPlayer:isCurrentActEnd() return self.cur_act == nil end

--当一次动作结束后，回调
function FightPlayer:onActEnd() self.cur_act = nil self:onRefreshHp() end

--设置战斗前动画是否播放完成
function FightPlayer:setPlayedAnimBeforeRound(is_played) self.is_played_anim_before_round = is_played end

--查询回合战斗是否播放完成
function FightPlayer:isPlayedAnimBeforeRound()  return self.is_played_anim_before_round end

--设置战斗前动画正处于播放中
function FightPlayer:setPlayingAnimBeforeRound(is_playing) self.is_playing_anim_before_round = is_playing end

--查询回合战斗是否正式开始
function FightPlayer:isPlayingAnimBeforeRound()  return self.is_playing_anim_before_round end

--查询是否攻守双方有全部死亡结果
function FightPlayer:isAtkOrDefAllDead()  
	local l_c = self.fightLogic:getAtkTotalHp() 
    local r_c = self.fightLogic:getDefTotalHp() 
	if l_c <= 0 or r_c <=0 then
		return true
	end
	return false
end

--计算一组actionSprite，在起播放时，所消耗的流程时间
function FightPlayer:computeTimeConsume(actionSpriteList)
    if not actionSpriteList then return 0 end
    local max_time_consume = 0
    for k,v in pairs(actionSpriteList) do
        local time_consume = v:getDurationConsume() + v:getDelay()
        if time_consume > max_time_consume then
            max_time_consume = time_consume
        end
    end
    
    return max_time_consume
end

--播放组合技
function FightPlayer:buildComboSkillActionSegment(combo_skill)
    local actionSegment = FightActionSegment:New()

    --播放“组合技触发”
    local actionSpriteList = self:getFightCard(combo_skill.starter):comboSkill(combo_skill)
    if actionSpriteList then
        for k,v in pairs(actionSpriteList) do
            actionSegment:addPrelude(v)
        end
    end
    
    --播放组合技buff
    for target_hero_pos,update_buffs in pairs(combo_skill.buffs) do
        if #update_buffs > 0 then --将多次掉血buff组织在一起，顺序播放
            local def_card = self:getFightCard(target_hero_pos)
            local delay = 0
            
            for k,v in pairs(update_buffs) do
                local actionSpriteList = def_card:dealBuff(v)
                if actionSpriteList then
                    for k3,v3 in pairs(actionSpriteList) do
                        v3:addDelay(delay)
                        actionSegment:changeHp(v3)
                    end
                    delay = self:computeTimeConsume(actionSpriteList)+0.3 --将上一个动画列表的播放流程时间，作为下一个动画列表播放开始的所需的延迟时间，从而使动画串行播放
                end
            end
        end
    end
    
    actionSegment:afterAtk(self:getFightCard(combo_skill.starter):actWait(1))
    return actionSegment
end

--播放结合技
function FightPlayer:playComboSkills(combo_skills,onFinishCallback)
    if self.is_order_to_skip then
        --跳过战斗
        self:onFinish(true)
        return
    end
    if #combo_skills ==0 then onFinishCallback() return end
    local combo_skill = table.remove(combo_skills,1)
    local actionSegment = self:buildComboSkillActionSegment(combo_skill)
    actionSegment:setOnActionEndCallback(function() self:playComboSkills(combo_skills,onFinishCallback) end)
    actionSegment:run()
end

--播放战斗前动画
function FightPlayer:playAnimBeforeRound(atk_combo_skills,def_combo_skills)
    --设置正在播放战斗前动画中
    self:setPlayingAnimBeforeRound(true)
    
    --当敌我双方的组合技都播放完成，则将组合技已播放完成的标识，置为true
    local function checkAllActionFinished()
        if self.atk_actionSegment_finished and self.def_actionSegment_finished then
            self:setPlayedAnimBeforeRound(true)
        end
    end
    
    --我方组合技动画
    self:playComboSkills(atk_combo_skills,function() cclog("atk_actionSegment_finished") self.atk_actionSegment_finished = true checkAllActionFinished() end)
    
    --敌方组合技动画
    self:playComboSkills(def_combo_skills,function() cclog("def_actionSegment_finished") self.def_actionSegment_finished = true checkAllActionFinished() end)
end


--一个回合开始
function FightPlayer:playOnRoundStart(act)

    local actionSegment = FightActionSegment:New()
    actionSegment:setOnActionEndCallback(function() self:onActEnd() end)
    
    --更新士气
    for k,v in pairs(act.morals) do
        local card = self:getFightCard(k)
        actionSegment:addPrelude(card:UpdateMorale(v,true))
    end
    
    --更新血量 (处理一次性buff)
    for target_hero_pos,buffList in pairs(act.buffs) do
        local hp_change_buffs = {}
        for k2,buff in ipairs(buffList) do
            if buff.is_show_once then
                table.insert(hp_change_buffs,buff)
             end
        end
        
        if #hp_change_buffs > 0 then --将多次掉血buff组织在一起，顺序播放
            local def_card = self:getFightCard(target_hero_pos)
            local delay = 0
            for k,v in pairs(hp_change_buffs) do
                local actionSpriteList = def_card:dealBuff(v)
                if actionSpriteList then
                    for k3,v3 in pairs(actionSpriteList) do
                        v3:addDelay(delay)
                        actionSegment:changeHp(v3)
                    end
                    delay = self:computeTimeConsume(actionSpriteList)+0.3 --将上一个动画列表的播放流程时间，作为下一个动画列表播放开始的所需的延迟时间，从而使动画串行播放
                end
             end
        end
    end
    
    --更新buff
    for target_hero_pos,buffList in pairs(act.buffs) do
        local update_buffs = {}
        for k2,buff in ipairs(buffList) do
            if not buff.is_show_once then
                table.insert(update_buffs,buff)
            end
        end
        if #update_buffs > 0 then --将多次掉血buff组织在一起，顺序播放
            local def_card = self:getFightCard(target_hero_pos)
            local delay = 0
            for k,v in pairs(update_buffs) do
                local actionSpriteList = def_card:dealBuff(v)
                if actionSpriteList then
                    for k3,v3 in pairs(actionSpriteList) do
                        v3:addDelay(delay)
                        actionSegment:addPrelude(v3)
                    end
                    delay = self:computeTimeConsume(actionSpriteList)+0.3 --将上一个动画列表的播放流程时间，作为下一个动画列表播放开始的所需的延迟时间，从而使动画串行播放
                end
             end
        end
    end
    
    actionSegment:run()
end

--一个行动
function FightPlayer:playAtk(act)

    local actionSegment = FightActionSegment:New()
    actionSegment:setOnActionEndCallback(function() self:onActEnd() end)
    
    --一次行动：
    --1.行动前的buff
    
    local atk_card = self:getFightCard(act.atk_pos)
    
    if not act.atk_is_giddiness then--如果眩晕
        --2.攻击 普通攻击武将跳起显示刀砍 医者只跳起 技能攻击显示集气
        local actionSpriteList = atk_card:attack(act)
        if actionSpriteList then
            for k,v in pairs(actionSpriteList) do
                actionSegment:atk(v)
            end
        end
        
        --3.普通受击， 医者加血， 或技能特效  
        if act.atk_is_single then --单体攻击
            for i=1,#act.defs do
                local def = act.defs[i]
                if def.def_is_hit then--未击中，则不播放击中动画
                    local def_card = self:getFightCard(def.def_pos)
                    local actionSpriteList = def_card:beAattackedSingle(act)
                    if actionSpriteList then
                        for k,v in pairs(actionSpriteList) do
                            actionSegment:def(v)
                        end
                    end
                end
            end
        else--群体攻击，只播一次
            local def = act.defs[1]
            local def_card = self:getFightCard(def.def_pos)
            local actionSpriteList = def_card:beAattackedGroup(act)
            if actionSpriteList then
                for k,v in pairs(actionSpriteList) do
                    actionSegment:def(v)
                end
            end  
        end
        
        --4.受击结果 miss, 格档 或 暴击
        for i=1,#act.defs do
            local def = act.defs[i]
            local def_card = self:getFightCard(def.def_pos)
            if not def.def_is_hit then--miss
                local actionSpriteList = def_card:miss()
                if actionSpriteList then
                    for k,v in pairs(actionSpriteList) do
                        actionSegment:defResult(v)
                    end
                end
            elseif def.def_is_crit then --暴击
				local actionSpriteList = def_card:crit(atk_card:isDoctor())
				if actionSpriteList then
					for k,v in pairs(actionSpriteList) do
						actionSegment:defResult(v)
					end
				end
            elseif def.def_is_block then --格挡
                local actionSpriteList = def_card:block()
                if actionSpriteList then
                    for k,v in pairs(actionSpriteList) do
                        actionSegment:defResult(v)
                    end
                end
            end         
        end
    end

    --5.掉血 (处理一次性buff)
    for target_hero_pos,buffList in pairs(act.buffs) do
        local hp_change_buffs = {}
        for k2,buff in ipairs(buffList) do
            if buff.is_show_once then
                table.insert(hp_change_buffs,buff)
             end
        end
        
        if #hp_change_buffs > 0 then --将多次掉血buff组织在一起，顺序播放
        
            local def_card = self:getFightCard(target_hero_pos)
            local delay = 0
            for k,v in pairs(hp_change_buffs) do
                local actionSpriteList = def_card:dealBuff(v)
                if actionSpriteList then
                    for k3,v3 in pairs(actionSpriteList) do
                        v3:addDelay(delay)
                        actionSegment:changeHp(v3)
                    end
                    delay = self:computeTimeConsume(actionSpriteList)+0.3 --将上一个动画列表的播放流程时间，作为下一个动画列表播放开始的所需的延迟时间，从而使动画串行播放
                end
             end
        end
    end
    

    if not act.atk_is_giddiness then --眩晕的武将不会攻击，也就不会被反击到
        --6.反击 及 7.被反击者的受击（产品保证只会有一个受击都反击)
        for i=1,#act.defs do
            local def = act.defs[i]
            local def_card = self:getFightCard(def.def_pos)
            
            if def.def_is_counterattack then
                --反击
                local actionSpriteList = def_card:counterattack()
                if actionSpriteList then
                    for k,v in pairs(actionSpriteList) do
                        actionSegment:counterattack(v)
                    end
                end
                --受反击
                actionSpriteList_be_counterattacked,actionSpriteList_be_counterattacked_drop_hp = atk_card:beCounterattacked(def.def_counterattack_hp,act.atk_blood)
                if actionSpriteList_be_counterattacked then
                    for k,v in pairs(actionSpriteList_be_counterattacked) do
                        actionSegment:beCounterattacked(v)
                    end
                end
                --受反击掉血 及 死亡
                if actionSpriteList_be_counterattacked_drop_hp then
                    for k,v in pairs(actionSpriteList_be_counterattacked_drop_hp) do
                        actionSegment:beCounterattackedChangeHp(v)
                    end
                end
                
                break
            end         
        end
   end
    
    --8.处理行动后的持续性buff
        --更新士气
        for k,v in pairs(act.morals) do
            local card = self:getFightCard(k)
            actionSegment:afterAtk(card:UpdateMorale(v,false))
        end
        
        --更新buff
        for target_hero_pos,buffList in pairs(act.buffs) do
            local update_buffs = {}
            for k2,buff in ipairs(buffList) do
                if not buff.is_show_once then
                    table.insert(update_buffs,buff)
                end
            end
            if #update_buffs > 0 then --将多次掉血buff组织在一起，顺序播放
                local def_card = self:getFightCard(target_hero_pos)
                local delay = 0
                for k,v in pairs(update_buffs) do
                    local actionSpriteList = def_card:dealBuff(v)
                    if actionSpriteList then
                        for k3,v3 in pairs(actionSpriteList) do
                            v3:addDelay(delay)
                            actionSegment:afterAtk(v3)
                        end
                        delay = self:computeTimeConsume(actionSpriteList)+0.3--将上一个动画列表的播放流程时间，作为下一个动画列表播放开始的所需的延迟时间，从而使动画串行播放
                    end
                end
            end
        end
        
        
        --需执行死亡检测的列表
        local deadCheckList = {}
        
        --攻击者是否死亡
        deadCheckList[act.atk_pos] = atk_card
        
        --被攻击都是否死亡
        if not act.atk_is_giddiness then --眩晕的武将不会攻击
            for k,v in pairs(act.defs) do
                deadCheckList[v.def_pos] = self:getFightCard(v.def_pos)
            end
        end
        
        --检查受buff影响死亡掉的
        for target_hero_pos,buffList in pairs(act.buffs) do
            deadCheckList[target_hero_pos] = self:getFightCard(target_hero_pos)
        end
        
        --执行死亡检查
        for k,v in pairs(deadCheckList) do
            local actionSpriteList = v:checkDead()
            if actionSpriteList then
                for k,v in pairs(actionSpriteList) do
                    actionSegment:afterAtk(v)
                end
            end
        end
        
    
    --9.死亡前的特效
    
    
    
    --10.死亡后的特效
	
	--11.全体死亡后的特效
	if self:isAtkOrDefAllDead() then

		local  alldead_action_sprite = ActionSpriteBuilder.buildFromActionData(self,self.root_layer,"Fight_All_Dead_Delay")
		actionSegment:afterAllDead(alldead_action_sprite)
	end

    actionSegment:run()
end



function FightPlayer:playNextAct(act)
    --cclogtab(act)
    self.cur_act = act
    --一个回合开始前：
    --移除buff或播放buff特效,更新士气
    
    --一次行动：
    --1.行动前显示buff
    --2.攻击
    --3.受击 或 格档 或 暴击
    --4.掉血
    --5.反击
    --6.被反击者的受击
    --7.行动后的buff
    --8.死亡前的特效
    --9.死亡后的特效
    
    if act.atk_pos == 0 then
        self:playOnRoundStart(act)
    else
        self:playAtk(act)
    end
 end
 
 
--设置播放速度
function FightPlayer:setSpeed(speed)
    self.speed = speed
end

--获取速度增加
function FightPlayer:getSpeed()
    return self.speed or 1
end
