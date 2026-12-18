--战斗结果逻辑
--Erica
--
require("EffectUtils")

SweepResultUIPanel = {
panel=nil,
forcesId=1,
maxForcesId,
maxEliteForcesId,
sceneId=1,
idx,
}


function SweepResultUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o    
end

--初始化入口
function SweepResultUIPanel:Create(para)
    local p_name = "SweepResultUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    local layer = panel.layer
    
    local dropList = para.dropList or {}
	if para.forcesId then
		self.sceneId = DataManager.getSceneId(para.forcesId) --怪物场景id
	elseif para.sceneId then
		self.sceneId = para.sceneId --怪物场景id
	end
    local layer = self.panel.layer
    
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    local pha = dropList.pha or 0
    local phd = dropList.phd or 0
    local php = dropList.hp or 0
    local ulv = dropList.ulv or 0   --用户升级数量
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
        local lvup = panel.lvup--CreateCCSprite("9.3.SweepResult/lvup.png")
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

    else
        cclogtab(lv_up_list)
        for k,v in ipairs(lv_up_list) do
            self.panel[v]:setVisible(true)
        end
    end
    --逐一淡入
    local delay = 0 
    local delay_intv = 0.4
    local function _runAction(hero)
        hero:setVisible(false)
        local arr = CCArray:create()
        local _delay = CCDelayTime:create(delay)
        ActionCallback(hero,_delay,{
            time = delay,
            onComplete=function()
                local fadein = CCFadeIn:create(delay_intv)
                hero:setVisible(true)
                hero:runAction(fadein)
            end
        })
        delay = delay + delay_intv
    end

    --掉落
    local spriteList ={}
    local hls = dropList.hls or {}
	local eqs = dropList.eqs or {}
	local tls = dropList.tls or {}
	
	if dropList.gd and dropList.gd > 0 then
		local item_gold = {}
		item_gold.icon = "res/task/2.png"
		item_gold.toolType = 1
		table.insert(spriteList,item_gold)
	end
	if dropList.co and dropList.co > 0 then
		local item_corn = {}
		item_corn.icon = "res/task/1.png"
		item_corn.toolType = 2
		table.insert(spriteList,item_corn)
	end
	if dropList.exp and dropList.exp > 0 then
		local item_exp = {}
		item_exp.icon = "common/exp.png"
		item_exp.toolType = 5
		table.insert(spriteList,item_exp)
	end
	
	local cal_hero_list = EffectUtils.CalculateHero(hls)
	local cal_que_list = EffectUtils.CalculateEqu(eqs)
	local cal_tool_list = EffectUtils.CalculateTool(tls)
    for k,v in pairs(cal_hero_list) do    --英雄
        local heroBean = DataManager.getHeroBySystemHeroId(v.shid)
        local hero
		if v.num then
			hero = GetHeroHeadForHandbook(heroBean,v.num)
		else
			hero = GetHeroHeadForHandbook(heroBean)
		end
        table.insert(spriteList,hero)
    end
    
    for k,v in pairs(cal_que_list) do    --装备
        local tmp_v = DataManager.getEquipmentBySystemEquipId(v.seid)
		local eq
		if v.num then
			eq = GetEquipmentHeadForHandbook(tmp_v,v.num)
		else
			eq = GetEquipmentHeadForHandbook(tmp_v)
		end
        table.insert(spriteList,eq)
    end
    
	for k,v in pairs(cal_tool_list) do    --材料
        local tmp_v = DataManager.getToolById(v.tid) --DataTranslater.tranEquipment(v)
        local tool 
		if v.num then
			tool = GetToolHead(tmp_v,v.num)
		else
			tool = GetToolHead(tmp_v)
		end
        table.insert(spriteList,tool)
    end
	
	self.idx = {}

    --显示网格
    if not spriteList then return end
    self.panel:InitListView(spriteList,{},nil)
    local items = self.panel.scroll_view.listview_items
    for i=1,#spriteList do
        if spriteList[i].toolType == 1 or spriteList[i].toolType == 2 or spriteList[i].toolType == 5 then
				local toolIcon = GetHeadByIcon(spriteList[i].icon) 
                toolIcon:setScale(0.88)
				toolIcon:setPosition(items[i].head_bg:getPosition())
				items[i].itemLayer:addChild(toolIcon)
		else
			local head = spriteList[i]
            head:setScale(0.88)
			items[i].itemLayer:addChild(head)
			head:setPosition(items[i].head_bg:getPosition())
		end
    end

    
    function SweepResultUIPanel_Ontouch(e,x,y)
        return true
    end
    
    function SweepResultUIPanel_Callback_on_button_sure_clicked()
		self:Hide()
		self:Release()
		BtnSoundEffect() 
		--活动场景则跳转到怪物部队页，精英副本，则跳转至精英地图；普通副本则跳转到普通地图
		Config.isShowNewPerform = true
		cclog("self.sceneId"..self.sceneId)
		if DataManager.isEliteCampaignScene(self.sceneId) then
			local cur_mapid = DataManager.getEliteMapIdFromSceneId(self.sceneId)
			LayerManager.jump("CampaignEliteTroopUIPanel","CampaignEliteUIPanel",{currentMapIdToShow=cur_mapid})
		else
			LayerManager.jump("SweepInfoUIPanel","CampaignUIPanel",{sceneId=self.sceneId})
		end
    end

    self.panel.button_txt_sure_btn.item:registerScriptTapHandler(SweepResultUIPanel_Callback_on_button_sure_clicked)
    self.panel.button_txt_sure_btn:setHandlerPriority(-130)
    self:ShowWin(dropList,result)
    
    

    return self.panel
