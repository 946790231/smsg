-- 活跃度弹出层逻辑文件
--
--
require("AnalyticsUmeng")

ActLevelUIPanel = {
panel = nil,
eventsPanel = nil,
eventsData = nil,
waitingUIPanle = nil,
corndata=nil,
}

function ActLevelUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--初始化入口
function ActLevelUIPanel:Create(para)
	
   	local p_name = "ActLevelUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	local actData = DataManager.getEventsActLevel() --活跃度静态数据
	local rewData = DataManager.getEventsTaskReward() --活跃度奖励静态数据
	local clickNum = nil
	
	function ActLevelUIPanel_resumePowerCallback(msgObj)
		local rc = msgObj.rc
        if rc == 1000 then
        	--发送补充体力的请求
            NetReq.Activity_getActivityTaskList()
            --刷新列表

            Tips("主公，您的体力恢复满了！")
        elseif rc == 2002 then
        	Tips("元宝不够啦，请充值！")
        elseif rc == 2003 then
            Tips("体力已经是满的咯！")
        elseif rc == 2004 then
            Tips("主公，够买体力次数已达上限！")
        end
	end
	 --体力恢复对话框回调
    local function HpRecover(buttonOrder)
        cclog("HpRecover="..buttonOrder)
    	if buttonOrder==1 then --确定
            NetReq.User_resumePower()
        end
    end

    local function enter_pvpPK()
    	if DataManager.getUserLevel() >= 35 then --35级才能进入百人斩
            self:showWaiting()
            DataManager.clearPvpData()
            NetReq.Arena_enter() 
        else
            Tips("35级可进入")
        end
    end

    function ActLevelUIPanel_enterPvpRq(msgObj)
    	self:hideWaiting()
        if msgObj.rc == 1000 then
            self:Hide()
            self:Release()
            LayerManager.jump("HomePanel","PVPUIPanel",{isHome=true})
        elseif msgObj.rc == 2001 or msgObj.rc == 2002 then
            Tips("每日20:00--20:30活动开启")
        end
    end

	
	local function actLevel_btnCallBack(itemdata)
		local taskId = itemdata.activityTaskId
		if taskId == 1 then
		
		elseif taskId == 2 then --进入百人斩
			enter_pvpPK()
		elseif taskId == 3 then--进入剧情副本
			if DataManager.getUserInfo().level < Config.elite_min_level then
				Tips(Config.elite_min_level.."级后才能参与剧情副本")
			else
				LayerManager.jump("CampaignUIPanel","CampaignEliteUIPanel")
			end
		elseif taskId == 4 then--进入争霸界面
			if DataManager.getUserInfo().level < Config.pk_min_level then
				Tips(Config.pk_min_level.."级后才能参与争霸")
			else
				LayerManager.jump("EventsUIPanel","PkUIPanel")
			end
		elseif taskId == 5 then--进入强化装备界面
			LayerManager.jump("EventsUIPanel","EquipmentPanel")
		elseif taskId == 6 then--进入酒馆界面
			LayerManager.jump("HomePanel","SkillUIPanel")
			--LayerManager.jump("EventsUIPanel","TavernPanel",{subPanelName="TavernEncounter"})
		elseif taskId == 8 then--进入吞噬武将界面
			LayerManager.jump("EventsUIPanel","HeroUpdatePanel")
		elseif taskId == 7 then--进入酒馆界面
			LayerManager.jump("EventsUIPanel","TavernPanel",{subPanelName="TavernEncounter"})
		elseif taskId == 9 then--进入吃包子活动界面
			if DataManager.getUserInfo().level < Config.open_babel_level then
				Tips(Config.open_babel_level.."级后才能参与转生塔")
			else
				LayerManager.jump("CampaignUIPanel","CampaignEliteUIPanel",{currentMapIdToShow=2})
			end
		elseif taskId == 10 then--弹出购买体力窗口
			DialogPanel.ShowMsg("补充满体力，需要花费"..DataManager.getNextBuyPowerCostMoney().."元宝", 2, HpRecover,"1.userInfoDetail/button_txt_hp.png",nil,"dialog/dialog_PowerTip_Label.png")
		end
	end
	--活跃度静态项
	function creat_actLevel_item(activityTaskList)
		--获取ft
		local function getfinishTIme(activityTaskId)
			local finishTIme = 0
			for k,v in pairs(activityTaskList) do
				if v.activityTaskId == activityTaskId then
					finishTIme =  v.finishTIme
					break
				end
			end
			return finishTIme
		end
		for i=0,2,1 do
			for j=1,5,1 do
				local index = i*5+j
				local d = actData[index]
				if d then
					local ft = getfinishTIme(d.activityTaskId)
					local ui_sprite = CreateCCSprite("common/iconbox.png")
					ui_sprite:setPosition(ccp(j*88 - 25,440-i*120))
					ui_sprite:setScale(0.8)
					self.panel.layer:addChild(ui_sprite)
					local sz = ui_sprite:getContentSize()
					
					local n = string.format("events/act_btn%d_nor.png",index)
					local p = string.format("events/act_btn%d_press.png",index)
					local ui_btn = createMenuItem(n,p,sz.width/2,sz.height/2,nil, nil,n)
					ui_btn.item:registerScriptTapHandler(function() actLevel_btnCallBack(d) end)
					ui_sprite:addChild(ui_btn)
					if index == 1 then -- 登录不可点
						ui_btn:setEnabled(false)
					end
					
					local gray_sprite = CreateCCSprite("events/num_bg.png")
					gray_sprite:setPosition(ccp(sz.width/2,16))
					ui_sprite:addChild(gray_sprite)
					
					local ui_text1 = CreateLabel(ft.."/"..d.needFinishTimes,nil,19,ccc3(255,255,255),kCCTextAlignmentCenter) 
					ui_text1:setPosition(ccp(sz.width/2,16))
					ui_sprite:addChild(ui_text1)
					
					local ui_text2 = CreateLabel(d.targetDesc,nil,19,ccc3(255,255,255),kCCTextAlignmentCenter) 
					ui_text2:setPosition(ccp(sz.width/2,-13))
					ui_sprite:addChild(ui_text2)
					
					local ui_text3 = CreateLabel(string.format("+%d活跃度",d.point),nil,19,ccc3(255,255,255),kCCTextAlignmentCenter) 
					ui_text3:setPosition(ccp(sz.width/2,-35))
					ui_sprite:addChild(ui_text3)
					
					--为了处理背景框的问题
					local bg_sprite = CreateCCSprite("events/handbook_icon_frame_1.png")
					bg_sprite:setPosition(ccp(j*88 - 25,440-i*120))
					--bg_sprite:setScale(0.8)
					--self.panel.layer:addChild(bg_sprite)
				end
			end
		end
	end

	-- 领取成功后回调
	function ActLevelUIPanel_suc_CallBack(n)
		local active_on = "active_button_on_"..n
		local active_button = "active_btn_"..n.."_btn"
		self.panel[active_on]:setVisible(false)
		self.panel[active_button]:setEnabled(false)
		self.panel[active_button].item:setEnabled(false)
	end

	function actProgress_btnCallBack(n,rewardId)
		clickNum = n
		NetReq.Activity_receiveActivityReward(rewardId)
	end

	--活跃度接口
	-- 参数1：number eg:5 
	-- 参数2：table  eg:{{rewardId,st},{rewardId,st},{rewardId,st},{rewardId,st}}
	function activeProgress(n,dataTable)
		--cclog("active-------------------"..table.getn(dataTable))
		self.panel.active_progress_frontground:setPercentage(n)
		for k,v in pairs(dataTable) do
			local active_on = "active_button_on_"..k
			local active_button = "active_btn_"..k.."_btn"
			
			if v.st==1 then 
				self.panel[active_on]:setVisible(true)
				self.panel[active_button]:setEnabled(true)
				self.panel[active_button].item:setEnabled(true)
				local action = CCArray:create()
				local action_delay = CCDelayTime:create(0.4)
				local action1 = CCFadeOut:create(0.35)
    			local action1Back = action1:reverse()
				action:addObject(action_delay)
				action:addObject(action1)
				action:addObject(action1Back)
				self.panel[active_on]:runAction(CCRepeatForever:create(CCSequence:create(action)))
				self.panel[active_button].item:registerScriptTapHandler(function() actProgress_btnCallBack(k,v.rewardId) end)
			else
				self.panel[active_on]:setVisible(false)
				self.panel[active_button]:setEnabled(false)
				self.panel[active_button].item:setEnabled(false)
			end
		end	
	end

	self:ActLevelUIPanel_TaskList()
	--返回领取活跃度奖励数据
	function ActLevelUIPanel_Reward_CallBack(rc)
		if rc == 1000 then
			Tips("领取成功")
			ActLevelUIPanel_suc_CallBack(clickNum)
			NetReq.Activity_getActivityTaskList()

		else
			Tips("领取失败")
		end
	end
    return self.panel
end

--返回查询活跃度完成列表数据
function ActLevelUIPanel:ActLevelUIPanel_TaskList()
	--self.panel.hide_bg:setVisible(false)
	local pt,activityTaskList,rewardIdList = DataManager.getActivityLevelList()
	if not activityTaskList then return end 
	creat_actLevel_item(activityTaskList)
	activeProgress(pt,rewardIdList)
end

function ActLevelUIPanel:SetEventsPanel(eventsPanel,eventsData)
	self.eventsPanel = eventsPanel
	self.eventsData = eventsData
end

--退出
function ActLevelUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ActLevelUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function ActLevelUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function ActLevelUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ActLevelUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end