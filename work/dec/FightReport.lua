FightReport = {}
require("Utils")
require("StaticDataLoader")

--战报样例
function FightReport.getTestReport()
    return DataManager.getTestFightReport()
end

--解析战取中的武将信息
local function transFightHeoInfo(reportHeroInfoList)
    local ret = {}
    for k,v in ipairs(reportHeroInfoList) do
        local t = {}
        --1,"张飞",0,0,5,105000,105000,25,11,"a5",0
        --[武将ID,武领名称,武将等级,武将图标名称,兵符名称,最大血量,血量,士气,技能,位置,攻击类型,怪物类型(1,2是否放大)] 
        t.systemHeroId = v[1]   --系统武将id
        t.heroName = v[2]       --武将名称
        t.level = v[3]          --武将等级
        t.imgId = v[4]          --武将图标ID
		local tmpStaticData = StaticDataManager.getHeroBySystemHeroId(t.systemHeroId)
		t.icon = ResourcesManager.getHeroIcon(tmpStaticData.imgId)	
        t.bf = v[5]             --兵符
        t.max_hp = v[6]         --最大血量
        t.hp = v[7]             --血量
        t.morale = v[8]         --士气
        t.skill = v[9]          --主动技能
        t.pos = v[10]           --站位
        t.atk_type = v[11]      --攻击类型
        t.monster_type = v[12]  --怪物类型
        table.insert(ret,t)
    end
    return ret
end

--位置pos上的武将，是否是我方
local function isAtk(pos)
    return string.sub(pos,1,1)=="a"
end

--解析buff
local function transBuffs(buffsData) 
    local buffs = {}
    for i=1,#buffsData do
        local buff = {}
        buff.target_hero_pos    = buffsData[i][1]   --BUFF武将位置
        buff.effect_num         = buffsData[i][2]   --效果数值
        buff.effect_id          = buffsData[i][3]   --效果ID
        buff.last_round_count   = buffsData[i][4]   --持续回合/移除，0： 移除，说明一个buff移除，100: 表示一个buff添加
        buff.is_remove = buff.last_round_count == 0     --是否是移除buff
        buff.is_add = buff.last_round_count == 100      --是否是添加buff
        buff.is_show_once = buff.last_round_count < 0   --是否是一次性特效
        buff.target_hero_blood  = buffsData[i][5]   --当前血量
        
        
        local skill_effect_data = StaticDataManager.getSkillEffect(buff.effect_id) --技能效果关联ID	skillEffectID	skill_effect_id
        if skill_effect_data then
            buff.skill_id = skill_effect_data.skillId   --技能ID	skillId	skill_id
            --skill_effect_data.showText --是否飘字	0 表示不飘字也不飘数值 1 表示飘字 2 表示飘数值 3 表示同时飘字和数值	
            buff.is_show_text = skill_effect_data.showText == 1 or skill_effect_data.showText == 3
            buff.is_show_num = skill_effect_data.showText == 2 or skill_effect_data.showText == 3
            buff.text = skill_effect_data.textName --飘字内容
            buff.buff_id = skill_effect_data.imgId --buff特效id
            local effect = StaticDataManager.getEffect(skill_effect_data.effectId)
            buff.is_good_for_me = effect.type==1    --增益buff
            buff.is_bad_for_me = effect.type==2     --减损buff
            buff.is_not_good_or_bad_for_me = (effect.type~=2 and effect.type~=1) --中性buff
        end
        if not buffs[buff.target_hero_pos] then buffs[buff.target_hero_pos] = {} end
        
        table.insert(buffs[buff.target_hero_pos],buff)
    end

    return buffs
end



--解析组合技
local function transComboSkill(combo_skills,atks,defs)
    if not combo_skills then
        return nil
    end
    
    --根据位置，取武将id
    local function getSystemHeroIdByPos(pos)
        local systemHeroId
        for i=1,#atks do
            if atks[i].pos == pos then
                systemHeroId = atks[i].systemHeroId
                break 
            end
        end
        if not systemHeroId then
            for i=1,#defs do
                if defs[i].pos == pos then
                    systemHeroId = defs[i].systemHeroId
                    break 
                end
            end
        end
        return systemHeroId
    end

    -- [["d5",245],["d2","d3","d4"],[["d5",-70000,149,-2,35000]]]
    -- [["武将位置", 武将的组合技能],[" 组合武将位置1", "组合武将位置2", ..],[BUFF武将位置,效果数值,效果ID,持续回合/移除,当前血量]   ]
    local atk_combo_skills = {}
    local def_combo_skills = {}
    
    for i=1,#combo_skills do 
        local c = combo_skills[i]
        local combo_skill = {}
        combo_skill.starter = c[1][1]       --技能发起者
        combo_skill.skill_id = c[1][2]      --组合技能id
        combo_skill.combos = c[2]            --参与组合的武将
        combo_skill.buffs = transBuffs(c[3]) --组合技buff
        local skill = DataManager.getOneHeroCombinationSkill(getSystemHeroIdByPos(combo_skill.starter),combo_skill.skill_id)
        combo_skill.skill_name = skill and skill.skillName or ""
            
        if isAtk(combo_skill.starter) then
            table.insert(atk_combo_skills,combo_skill)
        else
            table.insert(def_combo_skills,combo_skill)
        end
    end
    
    return atk_combo_skills,def_combo_skills
