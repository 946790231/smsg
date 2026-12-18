--任务页逻辑
--Erica
--

TaskPanel = {
panel = nil,
waitingUIPanle,
g_listView_offy = nil,
}

function TaskPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function TaskPanel:Create(para)
    local p_name = "TaskUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer

    

    local data = {
        -- {taskName="任务名称",taskDesc="拿下荆州",task_value="1/1",icon='common/head_img_normal.png'},
		-- {taskName="任务名称",taskDesc="拿下荆州",task_value="1/1",icon='common/head_img_normal.png'},
		-- {taskName="任务名称",taskDesc="拿下荆州",task_value="1/1",icon='common/head_img_normal.png'},
		-- {taskName="任务名称",taskDesc="拿下荆州",task_value="1/1",icon='common/head_img_normal.png'},
		-- {taskName="任务名称",taskDesc="拿下荆州",task_value="1/1",icon='common/head_img_normal.png'},
		-- {taskName="任务名称",taskDesc="拿下荆州",task_value="1/1",icon='common/head_img_normal.png'},
		-- {taskName="任务名称",taskDesc="拿下荆州",task_value="1/1",icon='common/head_img_normal.png'},
    }

    local idx = {
        item_list_name = "taskName",				--任务名称
        item_dis_value = "taskDesc",				--任务描述
        item_task_value = "task_value",				--任务数据		
		item_task_value_finished = "task_value",	
		item_task_icon = "icon",					--头像Icon
    }
	
	--触摸回调
	function TaskPanel_ItemCall(item,x,y)
		local pos_x,pos_y = item.task_statu_bg:getPosition()
		local contentSize = item.task_statu_bg:getContentSize()
		if math.abs(x-pos_x) <contentSize.width/2 and item.data.status == 1 then 
			TaskPanel_AwardTask(item.data.taskid) 
			BtnSoundEffect()
		end
	end
    
    --领取任务
    function TaskPanel_AwardTask(taskid)
    	self:showWaiting()
    	NetReq.getTasksOnline(taskid)
    end

	local function OnItemShowCallback(scroll_view,item,data,i)
		local sprite = nil		
		local sprite_bg = nil			
		if data.status == 0 then
			sprite = "5.UITask/doing_task_txt_img.png"
			sprite_bg = "common/button94_disable.png"
			item.task_value:setFntFile("fnt/task_unfinished_num.fnt")
		elseif data.status == 1 then
			sprite = "5.UITask/get_task_txt_img.png"
			sprite_bg = "common/button94_normal.png"
			--item.task_statu_btn.item:registerScriptTapHandler(function() TaskPanel_AwardTask(i) BtnSoundEffect()  end)	
			item.task_value:setFntFile("fnt/task_finished_num.fnt")
		end
		item.task_statu_bg:setDisplayFrame(GetDisplayFrame(sprite_bg))
		item.task_statu:setDisplayFrame(GetDisplayFrame(sprite))
	end	
	
	function TaskPanel_freshList() 	
		local  list = {}
        self.data = DataManager.getTaskData() or {}
        for i,v in ipairs(self.data) do
        	if v.type ~= 3 then
        		table.insert(list,v)
        	end
        end
        self.data = list
        table.sort(self.data,function(a,b) 
			
			if a.status>0 and b.status<=0 then
				return true
			elseif a.status<=0 and b.status>0 then
				return false
			else
				return a.sort < b.sort				
			end
		end)
		self.panel:InitListView(self.data,idx,OnItemShowCallback,TaskPanel_ItemCall,self.g_listView_offy)	
	end
	
	function TaskPanel_NetfreshList(result) 	
		self:hideWaiting()
		self.g_listView_offy = self.panel:getListViewOffY()
		if result == 1000 then
			TaskPanel_freshList() 
			Tips("任务奖励领取成功！")
		elseif result == 2001 then
			Tips("任务未完成")
		elseif result == 2002 then
			Tips("任务已领取")
		else
			Tips("任务奖励领取失败，请重试！")
		end
		NotificationManager.refreshMenuNotification()
	end
	
	function TaskPanel_InsertTaskList(result) 	
		if result == 1000 then
			TaskPanel_freshList() 
		end
		NotificationManager.refreshMenuNotification()
	end
	TaskPanel_freshList()
	function TaskPanel_Ontouch(e,x,y)
		return true
	end
	
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step8)
	
    return self.panel
end

--退出
function TaskPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TaskPanel:Hide()
	if self.panel then
		cclog("TaskPanel Hide")
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function TaskPanel:Show()
	if self.panel then
		cclog("TaskPanel Show")
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(TaskPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function TaskPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TaskPanel:hideWaiting()
    WaitingUIPanel_Hide()
end