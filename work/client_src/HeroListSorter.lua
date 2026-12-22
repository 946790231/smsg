
HeroListSorter = {}

--星级比较 返回0则相等，返回<0，a星小于b星
function HeroListSorter.compareStarAsc(a,b)
    return a.heroStar - b.heroStar
end
--品质比较
function HeroListSorter.compareColorAsc(a,b)
    return a.color - b.color
end
--等级比较
function HeroListSorter.compareLevelAsc(a,b)
    return a.level - b.level
end

--ID比较
function HeroListSorter.compareUhidAsc(a,b)
	if a.systemHeroId > b.systemHeroId  then
        return 1
    elseif a.systemHeroId < b.systemHeroId  then
        return -1
    else
        return 0
    end
end

--星级比较 返回0则相等，返回<0，a星大于b星
function HeroListSorter.compareStarDesc(a,b)
    return -1*HeroListSorter.compareStarAsc(a,b)
end
--品质比较
function HeroListSorter.compareColorDesc(a,b)
    return -1*HeroListSorter.compareColorAsc(a,b)
end
--等级比较
function HeroListSorter.compareLevelDesc(a,b)
    return -1*HeroListSorter.compareLevelAsc(a,b)
end

--ID比较
function HeroListSorter.compareUhidDesc(a,b)
    return -1*HeroListSorter.compareUhidAsc(a,b)
end

--是否为大财主
function isTheRich(userHeroId)
	local id = tostring(userHeroId or "")
	if id == "873" or id == "892" or id == "893" or id == "1445" or id == "1446" then
		return true
	else
		return false
	end
end

--是否大财主升序
function HeroListSorter.compareTheRichAsc(a,b)
    local ar = isTheRich(a.systemHeroId or a.userHeroId)
    local br = isTheRich(b.systemHeroId or b.userHeroId)
    if ar and not br then
        return 1
    elseif not ar and br then
		return -1
    else 
		return 0
    end
end

--是否大财主
function HeroListSorter.compareTheRichDesc(a,b)
    return -1*HeroListSorter.compareTheRichAsc(a,b)
end

--是否为沙场兵
function isBattleFieldSoldier(userHeroId)
	local id = tostring(userHeroId or "")
	if id == "681" or id == "894" or id == "895" or id == "1447" or id == "1448" or id == "1450" then
		return true
	else
		return false
	end
end

--是否沙场兵升序
function HeroListSorter.compareBattleFieldSoldierAsc(a,b)
    local ar = isBattleFieldSoldier(a.systemHeroId or a.userHeroId)
    local br = isBattleFieldSoldier(b.systemHeroId or b.userHeroId)
    if ar and not br then     
	   return 1
    elseif not ar and br then
        return -1
    else
		return 0
    end
end

--是否沙场兵
function HeroListSorter.compareBattleFieldSoldierDesc(a,b)
    return -1*HeroListSorter.compareBattleFieldSoldierAsc(a,b)
end


--是否上阵,<0
function HeroListSorter.compareCanUpgradeAsc(a,b)
    if a.can_upgrade and not b.can_upgrade then
        return 1
    elseif not a.can_upgrade and b.can_upgrade then
        return -1
    else
        return 0
    end
end

--是否上阵,<0则b未上阵，a上阵  =0，则都上或都未上
function HeroListSorter.compareCanUpgradeDesc(a,b)
    return -1*HeroListSorter.compareCanUpgradeAsc(a,b)
end


--是否上阵,<0则a未上阵，b上阵  =0，则都上或都未上
function HeroListSorter.compareOnlineAsc(a,b)
    if a.pos > 0 and b.pos <= 0 then
        return 1
    elseif a.pos <= 0 and b.pos > 0 then
        return -1
    else
        return 0
    end
end

--是否上阵,<0则b未上阵，a上阵  =0，则都上或都未上
function HeroListSorter.compareOnlineDesc(a,b)
    return -1*HeroListSorter.compareOnlineAsc(a,b)
end

function HeroListSorter.compareWithGod(a,b)
    if a.isArms > b.isArms then
        return -1
    elseif a.isArms < b.isArms then
        return 1
    else
        return 0
    end
end

local function DoSortHeroList(heroList,compareFuns)
    if not heroList then return end
    table.sort(heroList,function(a,b) 
	   for i=1,#compareFuns do
            local fun = compareFuns[i]
            local result = fun(a,b)
            if result<0 then
                return true
            elseif result>0 then
                return false
            end
        end
    end)
end

--按等级，品质，星级降序
function HeroListSorter.LevelStarColorDesc(heroList)
    local compareFuns = {}
    table.insert(compareFuns,HeroListSorter.compareLevelDesc)
	table.insert(compareFuns,HeroListSorter.compareColorDesc)
    table.insert(compareFuns,HeroListSorter.compareStarDesc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)

    DoSortHeroList(heroList,compareFuns)
