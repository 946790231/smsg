ContestEndUIPanel={
	panel = nil,
	data = nil,
	onlineTimerAnim = nil,
	onlineTimerAction = nil,
	onlineTime = nil
}
function ContestEndUIPanel:New(o)
	   o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function ContestEndUIPanel:Create(para)
	local p_name = "ContestEndUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    function ContestEndUIPanel_createTitle(num)--创建title并且添加到当前页面上排好位置
    	  local rootLayer = CCLayer:create()
		  self.rootLayer = rootLayer
		  local txt = CCLabelBMFont:create(num or 0,"fnt/num_24.fnt")
		  local cc1 = CreateCCSprite("contest/di.png") 
		  local cc2 = CreateCCSprite("contest/jie.png")
		  local cc3 = CreateCCSprite("contest/hehuoren.png")
		  self.rootLayer:addChild(txt)
		  self.rootLayer:addChild(cc1)
		  self.rootLayer:addChild(cc2)
		  self.rootLayer:addChild(cc3)
		  cc1:setPosition(ccp(cc1:getContentSize().width/2 , 0))
		  txt:setPosition(ccp(txt:getContentSize().width/2 + cc1:getContentSize().width ,0))
		  cc2:setPosition(ccp(cc2:getContentSize().width/2 + txt:getContentSize().width + cc1:getContentSize().width,0))
		  cc3:setPosition(ccp(cc1:getContentSize().width + cc2:getContentSize().width + txt:getContentSize().width + cc3:getContentSize().width/2 ,0))
		  self.panel.layer:addChild(self.rootLayer)
		  self.rootLayer:setPosition(ccp((self.panel.layer:getContentSize().width - txt:getContentSize().width - cc1:getContentSize().width - cc2:getContentSize().width - cc3:getContentSize().width)/2  , 565))
    end

    function ContestEndUIPanel_netCall(msgobj)
    	self:hideWaiting()
    	self.data = DataTranslater.tranContestReward(msgobj.dt)
    	self.onlineTime = self.data.cd
    	ContestEndUIPanel_initReward()
    	ContestEndUIPanel_createTitle(self.data.jieshu or 0)
    	self.panel.lun_time:setString(self.data.lunshu or 0)
    	self:startAction()
    end

    --领取奖励回调
    function ContestEndUIPanel_getAwardCallback(msgobj)
    	self:hideWaiting()
    	if msgobj.rc == 1000 then
    		Tips("领取奖励成功")
    	elseif msgobj.rc == 2001 then
    		Tips("已经领取奖励")
    	end

    	--帅新一下界面
    	for i,v in ipairs(self.data.rewardList) do
    		if v.id == msgobj.dt.id then
    			v.flag = 1
    		end
    	end
    	ContestEndUIPanel_initReward()
    end

    --刷新界面
    function Contest_recReward_refleshUI()
    	
    end

    --领取奖励
    function ContestEndUIPanel_getAward(value)
    	self:showWaiting()
    	NetReq.Contest_recReward({id = value})
    end

    function ContestEndUIPanel_initReward()
    	local idx = {}
	    local function OnItemShowCallback(scroll_view,item,data,i)
	    	local toolList = data.toolList
	    	for i,v in ipairs(toolList) do
	    		local info = DataManager.getToolsInfoByToolTypeAndId({toolType = v.toolType ,toolId = v.toolId})
	    		local num = v.toolNum
	    		local name = (info.name and info.name) or (info.heroName and info.heroName)
	    		if item['listItem_good'..i] and info then
	    			local head = GetToolHead(info,num or 0)
	    			item['listItem_good'..i]:setTexture(head:getTexture())
	    		end
	    		if item['listItem_good_bg'..i] and info then
	    			local path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor or 0) ..".png"
	    			local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
	    			item['listItem_good_bg'..i]:setTexture(bg_textture)
	    		end
	    		if item['good_name'..i] and info then
	    			item['good_name'..i]:setString(name or '')
	    		end
	    	end
	    	if item.qiang_txt then
	    		local num = self:getQiangTxt(data.id)
    			if num == 1 or num == 2 then
    				item.qiang_txt:setString("")
    				local cc = CreateCCSprite("contest/"..num..".png")
    				item.itemLayer:addChild(cc)
    				cc:setPosition(ccp(item.qiang:getPositionX() - cc:getContentSize().width/2 + 10,item.qiang:getPositionY()))
    				item.qiang:setVisible(false)
    			else
    				item.qiang:setVisible(true)
    				item.qiang_txt:setString(num)
    			end
	    	end
	    	if data.flag == 0 then --没有领取
	    		--item.listItem_button:setEnabled(true)
	    		item.listItem_button_btn.item:setEnabled(true)
	    	else
	    		--item.listItem_button:setEnabled(false)
	    		item.listItem_button_btn.item:setEnabled(false)
	    	end
	    	item.listItem_button_btn:setEnabled(false)
		    local function ContestEndUIPanel_btnClick(offx,itemBtn)
				ContestEndUIPanel_getAward(itemBtn.data.id)
			end
			-- item.listItem_button_btn.item["data"] = data
			-- item.listItem_button_btn.item:registerScriptTapHandler(ContestEndUIPanel_btnClick)
	    end 
	    local function ContestEndUIPanel_ItemCall(item,x,y)
	    	if x > 258 and x < 428 and y > 117 then
	    		if item.data.flag == 0 then
	    			ContestEndUIPanel_getAward(item.data.id)
	    		else
	    			cclog(item.data.flag)
	    		end
	    	end
	    end
	    self.panel:InitListView(self.data.rewardList,idx,OnItemShowCallback,ContestEndUIPanel_ItemCall)

    end

   self:showWaiting()
   NetReq.Contest_enterRecReward()

    return self.panel
