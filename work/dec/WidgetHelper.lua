-- Widget辅助构造
--looming
--
WidgetHelper = {}
require("EquipmentShowUIPanel")



--首页npc
function WidgetHelper.CreateNpc()
    local p_name = "NpcUI"
    local panel = Panel:New()
    local msgId = math.random(100)
	local show_npc = true
	panel.show_npc = show_npc
	local condition = 0
    panel:InitPanel(p_name)
	
    DataManager.loadSecretary(1)
	--NPC 睁眼闭眼动画
	function startNpcEyesAction()
		local animSprite 	--动画播放器
		local action 		--用来播放的动画
		--每次开始之前先关闭动画
		if animSprite ~= nil and action ~= nil then
			animSprite:stopAction(action)
			animSprite:setVisible(false)
			animSprite = nil
			action = nil
		end
		--创建动画
		actionArr = CCArray:create()
		actionArr:addObject(CCFadeIn:create(0.08))		--进行第一次眨眼
		actionArr:addObject(CCFadeOut:create(0.08))
		actionArr:addObject(CCDelayTime:create(2)) 		--第二次眨眼之前的间隔
		actionArr:addObject(CCFadeIn:create(0.08))		--第二次眨眼
		actionArr:addObject(CCFadeOut:create(0.08))	
		actionArr:addObject(CCDelayTime:create(0.03)) 	--第三次眨眼之前的间隔
		actionArr:addObject(CCFadeIn:create(0.08))		--第三次眨眼
		actionArr:addObject(CCFadeOut:create(0.08))	
		actionArr:addObject(CCDelayTime:create(3)) 		--距离下一轮的眨眼间隔
		action = CCRepeatForever:create(CCSequence:create(actionArr))
		--定义播放位置并播放动画
		panel.npc_close_eye_img:runAction(action)
	end

    --显示下一条npc对话信息
    local function nextMsg()
        panel.txt_msg:setString(DataManager.getSecretaryRandomContent(msgId) or "")
        msgId = msgId + 1
    end
	
	local function ChangeCenter(targetPanelName)
        require("AnalyticsUmeng")
        UmengLogEventLua(TAG_LOG_EVENT_ID_KV,targetPanelName or "Barrack")
        BtnSoundEffect()
		
        if targetPanelName then
            LayerManager.jump("HomePanel",targetPanelName,para)
        end
	end
	
	function panel.NpcOntouch(e,x,y)
		if panel.show_npc then
			if isClickSprite(panel.npc_bg,x,y) then
				if condition == 0 then
					nextMsg()
				elseif condition == 1 then
					ChangeCenter("CampaignUIPanel")
				elseif condition == 2 then
					ChangeCenter("TaskPanel")
				elseif condition == 3 then
					ChangeCenter("TavernPanel")
				elseif condition == 4 then
					ChangeCenter("TavernPanel")
				end
            end
		else
			return false
		end		
    end
	
	 --刷新界面
    function refresh(key)
		local key_words
		if key == 1 then
			key_words = "体力满"
		elseif key == 2 then
			key_words = "有已完成任务"
		elseif key == 3 then
			key_words = "武将背包已满"
		elseif key == 4 then
			key_words = "装备背包已满"
		end
		local contentArr = DataManager.getSecretaryConditionContent(key_words)
		if not contentArr then
			return
		end
		panel.txt_msg:setString(contentArr and contentArr.content or "")
		panel.next_jump:setVisible(true)
		panel.next_jump_bg:setVisible(true)
		local sprite = nil				
			
		if contentArr.condition == "体力满" then
			sprite = CreateCCSprite("npc/gotofight_img.png")
			condition = 1
		elseif contentArr.condition == "有已完成任务" then
			sprite = CreateCCSprite("npc/gettask_img.png")
			condition = 2
		elseif contentArr.condition == "武将背包已满" then
			sprite = CreateCCSprite("npc/gototevern_img.png")
			condition = 3
		elseif contentArr.condition == "装备背包已满" then
			sprite = CreateCCSprite("npc/gototevern_img.png")
			condition = 1
		end
		panel.next_jump:setTexture(sprite:getTexture())
		panel.next_cur:setVisible(false)
		panel.next_btn:setVisible(false)	
	end
	
	function panel.condition_refresh()
		if DataManager.getUserInfo().power >= 100 then
			refresh(1)
		elseif DataManager.isHaveNewTask() then
			refresh(2)
		elseif DataManager.isReachHeroBagLimit() then
			refresh(3)
		elseif DataManager.isReachEquipBagLimit() then
			refresh(4)
		end
	end

	function panel.setNpcShow(show)
		panel.show_npc = show
	end
		
	function showNPC() 
		startNpcEyesAction()
		panel.next_jump:setVisible(false)
		panel.next_jump_bg:setVisible(false)
		panel.txt_msg:setAnchorPoint(ccp(0,1))
		--npc名字
		local npcName = DataManager.getSecretaryName()
		if npcName then npcName = npcName..":" end
		panel.txt_name:setString(npcName or "npc:")
		
		--更换npc形象
		local npcSprite = CreateCCSprite(DataManager.getSecretaryImg())
		panel.layer:addChild(npcSprite)
		npcSprite:setPosition(panel.npc_img:getPosition())
		panel.npc_img:setVisible(false)
		
		local moveDown = CCMoveBy:create(0.16,ccp(0,-6))
		local moveUp = CCMoveBy:create(0.08,ccp(0,6))
		panel.next_cur:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(moveDown,moveUp)))

		nextMsg()
		panel.condition_refresh()
	end
   
	showNPC()
	panel.layer:registerScriptTouchHandler(panel.NpcOntouch)
	
    return panel
