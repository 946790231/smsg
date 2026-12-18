
HeroInfoHelper =  {}

--向武将bean中添加技能信息
function HeroInfoHelper.buildHeroBeanForHandbook(heroBean)
	local plan1 = DataManager.getSkillData(heroBean.plan)
	if plan1 then
		heroBean.planSkillName = plan1.name
		heroBean.planSkill = plan1.name .. "-" .. plan1.remark
		heroBean.planResId = plan1.imgId
	else
		heroBean.planSkillName = ""
		heroBean.planSkill = "" 
		heroBean.planResId = -1
	end
	
	local plan2 = DataManager.getSkillData(heroBean.normalPlan)
	if plan2 then
		heroBean.normalSkillName = plan2.name
		heroBean.normalSkill = plan2.name .. "-" .. plan2.remark
		heroBean.normalResId = plan2.imgId
	else
		heroBean.normalSkillName = ""
		heroBean.normalSkill = "" 
		heroBean.normalResId = -1
	end	
	local skill1 = DataManager.getSkillData(heroBean.skill1)
	if skill1 then
		heroBean.skillName1 = skill1.name
		heroBean.skillInfo1 = skill1.name .. "-" .. skill1.remark
		heroBean.skillResId1 = skill1.imgId
	else
		heroBean.skillName1 = ""
		heroBean.skillInfo1 = ""				--天赋技能1ID
		heroBean.skillResId1 = -1
	end
	
	local skill2 = DataManager.getSkillData(heroBean.skill2)
	if skill2 then
		heroBean.skillName2 = skill2.name
		heroBean.skillInfo2 = skill2.name .. "-" .. skill2.remark
	else
		heroBean.skillName2 = ""
		heroBean.skillInfo2 = ""				--天赋技能2ID
	end
	
	local skill3 = DataManager.getSkillData(heroBean.skill3)
	if skill3 then
		heroBean.skillName3 = skill3.name
		heroBean.skillInfo3 = skill3.name .. "-" .. skill3.remark	
	else
		heroBean.skillName3 = ""
		heroBean.skillInfo3 = ""				--天赋技能3ID
	end
	
	local skill4 = DataManager.getSkillData(heroBean.skill4)
	if skill4 then
		heroBean.skillName4 = skill4.name
		heroBean.skillInfo4 = skill4.name .. "-" .. skill4.remark
	else
		heroBean.skillName4 = ""
		heroBean.skillInfo4 = ""				--天赋技能4ID
	end

	local ritualSkill = DataManager.getSkillData(heroBean.BloodSacrificeSkillID)
    
    if ritualSkill then
       heroBean.ritualSkillName=ritualSkill.name
       heroBean.ritualSkillInfo = ritualSkill.name .. "-" .. ritualSkill.remark
	   heroBean.ritualSkillResId = ritualSkill.imgId
    else
       heroBean.ritualSkillName=''
       heroBean.ritualSkillInfo = ''
	   heroBean.ritualSkillResId = -1
    end
    
	
	local data1 = DataManager.getSkillData(heroBean.passive1)
	if data1 then
		heroBean.passiveName1 = data1.name
		heroBean.passiveInfo1 = data1.name .. "-" .. data1.remark
		heroBean.passiveResId1 = data1.imgId
	else
		heroBean.passiveName1 = ""
		heroBean.passiveInfo1 = ""				--被动技能1ID
		heroBean.passiveResId1 = -1
	end
	
	local data2 = DataManager.getSkillData(heroBean.passive2)
	if data2 then
		heroBean.passiveName2 = data2.name
		heroBean.passiveInfo2 = data2.name .. "-" .. data2.remark
		heroBean.passiveResId2 = data2.imgId
	else
		heroBean.passiveName2 = ""
		heroBean.passiveInfo2 = ""				--被动技能2ID
		heroBean.passiveResId2 = -1
	end
	
	local data3 = DataManager.getSkillData(heroBean.passive3)
	if data3 then
		heroBean.passiveName3 = data3.name
		heroBean.passiveInfo3 = data3.name .. "-" .. data3.remark
		heroBean.passiveResId3 = data3.imgId
	else
		heroBean.passiveName3 = ""
		heroBean.passiveInfo3 = ""				--被动技能3ID
		heroBean.passiveResId3 = -1
	end
	
	local data4 = DataManager.getSkillData(heroBean.passive4)
	if data4 then
		heroBean.passiveName4 = data4.name
		heroBean.passiveInfo4 = data4.name .. "-" .. data4.remark
		heroBean.passiveResId4 = data4.imgId
	else
		heroBean.passiveName4 = ""
		heroBean.passiveInfo4 = ""				--被动技能4ID
		heroBean.passiveResId4 = -1
	end

	local data5 = DataManager.getSkillData(heroBean.passive5)
	if data5 then
		heroBean.passiveName5 = data5.name
		heroBean.passiveInfo5 = data5.name .. "-" .. data5.remark
		heroBean.passiveResId5 = data5.imgId
	else
		heroBean.passiveName5 = ""
		heroBean.passiveInfo5 = ""				--被动技能4ID
		heroBean.passiveResId5 = -1
	end

	local data6 = DataManager.getSkillData(heroBean.passive6)
	if data6 then
		heroBean.passiveName6 = data6.name
		heroBean.passiveInfo6 = data6.name .. "-" .. data6.remark
		heroBean.passiveResId6 = data6.imgId
	else
		heroBean.passiveName6 = ""
		heroBean.passiveInfo6 = ""				--被动技能4ID
		heroBean.passiveResId6 = -1
	end

	--武将专属套装技能
	if heroBean.ExclusivePackageID and heroBean.ExclusivePackageID ~= 0 then
		local exclusivePackageSkill = DataManager.getSkillData(heroBean.ExclusivePackageID)
		if exclusivePackageSkill then
			heroBean.exclusivePackageSkillName = exclusivePackageSkill.name
			heroBean.exclusivePackageSkillInfo = exclusivePackageSkill.name .. "-" .. exclusivePackageSkill.remark
		else
			heroBean.exclusivePackageSkillName = ""
			heroBean.exclusivePackageSkillInfo = ""
		end
	end
    return heroBean
