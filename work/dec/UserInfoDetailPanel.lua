--用户详情页
--looming
--
UserInfoDetailPanel_isShowing = false
UserInfoDetailPanel = {
panel = nil,
}

function UserInfoDetailPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function UserInfoDetailPanel:Create(para)
	local p_name = "UserInfoDetailUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local panel = self.panel
	local vip_shine
	local viplevel = 0


    local function time_tostring(remainTime)
        local h = math.floor(remainTime/1000/60/60)
        local m = math.floor(remainTime/1000/60) % 60
        local s = math.floor(remainTime/1000) % 60
        return string.format("%02d:%02d:%02d",h,m,s)
    end
    
    
    local user_info = DataManager.getUserInfo()
    local maxHp = DataManager.getPowerLimitByLevel(user_info.vipLevel)
	
    local perMaxExp = DataManager.getExpByUserLevel(user_info.level)
    local maxExp = DataManager.getExpByUserLevel(user_info.level+1)
    local curExp =  user_info.exp-perMaxExp
	panel["hp_progress_frontground"]:setPercentage(user_info.power*100/maxHp)
	panel.txt_nickname:setString(user_info.username)
	panel.txt_level:setString(user_info.level)
	panel.txt_gold:setString(user_info.gold)
	panel.txt_silver:setString(user_info.copper)
	panel.txt_hp:setString(user_info.power.."/"..maxHp)
	--当经验达到最大值
	if maxExp == -1 then 
		panel.txt_exp:setString("MAX")
	else
		panel.txt_exp:setString(curExp)
	end
	--panel.txt_exp:setString(curExp)
	panel.txt_player_id:setString(DataManager.getUserPlayerId())
    panel.txt_silver:setString(DataManager.getUserInfoSilver())
	
	if DataManager.getUserInfo().level < Config.pk_min_level then
			-- my_score_title my_score my_pk_power_title my_pk_power rank_title my_rank
			panel.my_score_title:setVisible(false)
			panel.my_score:setVisible(false)
			panel.my_pk_power_title:setVisible(false)
			panel.my_pk_power:setVisible(false)
			panel.rank_title:setVisible(false)
			panel.my_rank:setVisible(false)
			
			panel.lock_img:setVisible(true)
			--panel.lock_txt:setVisible(true)
			panel.lock_str_txt:setVisible(true)
			panel.lock_str_txt:setString(Config.pk_min_level.."级才能参与争霸哦！")
	else
		local rank = DataManager.getRank() or 0
		local rankScore = DataManager.getRankSocre(DataManager.getRank()) or 0
		local maxRank = DataManager.getRankMax() or 0
		if rank > maxRank then rank=maxRank end
		panel.my_rank:setString(rank.."")
		panel.my_score:setString(DataManager.getScore() or "")
		local power_value
		local data = DataManager.getFightHeros() or {}
		if data then
			power_value = 0
			for i=1,#data do
				power_value = power_value + data[i].physicalAttack
				power_value = power_value + data[i].physicalDefense
				power_value = power_value + data[i].life
			end
		end
		panel.my_pk_power:setString(power_value or "0")
	end
	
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
	
    local function update_time()
		--服务器结时间 - （服务器开始时间 - 客户端开始时间） - 当前系统时间
		local left = user_info.power_add_time - (DataManager.getServerSystemTimeAtStart() - DataManager.getClientSystemTimeAtStart()) - os.time()*1000
        left = left >0 and left or 0
        if maxHp - user_info.power == 0  or user_info.power > maxHp then
            left = 0 
        end
        local power_add_interval = user_info.power_add_interval
        self.panel.txt_hp_next:setString(left>0 and time_tostring(left) or "00:00")
        local left_power = maxHp - user_info.power - 1 
        local all_need_time =left_power >=0 and (left + left_power * power_add_interval) or left
	    panel.txt_hp_all:setString(all_need_time >0 and time_tostring(all_need_time) or "00:00:00")
    end
    
    --刷新用户界面
    function UserInfoDetailPanel_freshUserInfo()
        if not UserInfoDetailPanel_isShowing then return end
        
    	local user_info = DataManager.getUserInfo()
        local perMaxExp = DataManager.getExpByUserLevel(user_info.level)
        local maxExp = DataManager.getExpByUserLevel(user_info.level+1)
        local curExp = maxExp == -1 and user_info.exp or user_info.exp-perMaxExp
		panel["hp_progress_frontground"]:setPercentage(user_info.power*100/maxHp)
    	panel.txt_nickname:setString(user_info.username)
    	panel.txt_level:setString(user_info.level)
    	panel.txt_gold:setString(user_info.gold)
    	panel.txt_silver:setString(user_info.copper)
    	panel.txt_hp:setString(user_info.power.."/"..maxHp)
    	--当经验达到最大值
    	if maxExp == -1 then 
			panel.txt_exp:setString("MAX")
		else
			panel.txt_exp:setString(curExp)
		end
        panel.txt_silver:setString(DataManager.getUserInfoSilver())
        panel.txt_player_id:setString(DataManager.getUserPlayerId())
		if DataManager.getUserInfo().level < Config.pk_min_level then
			-- my_score_title my_score my_pk_power_title my_pk_power rank_title my_rank
			panel.my_score_title:setVisible(false)
			panel.my_score:setVisible(false)
			panel.my_pk_power_title:setVisible(false)
			panel.my_pk_power:setVisible(false)
			panel.rank_title:setVisible(false)
			panel.my_rank:setVisible(false)
			
			panel.lock_img:setVisible(true)
			panel.lock_str_txt:setVisible(true)
			panel.lock_str_txt:setString(Config.pk_min_level.."级才能参与争霸哦！")		
		else
			local rank = DataManager.getRank() or 0
			local rankScore = DataManager.getRankSocre(DataManager.getRank()) or 0
			local maxRank = DataManager.getRankMax() or 0
			if rank > maxRank then rank=maxRank end
			panel.my_rank:setString(rank.."")
			panel.my_score:setString(DataManager.getScore() or "")
			local power_value
			local data = DataManager.getFightHeros() or {}
			if data then
				power_value = 0
				for i=1,#data do
					power_value = power_value + data[i].physicalAttack
					power_value = power_value + data[i].physicalDefense
					power_value = power_value + data[i].life
				end
			end
			panel.my_pk_power:setString(power_value or "0")
		end
    end
    
    --更新用户信息
    UserInfoDetailPanel_freshUserInfo()
    
    update_time()
    self:StartTimer(update_time)
    
    --网络回调
    function UserInfoDetailPanel_resumePowerCallback(msgObj)
        local rc = msgObj.rc
        self:hideWaiting()
        if rc == 1000 then
            Tips("体力恢复满了！")
            UserInfoDetailPanel_freshUserInfo(msgObj.dt.uinfo)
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

    panel.button_txt_close_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
    panel.button_txt_gold_btn.item:registerScriptTapHandler(function() self:ShowStore() BtnSoundEffect() end) 
	panel.button_txt_hp_btn.item:registerScriptTapHandler(function() HpRecoverPop() BtnSoundEffect() end)

    
    function UserInfoDetailPanel_Ontouch(e,x,y)
        --cclog("UserInfoDetailPanel_Ontouch -> x:"..x.." y:"..y)
        return true
    end
    
    local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)

	panel.layer:registerScriptTouchHandler(UserInfoDetailPanel_Ontouch,false,-128,true)
	panel.layer:setTouchEnabled(true)
    return panel
end

function UserInfoDetailPanel:ShowStore()
    --商城充值入口
    if not Config.isOpenRecharge then
         Tips("暂未开放")
         return
    end
    
    self:Hide()
    self:Release()
    LayerManager.jump("HomePanel","StoreUIPanel")
end

--启动冷却倒计时
function UserInfoDetailPanel:StartTimer(func)
    self.tickHandler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(func, 1, false)
end

--关闭冷却倒计时
function UserInfoDetailPanel:CancelTimer()
    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickHandler)
end


function UserInfoDetailPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function UserInfoDetailPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function UserInfoDetailPanel:Release()
	if self.panel then
        self:CancelTimer()
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function UserInfoDetailPanel:Hide()
    UserInfoDetailPanel_isShowing= false
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function UserInfoDetailPanel:Show()
    UserInfoDetailPanel_isShowing= true
	if self.panel then
		self.panel.layer:setVisible(true)
		--self.panel.layer:registerScriptTouchHandler(UserInfoDetailPanel_Ontouch)--,false,-128,true)
		--self.panel.layer:setTouchEnabled(true)
	end
end