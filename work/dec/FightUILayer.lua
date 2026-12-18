--ui结构化界面,包括用户操作交互，及结构化界面动画
--looming

local winSize = DirectorGetWinSize()


FightUILayer = {
round_count=0,
}

function FightUILayer:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FightUILayer:Create(para)
    local panel = Panel:New()
    local ex_layer = CCLayer:create()
    self.fightLogic = para.fightLogic
    self.fightResult = para.fightResult
    self.first = para.first or ""
	self.panel = panel
    panel.layer = ex_layer
    self.round = 0
	local isPvp = false --是否是百人斩
	if self.fightResult and self.fightResult.type == 5 then
		isPvp = true
	else
		isPvp = false
	end
	

    local fight_speed_1_limit_user_level = Config.fight_speed_1_limit_user_level
    local fight_speed_2_limit_user_level = Config.fight_speed_2_limit_user_level
    local SPEED1 = Config.SPEED1
    local SPEED2 = Config.SPEED2
    local SPEED3 = Config.SPEED3
    
    local user_level = DataManager.getUserLevel() or 1
    
    
    --初始化战斗速度
    --读取上次战斗播放器播放速度
    local fight_speed = ConfigManager.getLocalValueByKey(ConfigManager.KEY_FIGHT_SPEED) or 1
    
    if DataManager.getVipLevel() <= 1 then--不是vip，则执行等级限制检查
        if user_level < fight_speed_1_limit_user_level then
            fight_speed = SPEED1
        elseif user_level < fight_speed_2_limit_user_level then
            if fight_speed > SPEED2 then fight_speed = SPEED2 end
        else
            if fight_speed > SPEED3 then fight_speed = SPEED3 end
        end 
    else--是vip，只检测是否超过最大限制
        if fight_speed > SPEED3 then fight_speed = SPEED3 end
    end

    self.fightLogic:setSpeed(fight_speed)
    


    -- vs
    local vs = CreateCCSprite("fight/VS.png")
    local vs_c = vs:getContentSize()
    vs:setPosition(winSize.width/2,winSize.height-vs_c.height/2)
    ex_layer:addChild(vs)
    --name
    local user_name = CreateLabel(self.fightResult and self.fightResult.atkUsername or "玩家名字")
    user_name:setPosition(winSize.width/2-vs_c.width/4,winSize.height-vs_c.height/3)
    ex_layer:addChild(user_name)
    local monster_name 
    if self.fightResult and (self.fightResult.type == 2 or self.fightResult.type == 5 or self.fightResult.type == 6 or self.fightResult.type == 10 or self.fightResult.type == 7 or self.fightResult.type == -1) then--争霸战斗 或 演示demo
        monster_name = CreateLabel(self.fightResult.defUsername or "部队名称")
    else--副本战斗
        local force_bean = DataManager.getForcesById(self.fightResult and self.fightResult.forcesId)
        monster_name = CreateLabel(force_bean and force_bean.forcesName or "部队名称")
    end
    monster_name:setPosition(winSize.width/2+vs_c.width/4,winSize.height-vs_c.height/3)
    ex_layer:addChild(monster_name)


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
    
    --回合数
    local txt_round_count = CCLabelBMFont:create("0/20","fnt/num_16_infor.fnt") 
    ex_layer:addChild(txt_round_count)
    txt_round_count:setAnchorPoint(ccp(0.5,0.5))
    txt_round_count:setPosition(240,winSize.height-vs_c.height-10)
    self.panel.txt_round_count = txt_round_count

    --底部PK条
    local l_r_offset = 3
    local fight_blank = CreateCCSprite("fight/fight_blank.png")
    local sword = CreateCCSprite("fight/sword.png")
    local pk_left = CreateCCSprite("fight/fight_red.png")
    local sword_c = pk_left:getContentSize()
    fight_blank:setPosition(winSize.width/2,sword_c.height/2+0.5)
    ex_layer:addChild(fight_blank)
    pk_left:setAnchorPoint(ccp(0,0.5))
    pk_left:setPosition(0+l_r_offset,sword_c.height/2)
    ex_layer:addChild(pk_left)
    local pk_right = CreateCCSprite("fight/fight_blue.png")
    pk_right:setAnchorPoint(ccp(1,0.5))
    pk_right:setPosition(winSize.width-l_r_offset,sword_c.height/2)
    ex_layer:addChild(pk_right)
    sword:setPosition(winSize.width/2,sword_c.height/2+5)
    ex_layer:addChild(sword)
    self.pk_right = pk_right
    self.pk_left = pk_left
    self.sword = sword
    
    self:updatePKProcess()

    local btn_skip
    local btn_skip_txt
    local btn_increase_speed
    local btn_increase_speed_txt
    local v = true
    local function touch() --跳过显示与隐藏        
        v = not v
        if btn_skip then
			if isPvp then
				btn_skip:setVisible(true)
				btn_skip_txt:setVisible(true)
			else
				btn_skip:setVisible(v)
				btn_skip_txt:setVisible(v)
			end
            btn_increase_speed:setVisible(v)
            btn_increase_speed_txt:setVisible(v)
        end
    end
    
    --隐藏按钮
    function FightUILayer_hide_btn()
        btn_skip:setVisible(false)
        btn_skip_txt:setVisible(false)
        btn_increase_speed:setVisible(false)
        btn_increase_speed_txt:setVisible(false)
    end
    
    --跳过按键
    function FightUILayer_add_btn()
		local tool = DataManager.getToolById(Constant.tool_id_skip_fight)--toolId 12000表示火急令
        local times = tool and tool.toolNum or 0
	
        --路过按钮点击回调
        local function btn_skip_callback()
			--if not isPvp then
				local vip = DataManager.getVipLevel()
                local force = DataManager.getForcesById(self.fightResult.forcesId)
                -- cclog("force.forcesType",force.forcesType)
                -- cclog("DataManager.getEliteForcesIdMax()",DataManager.getEliteForcesIdMax())
                -- cclog("self.fightResult.forcesId",self.fightResult.forcesId)
                -- if force then --forceID能取出怪物
                --     if force.forcesType == 1 then --普通怪物
                --         if DataManager.getForcesIdMax() <= self.fightResult.forcesId then 
                --             Tips("战况未明，再观察一下吧！")
                --             return
                --         end
                --     elseif force.forcesType == 2 then --精英怪物
                --         if DataManager.getEliteForcesIdMax() <= self.fightResult.forcesId then 
                --             Tips("战况未明，再观察一下吧！")
                --             return
                --         end
                --     end
                -- end
                if self.fightResult.cp and self.fightResult.cp == 0 then
                    Tips("战况未明，再观察一下吧！")
                    return
                end
				if times > 0 then--使用火急令或vip10以上可以跳过战斗动画
					btn_skip.item:setEnabled(false)
					btn_increase_speed.item:setEnabled(false)
					self.fightLogic:skipFight()
					NetReq.BattlePass()
				elseif vip>=10 then
					btn_skip.item:setEnabled(false)
					btn_increase_speed.item:setEnabled(false)
					self.fightLogic:skipFight()
				else
					Tips("火急令不足，无法跳过！")
				end
			--end
        end
        
        --加速按钮点击回调
        local function btn_increase_speed_callback()
            if DataManager.getVipLevel() <= 1 then
                if user_level < fight_speed_1_limit_user_level then
                    Tips(fight_speed_1_limit_user_level.."级开放加速"..SPEED2.."倍")
                    self.fightLogic:setSpeed(SPEED1)
                    ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED1)
                elseif user_level < fight_speed_2_limit_user_level then
                    if self.fightLogic:getSpeed()==SPEED2 then
                        self.fightLogic:setSpeed(SPEED1)
                        ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED1)
                    else
                        self.fightLogic:setSpeed(SPEED2)
                        ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED2)
                    end
                else
                    if self.fightLogic:getSpeed()==SPEED1 then
                        self.fightLogic:setSpeed(SPEED2)
                        ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED2)
                    elseif self.fightLogic:getSpeed()==SPEED2 then
                        self.fightLogic:setSpeed(SPEED3)
                        ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED3)
                    else
                        self.fightLogic:setSpeed(SPEED1)
                        ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED1)
                    end
                end
            else
                if self.fightLogic:getSpeed()==SPEED1 then
                    self.fightLogic:setSpeed(SPEED2)
                    ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED2)
                elseif self.fightLogic:getSpeed()==SPEED2 then
                    self.fightLogic:setSpeed(SPEED3)
                    ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED3)
                else
                    self.fightLogic:setSpeed(SPEED1)
                    ConfigManager.saveLocal(ConfigManager.KEY_FIGHT_SPEED,SPEED1)
                end
            end
            
            btn_increase_speed_txt:setString("加速x"..self.fightLogic:getSpeed())
        end
		
		btn_skip = createMenuItem("common/button154_red_normal.png","common/button154_red_pressed.png",winSize.width*1/4,30,btn_skip_callback)
		ex_layer:addChild(btn_skip)
		local show_times = times < 10000 and times or (math.floor(times/10000)).."W"
		btn_skip_txt = CCLabelBMFont:create("跳过x"..show_times,"fnt/num_18_white.fnt")
		btn_skip_txt:setPosition(winSize.width*1/4,30)
		ex_layer:addChild(btn_skip_txt)
		btn_skip:setHandlerPriority(-130)
		
		
		local speedX = winSize.width/2
		--if isPvp then
			--speedX = winSize.width/2
		--else
			speedX = winSize.width*3/4
		--end
		
        btn_increase_speed = createMenuItem("common/button154_red_normal.png","common/button154_red_pressed.png",speedX,30,btn_increase_speed_callback)
        ex_layer:addChild(btn_increase_speed)
        
        btn_increase_speed_txt = CCLabelBMFont:create("加速x1","fnt/num_18_white.fnt") 
        if self.fightLogic:getSpeed() ~= 1 then
            btn_increase_speed_txt:setString("加速x"..(self.fightLogic:getSpeed()))
        end
        
        btn_increase_speed_txt:setPosition(speedX,30)
        
        ex_layer:addChild(btn_increase_speed_txt)
        btn_increase_speed:setHandlerPriority(-130)
        touch()
    end
    
    function FightUILayer_ontouch(e,x,y)
        --如果是演示动画，不响应用户操作
        if self.fightResult.is_demo then return true end
    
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
function FightUILayer:increaseRoundCount()
    self.round = self.round + 1
    self.panel.txt_round_count:setString(self.round.."/20")
