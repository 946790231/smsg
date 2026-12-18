require("PhoneAdapterUtil")
SoundEffect={}

local sound_list ={
--    ["atk"]={path="sound/atk.mp3",effectPath=nil,},--攻击 去掉攻击
    ["beattacted"]={path="sound/beattacted.mp3",effectPath=nil,},--暴击
    ["block"]={path="sound/block.wav",effectPath=nil,}, --格档
    ["crit"]={path="sound/crit.mp3",effectPath=nil,},--受击
	["crit2"]={path="sound/crit2.mp3",effectPath=nil,},--受击2
	["crit3"]={path="sound/crit3.mp3",effectPath=nil,},--受击3
    ["heal"]={path="sound/heal.mp3",effectPath=nil,},--治疗
    ["rain"]={path="sound/rain.mp3",effectPath=nil,},--火箭雨
    ["skill"]={path="sound/skill.mp3",effectPath=nil,},--集气
    ["fight_go_in"]={path="sound/fight_go_in.mp3",effectPath=nil,},--进入战斗
    ["fight_succ"]={path="sound/fight_succ.mp3",effectPath=nil,},--战斗胜利
    ["fight_failed"]={path="sound/fight_failed.mp3",effectPath=nil,},--战斗失败
    ["hero_update"]={path="sound/hero_update.mp3",effectPath=nil,},--武将升级
    ["hero_upgrade"]={path="sound/hero_upgrade.mp3",effectPath=nil,},--武将进阶
    ["man_die_01"]={path="sound/man_die_01.mp3",effectPath=nil,},--男战死
    ["man_die_02"]={path="sound/man_die_02.mp3",effectPath=nil,},--男战死
    ["man_die_03"]={path="sound/man_die_03.mp3",effectPath=nil,},--男战死
    ["woman_die_01"]={path="sound/woman_die_01.mp3",effectPath=nil,},--女战死
    ["woman_die_02"]={path="sound/woman_die_02.mp3",effectPath=nil,},--女战死
    ["woman_die_03"]={path="sound/woman_die_03.mp3",effectPath=nil,},--女战死
    ["campaign"]={path="sound/campaign.mp3",effectPath=nil,},--出征
    ["heroup"]={path="sound/heroup.mp3",effectPath=nil,},--武将升级或进阶
    ["inn"]={path="sound/inn.mp3",effectPath=nil,},--集市
    ["equ_update"] ={path="sound/equ_update.mp3",effectPath=nil,},--
    ["btn"] ={path="sound/btn.wav",effectPath=nil,},--
    ["tower_map_jump"] ={path="sound/tower_map_jump.mp3",effectPath=nil,},--塔内跳跃
	["ghost_in"] ={path="sound/ghost_in.mp3",effectPath=nil,},--魔化
	["ghost_out"] ={path="sound/ghost_out.mp3",effectPath=nil,},--魔化
}
local fight_effect_inited = false
local function fight_effect_init()
    for k,v in pairs(sound_list) do
        local effectPath = CCFileUtils:sharedFileUtils():fullPathForFilename(v.path)
        v.effectPath = effectPath
    end
    SimpleAudioEngine:sharedEngine():setEffectsVolume(1.0)
    SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(1.0)
    fight_effect_inited = true
end

function SoundEffect.playSoundEffect(sound_name)
	--i9100机型适配，不播放音效
	if PhoneAdapterUtil.isSoundEffectInvalid() then return end

    if not isNotPlaySound() then --音效开
        if not fight_effect_inited then
            fight_effect_init()
        end
        local path = "sound/"..sound_name..".mp3"
        local sound =  sound_list[sound_name] or {path=path,effectPath=CCFileUtils:sharedFileUtils():fullPathForFilename(path),}
        local effectPath = sound.effectPath or ""
        if effectPath~='' then 
            SimpleAudioEngine:sharedEngine():playEffect(effectPath)
        end
    end
end

