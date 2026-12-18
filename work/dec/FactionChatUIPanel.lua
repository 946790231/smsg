require("ChatFilter")
--帮派聊天界面
FactionChatUIPanel = {}
function FactionChatUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionChatUIPanel:Create(para)
	local p_name = "FactionChatUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
    if FactionOwnUIPanel_hideNotice then
         FactionOwnUIPanel_hideNotice()
     end

    --添加过滤器
    self.chatFilter = ChatFilter:New()

     --contentLayer
    local contentLayer = CCLayer:create()
   	 --滚动条
    local scrollView=CCScrollView:create()
    scrollView:setDirection(1) --垂直方向
    scrollView:setContainer(contentLayer)
    scrollView:setViewSize(CCSizeMake(380,330))
    scrollView:setPosition(ccp(50,180))
    self.panel.layer:addChild(scrollView)


    function FactionChatUIPanel_initScrollView()
    	contentLayer:removeAllChildrenWithCleanup(true)
    	scrollView:setContentOffset(ccp(0,0)) --清楚历史记录
    	local list = MsgManager.getFactionMsg()
    	local offy = 8
    	local MaxSize = 0
    	self.msgSpriteList = {}
    	for i,v in ipairs(list) do
    		local sp = MsgHelper.getLableSprite(v.value)
    		contentLayer:addChild(sp)
    		MaxSize = MaxSize + sp.height + offy
    		table.insert(self.msgSpriteList,sp)
    	end
    	MaxSize = MaxSize > 330 and MaxSize or 330
    	contentLayer:setContentSize(CCSize(380,MaxSize))
    	for j,k in ipairs(self.msgSpriteList) do
    		local y = 0
    		if j > 1 then
    			y = self.msgSpriteList[j-1]:getPositionY() - self.msgSpriteList[j-1].height - offy
    		else
    			y = MaxSize
    		end
    		k:setPosition(ccp(0,y))
    	end
    end

    function FactionChatUIPanel_netReflesh()
    	FactionChatUIPanel_initScrollView()
    end

    function FactionChatUIPanel_sendCall(msgObj)
    	self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips("发送成功")
			local msg = {}
			msg.channel = 4
			msg.rUserName = DataManager.getNickName()
			msg.userName = DataManager.getNickName()
			msg.level = DataManager.getUserLevel()
			msg.vipLevel = DataManager.getVipLevel()
			msg.content = self.panel.input_txt:getText()
			msg.uid = msgObj.dt.userId
			MsgManager.pushMsg(msg)
			self.panel.input_txt:setText("")
			FactionChatUIPanel_initScrollView()
			self.chatFilter:checkSaveTimes()
		elseif msgObj.rc == 2001 then
			Tips("内容大于50个字")
		elseif msgObj.rc == 2007 then
			Tips("有敏感字")
		end
	end

    function FactionChatUIPanel_send()
    	local content = self.panel.input_txt:getText()
    	if not content or content == "" then Tips("请输入聊天内容") return end
    	local data = {channel=4,tuName=nil,content=content}
    	local statu = self.chatFilter:filter(data.content)
    	if statu == CHAT_SUCC  then
	    	self:showWaiting()
    		NetReq.Chat_sendMessage(data)
	    elseif statu ==HIGH_FP_FORBID_STATUS then
	    	Tips("您打字太快了，请休息下~~")
	    elseif statu == SAME_FORBID_STATUS then
	    	Tips("您被禁言了")
    	end
	end
	FactionChatUIPanel_initScrollView()
    self.panel.button_send_btn.item:registerScriptTapHandler(function() FactionChatUIPanel_send() end)
    return panel
end

--退出
function FactionChatUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionChatUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FactionChatUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function FactionChatUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionChatUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end