end

--更新战斗进度条
function FightUILayer:updatePKProcess()
    local total = 0 
    local l_c = self.fightLogic:getAtkTotalHp() 
    local r_c = self.fightLogic:getDefTotalHp() 
    
    total = l_c + r_c
    self.pk_left:setScaleX(l_c/total)
    self.pk_right:setScaleX(r_c/total)
    local w = self.pk_left:getContentSize().width*l_c/total
    local x,y = self.sword:getPosition()
    self.sword:setPosition(w,y)
end

--从战斗页，跳转至出征页，继续新手引导
function FightUILayer:JumpToCampaignUIPanel()
    LayerManager.jump("FightDemoPanel","CampaignUIPanel") 
end

--显示战斗开始前的动画
function FightUILayer:ShowFightStartAnim(callback)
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
                                      FightUILayer_add_btn()
                                      callback()
                                      end
                                      })
                       end
                       })

end

--显示战斗结束的动画
function FightUILayer:ShowFightResultAnim()
    FightUILayer_hide_btn()
    local result_sprite
    local result_action
	if self.fightResult.result==1 then
        local victory = CreateCCSprite("fight/victory.png")
        victory:setPosition(winSize.width/2,winSize.height/2)
        result_sprite = CreateCCSprite("fight/win_light.png")
        result_sprite:setPosition(winSize.width/2,winSize.height/2)
        self.fightLogic.ex_layer:addChild(result_sprite)
        self.fightLogic.ex_layer:addChild(victory)
        result_action = CCRepeatForever:create(CCRotateBy:create(4,360))
        
    elseif self.fightResult.result==2 then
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

