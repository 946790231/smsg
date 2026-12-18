--封魔
--Erica
--
BossWinReslutUIPanel = {
panel=nil,
}

function BossWinReslutUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function BossWinReslutUIPanel:Create(para)
	local p_name = "BossWinReslutUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	local fightResult = para.fightResult
	local dropList = fightResult.dropList or {}
	local layer = self.panel.layer
	--退出
	local function exit_btnCallBakc()
		self:Hide()
       self:Release()
       BtnSoundEffect() 
       LayerManager.jump("BossWinReslutUIPanel","CampaignEliteUIPanel")
	end
	
    local vip_level = DataManager.getVipLevel()
    local si_percent = DataManager.getForcesCopperAddRatioByLevel(vip_level) or 0
    
    local si_percent_str = "+"..si_percent.."%"
    self.panel.si_exp:setString(si_percent_str)
	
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
		self.panel.win_num:setString(dropList.co)
		drop_idx = drop_idx+1
        if drop_idx <= 3 then
			local eq = GetHeadByIcon("res/task/1.png")
            eq:setScale(0.88)
			eq:setPosition(panel["dr"..drop_idx]:getPosition())
			layer:addChild(eq)
		end
	end
	if dropList.exp and dropList.exp > 0 then
		drop_idx = drop_idx+1
        if drop_idx <= 3 then
			local eq = GetHeadByIcon("common/exp.png")
			eq:setPosition(panel["dr"..drop_idx]:getPosition())
            eq:setScale(0.88)
			layer:addChild(eq)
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
			if drop_idx > 3 then break end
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
		end
    end
	if #eqs > 0 then
		for k,v in pairs(cal_que_list) do    --装备
			drop_idx = drop_idx+1
			if drop_idx > 3 then break end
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
		end
	end

	if #tls > 0 then
		for k,v in pairs(cal_tool_list) do    --材料
			drop_idx = drop_idx+1
			if drop_idx > 4 then break end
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
		end
	end
        
    for i=1,4 do --隐藏没有使用到的背景
        panel["dr"..i]:setVisible(i<=drop_idx)
    end
	
	self.panel.exit_btn.item:registerScriptTapHandler(exit_btnCallBakc)
	
	function BossWinReslutUIPanel_Ontouch()
		return true
	end

	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function BossWinReslutUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function BossWinReslutUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
    MainBGMusic()
end

--显示
function BossWinReslutUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(BossWinReslutUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_succ")
end