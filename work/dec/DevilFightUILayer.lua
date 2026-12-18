--ui结构化界面,包括用户操作交互，及结构化界面动画
--looming

local winSize = DirectorGetWinSize()


DevilFightUILayer = {
round_count=0,
}

function DevilFightUILayer:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function DevilFightUILayer:Create(para)
    local panel = Panel:New()
    local ex_layer = CCLayer:create()
    self.fightLogic = para.fightLogic
	self.bossResultList = para.bossResultList
	self.fightResultList = para.bossResultList.fightResultList
	self.fight_index = para.fightIndex
	self.first = para.first or ""
	self.panel = panel
    panel.layer = ex_layer
    self.round = 0
	self.atk_total_max_hp = 0
	self.boss_total_max_hp = 0
	
    local fight_speed_1_limit_user_level = Config.fight_speed_1_limit_user_level
    local fight_speed_2_limit_user_level = Config.fight_speed_2_limit_user_level
    local SPEED1 = 1
    local SPEED2 = Config.fight_speed_1_rate
    local SPEED3 = Config.fight_speed_2_rate
    
    local user_level = DataManager.getUserLevel() or 1
    
    --初始化战斗速度
    --读取上次战斗播放器播放速度
    local fight_speed = 2

    self.fightLogic:setSpeed(fight_speed)
    

    -- vs
    local vs = CreateCCSprite("boss/fight_top_bg.png")
    local vs_c = vs:getContentSize()
    vs:setPosition(winSize.width/2,winSize.height-vs_c.height/2)
    ex_layer:addChild(vs)

    --创建出先手
    local left_bg = CreateCCSprite("fight/left_bg.png")
    local size = left_bg:getContentSize()
    ex_layer:addChild(left_bg)
    left_bg:setPosition(winSize.width/2 - (vs_c.width/2 + size.width/2 - 15) ,winSize.height-size.height/2)
    local leftText = CreateCCSprite("fight/first.png")
    local textSize = leftText:getContentSize()
    ex_layer:addChild(leftText)
    leftText:setPosition(winSize.width/2 - (vs_c.width/2 + size.width/2 - 18) ,winSize.height-textSize.height/2)

    local right_bg = CreateCCSprite("fight/right_bg.png")
    right_bg:setPosition(winSize.width/2 + (vs_c.width/2 + size.width/2 - 15) ,winSize.height-size.height/2)
    ex_layer:addChild(right_bg)
    local rightText = CreateCCSprite("fight/first.png")
    ex_layer:addChild(rightText)
    rightText:setPosition(winSize.width/2 + (vs_c.width/2 + size.width/2 - 18) ,winSize.height-textSize.height/2)

    left_bg:setVisible(false)
    leftText:setVisible(false)
    rightText:setVisible(false)
    right_bg:setVisible(false)

    --先手方
    if self.first == "act" then --攻击方是先手方
        left_bg:setVisible(true)
        leftText:setVisible(true)
    elseif self.first == "def" then
        rightText:setVisible(true)
        right_bg:setVisible(true)
    end
	
	--血量 
    self.atk_total_max_hp = self.fightLogic:getBossAtkTotalMaxHp() 
	self.boss_total_max_hp = self.fightLogic:getBossDefTotalMaxHp()
	
	local att_pg_blood = CCProgressTimer:create(CreateCCSprite("boss/att_hp_bg.png"))
	att_pg_blood:setType(1)
	att_pg_blood:setAnchorPoint(ccp(0.5,0.5))
	att_pg_blood:setMidpoint(CCPoint(0, 1))
	att_pg_blood:setBarChangeRate(CCPoint(1, 0))
	att_pg_blood:setPosition((winSize.width/4)*3+8,winSize.height-vs_c.height/2+7)
    self.att_blood_sprite = att_pg_blood
	ex_layer:addChild(self.att_blood_sprite)
	
	local def_pg_blood = CCProgressTimer:create(CreateCCSprite("boss/def_hp_bg.png"))
	def_pg_blood:setType(1)
	def_pg_blood:setAnchorPoint(ccp(0.5,0.5))
	def_pg_blood:setMidpoint(CCPoint(0, 1)) -- (CCPoint(1,0)) 左到右
	def_pg_blood:setBarChangeRate(ccp(1,0))
	def_pg_blood:setPosition(winSize.width/4-8,winSize.height-vs_c.height/2+7)
    self.def_blood_sprite = def_pg_blood
	ex_layer:addChild(self.def_blood_sprite)
	local index = 1
	local x = winSize.width-50
	for k,v in pairs(self.fightResultList) do 
		if k == self.fight_index then
			self.fightResult = v.fightresult 
			local user_name = CreateLabel(v.username,nil,15)
			user_name:setPosition((winSize.width/4)*3+8,winSize.height-vs_c.height/2+7)
			ex_layer:addChild(user_name)
		end
		local userIcon
		if v.hero then
			userIcon = GetHeroHead(v.hero)
		else
			userIcon = GetEmptyHeroHead()
		end
		cclog("reportitem.userplayerid"..v.userplayerid)
		userIcon:setScale(0.8)
		userIcon:setAnchorPoint(ccp(0.5,0.5))
		userIcon:setPosition(x,winSize.height-((#self.fightResultList+1)-index)*90)
		ex_layer:addChild(userIcon)
		local player_name = CreateLabel(v.username,nil,15)
		player_name:setPosition(x,winSize.height-((#self.fightResultList+1)-index)*90-42)
		ex_layer:addChild(player_name)
		if v.status == -1 then
			local ko = CreateCCSprite("boss/ko_top_img.png")
			local ko_img = CreateCCSprite("boss/ko_img.png")
			ko:setAnchorPoint(ccp(0.5,0.5))
			ko:setPosition(x,winSize.height-((#self.fightResultList+1)-index)*90)
			ko_img:setAnchorPoint(ccp(0.5,0.5))
			ko_img:setPosition(x,winSize.height-((#self.fightResultList+1)-index)*90)
			ex_layer:addChild(ko)
			ex_layer:addChild(ko_img)
		elseif v.status == 1 then
			local current = CreateCCSprite("boss/cur_player_img.png")
			current:setAnchorPoint(ccp(0.5,0.5))
			current:setPosition(x,winSize.height-((#self.fightResultList+1)-index)*90)
			ex_layer:addChild(current,-1)
		end
		index = index + 1
	end
	
    --name
    local monster_name 
    if self.fightResult then--封魔
		local force_bean = DataManager.getForcesById(self.fightResult and self.fightResult.forcesId)
        monster_name = CreateLabel(force_bean and force_bean.forcesName or "部队名称",nil,15)
    end
    monster_name:setPosition(winSize.width/4-8,winSize.height-vs_c.height/2+7)
    ex_layer:addChild(monster_name)
    
    --回合数
    local txt_round_count = CCLabelBMFont:create("0/20","fnt/num_16_white_new.fnt") 
    ex_layer:addChild(txt_round_count)
    txt_round_count:setAnchorPoint(ccp(0.5,0.5))
    txt_round_count:setPosition(240,winSize.height-vs_c.height)
    self.panel.txt_round_count = txt_round_count

    self:updatePKProcess()

    local v = true
    local function touch() --跳过显示与隐藏        
        v = not v
    end
    
    function DevilFightUILayer_ontouch(e,x,y)
        --如果是演示动画，不响应用户操作
        if self.fightLogic:isFightFinished() then
            self:ShowFightResultPanel()
            return true
        end
        if e ~= "began" and e ~= "moved" and self.fightLogic:isFightStarted() and not self.fightLogic:isFightFinished() then
            touch()
        end
        return true
    end

    return panel
end

--更新回合数
function DevilFightUILayer:increaseRoundCount()
    self.round = self.round + 1
    self.panel.txt_round_count:setString(self.round.."/20")
end

--更新战斗进度条
function DevilFightUILayer:updatePKProcess()
	if self.left_hp_progress_frontground then
		self.def_blood_sprite:stopAction(self.left_hp_progress_frontground)
		if self.left_blood_top then
			self.def_blood_sprite:removeChild(self.left_blood_top,true)
			self.left_blood_top = nil
		end
		self.left_hp_progress_frontground = nil
		self.att_blood_sprite:stopAction(self.right_hp_progress_frontground)
		if self.right_blood_top then
			self.att_blood_sprite:removeChild(self.right_blood_top,true)
			self.right_blood_top = nil
		end
		self.right_hp_progress_frontground = nil
		if self.left_blood and self.left_blood_animation then
			self.left_blood:stopAction(self.left_blood_animation)
			self.left_blood = nil 
			self.left_blood_animation = nil
		end
		if self.right_blood and self.right_blood_animation then
			self.right_blood:stopAction(self.right_blood_animation)
			self.right_blood = nil 
			self.right_blood_animation = nil
		end
	end
    local l_c = self.fightLogic:getAtkTotalHp() 
    local r_c = self.fightLogic:getDefTotalHp() 
    --修改血条
	self.left_hp_progress_frontground,self.left_blood_top = ActionHelper.createBossProStepAction(self.def_blood_sprite,self.def_blood_sprite:getPercentage(),(r_c/self.boss_total_max_hp)*100,self.boss_total_max_hp*100/self.boss_total_max_hp,1)
	self.def_blood_sprite:runAction(self.left_hp_progress_frontground)
	
	self.right_hp_progress_frontground,self.right_blood_top = ActionHelper.createBossProStepAction(self.att_blood_sprite,self.att_blood_sprite:getPercentage(),(l_c/self.atk_total_max_hp)*100,self.atk_total_max_hp*100/self.atk_total_max_hp,2)
	self.att_blood_sprite:runAction(self.right_hp_progress_frontground)

end

--显示战斗开始前的动画
function DevilFightUILayer:ShowFightStartAnim(callback)
        --战斗开始
        local fight_img = CreateCCSprite("fight/start_fight.png")--CreateLabel("战斗开始",nil,30,ccc3(255,0,0))
        fight_img:setPosition(winSize.width/2,winSize.height/2)
        self.panel.layer:addChild(fight_img)
        fight_img:setScale(0.2)
        local scale_to = CCScaleTo:create(0.05,1.1)
        local scale_back = CCScaleTo:create(0.1,1)
        local arr = CCArray:create()
        arr:addObject(scale_to)
        arr:addObject(scale_back)
        local sq = CCSequence:create(arr)
        ActionCallback(fight_img,sq,{
                       time=0.15,
                       onComplete=function()
                       local delay = CCDelayTime:create(0.5)
                       local scale_to2 = CCScaleTo:create(0.1,1.2)
                       local fadeout = CCFadeOut:create(0.2)
                       local arr = CCArray:create()
                       arr:addObject(delay)
                       arr:addObject(scale_to2)
                       arr:addObject(fadeout)
                       local sq = CCSequence:create(arr)
                       ActionCallback(fight_img,sq,{
                                      time = 0.7,onComplete=function()
                                      fight_img:removeFromParentAndCleanup(true)
                                      callback()
                                      end
                                      })
                       end
                       })

end

--显示战斗结束的动画
function DevilFightUILayer:ShowFightResultAnim()
    local result_sprite
    local result_action
	local my_fight_result = self.bossResultList.my_fight_result
	if my_fight_result.result==1 then
        local victory = CreateCCSprite("fight/victory.png")
        victory:setPosition(winSize.width/2,winSize.height/2)
        result_sprite = CreateCCSprite("fight/win_light.png")
        result_sprite:setPosition(winSize.width/2,winSize.height/2)
        self.fightLogic.ex_layer:addChild(result_sprite)
        self.fightLogic.ex_layer:addChild(victory)
        result_action = CCRepeatForever:create(CCRotateBy:create(4,360))
        
    elseif my_fight_result.result==2 then
        result_sprite = CreateCCSprite("fight/draw.png")
        result_sprite:setPosition(winSize.width/2,winSize.height/2+30)
        self.fightLogic.ex_layer:addChild(result_sprite)
        result_action = CCMoveTo:create(0.3,ccp(winSize.width/2,winSize.height/2))
	else
		result_sprite = CreateCCSprite("fight/fail.png")
        result_sprite:setPosition(winSize.width/2,winSize.height/2+30)
        self.fightLogic.ex_layer:addChild(result_sprite)
        result_action = CCMoveTo:create(0.3,ccp(winSize.width/2,winSize.height/2))
    end

   
	ActionCallback(result_sprite, result_action, {
                                      time = 3,onComplete=function()
                                      self:ShowFightResultPanel()
                                      end
                                      })
end

function DevilFightUILayer:ShowFightResultPanel()
    if self.isShowFightResultPanel then
        return
    end
    self.isShowFightResultPanel = true

	local my_fight_result = self.bossResultList.my_fight_result
    --显示战斗结果界面
	local rf
	local result_panel
	if my_fight_result.result == 1 then
		require("BossWinReslutUIPanel")
		rf = BossWinReslutUIPanel:New()
	else
		require("FightResultFailedUIPanel")
		rf = FightResultFailedUIPanel:New()
	end
	result_panel = rf:Create({fightResult=my_fight_result})	
	rf:Show()
	
	self.panel.layer:addChild(result_panel.layer)
end

--退出
function DevilFightUILayer:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
	end
	self = nil
end

--隐藏
function DevilFightUILayer:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function DevilFightUILayer:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
        self.panel.layer:setTouchEnabled(true)
        self.panel.layer:registerScriptTouchHandler(DevilFightUILayer_ontouch,false,-128,true)
	end
end