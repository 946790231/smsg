--主页 looming
require("HeroUIPanel")
require("HeroUpdatePanel")
require("HeroUpgradePanel")
require("HeroExtendsUIPanel")--传承界面

require("TaskPanel")
require("EquipmentPanel")
require("TopRankUIPanel")

require("RechargePopUI")
require("NetHttpRequestHelper")
require("WidgetHelper")
require("OnlineAwardUIPanel")
require("List3DView2")
require("SkillUIPanel")
require("OnseriesLoginUIPanel")
require("OnThirtyDaysLoginUIPanel")
require("LimitedRewardUIPanel")
HomePanel = {
panel,
mSelectedPos = 1,
mSelectedFrameSprite = nil,
mSelectedHeroInfoWidget = nil,
goldBoxAnimSprite = nil,    --宝箱动画
goldBoxAction = nil,        --宝箱Action
onlineTimerAnim = nil,      --计时器Anim
onlineTimerAction = nil,    --计时器Action
needOnlineTime = 0,      --已经在线的时间
onlinePanel = nil,          --领取奖励对话框
onseriesLoginUIPanel = nil,  --七天连续登陆奖励
onThirtyDaysLoginUIPanel = nil,--30天连续登陆奖励
onLimitedRewardUIPanel = nil,--时限奖励
needOnLimitedTime = 0,--时限倒计时
giftStatu = 1,--礼包状态 1表示关闭状态 0表示打开状态
positionList = {ccp(50,531),ccp(50,446),ccp(50,361),ccp(50,276),},--礼包位置列表从上往下
txt_positionList = {ccp(50,491),ccp(50,406),ccp(50,321),ccp(50,236),},--字体位置
giftbg = nil, --卷轴图
giftbgLayer = nil, --bglayer
giftList={},--礼包列表
isOpen = nil, --打开弹出界面
cardView,--武将控件
battlePanel,--上阵武将弹框
eventLayer = nil,--用于屏蔽事件
}

--使用此全局变量，保存首页的武将详情展开状态
HomePanel_SelectedPos = 0

HomePanel_isShowSelectedPos=false

function HomePanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HomePanel:Create(para)
    local p_name = "HomeUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
	local panel_child
	local p_name_child

	if para then
		self.isOpen = para.isOpen --打开装备弹出界面
	end

	function initGiftbgLayer()--初始化一层layer
		self.giftbgLayer = CCLayer:create()
		self.panel.layer:addChild(self.giftbgLayer,2)
		self.giftbgLayer:setPosition(panel.gift_box_icon:getPosition())
	end

	function initGiftBgAndAdd()--初始化三张图片
		self.giftbg = {}
		local gift_head = CreateCCSprite("1.home/bg_head.png")
		local gift_central = CreateCCSprite("1.home/bg_central.png")
		local gift_bottom = CreateCCSprite("1.home/bg_bottom.png")
		self.giftbg['gift_head'] = gift_head
		self.giftbg['gift_central'] = gift_central
		self.giftbg['gift_bottom'] = gift_bottom
		self.giftbgLayer:addChild(self.giftbg['gift_head'],3)
		self.giftbgLayer:addChild(self.giftbg['gift_central'],2)
		self.giftbgLayer:addChild(self.giftbg['gift_bottom'],2)
	end

	--初始化的时候执行一次
	function reAdjstBgUI()
		local gift_headSize = self.giftbg['gift_head']:getContentSize()
		local gift_centralSize = self.giftbg['gift_central']:getContentSize()
		local gift_bottomSize = self.giftbg['gift_bottom']:getContentSize()
		local gift_headScaleY = 1
		local gift_centralScaleY = (30/self.giftbg['gift_central']:getContentSize().height)
		local gift_gift_bottomScaleY = 1
		local gift_head_y = 0
		local gift_central_y = gift_head_y - (gift_headSize.height * gift_headScaleY / 2 + gift_centralSize.height  *  gift_centralScaleY / 2)
		local gift_bottom_y =  gift_head_y - (gift_headSize.height * gift_headScaleY / 2 + gift_centralSize.height  *  gift_centralScaleY  + gift_bottomSize.height  *  gift_gift_bottomScaleY / 2)
		self.giftbg['gift_central']:setScaleY(gift_centralScaleY)
		self.giftbg['gift_head']:setPosition(ccp(0,gift_head_y)) 
		self.giftbg['gift_central']:setPosition(ccp(0,gift_central_y)) 
		self.giftbg['gift_bottom']:setPosition(ccp(0, gift_bottom_y)) 
	end

	function createThreeGift()
		self.giftList = {}
		local gift1 = {}
       	gift1['icon'] = panel.gold_box_img--图标
       	gift1['icon_btn'] = panel.gold_box_img_btn --按钮
       	gift1['txt'] = panel.time_txt--文字
       	gift1['statu'] = 1 --状态，1表示显示，2表示消失
       	gift1['notice'] = 0--默认状态不提醒 0不用提醒  1需要提醒 
       	gift1['noticer'] , gift1['action'] = NotificationManager.createNotification(0.8)
		gift1['icon']:addChild(gift1['noticer'])
       	gift1['noticer']:setPosition(ccp(60,60))
       	gift1['noticer']:setVisible(false)
       	gift1['noticer']:runAction(gift1['action'])


       	local gift2 = {}
       	gift2['icon'] = panel.loginIcon--图标
       	gift2['icon_btn'] = panel.loginIcon_btn --按钮
       	gift2['txt'] = panel.login_txt--文字
       	gift2['statu'] = 1 --状态，1表示显示，2表示消失
       	gift2['notice'] = 0--默认状态不提醒 0不用提醒  1需要提醒 
       	gift2['noticer'] , gift2['action'] = NotificationManager.createNotification(0.8)
		gift2['icon']:addChild(gift2['noticer'])
       	gift2['noticer']:setPosition(ccp(60,60))
		gift2['noticer']:setVisible(false)
		gift2['noticer']:runAction(gift2['action'])


       	local gift3 = {}
       	gift3['icon'] = panel.seriesLogin_icon--图标
       	gift3['icon_btn'] = panel.seriesLogin_icon_btn --按钮
       	gift3['txt'] = panel.seriesLogin_txt--文字
       	gift3['statu'] = 1 --状态，1表示显示，2表示消失
       	gift3['notice'] = 0--默认状态不提醒 0不用提醒  1需要提醒 
       	gift3['noticer'] , gift3['action'] = NotificationManager.createNotification(0.8)
       	gift3['icon']:addChild(gift3['noticer'])
       	gift3['noticer']:setPosition(ccp(60,60))
       	gift3['noticer']:setVisible(false)
       	gift3['noticer']:runAction(gift3['action'])


       	local gift4 = {}
       	gift4['icon'] = panel.limited_icon--图标
       	gift4['icon_btn'] = panel.limited_icon_btn --按钮
       	gift4['txt'] = panel.limitedTime_txt--文字
       	gift4['statu'] = 1 --状态，1表示显示，2表示消失
       	gift4['notice'] = 0--默认状态不提醒 0不用提醒  1需要提醒 
       	gift4['noticer'] , gift4['action'] = NotificationManager.createNotification(0.8)
       	gift4['icon']:addChild(gift4['noticer'])
       	gift4['noticer']:setPosition(ccp(60,60))
       	gift4['noticer']:setVisible(false)
       	gift4['noticer']:runAction(gift4['action'])

       	table.insert(self.giftList,1,gift1)
       	table.insert(self.giftList,2,gift2)
       	table.insert(self.giftList,3,gift3)
       	table.insert(self.giftList,4,gift4)
	end
	function checkNotice()--检测是否有需要提醒的礼包
		local index = 0
		for i,v in ipairs(self.giftList) do
			if v.notice == 1 then
				index  = index + 1
			end
		end
		return index > 0
	end

	function addGiftNotce()--给礼包添加效果
    	if panel.gift_box_icon['noticer'] == nil and panel.gift_box_icon['action'] == nil then
	    	local notice,action = NotificationManager.createNotification(0.8)
	    	panel.gift_box_icon:addChild(notice)
	    	notice:setPosition(75,70)
	    	notice:setVisible(false)
	    	notice:runAction(action)
	    	panel.gift_box_icon['noticer'] = notice
	    end
    end
    
	function giftInfoShowNotice()--礼包提醒
    	if checkNotice() and self.giftStatu and self.giftStatu == 1 then
    		if panel.gift_box_icon and panel.gift_box_icon['noticer'] then
    			panel.gift_box_icon['noticer']:setVisible(true)
    		end
    	else
			if panel.gift_box_icon and panel.gift_box_icon['noticer'] then
    			panel.gift_box_icon['noticer']:setVisible(false)
    		end
    	end
    end
    initGiftbgLayer()
	initGiftBgAndAdd()
	reAdjstBgUI()
    addGiftNotce()
	createThreeGift()
	-- self:pvpCountdown()
	-- self:startPvpTimer()

	local tmpLayer = CCLayerColor:create(ccc4(0,0,0,0))
	tmpLayer:setContentSize(CCSize(480,800))
	self.panel.layer:addChild(tmpLayer,10)
	tmpLayer:registerScriptTouchHandler(function(e,x,y)return true end,false,-129,true)
	tmpLayer:setTouchEnabled(false)
	tmpLayer:setVisible(false)
	self.eventLayer = tmpLayer
    
    if HomePanel_SelectedPos > 0 and HomePanel_SelectedPos <= 6 then
        self.mSelectedPos = HomePanel_SelectedPos
    else
        self.mSelectedPos = 1
    end
	
	 local data = DataManager.getFightHeros() or {}

	local function ChangeCenter(targetPanelName)
        require("AnalyticsUmeng")
        UmengLogEventLua(TAG_LOG_EVENT_ID_KV,targetPanelName or "Barrack")
        BtnSoundEffect()
		if targetPanelName == "HeroUpgradePanel" and DataManager.getUserInfo().level < Config.upgrade_min_level then
            Tips(Config.upgrade_min_level.."级后才能参与进阶")
            return
        end
		
        local para = nil
        if "SelectEngulfHeroPanel" == targetPanelName then
            para = {from="HomePanel"}
			para.userHeroId=data[self.mSelectedPos].userHeroId
			
        end
        
        if "SelectMergeHeroPanel" == targetPanelName then
            para = {from="HomePanel"}
			para.userHeroId=data[self.mSelectedPos].userHeroId
        end
		
		if "SkillUIPanel" == targetPanelName then
            para = {selectIndex=self.mSelectedPos}
        end

        if "HeroExtendsUIPanel" == targetPanelName then
        	  para = {from="HomePanel"}
			  para.userHeroId=data[self.mSelectedPos].userHeroId
    	end

    	if "HeroBloodRitualUIPanel" == targetPanelName then
    		  require("HeroBloodRitualUIPanel")
  	          para = {from="HomePanel"}
			  para.userHeroId=data[self.mSelectedPos].userHeroId
    	end
    	
        LayerManager.jump("HomePanel",targetPanelName,para)
        
        
        
	end
	
   --显示上阵已满提示
    local function showBattaryIsFullTips(pos)
        if DataManager.isFightHerosFull() then
            local lock_data = DataManager.getBattleCardLevel(pos)
            local nextLevel = DataManager.getNextLevelForOpenBattleNum()
            if nextLevel then
				Tips("上阵人数满啦,"..lock_data.level.."级开放！")
			else
				Tips("上阵人数满啦！")
            end
        else
			
		end
    end

	local hero_upgrade = false
	
	local function List3DView_CallBack(index)
		self.mSelectedPos = index
		HomePanel_SelectedPos=index
		local selectBean=data[self.mSelectedPos]
		if not selectBean then
			panel.button_txt_update_btn:setEnabled(false)
			panel.button_txt_update_btn.item:setEnabled(false)
			panel.button_txt_upgrade_btn:setEnabled(false)
			panel.button_txt_upgrade_btn.item:setEnabled(false)
			panel.button_txt_skill_btn.item:setEnabled(false)
			panel.button_txt_extends_btn:setEnabled(false)
			panel.button_txt_extends_btn.item:setEnabled(false)
			panel.button_txt_ritual_btn:setEnabled(false)
			panel.button_txt_ritual_btn.item:setEnabled(false)
			hero_upgrade = false
		else
			panel.button_txt_update_btn:setEnabled(true)
			panel.button_txt_update_btn.item:setEnabled(true)
			panel.button_txt_upgrade_btn:setEnabled(true)
			panel.button_txt_upgrade_btn.item:setEnabled(true)
			panel.button_txt_skill_btn.item:setEnabled(true)
			panel.button_txt_extends_btn:setEnabled(true)
			panel.button_txt_extends_btn.item:setEnabled(true)
			hero_upgrade = true
			if  selectBean.level < selectBean.maxLevel then
				panel.button_txt_upgrade_btn:setEnabled(false)
				panel.button_txt_upgrade_btn.item:setEnabled(false)
				hero_upgrade = false
			else
				panel.button_txt_update_btn:setEnabled(false)
				panel.button_txt_update_btn.item:setEnabled(false)
			end
			
			if (selectBean.heroStar<=5 and selectBean.level>=100) or selectBean.color>5 or selectBean.heroStar==1 then
				panel.button_txt_upgrade_btn:setEnabled(false)
				panel.button_txt_upgrade_btn.item:setEnabled(false)
				hero_upgrade = false
			end

			local user_info = DataManager.getUserInfo()

			if selectBean.heroStar <=2 or selectBean.level >= user_info.level or selectBean.color >= 7 or selectBean.maxLevel == selectBean.level then
				panel.button_txt_extends_btn:setEnabled(false)
				panel.button_txt_extends_btn.item:setEnabled(false)
			end	 

            if DataManager.isCanRitual(selectBean) then
                panel.button_txt_ritual_btn:setEnabled(true)
			    panel.button_txt_ritual_btn.item:setEnabled(true)
            else
              	panel.button_txt_ritual_btn:setEnabled(false)
			    panel.button_txt_ritual_btn.item:setEnabled(false)
            end

		end
		self.hero_upgrade = hero_upgrade
	end

	local function List3DView_ClickBack(index)

		local selectBean=data[self.mSelectedPos]
		if selectBean then
			require("BattleHeroInfoUIPanel")
			local info=BattleHeroInfoUIPanel:New()
			local infoPanel=info:Create(selectBean)
			self.panel.layer:addChild(infoPanel.layer,3)
			-- HomePanel_isShowSelectedPos=true
			self.battlePanel=info
		else
			
			local openNum = DataManager.getBattleNumByUserLevel(DataManager.getUserInfo().level) or 1
			
			if index > openNum then
				--UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"item_closeHero")
				showBattaryIsFullTips(index)
			else
				ChangeCenter("ReplaceHeroUIPanel")
			end
		end
		
	end

	function HomePanel_UserGuideHeroCardOpenCallBack()
		List3DView_ClickBack()
	end
	
	if HomePanel_isShowSelectedPos==true then
		List3DView_ClickBack()
	end
	
	
	--3D的滑动武将
	local cardArray = {} 
	
	for i=1,6 do
        local hearBean = data[i]
        if hearBean then
            local tmpCard = HeroCard:New()	--取卡牌
			tmpCard:Init(hearBean)
			cardArray[i] = tmpCard.card
        else
			local openNum = DataManager.getBattleNumByUserLevel(DataManager.getUserInfo().level) or 1
            if i > openNum then
				local lock_data = DataManager.getBattleCardLevel(i)
				local tmpSprite = CreateCCSprite("common/lock_card.png")
				cardArray[i] = tmpSprite
            else
				local tmpSprite = CreateCCSprite("common/fight_card_1.png")
				cardArray[i] = tmpSprite
			end
        end
    end
	local cardPara={
		data=cardArray,--精灵列表
		pos={x=240,y=400},--左下角坐标
		size={width=480,height=270},--大小
		bottomY=6,--下标显示的位置
		ChangeCallBack=List3DView_CallBack,--切换回调
		ClickCallBack=List3DView_ClickBack,--点击回调
		index = self.mSelectedPos,--标签
	}
	local cardView = List3DView2:New()
	local cardLayer = cardView:Create(cardPara)
	self.cardView = cardView
	self.panel.layer:addChild(cardLayer)

	function setGiftBgHideAndShow(index)--此方法完成隐藏和显示背景
		self:HideHomePanelEvents()
		local scale
		local delay
		if index then 
			scale = (85 * index + 30 ) / (self.giftbg['gift_central']:getContentSize().height)
			delay = 0.5
		else
			scale = (30/self.giftbg['gift_central']:getContentSize().height)
			delay = 0.2
		end
		local gift_headSize = self.giftbg['gift_head']:getContentSize()
		local gift_centralSize = self.giftbg['gift_central']:getContentSize()
		local gift_bottomSize = self.giftbg['gift_bottom']:getContentSize()
		local gift_headScaleY = 1
		local gift_centralScaleY = scale
		local gift_gift_bottomScaleY = 1
		local gift_head_y = 0
		local gift_central_y = gift_head_y - (gift_headSize.height * gift_headScaleY / 2 + gift_centralSize.height  *  gift_centralScaleY / 2)
		local gift_bottom_y =  gift_head_y - (gift_headSize.height * gift_headScaleY / 2 + gift_centralSize.height  *  gift_centralScaleY  + gift_bottomSize.height  *  gift_gift_bottomScaleY / 2)
		local action_sc1
		local action_sc2
		local action_sc3
		local action1 = CCMoveTo:create(0.2, ccp(0, gift_head_y))
		local action2 = CCMoveTo:create(0.2, ccp(0, gift_central_y))
		local action3 = CCMoveTo:create(0.2, ccp(0, gift_bottom_y))
		action_sc1 =  CCScaleTo:create(0.2,1,1)
		action_sc2 =  CCScaleTo:create(0.2,1,scale)
		action_sc3 =  CCScaleTo:create(0.2,1,1)
		self.giftbg['gift_head']:runAction(CCSpawn:createWithTwoActions(action_sc1,action1))
		self.giftbg['gift_central']:runAction(CCSpawn:createWithTwoActions(action_sc2,action2))
		self.giftbg['gift_bottom']:runAction(CCSpawn:createWithTwoActions(action_sc3,action3))

		local array = CCArray:create()
		array:addObject(CCDelayTime:create(delay))
		array:addObject(CCCallFunc:create(function()
			self.giftbg['gift_central']:setScaleY(scale)
			self.giftbg['gift_head']:setPosition(ccp(0,gift_head_y)) 
			self.giftbg['gift_central']:setPosition(ccp(0,gift_central_y)) 
			self.giftbg['gift_bottom']:setPosition(ccp(0, gift_bottom_y)) 
			self:ShowHomePanelEvents()
			end))
		self.panel.gift_box_icon:runAction(CCSequence:create(array))
	end

	function hideAllGift()--隐藏所有礼包
		self.panel.time_txt:setVisible(false)
		self.panel.login_txt:setVisible(false)
		self.panel.seriesLogin_txt:setVisible(false)
		self.panel.limitedTime_txt:setVisible(false)
		self.panel.gold_box_img:setVisible(false)
		self.panel.loginIcon:setVisible(false)
		self.panel.seriesLogin_icon:setVisible(false)
		self.panel.gold_box_img_btn:setVisible(false)
		self.panel.loginIcon_btn:setVisible(false)
		self.panel.seriesLogin_icon_btn:setVisible(false)
		self.panel.limited_icon:setVisible(false)
		self.panel.limited_icon_btn:setVisible(false)
		setGiftBgHideAndShow()
	end


	function countStatu()--计算一共显示多少个礼包
		local index = 0
		for i,v in ipairs(self.giftList) do
			if v.statu == 1 then
				index = index + 1
			end
		end
		return index
	end

	function showAllGift()--显示有礼包
		local count = countStatu()
		setGiftBgHideAndShow(count)
		function showGift()
			local index = 1
			for i,v in ipairs(self.giftList) do
				if v.statu == 1 then
					if v['notice'] == 1  then
						v['noticer']:setVisible(true)
					else
						v['noticer']:setVisible(false)
					end
					v['icon']:setVisible(true)
					v['icon']:runAction(createGiftAction())
					v['icon_btn']:runAction(createBtnAction(function() v['icon_btn']:setVisible(true) end))
					v['icon']:setPosition(self.positionList[index])
					v['icon_btn']:setPosition(self.positionList[index])
					v['txt']:setPosition(self.txt_positionList[index])
					if v['txt'] == self.panel.time_txt  then --特殊处理
						self.panel.time_txt:runAction(createBtnAction(function() self.panel.time_txt:setVisible(true) end))
					end
					if  v['txt'] == self.panel.limitedTime_txt then
						self.panel.limitedTime_txt:runAction(createBtnAction(function() self.panel.limitedTime_txt:setVisible(true) end))
					end
					index = index + 1
				end
			end
		end
		PerformWithDelay(nil,0.2,function() showGift() end)
	end



	function createBtnAction(callback)--创建按钮动画
		local arr = CCArray:create()
		arr:addObject(CCDelayTime:create(0.3))
		arr:addObject(CCCallFunc:create(function() if callback then callback() end end))
		local action = CCSequence:create(arr)
		return action
	end

	function createGiftAction()--创建出现动画
	    local arr = CCArray:create()
	    arr:addObject(CCScaleTo:create(0.08,1.2))
	    arr:addObject(CCScaleTo:create(0.16,0.8))
	    arr:addObject(CCScaleTo:create(0.08,1))
	    local action = CCSequence:create(arr)
	    return action
	end

	function showDothing()--显示时候执行
		showAllGift()
		updateAllTime()
	end

	function hideDothing()--隐藏的时候执行
		hideAllGift()
		self:stopOnlineTimer()
	end

	--礼包点击事件
	function onGiftClick()
		self:HideHomePanelEvents()
		if self.giftStatu == 1 then
			showDothing()
			self.giftStatu = 0
		elseif self.giftStatu == 0 then
			hideDothing()
			self.giftStatu = 1
		end
		giftInfoShowNotice()
	end

	--更新所有的界面
	function updateAllTime()
		self:stopOnlineTimer()
		self:startOnlineTimer()
	end



    --在线奖励按钮点击事件
    function onlineAwardClick()
        self.onlinePanel = OnlineAwardUIPanel:New()
        local tempPanel=self.onlinePanel:Create({needOnlineTime = self.needOnlineTime})
        self.panel.layer:addChild(tempPanel.layer,13)  
        self.onlinePanel:Show()
        --按钮点击后停止宝箱动画
        self:stopGoldBoxAnim()
    end

    function onseriesLoginClick()
    	self.onseriesLoginUIPanel = OnseriesLoginUIPanel:New()
    	local tempPanel=self.onseriesLoginUIPanel:Create()
        self.panel.layer:addChild(tempPanel.layer,13)  
        self.onseriesLoginUIPanel:Show()
    end

    function onThirtyLoginClick()
    	self.onThirtyDaysLoginUIPanel = OnThirtyDaysLoginUIPanel:New()
    	local tempPanel=self.onThirtyDaysLoginUIPanel:Create()
        self.panel.layer:addChild(tempPanel.layer,13)  
        self.onThirtyDaysLoginUIPanel:Show()
    end

    function onLimitedClick()
    	self.onLimitedRewardUIPanel = LimitedRewardUIPanel:New()
    	local tempPanel=self.onLimitedRewardUIPanel:Create({needOnlineTime = self.needOnLimitedTime})
        self.panel.layer:addChild(tempPanel.layer,13)  
        self.onLimitedRewardUIPanel:Show()
    end
	
	function HomePanel_EventsAction()
		local events = NotificationManager.showActionNotification()
		if events then
			events:setPosition(self.panel.button_txt_events_btn:getPosition())
			self.panel.layer:addChild(events)
			self.eventAction = events
		elseif self.eventAction then
			self.panel.layer:removeChild(self.eventAction,true)
			self.eventAction = nil
		end
	end
	
	HomePanel_EventsAction()

	function HomePanel_refresh_statu_gift(gift)--刷新礼包状态,传入礼包
		if self.giftStatu == 0 then --显示的时候执行
			if gift['notice'] == 1 then
				gift['noticer']:setVisible(true)
			else
				gift['noticer']:setVisible(false)
			end
		else--不显示则不执行
			--donothing
		end
	end

	function HomePanel_refresh_allGift()--更新礼包界面
		giftInfoShowNotice()
		hideDothing()--先进行隐藏
        if self.giftStatu == 1 then--隐藏界面状态下
        	
        else
        	showDothing()--不需要隐藏则显示
        end
	end
	--刷新在线宝箱界面
    function HomePanel_refresh_gold_box()
        --获取在线礼包信息
        local info = DataManager.getOnlineAwardInfo()
         self.giftList[1]['statu'] = 0
		if not info then return end
        --如果subType为0 则说明所有奖品已经领取完毕
        if info.subType == nil or info.subType == 0 then
            --隐藏在线礼包的所有内容
            --self:goneOnlineAward()
            self.giftList[1]['statu'] = 0
        elseif info.subType ~= 0 then
            DataManager.saveGameResetTime(info.reciveTime,os.time())
            self.giftList[1]['statu'] = 1
            if DataManager.getGameResetTime() then
				self.needOnlineTime = self:calOnlineTimeReduce()
				if self.needOnlineTime <= 0 then
					self.giftList[1]['notice'] = 1
				else
					self.giftList[1]['notice'] = 0
				end
			end
        end 
        -- if self.giftStatu == 0 then
        -- 	self.isNeedRunGoldBoxAnim = 1 --在线礼包2级页面关闭，到点需要播放动画
        -- else
        -- 	self.isNeedRunGoldBoxAnim = 0 --在线礼包2级页面关闭，到点需要播放动画
        -- end
        HomePanel_refresh_allGift()
		return isAward
    end
    HomePanel_refresh_gold_box()  --刷新界面

    --刷新7天登陆奖励状态
    function HomePanel_refresh_sevenDays_box()
    	local info = DataManager.getLoginRewardInfo()
    	self.giftList[3]['statu'] = 0
    	if not info then return end
    	self.giftList[3]['statu'] = 1
    	if info == 0 then--今天奖励没有领取，需要提醒用户
    		self.giftList[3]['notice'] = 1
    	else--则不用提醒
    		self.giftList[3]['notice'] = 0
    	end
    	HomePanel_refresh_allGift()
    end
    HomePanel_refresh_sevenDays_box()

     --刷新30天登陆奖励状态
    function HomePanel_refresh_thirtyDay_box()
    	local info = DataManager.getGetUserLoginRewardInfo()
    	self.giftList[2]['statu'] = 0
    	if not info then return end
    	if info == 1 then--今天奖励没有领取，需要提醒用户
    		self.giftList[2]['notice'] = 1
    		self.giftList[2]['statu'] = 1
    	elseif info == 2 then --没有奖励不用提醒用户
    		self.giftList[2]['statu'] = 1
    		self.giftList[2]['notice'] = 0
    	elseif info == 3 then--30登陆所有奖励都领取完成了
    		self.giftList[2]['statu'] = 0
    	end
    	HomePanel_refresh_allGift()
    end
    HomePanel_refresh_thirtyDay_box()

    --刷新限时奖励的状态
    function HomePanel_refresh_limited_box()
    	local info = DataManager.getLimOnlineReward()
    	 self.giftList[4]['statu'] = 0
    	 self.giftList[4]['notice'] = 0
    	 if not info then return end
    	 if info.st == 0 then--没有奖励可以领取
    	 	self.giftList[4]['statu'] = 0	
    	 elseif info.st == 1 then--有奖励可以领取
    	 	self.giftList[4]['statu'] = 1
    	 	self.needOnLimitedTime = self:calOnLimitedTimeRwduce()
			if self.needOnLimitedTime <= 0 then
				self.giftList[4]['notice'] = 1
			else
				self.giftList[4]['notice'] = 0
			end
    	 end
    	HomePanel_refresh_allGift()
    end
    HomePanel_refresh_limited_box()

 
	panel.button_txt_heros_btn.item:registerScriptTapHandler(function() ChangeCenter("HeroUIPanel") end)
	panel.button_txt_update_btn.item:registerScriptTapHandler(function() ChangeCenter("SelectEngulfHeroPanel")   SoundEffect.playSoundEffect("heroup")end)
	panel.button_txt_upgrade_btn.item:registerScriptTapHandler(function() ChangeCenter("SelectMergeHeroPanel")  SoundEffect.playSoundEffect("heroup")end)
	panel.button_txt_events_btn.item:registerScriptTapHandler(function() ChangeCenter("EventsUIPanel") end)
	panel.button_txt_tensei_btn.item:registerScriptTapHandler(function() ChangeCenter("SelectGhostHeroUIPanel") end)
	panel.button_txt_equipment_btn.item:registerScriptTapHandler(function() ChangeCenter("EquipmentPanel") end)
	panel.button_txt_skill_btn.item:registerScriptTapHandler(function() ChangeCenter("SkillUIPanel") end)
	panel.button_txt_extends_btn.item:registerScriptTapHandler(function() ChangeCenter("HeroExtendsUIPanel") end)
	panel.button_txt_ritual_btn.item:registerScriptTapHandler(function() ChangeCenter("HeroBloodRitualUIPanel") end)
    --注册在线奖励按钮点击事件
	panel.gold_box_img_btn.item:registerScriptTapHandler(onlineAwardClick)

    panel.seriesLogin_icon_btn.item:registerScriptTapHandler(onseriesLoginClick)

    panel.loginIcon_btn.item:registerScriptTapHandler(onThirtyLoginClick)

    panel.limited_icon_btn.item:registerScriptTapHandler(onLimitedClick)

    panel.gift_box_icon_btn.item:registerScriptTapHandler(onGiftClick)

	-- --注册百人斩点击事件
	-- function HomePanel_Arena_enter(msgObj)
	-- 	if msgObj.rc == 1000 then
	-- 		LayerManager.jump("HomePanel","PVPUIPanel",{isHome=true})
	-- 	elseif msgObj.rc == 2001 or msgObj.rc == 2002 then
	-- 		Tips("每日20:00--20:30活动开启")
	-- 	end
	-- end
	
	-- --进入活动
	-- panel.pvpIcon_btn.item:registerScriptTapHandler(function()
	-- 	if DataManager.getUserLevel() >= 35 then --35级才能进入百人斩
	-- 		DataManager.clearPvpData()
	-- 		NetReq.Arena_enter() 
	-- 	else
	-- 		Tips("35级可进入")
	-- 	end
	-- end)
	
	--绑定触摸事件
	local touch_pos
    local chosen_herobg
	function homePanelOntouch(e,x,y)
		if isClickSprite then
			local isClick1 = isClickSprite(self.giftbg['gift_bottom'],x,y)
			local isClick2 = isClickSprite(self.giftbg['gift_central'],x,y)
			if (isClick1 == false or isClick1 == false ) and self.giftStatu == 0 then
				hideDothing()
				self.giftStatu = 1
			end
		end
        if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(touch_pos.x -x ) >10 or math.abs(touch_pos.y - y ) >10 then
                    touch_pos = nil
                end
            end
        else 
    		if touch_pos then
                touch_pos = nil
    		end
        end
        return true
    end
	
	function HomePanel_freshList_on_received_net_response(rc)
		self:hideWaiting()
	end
	
	self:GetDataFromServer()
	
	--按钮动画
	self:StartAction()
	PerformWithDelay(panel.layer,10,function () self:StartAction() end,true)
	if hero_upgrade then
		self.userHeroId = data[self.mSelectedPos].userHeroId
		ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step15)
	end

    return panel
