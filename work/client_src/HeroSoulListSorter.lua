-- 武魂排序
-- LR
HeroSoulListSorter = {}

--品质比较
function HeroSoulListSorter.compareColorAsc(a,b)
    return a.color - b.color
end

--等级比较
function HeroSoulListSorter.compareLevelAsc(a,b)
    return a.level - b.level
end

-- 属性类型比较
function HeroSoulListSorter.compareAttrTypeAsc(a,b)
    return a.attrType - b.attrType
end

--品质比较
function HeroSoulListSorter.compareColorDesc(a,b)
    return -1*HeroSoulListSorter.compareColorAsc(a,b)
end

--等级比较
function HeroSoulListSorter.compareLevelDesc(a,b)
    return -1*HeroSoulListSorter.compareLevelAsc(a,b)
end

-- 类型比较
function HeroSoulListSorter.compareAttrTypeDesc(a,b)
     return -1*HeroSoulListSorter.compareAttrTypeAsc(a,b)
end

--是否上阵,<0则a未上阵，b上阵  =0，则都上或都未上
function HeroSoulListSorter.compareOnlineAsc(a,b)
    -- if a.pos > 0 and b.pos <= 0 then
    --     return -1
    -- elseif a.pos <= 0 and b.pos > 0 then
    --     return 1
    -- else
    --     return 0
    -- end
    return a.pos - b.pos 
end

--是否上阵,<0则b未上阵，a上阵  =0，则都上或都未上
function HeroSoulListSorter.compareOnlineDesc(a,b)
    return -1*HeroSoulListSorter.compareOnlineAsc(a,b)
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

--按上阵升序，类型升序，等级，品质降序
function HeroSoulListSorter.PositionLevelStarColorDesc(heroList)
    local compareFuns = {}
    table.insert(compareFuns,HeroSoulListSorter.compareOnlineAsc)
    table.insert(compareFuns,HeroSoulListSorter.compareAttrTypeAsc)
    table.insert(compareFuns,HeroSoulListSorter.compareLevelDesc)
	table.insert(compareFuns,HeroSoulListSorter.compareColorDesc)
    DoSortHeroList(heroList,compareFuns)
end

