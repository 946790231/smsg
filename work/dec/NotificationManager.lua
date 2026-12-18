require("DataManager")
--提醒类操作管理类
NotificationManager = {}

--创建普通通知
function NotificationManager.createNotification(scale)
	scale = scale or 1
	local task = CreateCCSprite("1.home/have_new_task.png")
	task:setScale(scale)
	local scaleAction = ActionHelper.createScaleActionForever(scale)
	return task,scaleAction
end

--显示活动通知
function NotificationManager.showActionNotification()
	local events,eventsAct=ActionHelper.createFrameAnim("event")
	if  DataManager.isShowEventTag() then
		events:runAction(eventsAct)
		return events
	end
	return nil
end

--显示菜单通知
--首页变动index-1  原来 3,4,6
function NotificationManager.showMenuNotification(index)
	local task,scaleAction = NotificationManager.createNotification()
	if index == 2 then
		if DataManager.isHaveNewTask() then
			task:runAction(scaleAction)
			return task
		end
	elseif index == 3 then
		if DataManager.isHaveNewHero() or DataManager.getUserToolDiscounts() == 1 then
			task:runAction(scaleAction)
			return task
		end
	elseif index == 6 then
		if DataManager.isNewEmail() then
			task:runAction(scaleAction)
			return task
		end
	elseif index == 4 then
		local act1 = DataManager.getBattleStartBOLisInfoByID(1)
		local act2 = DataManager.getBattleStartBOLisInfoByID(2)
		local act3 = DataManager.getBattleStartBOLisInfoByID(4)
		local boolean = false
		if act1 and act1.isStart == 1 then
			boolean = true
		elseif act2 and act2.isStart == 1 then
			boolean = true
		elseif act3 and act3.isStart == 1 then
			boolean = true
		end
		if boolean then
			task:runAction(scaleAction)
			return task
		end
	elseif index == 5 then
		if DataManager.getFunctionTips() then
			task:runAction(scaleAction)
			return task
		end
	end
	return nil
end

--显示小秘书通知
function NotificationManager.showNpcNotification()
	local task,scaleAction = NotificationManager.createNotification(0.7)
	local maxHp = DataManager.getPowerLimitByLevel(DataManager.getVipLevel())
	if DataManager.getUserInfo().power >= maxHp then
		task:runAction(scaleAction)
		return task
	elseif DataManager.isHaveNewTask() then
		task:runAction(scaleAction)
			return task
	elseif DataManager.isReachHeroBagLimit() then
		task:runAction(scaleAction)
			return task
	elseif DataManager.isReachEquipBagLimit() then
		task:runAction(scaleAction)
			return task
	end
	return nil
end

--刷新刷新通知
function NotificationManager.refreshMenuNotification()
	Main_freshMenuData()
end