--技能
--Terry
--
require("SkillReplaceUIPanel")
require("SkillTrainUIPanel")
require("SkillLearnUIPanel")
require("List3DView2")

local CRAD_TAG = 654 --卡片的tag
local SKILL_TAG = 587 --除去技能的tag（领悟技能）
local PASSIVE_SKILL_TAG = 750 --被动技能tag
local SKILL_NUM = 10 --总技能个数
local SAVVy_NUM = 4 --自身领悟技能（不可通过技能书学习的）
local LOCK_NUM = 6 --被动技能个数(学习)
local STATE_LOCK = 0 --技能锁住
local STATE_UNLOCK = 1 --技能解锁
local STATE_NORMAL = 2 --技能学习
local heroLevel = 30 --武将30级一起开放
local skillUserHeroId
SkillUIPanel = {
panel=nil,
selectPos = nil,
contentLayer=nil,--被动技能层
touchSkillImgs = {},
}

function SkillUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function SkillUIPanel:Create(para)
	local p_name = "SkillUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	local heroBeanData --武将数据
	local stateArray = {}
	local btnArray = {}
	btnArray[1] = self.panel.button_zhudong1_btn
	btnArray[2] = self.panel.button_zhudong2_btn
	btnArray[3] = self.panel.button_tianfu_btn
	btnArray[4] = self.panel.button_ritual_btn

	self.selectPos = para.selectIndex or 1
	local heros = DataManager.getFightHeros() or {}
	--HeroListSorter.LevelStarColorDesc(heros)--按等级,星级，品质降序

	local skillArray = {} --被动技能数组
	skillArray = {
		{name='button_beidong1',comment='被动1',p='skill/head_bg1.png',n='skill/head_bg1.png'},
		{name='button_beidong2',comment='被动2',p='skill/head_bg1.png',n='skill/head_bg1.png'},
		{name='button_beidong3',comment='被动3',p='skill/head_bg1.png',n='skill/head_bg1.png'},
		{name='button_beidong4',comment='被动4',p='skill/head_bg1.png',n='skill/head_bg1.png'},
		{name='button_beidong5',comment='被动5',p='skill/head_bg1.png',n='skill/head_bg1.png'},
		{name='button_beidong6',comment='被动6',p='skill/head_bg1.png',n='skill/head_bg1.png'},
	}

	-- 滑动区域创建
	self.contentLayer=CCLayer:create() 
  
 	local scrollView=CCScrollView:create()
 	scrollView:setDirection(0)
 	scrollView:setContainer(self.contentLayer)
 	self.panel.layer:addChild(scrollView)
 	size=panel.bd_box:getContentSize()
 	scrollView:setPosition(ccp(panel.bd_box:getPositionX()-size.width/2+7.5,panel.bd_box:getPositionY()-size.height/2)) 
 	scrollView:setViewSize(CCSizeMake(size.width-15,size.height+21)) 

	self.contentLayer:setContentSize(CCSizeMake((74+36)*6+70,74+21))

    -- 创建技能框
	for i=1,#skillArray do
		local btn = CreateCCSprite(skillArray[i].n)
		local x,y = btn:getContentSize().width/2+(btn:getContentSize().width+36)*(i-1),btn:getContentSize().height/2
		btn:setPosition(x,y+30)
		self.touchSkillImgs[i] = btn

		local unknow = CreateCCSprite('common/iconbox_unknow.png')
		unknow:setScale(0.8)
		unknow:setPosition(x,y+30)

		local nameBg = CreateCCSprite('skill/skill_name.png')
		local bx,by = x,y-btn:getContentSize().height/2-nameBg:getContentSize().height/2
		nameBg:setPosition(x,y-20)

		self.contentLayer:addChild(unknow)
		self.contentLayer:addChild(btn)
		self.contentLayer:addChild(nameBg)

		skillArray[i].x=x
		skillArray[i].y=y+30
	end	

	--被动技能锁住
	local function setSkillLock(level)
		for i=1,#skillArray do
			if heroLevel > level then
				local lockSprite = CreateCCSprite("common/lock.png")
				lockSprite:setPosition(skillArray[i].x,skillArray[i].y)
				lockSprite:setTag(PASSIVE_SKILL_TAG+i)
				self.contentLayer:addChild(lockSprite)
				stateArray[i+4] = STATE_LOCK
			else
				stateArray[i+4] = STATE_UNLOCK
			end
		end
	end
	
	--设置主动，被动，天赋技能图片
	-- planResId 主动技能  normalResId 普通攻击 skillResId1 天赋技能 ritualSkillResId 血祭技能
	--passiveResId1~4被动技能
	local function setSkillImage(heroBean)
		if heroBean then
			local imagePath = {heroBean.planResId,heroBean.normalResId,heroBean.skillResId1,heroBean.ritualSkillResId,
							   heroBean.passiveResId1,heroBean.passiveResId2,heroBean.passiveResId3,
							   heroBean.passiveResId4,heroBean.passiveResId5,heroBean.passiveResId6,}
			local skillname = {heroBean.planSkillName,heroBean.normalSkillName,heroBean.skillName1,heroBean.ritualSkillName,
							   heroBean.passiveName1,heroBean.passiveName2,heroBean.passiveName3,
							   heroBean.passiveName4,heroBean.passiveName5,heroBean.passiveName6,}

		-- 设置主动、普通、天赋、血祭技能图片
			for i=1,SAVVy_NUM,1 do
				if imagePath[i] > -1 then
					local skIcon =  CreateCCSprite(string.format("res/tool_icon/%d.png",imagePath[i]))
					panel.layer:addChild(skIcon)
					skIcon:setPosition(btnArray[i]:getPosition())
					skIcon:setScale(0.8)
					skIcon:setTag(i+SKILL_TAG)
					stateArray[i] = STATE_NORMAL --已经存在技能
				end
			end
		--设置被动技能图片
			for j=1,LOCK_NUM do
				if imagePath[j+SAVVy_NUM] and imagePath[j+SAVVy_NUM] > -1 then
					local skIcon =  CreateCCSprite(string.format("res/tool_icon/%d.png",imagePath[j+SAVVy_NUM]))
					self.contentLayer:addChild(skIcon)
					skIcon:setPosition(skillArray[j].x,skillArray[j].y)
					skIcon:setScale(0.8)
					skIcon:setTag(PASSIVE_SKILL_TAG+j)
					stateArray[j+4] = STATE_NORMAL --已经存在技能
					-- 设置技能名称
					local name_label = CreateLabel(skillname[j+SAVVy_NUM],nil,14,ccc3(255,255,255),kCCTextAlignmentCenter)
					name_label:setPosition(skillArray[j].x,skillArray[j].y-50)
					self.contentLayer:addChild(name_label)
					name_label:setTag(PASSIVE_SKILL_TAG+j+LOCK_NUM)
				end
			end	
		end
	end

	--设置被动技能
	local function setPassiveList(heroBean)
		-- 被动技能列表
		local skillList = DataManager.getHeroSkill(heroBean.userHeroId)
		for i=1,LOCK_NUM do
			heroBean["passive"..i] = nil
			heroBean["heroId"..i] = nil
			heroBean["passiveResId"..i] = nil
			heroBean["heroId"..i] = nil
			heroBean["skillGroupId"..i] = nil
		end
		
		for k,v in pairs(skillList) do
			heroBean["passive"..k] = v.skillId--技能ID
			heroBean["heroId"..k] = v.hero --武将技能ID
			heroBean["skillGroupId"..k] = v.skillGroupId --技能分组ID
		end
	end
	
	--设置训练技能
	local function setSkillState()
		local flag = false
		for i=1,LOCK_NUM,1 do
			if stateArray[i+4] == STATE_NORMAL then
				flag = true
			end
		end
		self.panel.button_sure_btn.item:setEnabled(flag)
	end
	
	--设置被动信息
	local function setSkillInfo(index)

		-- 领悟技能清除
		for i=1,SAVVy_NUM,1 do 
			if self.panel.layer:getChildByTag(SKILL_TAG+i) then
				self.panel.layer:removeChildByTag(SKILL_TAG+i,true)
			end	
			stateArray[i] = STATE_LOCK
		end

		-- 被动技能清除
		for j=1, LOCK_NUM do
			if self.contentLayer:getChildByTag(PASSIVE_SKILL_TAG+j) then
				self.contentLayer:removeChildByTag(PASSIVE_SKILL_TAG+j,true)
			end
			if self.contentLayer:getChildByTag(PASSIVE_SKILL_TAG+j+LOCK_NUM) then
				self.contentLayer:removeChildByTag(PASSIVE_SKILL_TAG+j+LOCK_NUM,true)
			end	
			stateArray[j+4] = STATE_LOCK
		end	

		local heroBean = heros[index] --主要是索引值和数据是相反的，是list导致的问题
		if heroBean then
			setPassiveList(heroBean)
			heroBean = HeroInfoHelper.buildHeroBeanForHandbook(heroBean) --转换数据
			setSkillLock(heroBean.level)
			setSkillImage(heroBean)
			setSkillState()
			heroBeanData = heroBean
			return heroBean.userHeroId
		else
			return 0
		end
	end
	skillUserHeroId = setSkillInfo(self.selectPos)

	--帮助
	
	local help_btn =  WidgetHelper.createRaiders(4,50,148)
	self.panel.layer:addChild(help_btn)
	
	--关闭按钮
	local function close_btnCallBack()
		LayerManager.back("SkillUIPanel","HomePanel")
		BtnSoundEffect()
	end
	self.panel.button_close_btn.item:registerScriptTapHandler(close_btnCallBack)
	
	--确定按钮
	local function sure_btnCallBack()
		local paras = {}
		paras.parent = self
		paras.heroBean = heroBeanData
		local train = SkillTrainUIPanel:New()
		local trainPanel = train:Create(paras)
		self.panel.layer:addChild(trainPanel.layer,2)
		BtnSoundEffect()
	end
	self.panel.button_sure_btn.item:registerScriptTapHandler(sure_btnCallBack)

	-- 向左移动技能
	local function moveLeft()
		local curX,curY = self.contentLayer:getPosition()
        self.contentLayer:runAction(CCMoveTo:create(0.2,ccp(0,curY)))
        self.panel.button_skill_left_btn.item:setVisible(false)
        self.panel.button_skill_right_btn.item:setVisible(true)
	end 	
	-- 向右移动技能
	local function moveRignht()
		local curX,curY = self.contentLayer:getPosition()
        self.contentLayer:runAction(CCMoveTo:create(0.2,ccp(-320,curY)))
        self.panel.button_skill_right_btn.item:setVisible(false)
        self.panel.button_skill_left_btn.item:setVisible(true)
	end

	-- 小箭头
	self.panel.button_skill_left_btn.item:setRotation(180)
	local moveLeftAction = ActionHelper.createMoveActionForever(-3,0)
	self.panel.button_skill_left_btn.item:runAction(moveLeftAction)
	
	local moveRightAction = ActionHelper.createMoveActionForever(3,0)
	self.panel.button_skill_right_btn.item:runAction(moveRightAction)
	-- 小箭头注册事件
	self.panel.button_skill_left_btn.item:registerScriptTapHandler(moveLeft)
	self.panel.button_skill_left_btn.item:setVisible(false)
	self.panel.button_skill_right_btn.item:registerScriptTapHandler(moveRignht)

	--技能按钮
	local function skil_btnCallBack(btnIndex)
		local state = stateArray[btnIndex]
		if state == STATE_NORMAL then
			local typeStr = nil
			if btnIndex ==1 then
				typeStr = "zhudong"
			elseif btnIndex == 2 then
				typeStr = "putong"
			elseif btnIndex == 3 then
				typeStr = "tianfu"
			elseif btnIndex == 4 then
				typeStr = "xueji"
			elseif btnIndex <= 10 then
				typeStr = "beidong"
			end
			
			if typeStr then --查看技能
				local paras = {}
				paras.showType = typeStr
				paras.index = btnIndex
				paras.parent = self
				paras.heroBean = heroBeanData
				local repleace = SkillReplaceUIPanel:New()
				local repleacePanel = repleace:Create(paras)
				self.panel.layer:addChild(repleacePanel.layer,2)
			end
		else
			if btnIndex > 4 and state == STATE_UNLOCK then --被动技能
				local paras = {}
				paras.heroBean = heroBeanData
				paras.selectPos = self.selectPos
				paras.skillUserHeroId = skillUserHeroId
				LayerManager.jump("SkillUIPanel","SkillLearnUIPanel",paras)
			elseif btnIndex > 4 then
				Tips(string.format("武将要达到%d级自动开放",heroLevel))
			end
		end
	end

    -- 领悟技能点击事件
	for i=1,SAVVy_NUM,1 do
		btnArray[i].item:registerScriptTapHandler(function() skil_btnCallBack(i) BtnSoundEffect() end)
	end

	-- 被动技能点击事件
	local isMove=false
	local curPos={x=0,y=0}
	function SkillUIPanel_Ontouch(e,x,y)
		if e=="began" then
			isMove=false
			curPos.x=x
			curPos.y=y
		elseif e=="moved" then
			if math.abs(x-curPos.x)>=3 then
				isMove=true
			end
		else
			local curX,curY = self.contentLayer:getPosition()
			if curX < 0 then
				self.panel.button_skill_right_btn.item:setVisible(false)
        		self.panel.button_skill_left_btn.item:setVisible(true)
			end	
			if curX > 0 then
				self.panel.button_skill_right_btn.item:setVisible(true)
        		self.panel.button_skill_left_btn.item:setVisible(false)
			end	

			if isMove==false then
				local cX,cY=self.contentLayer:convertToNodeSpace(ccp(x,y)).x,self.contentLayer:convertToNodeSpace(ccp(x,y)).y
				for i=1,#self.touchSkillImgs do
					if self.touchSkillImgs[i] then
						local img=tolua.cast(self.touchSkillImgs[i],"CCSprite")
						if img and img:boundingBox():containsPoint(ccp(cX,cY)) then
							skil_btnCallBack(i+SAVVy_NUM)
						end
					end
				end
			end
		end
		return true
	end
	--提供外部调用
	function SkillUIPanel_setSkillInfo(index)
		skillUserHeroId = setSkillInfo(index)
	end
	
	function SkillUIPanel_getSkillUserHeroId()
		return skillUserHeroId
	end
	
	local function List3DView_ClickBack(index)
		
	end
	
	local count = #heros
	if count < self.selectPos  then
		self.selectPos = count
	end
	
	--选择的圆
	local tx = 20*count
	local function createSelect()
		for k=1,count,1 do
			local selSpr = CreateCCSprite("events/unselect.png")
			selSpr:setPosition(ccp(240-tx/2+20*k,330))
			self.panel.layer:addChild(selSpr)
		end
		local unSelSpr = CreateCCSprite("events/select.png")
		unSelSpr:setPosition(ccp(240-tx/2,330))
		self.panel.layer:addChild(unSelSpr)
		return unSelSpr
	end
	local unSelSprite = createSelect() --获取圆
	
	local heroArray = {}
	local function createAllHero()
		for k,v in pairs(heros)do
			local tmpCard = HeroCard:New()	--取卡牌
			tmpCard:Init(v)
			tmpCard.card:setPosition(ccp(240,470))
			self.panel.layer:addChild(tmpCard.card)
			tmpCard.card:setVisible(false)
			heroArray[k] = tmpCard.card
		end
	end
	createAllHero()
	
	local function createHeroSprite(selectIndex)
		skillUserHeroId = setSkillInfo(selectIndex)
		unSelSprite:setPosition(ccp(240-tx/2+selectIndex*20,330))
		for k,v in pairs(heroArray)do
			if k == selectIndex then
				v:setVisible(true)
			else
				v:setVisible(false)
			end
		end
	end
	createHeroSprite(self.selectPos)
	
	local function left_btnCallBack()
		self.selectPos = self.selectPos - 1
		if self.selectPos <= 0 then
			self.selectPos = count
		end
		createHeroSprite(self.selectPos)
	end
	self.panel.button_left_btn.item:registerScriptTapHandler(left_btnCallBack)
	
	local function right_btnCallBack()
		self.selectPos = self.selectPos + 1
		if self.selectPos > count then
			self.selectPos = 1
		end
		createHeroSprite(self.selectPos)
	end
	self.panel.button_right_btn.item:registerScriptTapHandler(right_btnCallBack)
	
	--新手引导
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step1)
	
    return self.panel
end

function SkillUIPanel:UpdateSkill()
	SkillUIPanel_setSkillInfo(self.selectPos)
end

--退出
function SkillUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self.touchSkillImgs={}
		self = nil
	end
end

--隐藏
function SkillUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SkillUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SkillUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end