end

--开始播放时间倒转
function ContestEndUIPanel:startAction()
	self.onlineTimerAnim = CreateBlankCCSprite()
    local animation = CCAnimation:createWithSpriteFrames(nil,1)
    local arr = CCArray:create()
    arr:addObject(CCAnimate:create(animation))
    arr:addObject(CCDelayTime:create(0.1))
	arr:addObject(CCCallFunc:create(function() self:updateTime() end))
    self.onlineTimerAction = CCRepeatForever:create(CCSequence:create(arr))
    self.panel.layer:addChild(self.onlineTimerAnim)
    self.onlineTimerAnim:runAction(self.onlineTimerAction)
end


--停止在线计时
function ContestEndUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

function ContestEndUIPanel:updateTime()
	local time = self:callStartTime()
	local time_str = self:time_tostring(time)
	self.panel.time_txt:setString(time_str)
	--后续进行设置
end

--计算在线时间
function ContestEndUIPanel:callStartTime()
	local currentTime = DataManager.getServerSystemTimeNow() / 1000 --（当前时间 - 登陆时间）
	local restTime  = self.onlineTime / 1000
	local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

function ContestEndUIPanel:time_tostring(remainTime)--时间转换 remainTime为秒数
	local h = math.floor(remainTime/60/60)
	local m = math.floor(remainTime/60) % 60
	local s = math.floor(remainTime) % 60
	return string.format("%02d %02d %02d",h,m,s)
end

function ContestEndUIPanel:getQiangTxt(index)
	local x = 0
	if index == 8 then x = 128
	elseif index == 7 then x = 64 
	elseif index == 6 then x = 32 
	elseif index == 5 then x = 16 
	elseif index == 4 then x = 8 
	elseif index == 3 then x = 4 
	elseif index == 2 then x = 2 
	elseif index == 1 then x = 1 
	end
	return x
end

--退出
function ContestEndUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ContestEndUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function ContestEndUIPanel:Show()
	self.panel.layer:setVisible(true)
end


function ContestEndUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ContestEndUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end