end

function HomePanel:GetDataFromServer()
	--处理新接口，如果没有执行，则执行 
	if not DataManager.isForcesLoadSucc() then
		--执行网络请求
		self:showWaiting()
		NetReq.Scene_loadForces()
	end
end

--启动在线计时（倒计时）
function HomePanel:startOnlineTimer()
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
function HomePanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end


--启动在线计时（倒计时）
function HomePanel:startPvpTimer()
    --使用动画做计时器用(使用上面的方法在界面切换时，计时器不能被停止，因为计时器中有界面操作，所以会出现错误，因此使用动画计时器代替上述方法)
    self.pvpTimerAnim = CreateBlankCCSprite()
    local animation = CCAnimation:createWithSpriteFrames(nil,1)
    local arr = CCArray:create()
    arr:addObject(CCAnimate:create(animation))
    arr:addObject(CCDelayTime:create(1.0))
	arr:addObject(CCCallFunc:create(function() self:pvpCountdown() end))
    self.pvpTimerAction = CCRepeatForever:create(CCSequence:create(arr))
    self.panel.layer:addChild(self.pvpTimerAnim)
    self.pvpTimerAnim:runAction(self.pvpTimerAction)
end

--停止在线计时
function HomePanel:stopPvpTimer()
    if self.pvpTimerAnim ~= nil and self.pvpTimerAction ~= nil then
        self.pvpTimerAnim:stopAction(self.pvpTimerAction)
        self.pvpTimerAnim:setVisible(false)
        self.pvpTimerAnim = nil
        self.pvpTimerAction = nil
    end
