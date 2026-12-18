--邮件逻辑

EmailDialogUIPanel = {
panel = nil,
waitingUIPanle,
good_num=1,
product=nil,
}

function EmailDialogUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function EmailDialogUIPanel:Create(para)
    local p_name = "EmailDialogUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local panel = self.panel
	
	--设置邮件信息
	panel.txt_theme:setString(para.tt)--标题
	-- panel.txt_info:setString(para.content)--内容
	
	
	--信息区域设为滚动条
	-- local msg=ReadFileContentFromWritablePath("email.txt")
	local content=CCLabelTTF:create(para.content, "Arial", 16)
	content:setColor(ccc3(92,54,33))
	content:setDimensions(CCSize(332,0))
	content:setHorizontalAlignment(kCCTextAlignmentLeft)
	
	local size=(panel.dilalog_content_bg:getContentSize())
	size.height=panel.dilalog_content_bg:getContentSize().height-panel.dialog_attachment_bg:getContentSize().height-10
	local scrollView=CCScrollView:create()
	local contentLayer=CCLayer:create()
	contentLayer:addChild(content)
	
	scrollView:setDirection(1)
	scrollView:setViewSize(size)
	scrollView:setContainer(contentLayer)
	scrollView:setPosition(ccp(panel.dilalog_content_bg:getPositionX()-size.width/2,panel.dilalog_content_bg:getPositionY()-size.height/2+panel.dialog_attachment_bg:getContentSize().height/2+5))
	panel.layer:addChild(scrollView)
	if content:getContentSize().height>size.height then
		contentLayer:setPositionY(-math.abs(content:getContentSize().height-size.height))
		contentLayer:setContentSize(content:getContentSize())
		content:setPositionY(content:getContentSize().height/2)
	else
		contentLayer:setContentSize(CCSizeMake(size.width,size.height))
		content:setPositionY(size.height-content:getContentSize().height/2)
	end
	
	content:setPositionX(size.width/2)
	
	
	if  para.tls and #para.tls>0 then
		for i=1,4 do
			if para.tls[i] then
			local v=para.tls[i]
			local tool_num = v.cnt
			if v.tt == 6 or v.tt == 7 then
				tool_num = tool_num/5
			end
			local tool	= GetHeadByIdType(v.tid,v.tt,tool_num)--GetToolHead(tmp_v,v.cnt)
            tool:setScale(0.8)
			tool:setPosition(panel["attachment"..i]:getPosition())
			self.panel.layer:addChild(tool)
			
			end
			panel["attachment"..i]:setVisible(false)
		end
	else
		for i=1,4 do
				panel["attachment"..i]:setVisible(false)
		end
		
		panel.dialog_attachment_txt:setVisible(false)
		panel.dialog_attachment_bg:setVisible(false)
		panel.receive_txt:setVisible(false)
		panel.receive_txt_btn:setVisible(false)
	end
	
	--显示已经领取
	local function EmailDialogUIPanel_show_recive()
		for i=1,4 do
			if para.tls[i] then
				local recive=CreateCCSprite("email/recived_txt.png")
				local x=panel["attachment"..i]:getPositionX()-10
				local y=panel["attachment"..i]:getPositionY()+20
				recive:setPosition(ccp(x,y))
				self.panel.layer:addChild(recive)
			end
		end
		panel.receive_txt_btn.item:setEnabled(false)
	end
	
	--已经领取显示
	if para.rst==1 then
		EmailDialogUIPanel_show_recive()
	end
	
	--领取网络回调
	function EmailDialogUIPanel_Email_receiveRq(msgObj)
		self:hideWaiting()
		-- for i=1,4 do
			-- if para.tls[i] then
				-- DataManager.insertToolById(para.tls[i].tid,para.tls[i].tn)
			-- end
		-- end
		if msgObj.rc==1000 then
			EmailDialogUIPanel_show_recive()
			-- para.tls=nil
			para.rst=1
			DataManager.updateEmailByMid(para)
			
			Tips("领取成功")
		elseif msgObj.rc==2001 then
			Tips("邮件不存在")
		elseif msgObj.rc==2002 then
			Tips("邮件已经领取过")
		elseif msgObj.rc==2003 then
			Tips("邮件没有任何奖励")
		else
			Tips("删除失败 RC="..msgObj.rc)
		end
	end
	
	
	--请求领取
	local function reciveGift()
		self:showWaiting(msg)
		NetReq.Email_receive(para.mid)
		-- EmailDialogUIPanel_Email_receiveRq()
	end

	--领取按钮
	panel.receive_txt_btn.item:registerScriptTapHandler(reciveGift)
	
	--关闭按钮
	panel.close_txt_btn.item:registerScriptTapHandler(function() EmailSystemUIPanel_freshList() self:Release() end)
   
    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
	
	
    return self.panel
end


--兑奖
function EmailDialogUIPanel:Pk_exchange(awardId)
    self:showWaiting()
	NetReq.Pk_exchange(awardId)
end


--退出
function EmailDialogUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EmailDialogUIPanel:Hide()
	if self.panel then
		cclog("EmailDialogUIPanel Hide")
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EmailDialogUIPanel:Show()
	if self.panel then
		cclog("EmailDialogUIPanel Show")
		self.panel.layer:setVisible(true)
	end
end

function EmailDialogUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function EmailDialogUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end