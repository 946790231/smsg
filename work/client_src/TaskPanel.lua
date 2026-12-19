--任务页逻辑
--Erica
--
require("GiftDetailsUIPanel")

TaskPanel = {
panel = nil,
waitingUIPanle,
g_listView_offy = nil,
centerUIPanel = nil,
}

local function taskRewardNum(n)
    n = tonumber(n) or 0
    if n >= 10000 then
        local w = n / 10000
        if w == math.floor(w) then
            return tostring(w).."万"
        end
        return string.format("%.1f万", w)
    end
    return tostring(n)
end

local function taskRewardText(dropTool)
    if not dropTool then return "" end
    local parts = {}
    for i = 1, #dropTool do
        local r = dropTool[i]
        local tt = r.tt or 1001
        local num = tonumber(r.cnt) or 0
        if num > 0 then
            local name
            if tt == 2 then
                name = "银币"
            elseif tt == 1 then
                name = "元宝"
            else
                local tool = StaticDataManager.getToolById(r.tid)
                name = (tool and tool.name) or ("道具"..tostring(r.tid))
            end
            table.insert(parts, name.."×"..taskRewardNum(num))
        end
    end
    return table.concat(parts, " ")
end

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
		local pos_icon_x,pos_icon_y = item.task_icon:getPosition()
		local iconSize = item.task_icon:getContentSize()
		if math.abs(x-pos_x) <contentSize.width/2 and math.abs(y-pos_y)<contentSize.height/2 and item.data.status == 1 then
			TaskPanel_AwardTask(item.data.taskid)
			BtnSoundEffect()
		elseif math.abs(x-pos_icon_x) <iconSize.width/2 and math.abs(y-pos_icon_y)<iconSize.height/2 then
			local giftDetails = GiftDetailsUIPanel:New()
			local p = giftDetails:Create(item.data.dropTool or {})
			self.centerUIPanel = giftDetails
			self.centerUIPanel:Show()
			self.panel.layer:addChild(p.layer)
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

		-- 任务描述 + 奖励内容直接显示在任务条目上；点击左侧头像可打开奖励图标详情
		local rewardText = data.rewardText or taskRewardText(data.dropTool)
		local desc = data.taskDesc or ""
		if rewardText ~= "" then
			item.dis_value:setString(desc.."\n奖励："..rewardText)
		else
			item.dis_value:setString(desc)
		end
		if not item._taskBaseY then
			item._taskBaseY = {
				name = item.list_name:getPositionY(),
				desc = item.dis_value:getPositionY(),
				get = item.get_task:getPositionY(),
				value = item.task_value:getPositionY(),
			}
		end
		pcall(function() item.dis_value:setFontSize(11) end)
		pcall(function() item.dis_value:setDimensions(CCSize(200, 0)) end)
		pcall(function() item.dis_value:setHorizontalAlignment(kCCTextAlignmentLeft) end)
		pcall(function() item.get_task:setFontSize(11) end)
		pcall(function()
			item.list_name:setPositionY(item._taskBaseY.name + 9)
			item.dis_value:setPositionY(item._taskBaseY.desc - 2)
			item.get_task:setPositionY(item._taskBaseY.get - 11)
			item.task_value:setPositionY(item._taskBaseY.value - 11)
		end)
	end

	function TaskPanel_freshList()
		local  list = {}
        self.data = DataManager.getTaskData() or {}
        for i,v in ipairs(self.data) do
        	if v.type ~= 3 then
        		v.rewardText = taskRewardText(v.dropTool)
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

	-- 领取任务后播放获得物品/银币/元宝的盒子开启动画
	function TaskPanel_showRewardFlash(dt)
		if not self.panel or not dt then return end
		local dropList = {
			hls = dt.hls or {},
			eqs = dt.eqs or {},
			tls = dt.tls or {},
			co = dt.co or 0,
			gd = dt.gd or 0,
		}
		if #dropList.hls == 0 and #dropList.eqs == 0 and #dropList.tls == 0
				and dropList.co <= 0 and dropList.gd <= 0 then
			return
		end
		require('EffectUtils')
		EffectUtils.DropFlash(self.panel.layer, dropList)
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
	if self.centerUIPanel then
		self.centerUIPanel:Hide()
		self.centerUIPanel:Release()
		self.centerUIPanel = nil
	end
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