end

--计算在线时长（倒计时）
function HomePanel:calOnlineTimeReduce()
    --使用当前的系统时间减去启动时的系统时间
    local currentTime = DataManager.getServerSystemTimeNow() / 1000
    local restTime = DataManager.getGameResetTime() --剩余时间
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--计算时限奖励时长（倒计时）
function HomePanel:calOnLimitedTimeRwduce()
	--使用当前的系统时间减去启动时的系统时间
    local currentTime = DataManager.getServerSystemTimeNow() / 1000
    local restTime = math.floor((DataManager.getLimOnlineReward() and DataManager.getLimOnlineReward().rt or 0) / 1000)--剩余时间
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--刷新在线时间和时限奖励刷新在线时间
function HomePanel:updateTime()
	if DataManager.getGameResetTime() then
		self.needOnlineTime = self:calOnlineTimeReduce()
		self.panel.time_txt:setString(HomePanel.time_tostring(self.needOnlineTime))
		if self.needOnlineTime <= 0 then
			self.giftList[1]['notice'] = 1
			HomePanel_refresh_statu_gift(self.giftList[1])
			-- --播放宝箱动画(1表示播放 ，0表示不播放)
			-- if self.isNeedRunGoldBoxAnim == 1 then
			-- 	self:runGoldBoxAnim()
			-- end
			--停止计时器，直到领取奖励回调后，如果还有奖励再开始计时
		end
	end
	if DataManager.getLimOnlineReward() then
		self.needOnLimitedTime = self:calOnLimitedTimeRwduce()
		self.panel.limitedTime_txt:setString(HomePanel.time_tostring(self.needOnLimitedTime))
		if self.needOnLimitedTime <= 0 and DataManager.getLimOnlineReward() and DataManager.getLimOnlineReward().st == 1 then
			self.giftList[4]['notice'] = 1
			HomePanel_refresh_statu_gift(self.giftList[4])
		end
	end
	--两边的倒计时==0 then就停止倒计时
	if self.needOnlineTime <= 0 and self.needOnLimitedTime <= 0 then
		self:stopOnlineTimer()
	end