end

--将武将技术组织成列表
function HeroInfoHelper.buildSkillDataList(heroBean)
    local data = {}
    		--技能列表
	data[1] = {}
	data[2] = {}
	data[3] = {}
	data[1].skillInfo = "主动技能:"
	data[2].skillInfo = heroBean.planSkill
    

	data[3].skillInfo = "天赋技能:"		
	if heroBean.skillInfo1 ~="" then
		tmpSkillNum = 5
		data[4] = {}
		data[4].skillInfo = heroBean.skillInfo1
	end
	if heroBean.skillInfo2 ~="" then
		tmpSkillNum = 6
		data[5] = {}
		data[5].skillInfo = heroBean.skillInfo2
	end
	if heroBean.skillInfo3 ~="" then
		tmpSkillNum = 7
		data[6] = {}
		data[6].skillInfo = heroBean.skillInfo3
	end
	if heroBean.skillInfo4 ~="" then
		tmpSkillNum = 8
		data[7] = {}
		data[7].skillInfo = heroBean.skillInfo4
	end
	if heroBean.skillInfo1 == "" 
		and heroBean.skillInfo2 == "" 
		and heroBean.skillInfo3 == "" 
		and heroBean.skillInfo4 == "" then
		
		data[4] = {}
		data[4].skillInfo = "无"
		tmpSkillNum = 5
	end

	data[tmpSkillNum] = {}
	data[tmpSkillNum].skillInfo = "血祭技能:"
	data[tmpSkillNum].isTitle = true
    tmpSkillNum = tmpSkillNum + 1
    if heroBean.BloodSacrificeSkillID and heroBean.BloodSacrificeSkillID ~= 0 then

       local ritualSkillInfo = DataManager.getSkillData(heroBean.BloodSacrificeSkillID) or ''
       data[tmpSkillNum] = {} 
       data[tmpSkillNum].skillInfo = ritualSkillInfo.remark
    else
       data[tmpSkillNum] = {}
       data[tmpSkillNum].skillInfo = "无"
    end
    tmpSkillNum = tmpSkillNum + 1

	data[tmpSkillNum] = {}
	data[tmpSkillNum].skillInfo = "组合技能:"	
	data[tmpSkillNum].isTitle = true	
	local tmpComSkill = DataManager.getHeroCombinationSkillList(heroBean.heroId) or {}		
	for i=1, #tmpComSkill do
		data[tmpSkillNum+i] = {}
		data[tmpSkillNum+i].skillInfo = tmpComSkill[i].skillName .. "-" ..tmpComSkill[i].skillDesc
	end
	if #tmpComSkill == 0 then
		data[tmpSkillNum+1] = {}
		data[tmpSkillNum+1].skillInfo = "无"
	end	

	--新增一个专属套装技能
	if heroBean.ExclusivePackageID and heroBean.ExclusivePackageID ~= 0 then
		local index = tmpSkillNum + #tmpComSkill
		data[index] = {}
		data[index].skillInfo = "套装组合技能"
		data[index].isTitle = true
		data[index+1] = {}
		data[index+1].skillInfo = heroBean.exclusivePackageSkillInfo
	end
    
    data[1].isTitle = true
    data[3].isTitle = true
   
    
    return data
end