end

--获取先手方 return "act" or "def" 
function FightReport.getsTheFirstParty(fightReportStr)
    local report = Json.Decode(fightReportStr or FightReport.getTestReport())
    local fight_process = report.atl
    for i=1,#fight_process do
        local process = fight_process[i]
        local pos = process[1][1]
        if string.find(pos,"a") then
           return "act"
        elseif string.find(pos,"d") then
            return "def"
        end
    end
    return nil
end

function FightReport.parseFightReport(fightReportStr)
    local report = Json.Decode(fightReportStr or FightReport.getTestReport())
    local t = {}
    t.atks = transFightHeoInfo(report.ahl)
    t.defs = transFightHeoInfo(report.dhl)

    t.atk_combo_skills,t.def_combo_skills = transComboSkill(report.msl,t.atks,t.defs)
    
    local rounds = {}
    local fight_process = report.atl

    for i=1,#fight_process do
        -- [["a5",105000,10000],[["d5",1,1,0]],[["d5",-70000,149,-2,35000]],{"a5":50,"d5":50}]
        -- ["a5",105000,10000] ["武将位置",武将的血量,武将使用的技能],
        -- [["d5",1,1,0]]       ["被攻击者1位置",是否命中,是否暴击或者格挡,是否反击]
        -- [["d5",-70000,149,-2,35000]]   [BUFF武将位置,效果数值,效果ID,持续回合/移除,当前血量]   
        -- {"a5":50,"d5":50}
        
        --攻击者
        local process = fight_process[i]
        local act = {}
        act.atk_pos = process[1][1]
        act.atk_blood = process[1][2]
        act.atk_skill_id = process[1][3]
        --查询技能表
        local skill = StaticDataManager.getSkill(act.atk_skill_id) or {}
--        cclog("StaticDataManager.getSkill(act.atk_skill_id)================"..act.atk_skill_id)
--        cclogtab(skill)
        
        act.atk_skill_name = skill.name or ""
        act.atk_effect_res_id = skill.resId or 10001 --TODO 默认为普通攻击技能
        --普通攻击 的受击特效在我方为10000，在敌方为10001
        if act.atk_effect_res_id == 10001 then
            if string.sub(act.atk_pos,1,1)=="a" then
                act.atk_effect_res_id = 10001
            else
                act.atk_effect_res_id = 10000
            end
        end
        
        local skill_type = skill.prop or 1 --动画类型(8: 群攻 4:单列 2:单排 1:单体)

        act.atk_is_swarm = skill_type==8
        act.atk_is_horizontal = skill_type==2
        act.atk_is_vertical = skill_type==4
        act.atk_is_single = skill_type==1
        act.atk_is_normal_atk = act.atk_skill_id>=10000 and act.atk_skill_id < 20000 
        
        if process[2][1]  ~= 0 and process[2][1][1] == "0"  then
            act.atk_is_giddiness = true --被攻击者的位置为"0"，表明攻击者处于眩晕状态
        end
        
        --被攻击者
        act.defs = {}
        local process_defs = process[2]

        for i=1,#process_defs do
            if process_defs[i]  ~= 0 then
                local def = {}
                def.def_pos             = process_defs[i][1]
                def.def_is_hit          = process_defs[i][2]==1  -- 0 闪避 1 命中
                def.def_is_normal_hit   = process_defs[i][3] == 1 -- 1 普通攻击 2 暴击 3 格档
                def.def_is_crit         = process_defs[i][3] == 2 --暴击
                def.def_is_block        = process_defs[i][3] == 3 --格档
                def.def_is_counterattack = process_defs[i][4] > 0 --0无反击 1有反击
                def.def_counterattack_hp = process_defs[i][4]
                table.insert(act.defs,def)
             end
        end

        --buff
        act.buffs = transBuffs(process[3])

        
        -- 攻击完后，所有有士气
        act.morals = process[4]  --位置：士气 组成的值对
        
        if act.atk_pos == 0 then --如果无攻击者，则表示是新一回合的开始
            local round = {}
            table.insert(rounds,round)
            round.round_id = #rounds
            --返回下一个行动
            function round.getNextAct()
                if #round>0 then return table.remove(round,1) end
            end
        end
        table.insert(rounds[#rounds],act)
    end
    
    --返回下一个回合
    function t.getNextRoundReport()
        if #rounds>0 then 
            local round = table.remove(rounds,1) 
            return round
        end
    end
    
    --获取所有的组合技
    function t.getComboSkills()
        return t.atk_combo_skills,t.def_combo_skills
    end
    
    return t
end


