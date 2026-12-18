-- 系统邮件逻辑文件

require("EmailDialogUIPanel")
EmailSystemUIPanel = {
panel = nil,
index=nil,
g_listView_offy=nil,
}

function EmailSystemUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end

--初始化入口
function EmailSystemUIPanel:Create()
    local p_name = "EmailSystemUI"
    self.panel = Panel:New()
	if not self.panel then
		return nil
	end
    self.panel:InitPanel(p_name)
	
	local curItem=nil

	local idx = {
		item_item_theme="tt",
        --item_item_info="content",
		-- item_item_send_time="send_time",	
		-- item_item_delete_time="delete_time",		
    }
	
	
	--删除弹框回调
	local deleteId
	local function ShowDeleteDialogCallBack(i)
		if i==1 then --确定
			self:showWaiting()
			NetReq.Email_delete(deleteId)
		end
	end
	
	--删除二次确认
	local function ShowDeleteDialog(msg)
		DialogPanel.ShowMsg(msg, 1, ShowDeleteDialogCallBack,nil,nil,nil)
	end
	
	--列表item点击回调
	local function EmailSystemUIPanel_ItemCall(item,x,y)
		if x>323 and x<413 and y<46 and y>5 then
			deleteId=item.data.mid
			cclog(deleteId)
			if item.data.rst==0 and item.data.tls and #item.data.tls>0 then
				ShowDeleteDialog("您还有附件没领取确定删除吗")
			else
				-- ShowDeleteDialog("您确定删除该邮件吗")
				ShowDeleteDialogCallBack(1)
			end
		else
			self:showWaiting()
			--更新为已读
			NetReq.Email_read(item.data.mid)--发给服务器标记已读
			curItem=item
			-- item.data.st=1
			-- DataManager.updateEmailByMid(item.data)
			-- item.read_txt:setVisible(true)
			
			-- local emailPanel=EmailDialogUIPanel:New()
			-- local emailDialog=emailPanel:Create(item.data)
			-- self.panel.layer:addChild(emailDialog.layer)
		end
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local icon--=CreateCCSprite("email/email_icon.png")
		
		if data.rst==0 then
			icon=CreateCCSprite("email/email_gift_icon.png")
		else
			icon=CreateCCSprite("email/email_icon.png")
		end
		if icon then
			icon:setPosition(item.head_box:getPosition())
			icon:setScale(0.75)
			item.itemLayer:addChild(icon)
		end
		
		-- cclog("data.ct:"..data.ct)
		--接收时间
		local ct=os.date("*t", data.ct/1000)

		local h=ct.hour
        
        if h>12 then 
           h= h-12
        end

		local m=ct.min
		local cTime="上午"
		if ct.hour>12 or (ct.hour==12 and m>0 ) then
			cTime="下午"
		end
		if m<10 then
			m="0"..m
		end
		cTime=cTime..h..":"..m
		item.item_send_time:setString(cTime)
		
		--删除时间
		local curServerTime=DataManager.getServerSystemTimeAtStart()
		local dTime=math.floor((data.et-curServerTime)/1000/3600/24)
		dTime=dTime.."天后自动删除"
		item.item_delete_time:setString(dTime)
		
		if data.st == 1 then
			item.read_txt:setVisible(true)
		end
		
		local content = data.content
		item.item_info:setString(string.sub(content,1,9))
		
	end	
	
	--读取邮件
	local emailData = DataManager.getEmailByType(Constant.email_type_system) or {}
	

	--根据mid降序
	local function sortFunc(a,b)
		if a.mid>b.mid then
			return true
		end
		return false
	end
	
	--列表刷新
	function EmailSystemUIPanel_freshList(data) 
	
		local emails=data or DataManager.getEmailByType(Constant.email_type_system) or {}
		table.sort(emails,sortFunc)
		-- local delTime=os.time()
		-- cclog(delTime)
		-- local d = math.floor(delTime/60/60/24/365)
		-- local h = math.floor(delTime/60/60)
		-- local m = math.floor(delTime/60) % 60
		-- local s = math.floor(delTime) % 60
		-- delTime=os.date("*t", delTime)
		-- cclogtab(delTime)
		-- cclog(d)
		-- emails={
		-- {
		-- theme="补偿奖励",
		-- info="维护延迟补偿奖励，对XX前注册的用户进行补偿。",
		-- send_time="发送时间:下午3:30",
		-- delete_time="99天后自动删除",
		-- rst=0,
		-- st=1,
		-- ct=os.time(),
		-- et=os.time(),
		-- },
		-- {
		-- theme="维护奖励",
		-- info="维护延迟补偿奖励，对XX前注册的用户进行补偿。",
		-- send_time="发送时间:下午10:30",
		-- delete_time="9天后自动删除",
		-- rst=0,
		-- st=1,
		-- ct=os.time(),
		-- et=os.time(),
		-- },
		-- }
		
		if #emails ==0 then
			self.panel.show_none_txt:setVisible(true)
		else
			self.panel.show_none_txt:setVisible(false)
		end
		
		self.g_listView_offy = self.panel:getListViewOffY() or nil
		self.panel:InitListView(emails,idx,OnItemShowCallback,EmailSystemUIPanel_ItemCall,self.g_listView_offy)
		
	end
	
	
	EmailSystemUIPanel_freshList(emailData)
	--个人邮件按钮
	self.panel.email_person_btn.item:registerScriptTapHandler(function()
	LayerManager.jump("EmailSystemUIPanel","EmailPersonUIPanel") 
	BtnSoundEffect()  BtnSoundEffect() end)
	
	--系统邮件按钮
	self.panel.email_system_btn.item:registerScriptTapHandler(function()  BtnSoundEffect() end)
	self.panel.email_delateAll_btn.item:registerScriptTapHandler(function() EmailSystemUIPanel_OneKeyCall() BtnSoundEffect()  end)
	--返回按钮绑定
	-- self.panel.back_txt_btn.item:registerScriptTapHandler(function() BtnSoundEffect() end)
	
		
	function EmailSystemUIPanel_Ontouch(e,x,y)
		return true
	end
	
	
	--读取邮件列表回调
	function EmailSystemUIPanel_getListRq()
		self:hideWaiting()
		EmailSystemUIPanel_freshList()
	end
	--读取邮件回调
	function EmailSystemUIPanel_readRq(msgObj)
		self:hideWaiting()
		if curItem then
			curItem.data.st=1
			DataManager.updateEmailByMid(curItem.data)
			curItem.read_txt:setVisible(true)
			
			local emailPanel=EmailDialogUIPanel:New()
			local emailDialog=emailPanel:Create(curItem.data)
			self.panel.layer:addChild(emailDialog.layer,10)
		else
			Tips("读取邮件错误")
		end
	end

	--确认框回调
	local function EmailSystemUIPanel_showCall(i)
		if i==1 then --确定
			self:showWaiting()
			NetReq.Email_deleteAll()
		end
	end

	--一键删除邮件按钮事件
	function EmailSystemUIPanel_OneKeyCall()
		local emailData = DataManager.getEmailByType(Constant.email_type_system) or {}
		if emailData == {} or #emailData == 0 then Tips("没有可删除的邮件") return end --没有邮件直接return
		DialogPanel.ShowMsg("是否一键删除所有已阅读的的邮件？", 1, EmailSystemUIPanel_showCall,nil,nil,nil)
	end
	
	--一键删除邮件回调
	function EmailSystemUIPanel_oneKeyDelete(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips("一键删除邮件成功")
			local list = msgObj.dt.mil
			for i,v in ipairs(list) do --获取到已经读取并且已经领取的邮件
				DataManager.deleteEmailByMid(list[i])
			end
			EmailSystemUIPanel_freshList() 
		elseif msgObj.rc == 2001 then
			Tips("无可删除的邮件")
		else
			Tips("服务器返回："..msgObj.rc)
		end
	end
	
	--删除邮件回调
	function EmailSystemUIPanel_deleteRq(msgObj)
		self:hideWaiting()
		
		if msgObj.rc==1000 then
			if deleteId then
				DataManager.deleteEmailByMid(deleteId)
				EmailSystemUIPanel_freshList() 
			end
		elseif msgObj.rc==2001 then
			Tips("邮件不存在")
		else
			Tips("删除失败 RC="..msgObj.rc)
		end
		
		
	end
	
	
	DataManager.setNewEmail(false)
	Main_freshMenuData()
	
    return self.panel
end

--是否有未读或者未领取的邮件
function EmailSystemUIPanel:hasNotReadAndAward()
	-- local emailData = DataManager.getEmailByType(Constant.email_type_system) or {}
	-- for i,v in ipairs(emailData) do
	-- 	if emailData[i].st == 0 or (emailData[i].rst == 0 and emailData[i].tls and #emailData[i].tls > 0) then
	-- 		return true
	-- 	end
	-- end
	-- return false
end

--退出
function EmailSystemUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EmailSystemUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EmailSystemUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(EmailSystemUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end


function EmailSystemUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function EmailSystemUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