end

--按 等级，星级，品质升序
function HeroListSorter.LevelStarColorAsc(heroList)
    local compareFuns = {}
	table.insert(compareFuns,HeroListSorter.compareLevelAsc)
	table.insert(compareFuns,HeroListSorter.compareStarAsc)   
	table.insert(compareFuns,HeroListSorter.compareColorAsc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)
    DoSortHeroList(heroList,compareFuns)
end

--出售武将列表排序
function HeroListSorter.RichLevelStarColorAscSoldier(heroList)
    local compareFuns = {}
	table.insert(compareFuns,HeroListSorter.compareTheRichAsc)
	table.insert(compareFuns,HeroListSorter.compareLevelDesc)
    table.insert(compareFuns,HeroListSorter.compareStarDesc)
	table.insert(compareFuns,HeroListSorter.compareColorDesc)
    table.insert(compareFuns,HeroListSorter.compareBattleFieldSoldierAsc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)
    DoSortHeroList(heroList,compareFuns)
end

--武将列表排序
function HeroListSorter.PositionLevelStarColorDescRichSoldier(heroList)
    local compareFuns = {}
    table.insert(compareFuns,HeroListSorter.compareOnlineDesc)
    table.insert(compareFuns,HeroListSorter.compareLevelDesc)
    table.insert(compareFuns,HeroListSorter.compareStarDesc)
	table.insert(compareFuns,HeroListSorter.compareColorDesc)	
	table.insert(compareFuns,HeroListSorter.compareTheRichAsc)
	table.insert(compareFuns,HeroListSorter.compareBattleFieldSoldierAsc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)
    DoSortHeroList(heroList,compareFuns)
end

--更换武将列表排序
function HeroListSorter.LevelStarColorDescRichSoldier(heroList)
    local compareFuns = {}
    table.insert(compareFuns,HeroListSorter.compareLevelDesc)
    table.insert(compareFuns,HeroListSorter.compareStarDesc)
	table.insert(compareFuns,HeroListSorter.compareColorDesc)	
	table.insert(compareFuns,HeroListSorter.compareTheRichAsc)
	table.insert(compareFuns,HeroListSorter.compareBattleFieldSoldierAsc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)
    DoSortHeroList(heroList,compareFuns)
end

--吞噬武将列表排序
function HeroListSorter.SoldierLevelStarColorAscRich(heroList)
    local compareFuns = {}
	table.insert(compareFuns,HeroListSorter.compareBattleFieldSoldierAsc)
	table.insert(compareFuns,HeroListSorter.compareLevelDesc)
    table.insert(compareFuns,HeroListSorter.compareStarDesc)
	table.insert(compareFuns,HeroListSorter.compareColorDesc)
	table.insert(compareFuns,HeroListSorter.compareTheRichAsc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)
    DoSortHeroList(heroList,compareFuns)
end

--按上阵武将，等级，星级，品质降序
function HeroListSorter.PositionLevelStarColorDesc(heroList)
    local compareFuns = {}
    table.insert(compareFuns,HeroListSorter.compareOnlineDesc)
    table.insert(compareFuns,HeroListSorter.compareLevelDesc)
    table.insert(compareFuns,HeroListSorter.compareStarDesc)
	table.insert(compareFuns,HeroListSorter.compareColorDesc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)

    DoSortHeroList(heroList,compareFuns)
end


--按可进阶，上阵武将，等级，星级，品质降序
function HeroListSorter.CanupgradePositionLevelStarColorDesc(heroList)
    local compareFuns = {}
	table.insert(compareFuns,HeroListSorter.compareCanUpgradeDesc)
    table.insert(compareFuns,HeroListSorter.compareOnlineDesc)
    table.insert(compareFuns,HeroListSorter.compareLevelDesc)
    table.insert(compareFuns,HeroListSorter.compareStarDesc)
	table.insert(compareFuns,HeroListSorter.compareColorDesc)
	table.insert(compareFuns,HeroListSorter.compareUhidAsc)
	
    DoSortHeroList(heroList,compareFuns)
end

--按照是否拥有神器 ，等级排序
function HeroListSorter.hasGodEquipAndLever(heroList)
    local compareFuns = {}
    table.insert(compareFuns,HeroListSorter.compareWithGod)
    table.insert(compareFuns,HeroListSorter.compareLevelDesc)
    DoSortHeroList(heroList,compareFuns)
end

--按出售价格升序
function HeroListSorter.PriceAsc(heroList)
    if not heroList then return end
	table.sort(heroList,function(a,b) 
        return a.price < b.price
	end)
end

--按排行降序序
function HeroListSorter.RankDesc(heroList)
    if not heroList then return end
	table.sort(heroList,function(a,b) 
        return a.rank < b.rank
	end)
end