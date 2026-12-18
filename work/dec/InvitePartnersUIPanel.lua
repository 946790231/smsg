--创建角色引导页逻辑
--ERICA
--
require("GiftDetailsUIPanel")
InvitePartnersUIPanel = {
panel = nil,
data = nil,
channel = nil,
centerUIPanel = nil,
}


function InvitePartnersUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function InvitePartnersUIPanel:Create(para)
	local p_name = "InvitePartnersUI"
    local panel = Panel:New()
	self.panel = panel
    self.panel:InitPanel(p_name)

     local idx = {
        item_list_name = "taskName",				--任务名称
        item_dis_value = "taskDesc",				--任务描述
        item_task_value = "task_value",				--任务数据		
		item_task_value_finished = "task_value",	
		item_task_icon = "icon",					--头像Icon
    }

    local user_id = DataManager.getUserPlayerId()
    self.panel.events_inviteID:setString(user_id) --设置用户邀请ID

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
			item.task_value:setFntFile("fnt/task_finished_num.fnt")
		elseif data.status == 2 then
			sprite = "5.UITask/getOver_txt_img.png"
			sprite_bg = "common/button94_disable.png"
			item.task_value:setFntFile("fnt/task_finished_num.fnt")
		end
		item.task_statu_bg:setDisplayFrame(GetDisplayFrame(sprite_bg))
		item.task_statu:setDisplayFrame(GetDisplayFrame(sprite))
		item.task_icon:setScaleX(0.72)--设置x缩放
		item.task_icon:setScaleY(0.75)--设置y缩放
    end

    function TaskPanel_ItemCall(item,x,y)
		local pos_x,pos_y = item.task_statu_bg:getPosition()
		local contentSize = item.task_statu_bg:getContentSize()
    local pos_gift_x,pos_gift_y = item.task_icon:getPosition()
    local gift_contentSize = item.task_statu_bg:getPosition()
		if math.abs(x-pos_x) <contentSize.width/2 and math.abs(y-pos_y)<contentSize.height/2 and item.data.status == 1 then 
			InvitePartnersUIPanel_AwardTask(item.data.taskid) 
			BtnSoundEffect()
    elseif math.abs(x-pos_gift_x) <contentSize.width/2 and math.abs(y-pos_gift_y)<contentSize.height/2 then
       local giftDetails = GiftDetailsUIPanel:New()
       local p = giftDetails:Create(item.data.dropTool or {})
       self.centerUIPanel = giftDetails
       self.centerUIPanel:Show()
       self.panel.layer:addChild(p.layer)
		end
    end

    --领取任务
    function InvitePartnersUIPanel_AwardTask(taskid)
    	self:showWaiting()
    	NetReq.getTasksOnline(taskid)
    end

    function InvitePartnersUIPanel_freshList()
    	local list = {}
    	self.data = DataManager.getTaskData() or {}
    	for i,v in ipairs(self.data) do
    		if v.type == 3 then
    			table.insert(list,v)
    		end
    	end
 		self.data = list
    	table.sort(self.data,function(a,b) --排序
			
			if a.status>0 and b.status<=0 then
				return true
			elseif a.status<=0 and b.status>0 then
				return false
			else
				return a.sort < b.sort				
			end
		end)
		self.panel:InitListView(self.data,idx,OnItemShowCallback,TaskPanel_ItemCall,nil,0)
    end
    InvitePartnersUIPanel_freshList()

    --服务端刷新
    function InvitePartnersUIPanel_netFreshList(result)
    	self:hideWaiting()
		if result == 1000 then
			InvitePartnersUIPanel_freshList() 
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

    --插入任务
    function InvitePartnersUIPanel_InsertTaskList(result) 	
		if result == 1000 then
			InvitePartnersUIPanel_freshList() 
		end
		NotificationManager.refreshMenuNotification()
	end



	function InvitePartnersUIPanel_getApkUrlRq(msgObj)
    	  self:hideWaiting()
    	  local content = ''..'我在玩《神魔三国》，'..DataManager.getShareContent(true)
          share(self.channel,content)
    end

    local function reqApkAndShareHandler(channel)
          NetReq.User_getShareGift()
          self.channel = channel
          local url = DataManager.getApkUrl()
          if url then 
          	  local content = ''..'我在玩《神魔三国》，'..DataManager.getShareContent(true)
              share(channel,content)
          else 
              self:showWaiting()
              NetReq.System_getApkUrl(3)
          end
    end


    local function shareClickHandler(i,item)
        if ConfigManager.getPid()== '1009' then 
           Tips("该功能暂时尚未开放")
           return 
        end


        if item == self.panel.xlweibo_btn_btn.item then
         		reqApkAndShareHandler(3) 
        --elseif item  == self.panel.weixin_btn_btn.item then
              -- reqApkAndShareHandler(3)
      -- elseif item == self.panel.xlweibo_btn_btn.item then 
               --reqApkAndShareHandler(1)
        end
    end


    --注册面板事件
    self.panel.xlweibo_btn_btn.item:registerScriptTapHandler(shareClickHandler)--点击新浪微博响应
    --self.panel.txweibo_btn_btn.item:registerScriptTapHandler(shareClickHandler)--点击腾讯微博响应
    --self.panel.weixin_btn_btn.item:registerScriptTapHandler(shareClickHandler)--点击微信响应
   -- self.panel.weixin_btn_btn:setVisible(false)
    return self.panel
end

--退出
function InvitePartnersUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self.data = nil
		self.channel = nil
		self = nil
	end
end

--隐藏
function InvitePartnersUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function InvitePartnersUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function InvitePartnersUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function InvitePartnersUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

function InvitePartnersUIPanel:hideCenterPanel()
	if  self.centerUIPanel then
		self.centerUIPanel:Hide()
		self.centerUIPanel:Release()
	end
end