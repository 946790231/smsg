

MainMenuUIPanel = {}

function MainMenuUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function MainMenuUIPanel:Create(para)
    local p_name = "MainMenuUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
    
    --添加新活动的闪烁示意图
	DataManager.loadEvents()

	--修改出征按钮跳转逻辑
	function ExpeditionButtonClick()
		if LayerManager.lastCampaignPanelName == "CampaignUIPanel" then
			self:ChangeCenter("CampaignUIPanel") SoundEffect.playSoundEffect("campaign")
		elseif LayerManager.lastCampaignPanelName == "CampaignActivityUIPanel" then
			self:ChangeCenter("CampaignActivityUIPanel") SoundEffect.playSoundEffect("campaign")
		elseif LayerManager.lastCampaignPanelName == "CampaignEliteUIPanel" then
			self:ChangeCenter("CampaignEliteUIPanel") SoundEffect.playSoundEffect("campaign")
		end
	end
	-- 获取邮件列表返回
	function MainMenuUIPanel_getMailListRq()
		self:hideWaiting()
		local personEmail = DataManager.getEmailByType(Constant.email_type_person) or {}
		local systemEmail = DataManager.getEmailByType(Constant.email_type_system) or {}
		--有个人邮件，或者无邮件优先打开个人邮件
		if #personEmail ~= 0 or #systemEmail == 0 then
			self:ChangeCenter("EmailPersonUIPanel")
		else
			self:ChangeCenter("EmailSystemUIPanel")
		end	
	end	

	-- 获取邮件列表
	local function getMailList()
		self:showWaiting("正在获取邮件信息")
		NetReq.Email_getList(DataManager.getEmailMaxMid())
	end	
	
	local btn_list = {
		-- {y=37,x=40,isShowTip=false,n='1.main_menu/menu_item_home_normal.png',p='1.main_menu/menu_item_home_pressed.png',func=function() self:ChangeCenter("HomePanel") BtnSoundEffect()end},
		{y=40,x=120,isShowTip=false,n='1.main_menu/menu_item_expedition_normal.png',p='1.main_menu/menu_item_expedition_pressed.png',func=function() ExpeditionButtonClick() end},
		{y=34,x=205,isShowTip=true,n='1.main_menu/manu_item_task_normal.png',p='1.main_menu/manu_item_task_pressed.png',func=function() self:ChangeCenter("TaskPanel") BtnSoundEffect()end},
		{y=37,x=280,isShowTip=true,n='1.main_menu/menu_item_inn_normal.png',p='1.main_menu/menu_item_inn_pressed.png',func=function() self:ChangeCenter("TavernPanel") SoundEffect.playSoundEffect("inn")end},
		
		{y=36,x=360,isShowTip=true,n='1.main_menu/menu_item_pk_normal.png',p='1.main_menu/menu_item_pk_pressed.png',func=function() self:ChangeCenter("PKEntranceUIPanel") BtnSoundEffect()end},
		{y=37,x=440,isShowTip=true,n='1.main_menu/menu_item_faction_normal.png',p='1.main_menu/menu_item_faction_pressed.png',func=function() self:ChangeCenter("FactionUIPanel") BtnSoundEffect()end},
		-- {y=35,x=440,isShowTip=true,n='1.main_menu/menu_item_email_normal.png',p='1.main_menu/menu_item_email_pressed.png',func=function() self:ChangeCenter("EmailSystemUIPanel") BtnSoundEffect()end},
		{y=35,x=520,isShowTip=true,n='1.main_menu/menu_item_email_normal.png',p='1.main_menu/menu_item_email_pressed.png',func=function() getMailList() BtnSoundEffect()end},
		
		{y=35,x=600,isShowTip=false,n='1.main_menu/manu_item_rank_normal.png',p='1.main_menu/manu_item_rank_pressed.png',func=function() self:ChangeCenter("TopRankUIPanel") BtnSoundEffect()end},
		{y=37,x=680,isShowTip=false,n='1.main_menu/menu_item_help_normal.png',p='1.main_menu/menu_item_help_pressed.png',func=function() self:ChangeCenter("HelpUIPanel") BtnSoundEffect()end},
		
		
	}
	panel.home_btn_btn.item:registerScriptTapHandler(function() self:ChangeCenter("HomePanel") BtnSoundEffect() end)
	local isScrollToRight = false
	local current_idx = 1
	self.current_idx = current_idx
	local winSize = DirectorGetWinSize()
	local scroll_view = CCScrollView:create()
	scroll_view:setAnchorPoint(ccp(0,0))
    scroll_view:setDirection(0) -- 方向
	scroll_view:setViewSize(CCSizeMake(winSize.width,80))
	-- scroll_view:setPosition(0,0)
	scroll_view:setPosition(80,0)
	scroll_view:setContentOffset(ccp(0,0))
	scroll_view:setTouchEnabled(false)  
	
    panel.layer:addChild(scroll_view)
	
	local function isTouchScrollView(x,y)
        local sx,sy = scroll_view:getPosition()
        local contentSize = scroll_view:getContentSize()
        local w = contentSize.width
        local h = contentSize.height
        
        if x>sx and x<sx+w and y>sy and y<sy+h then
            return true
        end
        return false
    end
	
	local width = 0
	local height = 80 
	local offset = 5
	local item_width = 80
	local content_layer = CCLayer:create()
    self.content_layer = content_layer
	self.btnCc = {}
	for k,v in ipairs(btn_list) do
		local btn = CreateCCSprite(v.n)
		btn:setPosition(v.x,v.y)
		if v.isShowTip then
			local tip = NotificationManager.showMenuNotification(k)
			if tip then
				tip:setPosition(height-10,item_width-20)
				btn:addChild(tip)
				btn.tip = tip
			end
		end
		btn:setPosition(v.x-80,v.y)
		self.content_layer:addChild(btn)
		table.insert(self.btnCc,btn)
		width = width + item_width
	end
    self.content_layer:setPosition(0,0)--可滑动层位置
	self.content_layer:setContentSize(CCSize(width,height))
	scroll_view:setContainer(self.content_layer)
	
		
	local arrow_next = CreateCCSprite("1.home/arrow_next.png")
	arrow_next:setPosition(468,12)
	local moveLeftAction = ActionHelper.createMoveActionForever(-3,0)
	arrow_next:runAction(moveLeftAction)
	panel.layer:addChild(arrow_next)
	local arrow_next_left = CreateCCSprite("1.home/arrow_next.png")
	-- arrow_next_left:setPosition(12,12)
	arrow_next_left:setPosition(92,12)
	arrow_next_left:setRotation(180)
	local moveRightAction = ActionHelper.createMoveActionForever(-3,0)
	arrow_next_left:runAction(moveRightAction)
	panel.layer:addChild(arrow_next_left)
	self.arrow_next = arrow_next
	self.arrow_next_left = arrow_next_left
	
	self.arrow_next_left:setVisible(false)
	local function moveToRight()
        local curX,curY = self.content_layer:getPosition()
        local curX = -(width - winSize.width+80)
        self.content_layer:runAction(CCMoveTo:create(0.2,ccp(curX,curY)))
		isScrollToRight = true
		if self.arrow_next_left then
			self.arrow_next_left:setVisible(true)
			self.arrow_next:setVisible(false)
		end
    end
    
    local function moveToLeft()
        local curX,curY = self.content_layer:getPosition()
        local curX = 0
        self.content_layer:runAction(CCMoveTo:create(0.2,ccp(curX,curY)))
		isScrollToRight = false
		if self.arrow_next then
			self.arrow_next:setVisible(true)
			self.arrow_next_left:setVisible(false)
		end
    end
	
	function panel.refreshMenuTask()
		for k,v in pairs(self.btnCc) do
			local show_tip = NotificationManager.showMenuNotification(k)
			if not show_tip then
				if v.tip then
					v.tip:setVisible(false)
					v.tip = nil
				end
			else
				if not v.tip then
					show_tip:setPosition(height-10,item_width-20)
					v:addChild(show_tip)
					v.tip = show_tip
				end
			end
		end
	end
	
	function selectTab(tab_idx)
		self.current_idx = tab_idx
		if self.current_idx >= 5 then
			moveToRight()
		elseif self.current_idx < 5 then
			moveToLeft()
		end
		--展示内容
		local click_btn = btn_list[tab_idx]
		if click_btn then
			click_btn.func()
			panel.refreshMenuTask()
		end
	end
	
	
	local function clickTab(x,y)
        if not isTouchScrollView(x,y) then
            return
        end
        local sx,sy = scroll_view:getPosition()
        x = x - sx
        
        if isScrollToRight then
            x = x + item_width*(#self.btnCc-5)
        end
        
        for i=1,#self.btnCc do
            local bx,by = self.btnCc[i]:getPosition()
        	local contentSize = self.btnCc[i]:getContentSize()
            if x>bx-contentSize.width/2 and x<bx+contentSize.width/2 then
                selectTab(i)
                return
            end
        end
    end
	
	local function touchTab(x,y)
        if not isTouchScrollView(x,y) then
            return
        end
        local sx,sy = scroll_view:getPosition()
        x = x - sx
        
        if isScrollToRight then
            x = x + item_width*(#self.btnCc-6)
        end
        
        for i=1,#self.btnCc do
            local bx,by = self.btnCc[i]:getPosition()
        	local contentSize = self.btnCc[i]:getContentSize()
            if x>bx-contentSize.width/2 and x<bx+contentSize.width/2 then
                local touch_sp = self.btnCc[i]
				local touch_pressed = CreateCCSprite(btn_list[i].p)
				touch_sp:setTexture(touch_pressed:getTexture())
            end
        end
    end
	
	local function releaseButton()
		for i=1,#self.btnCc do
			local touch_sp = self.btnCc[i]
			local touch_pressed = CreateCCSprite(btn_list[i].n)
			touch_sp:setTexture(touch_pressed:getTexture())
        end
	end
	
	local start_pos
    local touch_pos
	local isMove = false
    local curX,curY
    local resX,resY
	local function ontouch(e,x,y)
		if e == "began" then
            if isTouchScrollView(x,y) then--触摸事件是否发生的scroll_view区域
               start_pos={x=x,y=y}
			   touch_pos={x=x,y=y}
			   resX,resY = content_layer:getPosition()
			   touchTab(x,y)
            end
        elseif e=="moved" then
			if touch_pos then
               if math.abs(touch_pos.x-x) > 20 or math.abs(touch_pos.y-y) > 20 then
                    touch_pos = nil
               end
            end
			if start_pos then
               content_layer:setPosition(resX+(x-start_pos.x),resY)
            end
        else 
			if start_pos then
                if x - start_pos.x > 20 then
                    moveToLeft()
                elseif x - start_pos.x < -20 then
				    moveToRight()
                else
					local curX,curY = self.content_layer:getPosition()
					if (curX-resX) ~=0 then
						if isScrollToRight then
							self.content_layer:setPosition(-(width - winSize.width),0)
							self.content_layer:runAction(CCMoveTo:create(0.2,ccp(-(width - winSize.width),curY)))
						else
							self.content_layer:setPosition(0,curY)
						end
					else
						self.content_layer:runAction(CCMoveTo:create(0.3,ccp(resX,resY)))
					end
			    end
                start_pos = nil 
			    if touch_pos then
				   clickTab(x,y)
				   touch_pos = nil
			    end
				releaseButton()
            end
        end
        return true
    end
	
	panel.layer:registerScriptTouchHandler(ontouch)
    panel.layer:setTouchEnabled(true)
	
	
    return panel
end

--底部导航菜单切换回调
function MainMenuUIPanel:ChangeCenter(targetPanelName)        
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,targetPanelName)
    if targetPanelName == "PkUIPanel" and DataManager.getUserInfo().level < Config.pk_min_level then
        Tips(Config.pk_min_level.."级后才能参与争霸")
        return
    elseif targetPanelName == "TopRankUIPanel" and DataManager.getUserInfo().level < Config.topRank_level then
    	Tips(Config.topRank_level.."级以后可查看")
    	return
    elseif targetPanelName == "PKEntranceUIPanel" then
		require("PkEntranceUIPanel")
		--self.panel.layer:setTouchEnabled(false)
		local rf = PKEntranceUIPanel:New()		
		local tempPanel=rf:Create()
        LayerManager.getMainScene():addChild(tempPanel.layer,30)  
		rf:Show()
		return
	elseif targetPanelName == "FactionUIPanel" and DataManager.getUserInfo().level < Config.Faction_level then
		Tips(Config.Faction_level.."级后才能进入帮派")
		return 
    end

    
    --进入出征时，判断普通副本是否已打满，已打满则跳转精英副本
    -- if targetPanelName=="CampaignUIPanel" and not DataManager.canGoOnInNormalScene() then
        -- targetPanelName = "CampaignEliteUIPanel"
    -- end
    
    LayerManager.jump("HomePanel",targetPanelName)
end


--退出
function MainMenuUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function MainMenuUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function MainMenuUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function MainMenuUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function MainMenuUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