end

--隐藏在线礼包
function HomePanel:goneOnlineAward()
    --self.panel.time_txt:setVisible(false)
    self.panel.gold_box_img:setVisible(false)
	self.panel.gold_box_img_btn:setVisible(false)
    --self.panel.gold_box_txt_img:setVisible(false)
	self.panel.pvp_txt:setPosition(ccp(50,535))
	self.panel.close_time_txt:setPosition(ccp(50,555))
	self.panel.pvpIcon_btn:setPosition(ccp(50,610))
end


--百人斩倒计时
function HomePanel:pvpCountdown()
	local currentTime = os.time()
    local alreadyTime1 = DataManager.getPvpStartTime() - currentTime
	local alreadyTime2 = DataManager.getPvpEndTime() - currentTime
	if alreadyTime1 <= 0 and alreadyTime2 >= 0 then
		self.panel.close_time_txt:setString("关闭时间")
		self.panel.pvpIcon_btn.item:setEnabled(true)
		self.panel.pvp_txt:setString(HomePanel.time_tostring(alreadyTime2))	
	else
		--self.panel.close_time_txt:setString("20:00开启")
		--self.panel.pvpIcon_btn.item:setEnabled(false)
		self.panel.close_time_txt:setString("")
		self.panel.pvp_txt:setString("")
	end
