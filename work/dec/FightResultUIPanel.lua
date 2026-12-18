--战斗结果逻辑
--Erica
require("UserGuideCampaignPanel6_FightResult")
FightResultUIPanel = {
panel=nil,
forcesId=1,
maxForcesId,
maxEliteForcesId,
sceneId=1,
isLastForce=false,
}


function FightResultUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o	
end

--初始化入口
function FightResultUIPanel:Create(para)
    local p_name = "FightResultUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    local layer = panel.layer
    local fightResult = para.fightResult
    self.forcesId = fightResult.forcesId --怪物部队ID
    self.maxForcesId = fightResult.maxForcesId --开放的最大普通副本怪物id
    self.maxEliteForcesId = fightResult.maxEliteForcesId --开放的最大的精英副本怪物id
    self.isOpenNewEliteForce = fightResult.isOpenNewEliteForce --是否开放了新的精英副本怪物
    self.isOpenNewForce = fightResult.isOpenNewForce--是否开放了新的普通副本怪物
    self.sceneId = DataManager.getSceneId(self.forcesId) --怪物场景id
    self.floorId = fightResult.floorId --战斗发生前，转生塔所在房间id
    self.is_meet_boss = fightResult.is_meet_boss--是否是遭遇大BOSS
    self.tower_map_current_pos = fightResult.tower_map_current_pos--当前在地图中的位置
    self.uhid = DataManager.getBattleUhid()

    --如果是最后一个关卡则隐藏下一关按钮，并修改关闭按钮的位置
    self:MoveCloseBtn()
    local dropList = fightResult.dropList or {}
    if type(dropList)=='string' then
        cclog("EROR!FightResultUIPanel dropList is a string")
    end
    
    local layer = self.panel.layer
    
    local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    local pha = dropList.pha or 0
    local phd = dropList.phd or 0
    local php = dropList.hp or 0
    local ulv = dropList.ulv or 0	--用户升级数量
    local level_up = ulv>0 or php>0 or phd>0 or pha>0
    local offset_y = 0 ---30 --整体向下偏移

    local lv_up_list = {
        -- "lv_up_hp_add",
        -- "lv_up_attack_add",
        -- "lv_up_defenses_add",
        -- "txt_hp_add",
        -- "txt_attack_add",
        -- "txt_defenses_add",
    }
    local function LevelUp()
        --增加升级                            
        local lvup = panel.lvup--CreateCCSprite("9.3.FightResult/lvup.png")
        lvup:setVisible(true)
        local winSize = DirectorGetWinSize()
        local arr = CCArray:create()
        local scale = CCScaleTo:create(0.1,2)
        local _delay = CCDelayTime:create(0.4)
        local scale2 = CCScaleTo:create(0.1,1)
        arr:addObject(scale)
        arr:addObject(_delay)
        arr:addObject(scale2)
        local sq = CCSequence:create(arr)
        lvup:runAction(sq)
        for k,v in ipairs(lv_up_list) do
            panel[v]:setVisible(true)
        end
        --
    end
    if level_up then --升级
        LevelUp()
        --20级进行分享
        if DataManager.getUserLevel()== 20 then
               PerformWithDelay(scene,1,function () 
                   require("ShowOffUIPanel")
                   local sp = ShowOffUIPanel:New()
                   local panel = sp:Create({head="刚刚在《神魔三国》游戏中成功到达了20级！"}) 
                   if self.panel then               
                      self.panel.layer:addChild(panel.layer)
                   end
               end
              )
        end
        if DataManager.getUserLevel() == Config.openSkill_level then
		            Config.isShowNewPerform = true
        end
        if DataManager.getUserLevel == Config.Faction_level then
            Config.isShowNewPerform = true
        end    
    else
        for k,v in ipairs(lv_up_list) do
            panel[v]:setVisible(true)
        end
    end
    --逐一淡入
    local action_delay = 0
    local function _runAction(sprite)
        local action = CCSpawn:createWithTwoActions(CCFadeIn:create(0.5),CCOrbitCamera:create(0.5,1,0,0,360,0,0))
        action = CCSequence:createWithTwoActions(CCDelayTime:create(action_delay),action)
        sprite:runAction(action)

        action_delay = action_delay + 0.1
    end

    --宝箱动画特殊处理
    local function _runGoldAction(sprite)
        local action = CCSpawn:createWithTwoActions(CCFadeIn:create(0.5),CCOrbitCamera:create(0.5,1,0,0,360,0,0))
        action = CCSequence:createWithTwoActions(CCDelayTime:create(action_delay),action)
        sprite:runAction(action)
    end

    --掉落
    local drop_idx = 0
    
    --掉金币
    local gold = dropList.gd
    if gold and gold>0 then
        drop_idx = drop_idx+1
        local gold_bright_sprite = GetHeadByIcon("9.3.FightResult/gold_bright.png")
        local gold_normal_sprite = GetHeadByIcon("9.3.FightResult/gold_normal.png")
        gold_bright_sprite:setScale(0.88)
        gold_normal_sprite:setScale(0.88)
        gold_normal_sprite:setPosition(panel["dr"..drop_idx]:getPosition())
        gold_bright_sprite:setPosition(panel["dr"..drop_idx]:getPosition())
        layer:addChild(gold_normal_sprite)
        layer:addChild(gold_bright_sprite)
        _runGoldAction(gold_normal_sprite)
        _runGoldAction(gold_bright_sprite)
        action_delay = action_delay + 0.1
        gold_bright_sprite:runAction(ActionHelper.createFadeInFadeOutForever())
    end
    
	if dropList.co and dropList.co > 0 then
		drop_idx = drop_idx+1
        if drop_idx <= 8 then
			local eq = GetHeadByIcon("res/task/1.png")
            eq:setScale(0.88)
			eq:setPosition(panel["dr"..drop_idx]:getPosition())
			layer:addChild(eq)
			_runAction(eq)
		end
	end
	if dropList.exp and dropList.exp > 0 then
		drop_idx = drop_idx+1
        if drop_idx <= 8 then
			local eq = GetHeadByIcon("common/exp.png")
			eq:setPosition(panel["dr"..drop_idx]:getPosition())
            eq:setScale(0.88)
			layer:addChild(eq)
			_runAction(eq)
		end
	end
	
    local hls = dropList.hls or {}
	local eqs = dropList.eqs or {}
	local tls = dropList.tls or {}
    
    --hls = DataManager.getHeroList()
	local cal_hero_list = EffectUtils.CalculateHero(hls)
	local cal_que_list = EffectUtils.CalculateEqu(eqs)
	local cal_tool_list = EffectUtils.CalculateTool(tls)

	if #hls > 0 then
		for k,v in pairs(cal_hero_list) do    --英雄
			drop_idx = drop_idx+1
			if drop_idx > 8 then break end
			local heroBean = DataManager.getHeroBySystemHeroId(v.shid)
			local hero
			if v.num then
				hero = GetHeroHeadForHandbook(heroBean,v.num)
			else
				hero = GetHeroHeadForHandbook(heroBean)
			end
			hero:setPosition(panel["dr"..drop_idx]:getPosition())
            hero:setScale(0.88)
			layer:addChild(hero)
			_runAction(hero)
		end
    end
	if #eqs > 0 then
		for k,v in pairs(cal_que_list) do    --装备
			drop_idx = drop_idx+1
			if drop_idx > 8 then break end
			local tmp_v = DataManager.getEquipmentBySystemEquipId(v.seid)
			local eq
			if v.num then
				eq = GetEquipmentHeadForHandbook(tmp_v,v.num)
			else
				eq = GetEquipmentHeadForHandbook(tmp_v)
			end
            eq:setScale(0.88)
			eq:setPosition(panel["dr"..drop_idx]:getPosition())
			layer:addChild(eq)
			_runAction(eq)
		end
	end

	if #tls > 0 then
		for k,v in pairs(cal_tool_list) do    --材料
			drop_idx = drop_idx+1
			if drop_idx > 8 then break end
			local tmp_v = DataManager.getToolById(v.tid) --DataTranslater.tranEquipment(v)
			local tool 
			if v.num then
				tool = GetToolHead(tmp_v,v.num)
			else
				tool = GetToolHead(tmp_v)
			end
            tool:setScale(0.88)
			tool:setPosition(panel["dr"..drop_idx]:getPosition())
			layer:addChild(tool)
			_runAction(tool)
		end
	end
        
    for i=1,8 do --隐藏没有使用到的背景
        panel["dr"..i]:setVisible(i<=drop_idx)
    end
    
    function FightResultUIPanel_Ontouch(e,x,y)
        return true
    end

    local function FightResultUIPanel_Callback_on_button_sure_clicked()
       self:Hide()
       self:Release()
       BtnSoundEffect() 
       --活动场景则跳转到怪物部队页，精英副本，则跳转至精英地图；普通副本则跳转到普通地图
       if DataManager.isInEliteCampaignScene(self.forcesId) then --精英副本
            local sceneId = self.sceneId
            -- if self.isOpenNewEliteForce then 
            --     isOpenNewForce = true
            --     sceneId = DataManager.getSceneId(self.maxEliteForcesId) 
            -- end
            -- LayerManager.jump("FightResultUIPanel","CampaignEliteUIPanel",{sceneId=sceneId,isOpenNewForce=self.isOpenNewEliteForce})
            
            if isLastForce then
                LayerManager.jump("FightResultUIPanel","CampaignEliteUIPanel")
                ImgTips("9.3.FightResult/canNext.png")
            else
                LayerManager.jump("FightResultUIPanel","CampaignEliteUIPanel",{sceneId=sceneId,isOpenNewForce=self.isOpenNewEliteForce})
            end  
            
       elseif DataManager.isInActivityCampaignScene(self.forcesId) then --活动副本
            LayerManager.jump("FightResultUIPanel","CampaignDuplicateUIPanel",{sceneId=self.sceneId})
       elseif DataManager.isInNormalCampaignScene(self.forcesId) then --普通副本
            local sceneId = self.sceneId
            -- if self.isOpenNewForce then
            --     isOpenNewForce = true
            --     sceneId = DataManager.getSceneId(self.maxForcesId)
            -- end
            if isLastForce then
                LayerManager.jump("FightResultUIPanel","CampaignUIPanel")
                ImgTips("9.3.FightResult/canNext.png")
            else
                LayerManager.jump("FightResultUIPanel","CampaignUIPanel",{sceneId=sceneId,isOpenNewForce=self.isOpenNewForce})
            end    
            
       elseif DataManager.isInTowerMap(self.forcesId) then --转生塔
            if self.is_meet_boss then
                if math.mod(self.floorId,5)==0 then
                    LayerManager.jump("FightResultUIPanel","CampaignEliteBabelUIPanel",{isOpenNewForce=true})
                else
                    LayerManager.jump("FightResultUIPanel","TowerMapPanel",{floorId=self.floorId+1})
                end
            else
                LayerManager.jump("FightResultUIPanel","TowerMapPanel",{floorId=self.floorId,current_pos=self.tower_map_current_pos})
            end
       elseif DataManager.isInBossFight(self.forcesId) then
			LayerManager.jump("FightResultUIPanel","CampaignEliteUIPanel")
       elseif DataManager.isGodFight(self.forcesId) then
            local hero = DataManager.getHeroById(self.uhid)
            if not hero then cclog("function FightResultUIPanel_Callback_on_button_sure_clicked has a nil value(hero)") return end
            local define = StaticDataManager.getSystemDeifyDefineInfoByHeroId(hero.heroId)
            if not define then cclog("FightResultUIPanel_Callback_on_button_sure_clicked has a nil value(define)") return end
            LayerManager.jump("FightResultUIPanel","CampaignEliteUIPanel",{uhid = self.uhid,currentMapIdToShow = 7,godSceneId=define.forcesId})
	   else 
            ccloge("forcesId="..self.forcesId.." not in any scene")
       end
	   Config.isShowNewPerform = true
    end

    function FightResultUIPanel_ShowDialogToGoToElite( ... )
        function FightResultUIPanel_jump_to_elite_callBack(buttonOrder)
            if buttonOrder==1 then --确定
                if DataManager.getUserInfo().level < Config.elite_min_level then
                    Tips(Config.elite_min_level.."级后才能参与剧情副本")
                    return
                else
                    LayerManager.jump("FightResultUIPanel","CampaignEliteUIPanel")
                end
            else
            end        
        end
    
        DialogPanel.ShowMsg("主公，完成当前地图所有剧情后将开启新训练地图！", 2, FightResultUIPanel_jump_to_elite_callBack,"dialog/dialog_goto_pic.png",nil,"dialog/new_perform_img.png")
    end

    --下一关
    function FightResultUIPanel_NextFight()
        --计算下一关的forceId,首先要确定是剧情副本还是训练副本
        -- local nextForceId = self.forcesId
        if DataManager.isInEliteCampaignScene(self.forcesId) then
            --剧情副本
            while true do
                cclog("while ***      *** while")
                if self.forcesId < self.maxEliteForcesId then
                    self.forcesId = self.forcesId + 1   
                    --到下一个旗子
                    if self.forcesId > DataManager.getMaxForcesIdBySence(self.sceneId) then
                        self.sceneId = self.sceneId+1
                        local forcesList = DataManager.getOpenedForcesList(self.sceneId )
                        self.forcesId = forcesList[#forcesList].forcesId
                    end
                    local force = DataManager.getForcesById(self.forcesId)
                    --如果下个部队已经被打通，则跳过
                    if force.times == 0 then
                        break
                    end
                elseif self.forcesId >= self.maxEliteForcesId then
                    self.forcesId = self.maxEliteForcesId
                    break
                end
            end
        else
            --训练副本
            while true do
                cclog("while ************* while")
                if self.forcesId < self.maxForcesId then
                    self.forcesId = self.forcesId + 1   
                    --到下一个旗子
                    if self.forcesId > DataManager.getMaxForcesIdBySence(self.sceneId) then
                        self.sceneId = self.sceneId+1
                        local forcesList = DataManager.getOpenedForcesList(self.sceneId )
                        self.forcesId = forcesList[#forcesList].forcesId
                    end
                    local force = DataManager.getForcesById(self.forcesId)
                    --如果下个部队已经被打通，则跳过
                    if (force.times ~= nil and force.times < 20) or force.timesLimit < 20 then
                        break
                    end
                elseif self.forcesId >= self.maxForcesId then
                    self.forcesId = self.maxForcesId
                    break
                end
            end
        end    

        -- self.forcesId+1，下一关
        FightResultUIPanel_fight_Next()
    end

    -- 继续战斗
    function FightResultUIPanel_fight_Next()
         --得到本关所有的怪物部队数据
        local data = DataManager.getOpenedForcesList(self.sceneId) or {}
        local tempIndex = nil
        for i=1,#data do
            if data[i].forcesId == self.forcesId then
                tempIndex = i
                break
            end
        end
        --根据当前关卡的数据得到下一关的数据
        if data[tempIndex].needPower > DataManager.getUserInfo().power then
            DialogPanel.ShowMsg("体力不足，是否补充体力?", 2, CampaignTroopUIPanel_BtnCallBack,"1.userInfoDetail/button_txt_hp.png",nil,"dialog/dialog_PowerTip_Label.png")
            return
        end
       
        --是否达到攻打上限
        if  data[tempIndex].timesLimit <=data[tempIndex].times then
            Tips("主公，该关卡已挑战完毕，\n请挑战【下一关】！")
            return
        end
        --是否装备背包已满
        if DataManager.isReachEquipBagLimit() then
            require("BagIsFullPanel")
            local tmpBagIsFull = BagIsFullPanel:New()
            local tmppanel = tmpBagIsFull:Create(nil,"CampaignTroopUIPanel")
            tmpBagIsFull:Show()
            self.panel.layer:addChild(tmppanel.layer)   
            return
        end
        --是否武将背包已满
        if DataManager.isReachHeroBagLimit() then
            require("BagIsFullPanel")
            local tmpBagIsFull = BagIsFullPanel:New()
            local tmppanel = tmpBagIsFull:Create("hero","CampaignTroopUIPanel")
            tmpBagIsFull:Show()
            self.panel.layer:addChild(tmppanel.layer)   
            return
        end
        
        --释放相关的资源开始下一关
        function FightResultUIPanel_NextRelease( ... )
            self:Hide()
            self:Release()
            BtnSoundEffect() 
        end
        LayerManager.jump("FightResultUIPanel","ChangeBattleArrayPanel",{forcesId=self.forcesId,isPk=false})
        FightResultUIPanel_NextRelease()
    end  

    --关闭新引导
    function FightResultUIPanel_closeUserguideFightResult()
        FightResultUIPanel_Callback_on_button_sure_clicked()
    end

    --启动新引导
    local guide = ConfigManager.getValueByKey(ConfigManager.KEY_FIGHT_RESULT)
    if not guide then
        self:CreateGuideLayer()
    end

    --关闭按钮
    self.panel.button_txt_sure_btn.item:registerScriptTapHandler(FightResultUIPanel_Callback_on_button_sure_clicked)
    -- 
    self.panel.button_txt_go_on_btn.item:registerScriptTapHandler(FightResultUIPanel_fight_Next)
    --下一关按钮
    self.panel.button_txt_next_btn.item:registerScriptTapHandler(FightResultUIPanel_NextFight)

    if DataManager.isGodFight(self.forcesId) then
        self.panel.button_txt_next:setVisible(false)
        self.panel.button_txt_next_btn:setVisible(false)
        self.panel.button_txt_go_on:setVisible(false)
        self.panel.button_txt_go_on_btn:setVisible(false)
    end

    self:ShowWin(dropList)
	
    return self.panel
end

--如果是本地图最后一关或者本旗子最后一关，则隐藏下一关的按钮
function FightResultUIPanel:MoveCloseBtn()
    -- if (self.forcesId == self.maxForcesId and DataManager.isFinishLastForce()) --到达训练关的最后
    --  or (self.forcesId == self.maxEliteForcesId and
    --     self.forcesId == DataManager.getMaxForcesIdBySence(self.sceneId) --剧情当前图的最后一个旗
    --  or (DataManager.isInTowerMap(self.forcesId))--转生塔时隐藏下一关
    --  or (DataManager.isCampaignActivity(self.forcesId))--剧情活动时隐藏下一关
    --     )
    --  then
    --     --隐藏下一关按钮
    --     self.panel.button_txt_next_btn:setVisible(false)
    --     self.panel.button_txt_next:setVisible(false)
    --     self.panel.button_txt_sure_btn:setPosition(self.panel.none_img:getPosition())
    --     self.panel.button_txt_sure:setPosition(self.panel.none_img:getPosition())
    -- end

    isLastForce = false

    if DataManager.isInTowerMap(self.forcesId) then--转生塔时隐藏下一关,继续战斗按钮
        self.panel.button_txt_next_btn:setVisible(false)
        self.panel.button_txt_next:setVisible(false)
        self.panel.button_txt_go_on_btn:setVisible(false)
        self.panel.button_txt_go_on:setVisible(false)
    end    

    if (DataManager.isCampaignActivity(self.forcesId))--活动时隐藏下一关
    or (self.forcesId == DataManager.getMaxForcesIdBySence(self.sceneId))--训练、剧情时secen最后一关隐藏下一关
    then
    --隐藏下一关按钮
        self.panel.button_txt_next_btn:setVisible(false)
        self.panel.button_txt_next:setVisible(false)
        self.panel.button_txt_go_on_btn:setPosition(self.panel.none_img:getPosition())
        self.panel.button_txt_go_on:setPosition(self.panel.none_img:getPosition())

        isLastForce = true
    end

    --剧情副本隐藏继续战斗 
    if DataManager.isInEliteCampaignScene(self.forcesId) then
        self.panel.button_txt_go_on_btn:setVisible(false)
        self.panel.button_txt_go_on:setVisible(false)
        self.panel.button_txt_next_btn:setPosition(self.panel.none_img:getPosition())
        self.panel.button_txt_next:setPosition(self.panel.none_img:getPosition())
    end    

end

--添加新手引导进行条件判断
function FightResultUIPanel:CreateGuideLayer()
    ConfigManager.save(ConfigManager.KEY_FIGHT_RESULT,true)
    local cg = UserGuideCampaignPanel6_FightResult:New()
    local cgPanel = cg:Create()
    self.panel.layer:addChild(cgPanel.layer)
    
end

--启动冷却倒计时
function FightResultUIPanel:StartTimer()
    self.tickHandler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(FightResultUIPanel_Tick, 0, false)
end

--关闭冷却倒计时
function FightResultUIPanel:CancelTimer()
    if self.tickHandler then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickHandler)
    end
end

function FightResultUIPanel:ShowWin(dropList)

	-- local vip_shine
    local co = dropList and dropList.co or 0
    local exp = dropList and dropList.exp or 0
    local pha = dropList and dropList.pha or 0
    local phd = dropList and dropList.phd or 0
    local hp = dropList and dropList.hp or 0
	local gd = dropList and dropList.gd or 0
    --co	掉落银币	coin
    --exp	掉落经验	exp
    --aco	vip增加的掉落银币	addCoin
    --aexp	vip增加的掉落经验	addExp
    local vip_aco = dropList.aco
    local vip_aexp = dropList.aexp
    local vip_level = DataManager.getVipLevel()
    local vip_percent = DataManager.getUserExpAddRatioByLevel(vip_level) or 0
    local si_percent = DataManager.getForcesCopperAddRatioByLevel(vip_level) or 0
    
	
    local vip_percent_str = "+"..vip_percent.."%"
    local si_percent_str = "+"..si_percent.."%"
    self.panel.vip_exp:setString(vip_percent_str)
    self.panel.si_exp:setString(si_percent_str)
    local user_info = DataManager.getUserInfo()                
    local perMaxExp = DataManager.getExpByUserLevel(user_info.level)
    local maxExp = DataManager.getExpByUserLevel(user_info.level+1)
    local curExpStep = maxExp-perMaxExp
    local curProgress = (user_info.exp-perMaxExp)/(maxExp-perMaxExp)*100
    if maxExp == -1 then 
       curProgress  = 100 
    end
	if exp==0 then--战斗失败
        self.panel.exp_progress_fg_frontground:setPercentage(curProgress)      --进度条
    else
        self.panel.exp_progress_fg_frontground:runAction(CCProgressTo:create(0.3,curProgress))
    end
    local _list = {
        _co={0,co},
        _exp={0,exp},
        _pha={0,pha},
        _phd={0,phd},
        _hp={0,hp},
		_gd={0,gd}
    }
    function FightResultUIPanel_Tick() 
        local to_close = true
        for k,v in pairs(_list) do
            if v[1]<v[2] then
                v[1] = v[1] +math.ceil(v[2]/30)
                v[1] =  v[1] >= v[2] and v[2] or v[1]
                to_close = false
            end
        end
        --增加银币
       self.panel.txt_silver_add:setString("+".._list["_co"][1] or 0)
       --增加金币                                       
       self.panel.txt_add_gold:setString("+".._list["_gd"][1] or 0)
       --如果经验达到最大值
       if maxExp == -1 then
            self.panel.txt_exp:setString("MAX")    --比例
        else 
            self.panel.txt_exp:setString((user_info.exp-perMaxExp).."/"..curExpStep)    --比例
        end
       
       self.panel.txt_attack_add:setString("+".._list["_pha"][1] or 0)                                       --升级增加攻击
       self.panel.txt_defenses_add:setString("+".._list["_phd"][1] or 0)                                     --升级增加防御
       self.panel.txt_hp_add:setString("+".._list["_hp"][1] or 0)                                            --升级增加血量
        if to_close then
            FightResultUIPanel:CancelTimer()
        end
    end
    FightResultUIPanel:StartTimer()
end

--退出
function FightResultUIPanel:Release()
    self:CancelTimer()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function FightResultUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
    MainBGMusic()
end

--显示
function FightResultUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(FightResultUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_succ")
end
