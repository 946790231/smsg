require("FightPer")
require("CardManager")

g_change_battle_array_waterflowcode = 0

ChangeBattleArrayPanel = {
panel,
forcesId,
isPk,
}

function ChangeBattleArrayPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function ChangeBattleArrayPanel:Create(para)
    local p_name = "ChangeBattleArrayUI"
    local panel = Panel:New()
	self.panel = panel
    panel:InitPanel(p_name)
    self.isPk = para.isPk or false
    self.forcesId = para.forcesId --攻击目标部队id

    function ChangeBattleArrayPanel_OnFightRqCallback(rc,fightResult)
		self:hideWaiting()
        if rc == 1000 then
			--跳转到战斗界面
         	LayerManager.jump("ChangeBattleArrayPanel","FightPanel",{fightResult=fightResult})
        else
            panel.button_txt_sure_btn.item:setEnabled(true)
    		if para.eliteBossScene and rc == 2001 then
                Tips("打通本图后开放剧情首领")
            elseif para.eliteBossScene and rc == 2002 then
                Tips("本图首领今天已挑战")
            elseif rc==2001 then
    			Tips("副本不存在！")
    		elseif rc == 2002 then
    			Tips("请先打败前置的副本！")
			elseif rc == 2003 then
    			Tips("体力不足！")
			elseif rc == 2004 then
    			Tips("挑战次数不足")
			elseif rc == 2101 then
    			Tips("武将背包已满")
			elseif rc == 2102 then
    			Tips("装备背包已满")
            elseif rc == 2103 then
                Tips("活动时间已过")
    		else 
    			Tips("未知错误 rc="..rc)
    		end
         end
    end
    
    --显示武将图标
    function showHeroIcon(systemHeroId,x,y)
        local heroBean = DataManager.getHeroBySystemHeroId(systemHeroId)
        local heroIcon = GetHeroHeadForHandbook(heroBean)
        heroIcon:setPosition(x,y)
        heroIcon:setScale(0.77)
        panel.layer:addChild(heroIcon)
    end
    
    --显示装备图标
    function showEquimentIcon(systemEquimentId,x,y)
        local equimentBean = DataManager.getEquipmentBySystemEquipId(systemEquimentId)
        local equimentIcon = GetEquipmentHeadForHandbook(equimentBean)
        equimentIcon:setPosition(x,y)
        equimentIcon:setScale(0.77)
        panel.layer:addChild(equimentIcon)
    end
	
	--显示材料图标
    function showToolIcon(toolId,x,y)
        local toolBean = DataManager.getToolById(toolId)
        local toolIcon = GetToolHead(toolBean)
        toolIcon:setPosition(x,y)
        toolIcon:setScale(0.77)
        panel.layer:addChild(toolIcon)
    end

    function isHaveDrop(toolType,dropList)
		for i=1,#dropList do
			if dropList[i].toolType == toolType then
				return true
			end
		end
	end
	
	function restoreData(dropList)
		local spriteList = {}
		local item_gold = {}
		item_gold.icon = "res/task/2.png"
		item_gold.toolType = 1
		local item_corn = {}
		item_corn.icon = "res/task/1.png"
		item_corn.toolType = 2
		local item_exp = {}
		item_exp.icon = "common/exp.png"
		item_exp.toolType = 5
		if DataManager.isInEliteCampaignScene(self.forcesId) then
			if isHaveDrop(item_gold.toolType,dropList) then
				table.insert(spriteList,item_gold)
			end
			if isHaveDrop(item_corn.toolType,dropList) then
				table.insert(spriteList,item_corn)
			end
        elseif DataManager.isInActivityCampaignScene(self.forcesId) then
  
        else
			if isHaveDrop(item_gold.toolType,dropList) then
				table.insert(spriteList,item_gold)
			end
			if isHaveDrop(item_corn.toolType,dropList) then
				table.insert(spriteList,item_corn)
			end  
			table.insert(spriteList,item_exp)			
        end
		for i=1,#dropList do
			if dropList[i].toolType ~= 1 and dropList[i].toolType ~= 2 and dropList[i].toolType ~= 5 then
				table.insert(spriteList,dropList[i])
			end
		end
		return spriteList
	end
	
    --如果是攻打普通部队，则显示掉落列表
    if not self.isPk  then
        local dropList = DataManager.getForcesDrop(self.forcesId)
        if para.eliteBossScene then
            table.insert(dropList, {toolType=1001, toolId=Constant.tool_id_assault_elite})
        end
		--普通副本掉经验、元宝、银币
		local spriteList = {}
		spriteList = restoreData(dropList)
		
        --移动界面元素位置
        local upMove = 30
        for i=1,6 do
            local x,y = panel["hero_bg"..i]:getPosition()
            panel["hero_bg"..i]:setPosition(x,y+upMove)
        end
		for i=1,6 do
            local x,y = panel["name"..i]:getPosition()
            panel["name"..i]:setPosition(x,y+upMove)
        end

        --上移后三排的武将卡牌
        local upMoveCard = 20
        for i=4,6 do
            local x,y = panel["hero_bg"..i]:getPosition()
            panel["hero_bg"..i]:setPosition(x,y+upMoveCard)
        end
        for i=4,6 do
            local x,y = panel["name"..i]:getPosition()
            panel["name"..i]:setPosition(x,y+upMoveCard)
        end
        
        local downMove = 25
        local x,y = panel.button_txt_sure_btn:getPosition()
        panel.button_txt_sure_btn:setPosition(x,y-downMove)   
        panel.button_txt_sure:setPosition(x,y-downMove) 

        --攻打普通副本则将“马上挑战”改为“马上出征”
        local sprite = CreateCCSprite("9.2.HeroPerFight/button_txt_go_fight.png") 
        self.panel.button_txt_sure:setTexture(sprite:getTexture()) 
        
        --初始化背景
        self.panel.change_battle_bottom_bg:setVisible(false)    --隐藏符文背景
        self.panel.fight_main_bg:setVisible(true)               --显示背景图
            
        self.idx = {}
    
		if spriteList and #spriteList <=5 then
			panel.arrow_left:setVisible(false)
			panel.arrow_right:setVisible(false)
		end

		--显示网格
		self.panel:InitListView(spriteList,{},nil,nil,nil,0)
		local items = self.panel.scroll_view.listview_items
        cclog("spriteList",#spriteList)
		for i=1,#spriteList do
			if spriteList[i].toolType == 3001 then --武将
			    local heroBean = DataManager.getHeroBySystemHeroId(spriteList[i].toolId)
				local heroIcon = GetHeroHeadForHandbook(heroBean)
				heroIcon:setPosition(items[i].head_bg:getPosition())
				heroIcon:setScale(0.77)
				items[i].itemLayer:addChild(heroIcon)
			elseif spriteList[i].toolType == 2001 then --装备
				local equimentBean = DataManager.getEquipmentBySystemEquipId(spriteList[i].toolId)
				local equimentIcon = GetEquipmentHeadForHandbook(equimentBean)
				equimentIcon:setPosition(items[i].head_bg:getPosition())
				equimentIcon:setScale(0.77)
				items[i].itemLayer:addChild(equimentIcon)

			elseif spriteList[i].toolType == 1001 or spriteList[i].toolType == 5001  or spriteList[i].toolType == 4001 or spriteList[i].toolType == 6001 or spriteList[i].toolType == 9001 or spriteList[i].toolType == 11001  then
				local toolBean = DataManager.getToolById(spriteList[i].toolId)
				local toolIcon = GetToolHead(toolBean)
				toolIcon:setPosition(items[i].head_bg:getPosition())
				toolIcon:setScale(0.77)
				items[i].itemLayer:addChild(toolIcon)
			elseif spriteList[i].toolType == 1 or spriteList[i].toolType == 2 or spriteList[i].toolType == 5 then
				local toolIcon = GetHeadByIcon(spriteList[i].icon) 
				toolIcon:setPosition(items[i].head_bg:getPosition())
				toolIcon:setScale(0.77)
				items[i].itemLayer:addChild(toolIcon)
            else
                local toolBean = DataManager.getToolById(spriteList[i].toolId)
                local toolIcon = GetToolHead(toolBean)
                toolIcon:setPosition(items[i].head_bg:getPosition())
                toolIcon:setScale(0.77)
                items[i].itemLayer:addChild(toolIcon)
			end
		end
    else     
        panel.fight_result_bg:setVisible(false)
        panel.fight_result_perview:setVisible(false)

		panel.arrow_left:setVisible(false)
		panel.arrow_right:setVisible(false)
    end
    

	--上阵武将动态数据
    local data = DataManager.getFightHerosWithoutDeepCopy() or {}
    local lv_offset = 15
    local herobg_contentSize
    for k,v in ipairs(data) do
		local heroCardSmall = HeroCardSmallNormal:New()
		heroCardSmall:Init(v)
		
        local herobg = panel["hero_bg"..v.pos]
        local pos = v.pos
        heroCardSmall.card:setPosition(herobg:getPosition())
        panel.layer:addChild(heroCardSmall.card)
        
        heroCardSmall.card.data = v
        herobg.hero = heroCardSmall.card
    end
   
	
	local idx = {
        item_item_name="heroName",
        item_atk_value="physicsAttack",
        item_def_value="physicsefense",
        item_blood_value="life",
    }
	
	
	local function ischosen(x,y)
        for i=1,6 do
            local herobg = panel["hero_bg"..i]
            local hero = herobg.hero
            if hero then
                if isClickSprite(herobg,x,y) then
                    return herobg
                end 
            end
        end
        return nil
    end
    
    local function isInHerobg(x,y)
        for i=1,6 do
            local herobg = panel["hero_bg"..i]
            if isClickSprite(herobg,x,y) then
                return herobg,i
            end
        end
    end
    
    --发送网络请求：武将更换战位
    local function NetReq_Embattle_amend()
        --遍历找出每个武将的位置
        local fightHeroIds = {}
        
        for k,v in ipairs(data) do
    		fightHeroIds[v.pos] = v.userHeroId
        end
        g_change_battle_array_waterflowcode = g_change_battle_array_waterflowcode + 1
        timeStamp = os.time()..string.format("%04d",math.mod(g_change_battle_array_waterflowcode,1000))
        NetReq.Embattle_amend(timeStamp,fightHeroIds[1],fightHeroIds[2],fightHeroIds[3],fightHeroIds[4],fightHeroIds[5],fightHeroIds[6])
    end
    
    --发送网络请求：战斗
    function ChangeBattleArrayPanel_fightNetReq() 
        panel.button_txt_sure_btn.item:setEnabled(false)
        self:showWaiting()
        
        --遍历找出每个武将的位置
        local fightHeroIds = {}
        
        for k,v in ipairs(data) do
    		fightHeroIds[v.pos] = v.userHeroId
        end
        g_change_battle_array_waterflowcode = g_change_battle_array_waterflowcode + 1
        timeStamp = os.time()..string.format("%04d",math.mod(g_change_battle_array_waterflowcode,1000))
        if para.eliteBossScene then
            NetReq.Boss_challengeElite(para.eliteBossScene)
            return
        end
        NetReq.BattleFight(self.isPk and 2 or 1,0,self.forcesId,fightHeroIds[1],fightHeroIds[2],fightHeroIds[3],fightHeroIds[4],fightHeroIds[5],fightHeroIds[6],timeStamp)
    end
	
	--绑定触摸事件
	local touch_pos
    local chosen_herobg
	function changeBattleArrayPanelOntouch(e,x,y) --cclog("home touch",e,x,y)
        if e == "began" then
            touch_pos={x=x,y=y}
            chosen_herobg = ischosen(x,y)
            if chosen_herobg then
                panel.layer:reorderChild(chosen_herobg.hero,0)
            end
        elseif e=="moved" then
            if touch_pos then
                if math.abs(touch_pos.x -x ) >10 or math.abs(touch_pos.y - y ) >10 then
                    touch_pos = nil
                end
            end
            if chosen_herobg then
                chosen_herobg.hero:setPosition(x,y)
            end
        else 
            if chosen_herobg then
                local op,pos = isInHerobg(x,y)
                if op and pos ~= chosen_herobg.hero.data.pos then
                    if op.hero then --位置已被占则交换
                        local pos1 = chosen_herobg.hero.data.pos
                        local pos2 = op.hero.data.pos
                        chosen_herobg.hero.data.pos = pos2
                        op.hero.data.pos = pos1
                        local tmp = op.hero
                        op.hero = chosen_herobg.hero
                        chosen_herobg.hero = tmp
                        chosen_herobg.hero:setPosition(chosen_herobg:getPosition())
                        op.hero:setPosition(op:getPosition())
                    else --位置空则占领
                        chosen_herobg.hero:setPosition(op:getPosition())
                        op.hero = chosen_herobg.hero
                        op.hero.data.pos = pos
                        panel.layer:reorderChild(chosen_herobg.hero,0)
                        chosen_herobg.hero = nil
                    end
                    NetReq_Embattle_amend()
                else --没有更换
                    chosen_herobg.hero:setPosition(chosen_herobg:getPosition())
                    panel.layer:reorderChild(chosen_herobg.hero,0)
                end
                chosen_herobg = nil
               
            end
    		if touch_pos then               
                local clickeHero,_pos = isInHerobg(x,y)
                touch_pos = nil
    		end

        end
        return true
    end

    
    --返回
    function ChangeBattleArrayPanel_Back()
        BtnSoundEffect()
        local sceneId = DataManager.getSceneId(self.forcesId)
        local forcesId = self.forcesId

        if self.isPk then
            LayerManager.back("ChangeBattleArrayPanel","PkUIPanel")
        else
            if DataManager.isInEliteCampaignScene(forcesId) then
                LayerManager.back("ChangeBattleArrayPanel","CampaignEliteUIPanel",{sceneId=sceneId})
            elseif DataManager.isInActivityCampaignScene(forcesId) then
  
                LayerManager.back("ChangeBattleArrayPanel","CampaignDuplicateUIPanel",{sceneId=sceneId})
           else
                LayerManager.back("ChangeBattleArrayPanel","CampaignUIPanel",{sceneId=sceneId})
            end
        end
    end
    
    panel.button_txt_sure_btn.item:registerScriptTapHandler(function() ChangeBattleArrayPanel_fightNetReq() BtnSoundEffect() end)
    self.panel.back_btn_btn.item:registerScriptTapHandler(function() ChangeBattleArrayPanel_Back() BtnSoundEffect() end)

    return panel
end


function ChangeBattleArrayPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ChangeBattleArrayPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function ChangeBattleArrayPanel:Release()
	if panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ChangeBattleArrayPanel:Hide()
	if self.panel then
		self.panel.layer:setTouchEnabled(false)
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ChangeBattleArrayPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(changeBattleArrayPanelOntouch)
		self.panel.layer:setTouchEnabled(true)
	end
end