end

--播放宝箱动画
function HomePanel:runGoldBoxAnim()    
    --将按钮设置为透明的
    self.panel.gold_box_img:setOpacity(0)
    self.panel.gold_box_img_btn:setOpacity(0)
    local animSprite,action = ActionHelper.createFrameAnim("online_gold_box")
    animSprite:setPosition(self.panel.gold_box_img:getPosition())
    self.panel.layer:addChild(animSprite,2)
    animSprite:runAction(action)
    --用于停止动画
    self.goldBoxAnimSprite = animSprite
    self.goldBoxAction = action
end

--停止宝箱动画
function HomePanel:stopGoldBoxAnim()    
    --将按钮恢复正常
    self.panel.gold_box_img:setOpacity(255)
    self.panel.gold_box_img_btn:setOpacity(255)
    if self.goldBoxAnimSprite ~= nil and self.goldBoxAction ~= nil then
        self.goldBoxAnimSprite:stopAction(self.goldBoxAction)
        self.goldBoxAnimSprite:setVisible(false)
        self.goldBoxAnimSprite = nil
        self.goldBoxAction = nil
    end
end

function HomePanel:StartAction()
	
	local arr=CCArray:create()
	-- arr:addObject(CCDelayTime:create(10))
	arr:addObject(CCCallFunc:create(function()
		-- cclog(1)
		local equipment,equipmentAct=ActionHelper.createFrameAnim("equipment")
		local x,y=self.panel.button_txt_equipment_btn:getPositionX(),self.panel.button_txt_equipment_btn:getPositionY()
		equipment:setPosition(ccp(x-15,y-4))
		self.panel.layer:addChild(equipment)
		
		-- equipment:runAction(equipmentAct)
		equipment:runAction(CCSequence:createWithTwoActions(equipmentAct,
		CCCallFunc:create(function()
			equipment:removeFromParentAndCleanup(true)
		end)))
		
	end))
	arr:addObject(CCDelayTime:create(0.13))
	arr:addObject(CCCallFunc:create(function()
		-- cclog(2)
		local skill,skillAct=ActionHelper.createFrameAnim("skill")
		self.panel.layer:addChild(skill)
		local x,y=self.panel.button_txt_skill_btn:getPositionX(),self.panel.button_txt_skill_btn:getPositionY()
		skill:setPosition(ccp(x+19,y-5))
		skill:runAction(skillAct)
		skill:runAction(CCSequence:createWithTwoActions(skillAct,
		CCCallFunc:create(function()
			skill:removeFromParentAndCleanup(true)
		end)))
	end))
	arr:addObject(CCDelayTime:create(0.13))
	arr:addObject(CCCallFunc:create(function()
		-- cclog(3)
		local ghost,ghostAct=ActionHelper.createFrameAnim("ghost")
		self.panel.layer:addChild(ghost)
		local x,y=self.panel.button_txt_tensei_btn:getPositionX(),self.panel.button_txt_tensei_btn:getPositionY()
		ghost:setPosition(ccp(x-28,y+5))
		ghost:runAction(ghostAct)
		ghost:runAction(CCSequence:createWithTwoActions(ghostAct,
		CCCallFunc:create(function()
			ghost:removeFromParentAndCleanup(true)
		end)))
	end))
	arr:addObject(CCDelayTime:create(0.13))
	arr:addObject(CCCallFunc:create(function()
		-- cclog(4)
		local hero,heroAct=ActionHelper.createFrameAnim("hero")
		self.panel.layer:addChild(hero)
		local x,y=self.panel.button_txt_heros_btn:getPositionX(),self.panel.button_txt_heros_btn:getPositionY()
		hero:setPosition(ccp(x+28,y+5))
		hero:runAction(heroAct)
		hero:runAction(CCSequence:createWithTwoActions(heroAct,
		CCCallFunc:create(function()
			hero:removeFromParentAndCleanup(true)
		end)))
	end))
	local action=CCSequence:create(arr)
	self.panel.layer:runAction(action)
	
end

--时间转换 remainTime为秒数
function HomePanel.time_tostring(remainTime)
  local h = math.floor(remainTime/60/60)
  local m = math.floor(remainTime/60) % 60
  local s = math.floor(remainTime) % 60
  return string.format("%02d:%02d:%02d",h,m,s)
end

--退出
function HomePanel:CloseBattleHeroDialog()
	if self.panel then
		if self.battlePanel then
			self.battlePanel:Release()
			HomePanel_isShowSelectedPos=false
		end
	end
end

--屏蔽抽奖面板事件
function HomePanel:HideHomePanelEvents()
	if self.eventLayer then
		self.eventLayer:setVisible(true)
		self.eventLayer:setTouchEnabled(true)
	end
end

--释放面板事件
function HomePanel:ShowHomePanelEvents()
	if self.eventLayer then
		self.eventLayer:setVisible(false)
		self.eventLayer:setTouchEnabled(false)
	end
end

--退出
function HomePanel:Release()
	if self.panel then
		if self.cardView then
			self.cardView:Release()
			self.cardView = nil
		end
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HomePanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function HomePanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(homePanelOntouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function HomePanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function HomePanel:hideWaiting()
    WaitingUIPanel_Hide()
end

