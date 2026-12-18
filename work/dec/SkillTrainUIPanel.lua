--
--Terry
--
local SPRITE_TAG = 212 --sprite的Tag
SkillTrainUIPanel = {
panel=nil,
detail_txt = nil,
contentLayer = nil,
}

function SkillTrainUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function SkillTrainUIPanel:Create(para)
	local p_name = "SkillTrainUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	local isTrain = false
	local stateArray --锁定的状态
	local trainPriceArray -- 训练花费银币
	local lockPriceArray --锁定花费银币
	local netSkillArray = {}
	local spriteArray = {} --背景框
	local heroIdArray = {} --武将技能的ID

	local function moneyToString(money)
		local tm = money
		if math.abs(money) >= 10000 then
			tm = money / 10000.0 .. "W"
		end
		return tm
	end
	--总银牌的位置
	local function countMoneyPostion(flag)
		local x1,x2,x3,y1
		if flag then
			x1 = 210
			x2 = 240
			x3 = 225
			y1 = 207
		else
			x1 = 335
			x2 = 365
			x3 = 345
			y1 = 207
		end
		self.panel.corn_img:setPosition(ccp(x1,y1))
		self.panel.money_bg:setPosition(ccp(x2,y1))
		self.panel.money_text:setPosition(ccp(x3,y1))
	end
	
	local function getUnLockTable()
		local lhskids = {}
		for k,v in pairs(stateArray) do
			if v then
				lhskids[#lhskids+1] = heroIdArray[k]
			end
		end
		return lhskids
	end
	
	--消费的
	local function GetCountMenoy()
		local money = 0
		local count = 0
		for k,v in pairs(stateArray) do
			if v then
				money = money+ lockPriceArray[k]
				count = count + 1
			else
				money = money+ trainPriceArray[k]
			end
		end
		return count,money
	end
	
	--点击锁
	local function lock_btnCallBack(index,flag)
		--非训练的操作
		if not isTrain and index <= #spriteArray then 
			local tempSprite = spriteArray[index]
			tempSprite.lock_btn:setVisible(not flag)
			tempSprite.unlock_btn:setVisible(flag)
			stateArray[index] = not flag
			if stateArray[index] then --锁住和训练的价格
				tempSprite.money_text:setString(moneyToString(lockPriceArray[index]))
			else
				tempSprite.money_text:setString(moneyToString(trainPriceArray[index]))
			end
			
			local count,money = GetCountMenoy()
			self.panel.money_text:setString(moneyToString(money))
			
			--训练按钮不可点
			if count == #stateArray or money > DataManager.getUserInfoSilver() then 
				self.panel.button_train_btn.item:setEnabled(false)
			else
				self.panel.button_train_btn.item:setEnabled(true)
			end
		end
	end
	
	--播放箭头效果
	function playAnimiteUp(upSprite,leftSprite,flag)
		local px1 = flag and 280 or -280
		leftSprite:runAction(CCMoveBy:create(0.6,ccp(px1,0)))
		leftSprite:runAction(ActionHelper.createInOutAnim(0.2))
		
		local px2 = flag and 6 or -6
		ActionHelper.createMoveScaleAnim(upSprite,px2) --缩小
	end
	
	--训练列表
	function setTrainItem(index,money,isLock,skill,passive1,passive2,maxValue)
		local maxValue = maxValue or 0
		local value1 = passive1 and passive1.value or 0
		local value2 = passive2 and passive2.value or 0
        local specialSkill = false
        
        if value1>100 then 
           specialSkill = true
        end
        

		local name = skill and skill.name or "技能名称"
		local imgId = skill and string.format("res/tool_icon/%d.png",skill.imgId) or "common/iconbox_unknow.png"
		--背景
		self.panel.big_dialog_bg:removeChildByTag(index+SPRITE_TAG,true)
		
		local ui_sprite = CreateCCSprite("skill/train_box.png")
		ui_sprite:setPosition(ccp(205,565-index*107))
		ui_sprite:setTag(index+SPRITE_TAG)
		-- self.panel.big_dialog_bg:addChild(ui_sprite)
		local sz = ui_sprite:getContentSize()
		
		--标题的背景
		local pro_sprite = CreateCCSprite("skill/title_bg.png")
		pro_sprite:setPosition(ccp(sz.width/2+40,52))
		ui_sprite:addChild(pro_sprite)
		
		--锁
		local lock_btn = createMenuItem("skill/lock.png","skill/lock.png",315,35)
		lock_btn.item:registerScriptTapHandler(function() lock_btnCallBack(index,true) end)
		lock_btn:setVisible(isLock)
		ui_sprite:addChild(lock_btn)
		ui_sprite.lock_btn = lock_btn
		
		local unlock_btn = createMenuItem("skill/unlock.png","skill/unlock.png",315,35)
		unlock_btn.item:registerScriptTapHandler(function() lock_btnCallBack(index,false) end)
		unlock_btn:setVisible(not isLock)
		ui_sprite:addChild(unlock_btn)
		ui_sprite.unlock_btn = unlock_btn
		
		--头像背景
		local frame_sprite = CreateCCSprite("common/iconbox.png")
		frame_sprite:setPosition(ccp(50,sz.height/2))
		ui_sprite:addChild(frame_sprite)
		
		--头像
		local head_sprite = CreateCCSprite(imgId)
		head_sprite:setPosition(ccp(50,sz.height/2))
		ui_sprite:addChild(head_sprite)
		
		--max
		local max_sprite = CreateCCSprite("skill/max.png")
		max_sprite:setPosition(ccp(120,18))
		ui_sprite:addChild(max_sprite)
		
		--进度条
		local proValue = 0
		if maxValue > 0 then
		 proValue = value1*100/maxValue 
		end
		local skill_pro = CCProgressTimer:create(CCSprite:create("skill/pro_fg.png"))
		skill_pro:setType(1)
		skill_pro:setMidpoint(CCPoint(0, 1))
		skill_pro:setBarChangeRate(CCPoint(1, 0))
		skill_pro:setPosition(ccp(sz.width/2+17,50))
		skill_pro:setPercentage(proValue)
		ui_sprite:addChild(skill_pro)
		
		--需要的银币
		local money_text = CCLabelBMFont:create(moneyToString(money),"fnt/red_num_16.fnt") 
		money_text:setPosition(ccp(223,18))
		money_text:setAnchorPoint(ccp(0,0.5))
		ui_sprite:addChild(money_text)
		ui_sprite.money_text = money_text
		if money < 0 then
			money_text:runAction(ActionHelper.createFadeInFadeOutDealyForever())
		end
				
		--名称值
		local name_text = CreateLabel(name,nil,19,ccc3(255,255,255),kCCTextAlignmentLeft)
		name_text:setPosition(ccp(105,82))
		ui_sprite:addChild(name_text)
		
		--属性基础2
		if value1 == maxValue and maxValue ~= 0 then
			--名称值
			local max_sprite = CreateCCSprite("skill/max_greed.png")
			max_sprite:setPosition(ccp(sz.width/2+20,48))
			ui_sprite:addChild(max_sprite)
		else
			local vm = value1-value2
            
            if specialSkill then
               vm = vm/100
            end

			local fnt = "fnt/task_finished_num.fnt"
			if vm < 0 then
				fnt = "fnt/task_unfinished_num.fnt"
			elseif vm > 0 then
				vm = "+"..vm
			end

			local num_attr2_text = CCLabelBMFont:create(vm,fnt) 

			num_attr2_text:setPosition(ccp(300,81))
			num_attr2_text:setAnchorPoint(ccp(0,0.5))
			ui_sprite:addChild(num_attr2_text)
			ui_sprite.num_attr2_text = num_attr2_text
			if value1-value2 ~= 0 then
				num_attr2_text:runAction(ActionHelper.createFadeInFadeOutDealyForever())
			end
			
			--基本值
			local value_text = CCLabelBMFont:create(value1.."%","fnt/num_16_infor.fnt")

            if specialSkill then
                  value_text:setString(value1/100)
            end

			value_text:setPosition(ccp(180,48))
			value_text:setAnchorPoint(ccp(0.5,0.5))
			ui_sprite:addChild(value_text)
		end

		--最大值
		local maxValue_text = CCLabelBMFont:create(maxValue.."%","fnt/num_16_infor.fnt")

	    if specialSkill then
              maxValue_text:setString(maxValue/100)
        end

		maxValue_text:setPosition(ccp(145,18))
		maxValue_text:setAnchorPoint(ccp(0,0.5))
		ui_sprite:addChild(maxValue_text)

		--判断是否变大
		if isTrain and value1 ~= value2 then
			local px
			local flag
			local upStr1
			local upStr2
			local value = value1-value2
			if value <= 0 then
				px = 320
				flag = false
				upStr1 = "skill/down1.png"
				upStr2 = "skill/down2.png"
			else
				px = 60
				flag = true
				value = "+"..value
				upStr1 = "skill/up1.png"
				upStr2 = "skill/up2.png"
			end
			
			local up1_sprite = CreateCCSprite(upStr1)
			up1_sprite:setPosition(ccp(73,30))
			ui_sprite:addChild(up1_sprite)
			
			local up2_sprite = CreateCCSprite(upStr2)
			up2_sprite:setPosition(ccp(px,50))
			up2_sprite:setOpacity(0)
			ui_sprite:addChild(up2_sprite)
			
			playAnimiteUp(up1_sprite,up2_sprite,flag)
			skill_pro:runAction(ActionHelper.createProStepAction(skill_pro,value1/maxValue,value2/maxValue,maxValue))
		end
		
		return ui_sprite
	end
	
	function getMoneyItem(index)
		local money = 0
		if stateArray[index] then
			money = lockPriceArray[index]
		else
			money = trainPriceArray[index]
		end
		return money
	end
	
	--获取训练的消耗的银币
	function getTrainMoney(groupIdList)
		--获取训练的消耗的银币
		trainPriceArray,lockPriceArray =  DataManager.getSystemSkillTrainPrice(groupIdList)
		--总价格,训练花费银币
		local money = 0
		for k,v in pairs(trainPriceArray) do
			money = money+getMoneyItem(k)
		end
		if money > DataManager.getUserInfoSilver() then --训练按钮不可点
			self.panel.button_train_btn.item:setEnabled(false)
		else
			self.panel.button_train_btn.item:setEnabled(true)
		end
		
		self.panel.money_text:setString(moneyToString(money))
	end

	-- 滑动区域创建
	self.contentLayer=CCLayer:create() 
	local scrollView=CCScrollView:create()
 	scrollView:setDirection(1)
 	scrollView:setContainer(self.contentLayer)
 	self.panel.layer:addChild(scrollView)
 	scrollView:setPosition(ccp(65,220)) 
 	scrollView:setViewSize(CCSizeMake(350,425)) 

	self.contentLayer:setContentSize(CCSizeMake(350,630+20))
	self.contentLayer:setPosition(ccp(0,-218))
	self.contentLayer:setAnchorPoint(ccp(0,0))
	--设置被动技能
	function setPassiveList(skillIdList,groupIdList,hsList,stateList,userHeroId)
		self.contentLayer:removeAllChildrenWithCleanup(true)
		if stateArray == nil then --不更新锁定状态
			stateArray  = stateList
		else	
			stateList  = stateArray
		end
		
		heroIdArray = hsList 
		getTrainMoney(groupIdList)--获取训练的消耗的银币
	
		--原始基础数据，主要为了对比
		local skillBase = DataManager.getHeroSkill(userHeroId)
		local ix = #skillIdList
		for k=1,ix do --已学的技能
			local money = getMoneyItem(k)
			local maxValue = DataManager.getSystemPassiveSkillMaxValue(groupIdList[k]) --获取最大值
			local skill= DataManager.getSkillData(skillIdList[k]) --技能的静态数据
			local passive1 = DataManager.getSystemPassiveSkillGroundId(skillIdList[k],groupIdList[k])--被动静态数据
			local passive2 = DataManager.getSystemPassiveSkillGroundId(skillBase[k].skillId,groupIdList[k])--上一次数据
			local uiSprite = setTrainItem(k,money,stateList[k],skill,passive1,passive2,maxValue)
			spriteArray[k] = uiSprite
			uiSprite:setPosition(ccp(350/2,642-k*107+55))
			self.contentLayer:addChild(uiSprite)

		end
		
		for k=ix+1,6 do --未学的技能
			local uiSprite = setTrainItem(k,0,false)
			uiSprite:setPosition(ccp(350/2,642-k*107+55))
			self.contentLayer:addChild(uiSprite)
		end
	end

	--网络数据
	function setPassiveNet(hsktls)
		local idList = {}
		local gsList = {}
		local hsList = {}
		local stateList = {}
		for k,v in pairs(hsktls) do
			idList[k] = v.skid
			gsList[k] = v.sgid
			hsList[k] = v.hskid
			if v.lk == 1 then
				stateList[k] = true
			else
				stateList[k] = false
			end
		end
		setPassiveList(idList,gsList,hsList,stateList,para.heroBean.userHeroId)
	end
	
	--获取武将的被动技能
	function setPassiveHero(userHeroId)
		local skillList = DataManager.getHeroSkill(userHeroId)
		local idList = {}
		local gsList = {}
		local hsList = {}
		local stateList = {}
		for k,v in pairs(skillList) do
			idList[k] = v.skillId
			gsList[k] = v.skillGroupId
			hsList[k] = v.hero
			stateList[k] = false
		end
		setPassiveList(idList,gsList,hsList,stateList,userHeroId)
	end
	
	--改变按钮的显示
	local function changeBtn(flag)
		self.panel.button_save:setVisible(flag)
		self.panel.button_forgo:setVisible(flag)
		self.panel.button_train:setVisible(not flag)
		
		self.panel.button_save_btn:setVisible(flag)
		self.panel.button_forgo_btn:setVisible(flag)
		self.panel.button_train_btn:setVisible(not flag)
	end
	
	--读取上次技能训练结果
	function SkillTrainUIPanel_Hero_getTrainList(msgObj)
		self:hideWaiting()
		if msgObj then
			if msgObj.rc == 1000 then
				if msgObj.dt and msgObj.dt.hsktls and #msgObj.dt.hsktls > 0  then
					isTrain = true
					netSkillArray = msgObj.dt.hsktls
					setPassiveNet(netSkillArray)
				else
					isTrain = false
					setPassiveHero(para.heroBean.userHeroId)
				end
				changeBtn(isTrain)
				countMoneyPostion(isTrain)
			end
		end
	end
	
	--技能训练
	function SkillTrainUIPanel_Hero_trainSkill(msgObj)
		self:hideWaiting()
		if msgObj then
			if msgObj.rc == 1000 then
				if msgObj.dt.hsktls then
					countMoneyPostion(true)
					changeBtn(true)
					netSkillArray = msgObj.dt.hsktls
					setPassiveNet(netSkillArray)
				end
			elseif msgObj.rc == 2001 then
				Tips("银币不足")
			end
		end
	end
	
	--技能训练放弃
	function SkillTrainUIPanel_Hero_trainSkillCancel(msgObj)
		self:hideWaiting()
		if msgObj then
			if msgObj.rc == 1000 then
				isTrain = false
				countMoneyPostion(false)
				changeBtn(isTrain)
				setPassiveHero(para.heroBean.userHeroId)
			end
		end
	end
	
	--技能训练保存
	function SkillTrainUIPanel_Hero_trainSkillSave(msgObj)
		self:hideWaiting()
		if msgObj then
			if msgObj.rc == 1000 then
				if msgObj.dt and msgObj.dt.hskls then
					isTrain = false
					changeBtn(isTrain)
					countMoneyPostion(false)
					setPassiveNet(msgObj.dt.hskls)
					para.parent:UpdateSkill()--更新SkillPanel界面
				end
			end
		end
	end
	
	--关闭按钮
	local function close_btnCallBack()
		self:Release()
		BtnSoundEffect()
	end
	self.panel.button_close_btn.item:registerScriptTapHandler(close_btnCallBack)
	
	--训练按钮
	local function train_btnCallBack()
		isTrain = true
		self:showWaiting()
		NetReq.Hero_trainSkill(para.heroBean.userHeroId,getUnLockTable())
		BtnSoundEffect()
	end
	self.panel.button_train_btn.item:registerScriptTapHandler(train_btnCallBack)
	
	--保存按钮
	local function save_btnCallBack()
		self:showWaiting()
		NetReq.Hero_trainSkillSave(para.heroBean.userHeroId)
		BtnSoundEffect()
	end
	self.panel.button_save_btn.item:registerScriptTapHandler(save_btnCallBack)
	
	--忘记按钮
	local function forgo_btnCallBack()
		self:showWaiting()
		NetReq.Hero_trainSkillCancel(para.heroBean.userHeroId)
		BtnSoundEffect()
	end
	self.panel.button_forgo_btn.item:registerScriptTapHandler(forgo_btnCallBack)
	
	--帮助
	
	local help_btn =  WidgetHelper.createRaiders(9,50,60)
	self.panel.layer:addChild(help_btn)
	
	--加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)

	local function SkillTrainUIPanel_Ontouch(e,x,y)
		return true
	end
    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(SkillTrainUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)

	NetReq.Hero_getTrainList(para.heroBean.userHeroId) --请求上一次
		
	
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step2)
	
    return self.panel
end

--退出
function SkillTrainUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SkillTrainUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SkillTrainUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function SkillTrainUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SkillTrainUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end