
EquipmentListSorter = {}

--星级比较 返回0则相等，返回<0，a星小于b星
function EquipmentListSorter.compareStarAsc(a,b)
    return a.equipStar - b.equipStar
end
--品质比较
function EquipmentListSorter.compareColorAsc(a,b)
    return a.equipColor - b.equipColor
end
--等级比较
function EquipmentListSorter.compareLevelAsc(a,b)
	if not a.equipLevel or not b.equipLevel then
		return -1
	else
		return a.equipLevel - b.equipLevel
	end
end

--星级比较 返回0则相等，返回<0，a星大于b星
function EquipmentListSorter.compareStarDesc(a,b)
    return -1*EquipmentListSorter.compareStarAsc(a,b)
end
--品质比较
function EquipmentListSorter.compareColorDesc(a,b)
    return -1*EquipmentListSorter.compareColorAsc(a,b)
end
--等级比较
function EquipmentListSorter.compareLevelDesc(a,b)
    return -1*EquipmentListSorter.compareLevelAsc(a,b)
end

--是否穿戴,<0
function EquipmentListSorter.compareCanUpgradeAsc(a,b)
	if not a.userHeroId then
		a.userHeroId = ""
	end
	if not b.userHeroId then
		b.userHeroId = ""
	end
    if #a.userHeroId>0 and #b.userHeroId<=0 then
		return 1
	elseif #a.userHeroId<=0 and #b.userHeroId>0 then
		return -1
    else
        return 0
    end
end

--是否穿戴,<0则b为穿戴，a穿戴  =0，则都穿戴或者未穿戴
function EquipmentListSorter.compareIsDressedDesc(a,b)
    return -1*EquipmentListSorter.compareCanUpgradeAsc(a,b)
end


local function DoSortequipmentList(equipmentList,compareFuns)
    if not equipmentList then return end
    table.sort(equipmentList,function(a,b) 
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
function EquipmentListSorter.LevelStarColorDesc(equipmentList)
    local compareFuns = {}
    table.insert(compareFuns,EquipmentListSorter.compareLevelDesc)
	table.insert(compareFuns,EquipmentListSorter.compareStarDesc)
	table.insert(compareFuns,EquipmentListSorter.compareColorDesc)
    
    DoSortequipmentList(equipmentList,compareFuns)
end

--按 等级，星级，品质升序
function EquipmentListSorter.LevelStarColorAsc(equipmentList)
    local compareFuns = {}
	table.insert(compareFuns,EquipmentListSorter.compareLevelAsc)
    table.insert(compareFuns,EquipmentListSorter.compareStarAsc)
	table.insert(compareFuns,EquipmentListSorter.compareColorAsc)

    DoSortequipmentList(equipmentList,compareFuns)
end

--按已穿戴，品质，等级，星级降序
function EquipmentListSorter.IsDressedLevelColorStarDesc(equipmentList)
    local compareFuns = {}
	table.insert(compareFuns,EquipmentListSorter.compareIsDressedDesc)
    table.insert(compareFuns,EquipmentListSorter.compareColorDesc)  
    table.insert(compareFuns,EquipmentListSorter.compareLevelDesc)
    table.insert(compareFuns,EquipmentListSorter.compareStarDesc)
    DoSortequipmentList(equipmentList,compareFuns)
end

--是改武将的专属神器排前面
function EquipmentListSorter.sortByExclusive(equipmentList,equipmentId)
   local list = {}
   local list1 = {}
   local list2 = {}
   for i,v in ipairs(equipmentList) do
        if v then
            cclog("equipmentList[i].equipId == equipmentId",equipmentList[i].equipId == equipmentId )
            if equipmentList[i].equipId == equipmentId then
                table.insert(list1,v)
            else
                table.insert(list2,v)
            end
        end
   end
   for i,v in ipairs(list1) do
       cclog("v.equipId1",v.equipId)
       table.insert(list,v)
   end
   for i,v in ipairs(list2) do
       table.insert(list,v)
   end
   for i,v in ipairs(list) do
       cclog("v.equipId2",v.equipId)
   end
   return list
end

--按照是否拥有神器 ，等级排序