end

--启动冷却倒计时
function SweepResultUIPanel:StartTimer()
    self.tickHandler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(SweepResultUIPanel_Tick, 0, false)
end

--关闭冷却倒计时
function SweepResultUIPanel:CancelTimer()
    if self.tickHandler then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickHandler)
    end
end

function SweepResultUIPanel:ShowWin(dropList,result)
  
	local vip_shine
    local co = dropList and dropList.co or 0
    local exp = dropList and dropList.exp or 0
    local pha = dropList and dropList.pha or 0
    local phd = dropList and dropList.phd or 0
    local hp = dropList and dropList.hp or 0
    local gd = dropList and dropList.gd or 0
    --co    掉落银币    coin
    --exp   掉落经验    exp
    --aco   vip增加的掉落银币  addCoin
    --aexp  vip增加的掉落经验  addExp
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
    if result~=1 then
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
    function SweepResultUIPanel_Tick() 
        local to_close = true
        for k,v in pairs(_list) do
            if v[1]<v[2] then
                v[1] = v[1] +math.ceil(v[2]/30)
                v[1] =  v[1] >= v[2] and v[2] or v[1]
                to_close = false
            end
        end
       self.panel.txt_silver_add:setString("+".._list["_co"][1] or 0)                                        --增加银币
       self.panel.txt_exp_add:setString("+".._list["_exp"][1] or 0)
        --如果经验达到最大值
        if maxExp == -1 then
            self.panel.txt_exp:setString("MAX")    --比例
        else 
            self.panel.txt_exp:setString((user_info.exp-perMaxExp).."/"..curExpStep)    --比例
        end
        self.panel.txt_attack_add:setString("+".._list["_pha"][1] or 0)                                       --升级增加攻击
        self.panel.txt_defenses_add:setString("+".._list["_phd"][1] or 0)                                     --升级增加防御
        self.panel.txt_hp_add:setString("+".._list["_hp"][1] or 0)                                            --升级增加血量
        self.panel.ingot_value:setString("+".._list["_gd"][1] or 0)                                            --升级增加金币
        if to_close then
            SweepResultUIPanel:CancelTimer()
        end
    end
    SweepResultUIPanel:StartTimer()
end

--退出
function SweepResultUIPanel:Release()
    self:CancelTimer()
    self.panel.layer:removeFromParentAndCleanup(true)
    self.panel = nil
    self = nil
end

--隐藏
function SweepResultUIPanel:Hide()
    self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
    MainBGMusic()
end

--显示
function SweepResultUIPanel:Show()
    self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(SweepResultUIPanel_Ontouch,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_succ")
end