end

--首页信息查看
function WidgetHelper.CreateWidgetHeroInfo(heroBean,selectIndex,isOpen)
    local p_name = "WidgetHeroInfoUI"
    local panel = Panel:New()
    panel:InitPanel(p_name)
	
    local function onCardClickCallback()        
        if heroBean then
    		local tmpHeroInfo = HeroInfoPanel:New()
            local para = {}
            para.heroBean = heroBean
            para.onlyShowCloseButton = false
            para.showChange = true
        	local tmppanel = tmpHeroInfo:Create(para)
    		tmpHeroInfo:Show()
    		panel.layer:addChild(tmppanel.layer)	
    	else
            UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"selecthero_btn_btn") --umeng 阵容武将
            LayerManager.jump("HomePanel","ReplaceHeroUIPanel")
    	end	  
    end
    
	local function WidgetHeroInfoOntouch(e,x,y)
        return true
    end
	
	local function EquipmentShow()
		local equipment = EquipmentShowUIPanel:New()
		local equPanel = equipment:Create(heroBean)
		panel.layer:addChild(equPanel.layer,1)
	end
	
    panel.level_info_value:setString(heroBean and heroBean.level_info or 0)
    panel.blood_value:setString(heroBean and heroBean.life or 0)
    panel.atk_value:setString(heroBean and heroBean.physicalAttack or 0)
    panel.def_value:setString(heroBean and heroBean.physicalDefense or 0)
    panel.hero_exp_info:setString(heroBean and heroBean.exp_info or 0)
    panel.hero_pic_bg_btn.item:registerScriptTapHandler(onCardClickCallback)
    panel["hero_exp_progress_frontground"]:setPercentage(heroBean and heroBean.exp_percentage or 0)
	panel.equ_atk_value:setVisible(false)
	panel.equ_def_value:setVisible(false)
	panel.equ_blood_value:setVisible(false)  
    if heroBean then
        tmpCard = HeroCard:New()	--取卡牌
        tmpCard:Init(heroBean)
    	tmpCard.card:setPosition(panel.hero_pic_bg:getPosition())
    	panel.layer:addChild(tmpCard.card)
        panel.hero_pic_bg:setOpacity(0)
        panel.hero_pic_bg_btn:setOpacity(0)

        --显示武将穿戴的装备
        local eqsDic = DataManager.getEquipmentDicById(heroBean.userHeroId) or {}
        function showEquipment(etype)
            local para = {}
            para.type = etype
            para.heroId = heroBean.userHeroId

            if eqsDic[etype] then
				if etype == 1 then
					panel.atk_value:setString(heroBean and heroBean.physicalAttack - eqsDic[etype].physicalAttack or 0)
					panel.equ_atk_value:setString(eqsDic[etype] and "+"..eqsDic[etype].physicalAttack or "+0")
					panel.equ_atk_value:setVisible(true)
				elseif etype == 2 then
					panel.def_value:setString(heroBean and heroBean.physicalDefense - eqsDic[etype].physicalDefense or 0)
					panel.equ_def_value:setString(eqsDic[etype] and "+"..eqsDic[etype].physicalDefense or "+0")
					panel.equ_def_value:setVisible(true)
				elseif etype == 3 then
					panel.blood_value:setString(heroBean and heroBean.life - eqsDic[etype].life or 0)
					panel.equ_blood_value:setString(eqsDic[etype] and "+"..eqsDic[etype].life or "+0")
					panel.equ_blood_value:setVisible(true)
				end
				--[[
                local eqIcon =  GetEquipmentHead(eqsDic[etype])
        		panel.layer:addChild(eqIcon)
        		eqIcon:setPosition(panel["eq_icon_"..etype]:getPosition())
                eqIcon:setScale(0.77)]]
            end

            panel["eq_icon_"..etype.."_btn"].item:registerScriptTapHandler(function()
				if etype == 1 then
					EquipmentShow()
				elseif etype == 2 then
					require("SkillUIPanel")
					LayerManager.jump("HomePanel","SkillUIPanel",selectIndex)
				elseif etype == 3 then
					Tips("暂未开放")
				end
                --UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"small_card_"..etype.."_btn") -- umeng 阵容武器 阵容防具 阵容马匹
                --LayerManager.jump("HomePanel","ReplaceWeaponUIPanel", para)
				end)
        end
        
        --装备类型，1:武器，2:防具, 3:坐骑
        showEquipment(1)
        showEquipment(2)
        showEquipment(3)
    end
	
	if isOpen == true then --返回再弹出
		EquipmentShow()
	end
	
	WidgetHelper.createRotateFadeForever(panel.layer,129,292,'common/change_hero.png')
    panel.layer:registerScriptTouchHandler(WidgetHeroInfoOntouch)
    return panel
