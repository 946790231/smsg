--战斗动画播放的最小单元
--looming

require("Scheduler")

FightActionSegment = {}

function FightActionSegment:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--1.行动前动画
function FightActionSegment:addPrelude(actionSprite)
    if not self._prelude then self._prelude = {} end
    table.insert(self._prelude,actionSprite)
end

--2.攻击动画
function FightActionSegment:atk(actionSprite)
    if not self._atk then self._atk = {} end
    table.insert(self._atk,actionSprite)
end

--3.受击动画
function FightActionSegment:def(actionSprite)
    if not self._def then self._def = {} end
    table.insert(self._def,actionSprite)
end

--4 miss,格档或暴击
function FightActionSegment:defResult(actionSprite)
    if not self._def_result then self._def_result = {} end
    table.insert(self._def_result,actionSprite)
end

--5.掉血,及一次性buff
function FightActionSegment:changeHp(actionSprite)
    if not self._change_hp then self._change_hp = {} end
    table.insert(self._change_hp,actionSprite)
end

--6.反击
function FightActionSegment:counterattack(actionSprite)
    if not self._counterattack then self._counterattack = {} end
    table.insert(self._counterattack,actionSprite)
end

--7.被反击者受击
function FightActionSegment:beCounterattacked(actionSprite)
    if not self._be_counterattacked then self._be_counterattacked = {} end
    table.insert(self._be_counterattacked,actionSprite)
end

--7.1被反击者受击后掉血
function FightActionSegment:beCounterattackedChangeHp(actionSprite)
    if not self._be_counterattacked_change_hp then self._be_counterattacked_change_hp = {} end
    table.insert(self._be_counterattacked_change_hp,actionSprite)
end

--8.行动后的buff
function FightActionSegment:afterAtk(actionSprite)
    if not self._after_atk then self._after_atk = {} end
    table.insert(self._after_atk,actionSprite)
end

--9.死亡前的特效
function FightActionSegment:beforeDead(actionSprite)
    if not self._before_dead then self._before_dead = {} end
    table.insert(self._before_dead,actionSprite)
end

--9.死亡特效
function FightActionSegment:dead(actionSprite)
    if not self._dead then self._dead = {} end
    table.insert(self._dead,actionSprite)
end

--10.死亡后的特效
function FightActionSegment:afterDead(actionSprite)
    if not self._after_dead then self._after_dead = {} end
    table.insert(self._after_dead,actionSprite)
end

--11.全体死亡后的特效
function FightActionSegment:afterAllDead(actionSprite)
    if not self._after_all_dead then self._after_all_dead = {} end
    table.insert(self._after_all_dead,actionSprite)
end

--一段动画效果播放完后回调该方法，使流程进入下一个环结
function FightActionSegment:setOnActionEndCallback(onActionEndCallback)
    self._onActionEndCallback = onActionEndCallback
end

--播放动画
function FightActionSegment:run()
    self.total_duration_consume = 0
    local function runAction(progress,actionSprites)
        if not actionSprites then return 0 end
        
        local max_duration_consume = 0
        for i=1,#actionSprites do
            local actionSprite = actionSprites[i]
            actionSprite:run(progress)
            local duration_consume = actionSprite:getDurationConsume() + actionSprite:getDelay()
            if max_duration_consume < duration_consume then
                max_duration_consume = duration_consume
            end
        end
        self.total_duration_consume = self.total_duration_consume + max_duration_consume
        return max_duration_consume
    end
    
    local progress = 0
    progress = progress + runAction(progress,self._prelude)
    progress = progress + runAction(progress,self._atk)
    progress = progress + runAction(progress,self._def)
    progress = progress + runAction(progress,self._def_result)
    progress = progress + runAction(progress,self._change_hp)
    progress = progress + runAction(progress,self._counterattack)
    progress = progress + runAction(progress,self._be_counterattacked)
    progress = progress + runAction(progress,self._be_counterattacked_change_hp)
    progress = progress + runAction(progress,self._after_atk)
    progress = progress + runAction(progress,self._before_dead)
    progress = progress + runAction(progress,self._dead)
    progress = progress + runAction(progress,self._after_dead)
	progress = progress + runAction(progress,self._after_all_dead)
    
    --动画播放完成后的回调
    if self._onActionEndCallback then
        PerformWithDelay(nil,self.total_duration_consume, self._onActionEndCallback)
    end
end
