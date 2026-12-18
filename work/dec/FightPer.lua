
FightPer = {}

function FightPer.saveFightResult(fightResult)
    if fightResult.type == 1 then--攻打副本
        if fightResult.dropList then 
            DataManager.insertHerosWithoutTranslate(fightResult.dropList.hls)--掉落武将列表
            DataManager.insertEquipmentsWithoutTranslate(fightResult.dropList.eqs)--掉落装备列表
    		DataManager.insertToolsWithoutTranslate(fightResult.dropList.tls)--掉落材料列表
            
            --保存新开放的关卡
            DataManager.saveForcesIdMax(fightResult.maxForcesId)        --最近开放的普通副本怪物id
            DataManager.saveEliteForcesIdMax(fightResult.maxEliteForcesId)  --最近开放的精英副本怪物id
            DataManager.saveForcesIdMaxSucc(fightResult.maxForcesIdSucc)--最近开放的普通副本怪物id，是否已打过
			DataManager.saveEliteForcesIdMaxSucc(fightResult.maxEliteForcesIdSucc)--最近开放的精英副本怪物id，是否已打过
            
            --增加攻击次数
            DataManager.increaseFightTimes(fightResult.forcesId)
        end
	elseif fightResult.type == 2 then--争霸
		DataManager.savePkTimes(fightResult.pkTimes)
	elseif fightResult.type == 3 then--攻塔 
		if fightResult.dropList then 
            DataManager.insertHerosWithoutTranslate(fightResult.dropList.hls)--掉落武将列表
            DataManager.insertEquipmentsWithoutTranslate(fightResult.dropList.eqs)--掉落装备列表
    		DataManager.insertToolsWithoutTranslate(fightResult.dropList.tls)--掉落材料列表
        end
	elseif fightResult.type == 4 then--boss战斗
		if fightResult.dropList then 
            DataManager.insertHerosWithoutTranslate(fightResult.dropList.hls)--掉落武将列表
            DataManager.insertEquipmentsWithoutTranslate(fightResult.dropList.eqs)--掉落装备列表
    		DataManager.insertToolsWithoutTranslate(fightResult.dropList.tls)--掉落材料列表
        end
	elseif fightResult.type == 5 then --百人斩
		--无需保存数据
    elseif fightResult.type == 11 then --器灵之战
        --增加攻击次数
        if fightResult.result ~= 3 then
            DataManager.insertHerosWithoutTranslate(fightResult.dropList.hls)--掉落武将列表
            DataManager.insertEquipmentsWithoutTranslate(fightResult.dropList.eqs)--掉落装备列表
            DataManager.insertToolsWithoutTranslate(fightResult.dropList.tls)--掉落材料列表
            DataManager.increaseFightTimes(fightResult.forcesId)
        end
    end
    
end