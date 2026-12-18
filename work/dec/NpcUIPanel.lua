--小秘书弹出框
NpcUIPanel_isShowing = false
NpcUIPanel = {
panel = nil,
}

function NpcUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function NpcUIPanel:Create(para)
	local p_name = "NpcUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local panel = self.panel

    local msgId = math.random(100)
	local show_npc = true
	self.show_npc = show_npc
	local condition = 0
	
    DataManager.loadSecretary(1)
	--NPC 睁眼闭眼动画
	--[[function startNpcEyesAction()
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
	end-]]

    --显示下一条npc对话信息
    local function nextMsg()
        panel.txt_msg:setString(DataManager.getSecretaryRandomContent(msgId) or "")
        msgId = msgId + 1
    end
	
	local function ChangeCenter(targetPanelName)
        require("AnalyticsUmeng")
        UmengLogEventLua(TAG_LOG_EVENT_ID_KV,targetPanelName or "Barrack")
        self:Hide() 
		self:Release() 
		BtnSoundEffect()
		
        if targetPanelName then
            LayerManager.jump("HomePanel",targetPanelName,para)
        end
	end
	
	function NpcOntouch(e,x,y)
		if e == "began" then
           if not isClickSprite(panel.npc_bg,x,y) then
				return true
		   end
        elseif e=="moved" then
			
        else 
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
		end	
		return true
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
			condition = 3
		end
		panel.next_jump:setTexture(sprite:getTexture())
		panel.next_cur:setVisible(false)
		panel.next_btn:setVisible(false)	
	end
	
	function panel.condition_refresh()
		local maxHp = DataManager.getPowerLimitByLevel(DataManager.getVipLevel())
		if DataManager.getUserInfo().power >= maxHp then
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
   
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
   
	showNPC()
	panel.close_btn_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
	panel.layer:registerScriptTouchHandler(NpcOntouch,false,-128,true)
	panel.layer:setTouchEnabled(true)
	
    return panel
end

--退出
function NpcUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function NpcUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function NpcUIPanel:Show()
    NpcUIPanel_isShowing= true
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end