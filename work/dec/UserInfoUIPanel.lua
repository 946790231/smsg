

UserInfoUIPanel = {}

function UserInfoUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function UserInfoUIPanel:Create(para)
    local p_name = "UserInfoUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
    local action_bling
	local action_hp_progress_frontground
	local action_txt_gold
	local action__silver
	local vip_shine
	local viplevel = 0

    --显示用户详情
    local function ShowUserInfoDetail()
        require("UserInfoDetailPanel")
        local userInfoDetailPanelControl = UserInfoDetailPanel:New()
        local userInfoDetailPanel = userInfoDetailPanelControl:Create()
        userInfoDetailPanelControl:Show()
        para.mainScene:addChild(userInfoDetailPanel.layer,128)
    end
    panel.user_info_bg_btn.item:registerScriptTapHandler(function()ShowUserInfoDetail() BtnSoundEffect() end)
	
	function runRefreshAction(user_info,perMaxExp,maxExp,maxHp)	
		if action_hp_progress_frontground then
			panel["hp_progress_frontground"]:stopAction(action_hp_progress_frontground)
			action_hp_progress_frontground = nil	
			panel["hp_progress_frontground"]:setOpacity(255)
		end
		if action_txt_gold then
			panel.txt_gold:stopAction(action_txt_gold)
			action_txt_gold = nil
			panel.txt_gold:setOpacity(255)			
		end
		if action_txt_silver then
			panel.txt_silver:stopAction(action_txt_silver)
			action_txt_silver = nil	
			panel.txt_silver:setOpacity(255)	
		end
		action_hp_progress_frontground = ActionHelper.createProStepAction(panel["hp_progress_frontground"],panel["hp_progress_frontground"]:getPercentage(),user_info.power*100/maxHp,maxHp)
		action_txt_gold = ActionHelper.createDataStepAction(panel.txt_gold,panel.txt_gold:getString(),user_info.gold)
		action_txt_silver = ActionHelper.createDataStepAction(panel.txt_silver,panel.txt_silver:getString(),user_info.copper)
		panel["hp_progress_frontground"]:runAction(action_hp_progress_frontground)
		
		panel.txt_gold:runAction(action_txt_gold)
		panel.txt_silver:runAction(action_txt_silver)

		--经验值
		--当达到满级的时候
		--cclog("........................."..(maxExp-perMaxExp).."..................."..maxExp)
		if maxExp == -1 then
			action_exp_progress_frontground = ActionHelper.createProStepAction(panel["exp_progress_frontground"],panel["exp_progress_frontground"]:getPercentage(),100,100)
		else
			action_exp_progress_frontground = ActionHelper.createProStepAction(panel["exp_progress_frontground"],panel["exp_progress_frontground"]:getPercentage(),(user_info.exp-perMaxExp)*100/(maxExp-perMaxExp),maxExp-perMaxExp)
		end
		
   		panel["exp_progress_frontground"]:setType(kCCProgressTimerTypeBar)
   		panel["exp_progress_frontground"]:setMidpoint(ccp(0,0)) 
   		panel["exp_progress_frontground"]:setBarChangeRate(ccp(0,1))
    	panel["exp_progress_frontground"]:runAction(action_exp_progress_frontground)
		
	end

	--小秘书提醒
	function UserInfoUIPanel_Remind()
		local tip = NotificationManager.showNpcNotification()
		if tip then
			if not self.tip then
				tip:setPosition(self.panel.remind_img:getPosition())
				self.panel.layer:addChild(tip)
				self.tip = tip
			end
		else
			if self.tip then
				self.panel.layer:removeChild(self.tip,true)
				self.tip = nil
			end
		end
	end

    --刷新界面
    function panel.refresh()
        local user_info = DataManager.getUserInfo()
    	local maxHp = DataManager.getPowerLimitByLevel(user_info.vipLevel)
		local perMaxExp = DataManager.getExpByUserLevel(user_info.level)
        local maxExp = DataManager.getExpByUserLevel(user_info.level+1)
        local curExpStep = maxExp-perMaxExp
        local curProgress = (user_info.exp-perMaxExp)/(maxExp-perMaxExp)*100
        if perMaxExp == -1 then 
            curExpStep = -1
            curProgress  = 100 
        end
        
		panel.txt_nickname:setString(user_info.username)
		panel.txt_level:setString(user_info.level)
    	panel.txt_hp:setString(user_info.power.."/"..maxHp)
    	
		local mol_exp = (user_info.exp-perMaxExp) > 10000 and math.floor((user_info.exp-perMaxExp)/10000).."w" or (user_info.exp-perMaxExp)
		local den_exp = (maxExp-perMaxExp) > 10000 and math.floor((maxExp-perMaxExp)/10000).."w" or (maxExp-perMaxExp)
        if maxExp == -1 then
        	panel.txt_exp:setString("MAX")
        else 
        	panel.txt_exp:setString(mol_exp.."/"..den_exp)
     	end
    	--panel.txt_exp:setString(mol_exp.."/"..den_exp)
		if user_info.vipLevel and user_info.vipLevel > 0 and viplevel ~= user_info.vipLevel then
			viplevel = user_info.vipLevel
			if vip_shine then
				panel.layer:removeChild(vip_shine,true)
				vip_shine = nil
			end
			vip_shine = WidgetHelper.createVipLevelForever(user_info.vipLevel)
			vip_shine:setPosition(panel.vip_level:getPosition())
			vip_shine:setScale(0.7)
			panel.layer:addChild(vip_shine)
		end
		runRefreshAction(user_info,perMaxExp,maxExp,maxHp)
		--小秘书提醒
		UserInfoUIPanel_Remind()
		
    end
	
	    --网络回调
    function UserInfoUIPanel_resumePowerCallback(msgObj)
        local rc = msgObj.rc
        self:hideWaiting()
        if rc == 1000 then
            Tips("体力恢复满了！")
        elseif rc == 2002 then
        	Tips("元宝不够啦，请充值！")
        elseif rc == 2003 then
            Tips("体力已经是满的咯！")
        elseif rc == 2004 then
            Tips("主公，够买体力次数已达上限！")
        end
    end
    
    --体力恢复对话框回调
    function HpRecover(buttonOrder)
        cclog("HpRecover="..buttonOrder)
    	if buttonOrder==1 then --确定
            cclog("确定")
            self:showWaiting()
            NetReq.User_resumePower()
            --发送补充体力的请求
        end
    end
    
    --体力恢复二次确认框
    function HpRecoverPop()
    	DialogPanel.ShowMsg("补充满体力，需要花费"..DataManager.getNextBuyPowerCostMoney().."元宝", 1, HpRecover,nil,nil,"dialog/dialog_PowerTip_Label.png")
    end
	
	
	--NPC 睁眼闭眼动画
	function startNpcEyesAction()
		local animSprite 	--动画播放器
		local action 		--用来播放的动画
		--每次开始之前先关闭动画
		if animSprite ~= nil and action ~= nil then
			animSprite:stopAction(action)
			animSprite:setVisible(false)
			animSprite = nil
			action = nil
		end
		--创建动画
		actionArr = CCArray:create()
		actionArr:addObject(CCFadeIn:create(0.08))		--进行第一次眨眼
		actionArr:addObject(CCFadeOut:create(0.08))
		actionArr:addObject(CCDelayTime:create(2)) 		--第二次眨眼之前的间隔
		actionArr:addObject(CCFadeIn:create(0.08))		--第二次眨眼
		actionArr:addObject(CCFadeOut:create(0.08))	
		actionArr:addObject(CCDelayTime:create(0.03)) 	--第三次眨眼之前的间隔
		actionArr:addObject(CCFadeIn:create(0.08))		--第三次眨眼
		actionArr:addObject(CCFadeOut:create(0.08))	
		actionArr:addObject(CCDelayTime:create(3)) 		--距离下一轮的眨眼间隔
		action = CCRepeatForever:create(CCSequence:create(actionArr))
		--定义播放位置并播放动画
		--panel.eye_img:runAction(action)
	end
	
	local marquee = Marquee.Init()
    self.panel.layer:addChild(marquee,-1)
	
	startNpcEyesAction()
	UserInfoUIPanel_Remind()
	
	function showNpcView()	
		--显示npc
		require("NpcUIPanel")
        local npcUIPanelPanelControl = NpcUIPanel:New()
        local npcUIPanel = npcUIPanelPanelControl:Create()
		local m_Sence = Main_getCurSence()
        m_Sence:addChild(npcUIPanel.layer)
	end

	function JumpToRecharge()
		if not Config.isOpenRecharge then
		   Tips("暂未开放")
		   return
		end
		LayerManager.jump("HomePanel","StoreUIPanel")	
	end
	
	panel.add_power_btn.item:registerScriptTapHandler(function() HpRecoverPop() BtnSoundEffect() end)
	panel.add_gold_btn.item:registerScriptTapHandler(function() JumpToRecharge() BtnSoundEffect() end)
	panel.butty_img_btn.item:registerScriptTapHandler(function() showNpcView() end)
	
    return panel
end

--退出
function UserInfoUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserInfoUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function UserInfoUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function(e,x,y) end)
		self.panel.layer:setTouchEnabled(true)
	end
end

function UserInfoUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function UserInfoUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end