end

--是否显示可更换标记
function WidgetHelper.createRotateFadeForever(container_layer,x,y,pic)
	local rotate_btn = CreateCCSprite(pic)
	rotate_btn:setPosition(x,y)
	local scaleAction = ActionHelper.createFadeInFadeOutForever()
	rotate_btn:runAction(scaleAction)
	container_layer:addChild(rotate_btn)
	return rotate_btn
end

--是否显示VIP标记
function WidgetHelper.createVipLevelForever(vipLevel)
	local sprite
	if vipLevel > 0 then
		if vipLevel <= 12 then
			sprite = CreateCCSprite("toprank/v"..vipLevel..".png") 
		else
			sprite = CreateCCSprite("toprank/v12.png") 
		end
	end
	local light_img = CreateCCSprite("1.user_info/bling_img.png")
	local sprite_c = sprite:getContentSize()
	local action_bling = ActionHelper.createBlingRotateForever()
	light_img:setPosition(sprite_c.width/2-8,sprite_c.height/2+12)
    light_img:runAction(action_bling)
	sprite:addChild(light_img)
	sprite.light = light_img
	sprite.action = action_bling
	
	return sprite
end 



--帮助文档 wolfer
--id 需要弹出的内容ID
--x 按钮的X
--y 按钮的Y
function WidgetHelper.createRaiders(id,x,y)
	local x = x or 55
	local y = y or 148
	
	--帮助回调
	local function help_btnCallBack()
		BtnSoundEffect()
		require("RaidersDetailUIPanel")
		local rf = RaidersDetailUIPanel:New()		
        local para={id=id}	
		local tempPanel=rf:Create(para)
        LayerManager.getMainScene():addChild(tempPanel,1000)  
		rf:Show()
		LayerManager.setWiderLayer(rf)
	end

	local help_btn = createMenuItem("6.3equiment/help_nor_img.png","6.3equiment/help_press_img.png",x,y,help_btnCallBack)

	return help_btn
end