function FightUILayer:ShowFightResultPanel()
    FightUILayer_hide_btn()
    if self.isShowFightResultPanel then
        return
    end
    self.isShowFightResultPanel = true

    --显示战斗结果界面
    if self.fightResult.type == 2 then--争霸 
        local rf
        if self.fightResult.result == 1 then
            require("PkResultUIPanel")
            rf = PkResultUIPanel:New()
        else
            require("PkResultFailedUIPanel")
            rf = PkResultFailedUIPanel:New()
        end
        
        local result_panel = rf:Create({fightResult=self.fightResult})
        rf:Show()
        self.panel.layer:addChild(result_panel.layer)
	elseif self.fightResult.type == 5 then  --百人斩
		--LayerManager.back("FightPanel","PVPUIPanel")
		local pvp
		if self.fightResult.result == 1 then --1进攻方赢
			require("PVPWinReslutUIPanel")
			pvp = PVPWinReslutUIPanel:New()
		else
			require("PVPFailReslutUIPanel")
			pvp = PVPFailReslutUIPanel:New()
		end
		local reslutPanel = pvp:Create({coin = self.fightResult.coin})
		self.panel.layer:addChild(reslutPanel.layer)
    elseif self.fightResult.type == 6 then
        require("WarReslutUIPanel")
        local rf = WarReslutUIPanel:New()
        local result_panel = rf:Create({fightResult=self.fightResult})
        rf:Show()
        self.panel.layer:addChild(result_panel.layer)
    elseif self.fightResult.type == 10 then
        local rf
        if self.fightResult.result == 1 then
            require("RepairFightResultWinUIPanel")
            rf = RepairFightResultWinUIPanel:New()
        else
            require("RepairFightResultFailedUIPanel")
            rf = RepairFightResultFailedUIPanel:New()
        end
        if self.fightResult.aod ~= 1 then
            require("RepairDeFightResultUIPanel")
            rf = RepairDeFightResultUIPanel:New()
        end
        local result_panel = rf:Create({fightResult=self.fightResult})
        rf:Show()
        self.panel.layer:addChild(result_panel.layer)
    elseif self.fightResult.type == 7 then
        require("ContestFightResultUIPanel")
        local rf = ContestFightResultUIPanel:New()
        local result_panel = rf:Create({fightResult=self.fightResult})
        rf:Show()
        self.panel.layer:addChild(result_panel.layer)
    elseif self.fightResult.type == 11 then
        local rf
        if self.fightResult.result == 1 then
            require("FightResultUIPanel")
            rf = FightResultUIPanel:New()
        else
            require("ForTheSpiritFightResultFailedUIPanel")
            rf = ForTheSpiritFightResultFailedUIPanel:New()
        end
        local result_panel = rf:Create({fightResult=self.fightResult})
        rf:Show()
        self.panel.layer:addChild(result_panel.layer)
    else --普通战斗 或 转生塔内战斗
        local rf
        if self.fightResult.result == 1 then
            require("FightResultUIPanel")
            rf = FightResultUIPanel:New()
        else
            require("FightResultFailedUIPanel")
            rf = FightResultFailedUIPanel:New()
        end
        local result_panel = rf:Create({fightResult=self.fightResult})
        rf:Show()
        self.panel.layer:addChild(result_panel.layer)
	end
    
end


--退出
function FightUILayer:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
	end
	self = nil
end

--隐藏
function FightUILayer:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function FightUILayer:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
        self.panel.layer:setTouchEnabled(true)
        self.panel.layer:registerScriptTouchHandler(FightUILayer_ontouch,false,-128,true)
	end
end


