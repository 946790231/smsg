ArtifactForgingUIPanel = {
	panel,
	_type = 1,
	equipment_info = {},
	hero_info = {},
}

function ArtifactForgingUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ArtifactForgingUIPanel:Create(para)
    local p_name = "ArtifactForgingUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local tmpCard
    local forgeData
    local paraData = {}
    local equi_name = ''
    paraData.tp = self._type --武器
    paraData.uhid = para.uhid
    if not para then cclog("function ArtifactForgingUIPanel:Create() has not para") return end
    self.hero_info = DataManager.getHeroById(paraData.uhid)
    self.equipment_info = DataManager.getEquipmentByTypeAndHero(self._type,self.hero_info)
    equi_name = self.equipment_info.equipName
    require("CardManager")
	tmpCard = EquipmentCard:New()
	tmpCard:Init(self.equipment_info)
	tmpCard.card:setPosition(self.panel.title_bg_left:getPosition())
	self.panel.layer:addChild(tmpCard.card)
	self.tmpCard = tmpCard.card



	function ArtifactForgingUIPanel_playAction()
		self.privewCard:removeFromParentAndCleanup(true)
		self.tmpCard:removeFromParentAndCleanup(true)
		 --加黑色半透明层
		local tmpLayer = createTranslucentLayerByValue(200)
		self.panel.layer:addChild(tmpLayer)

		tmpLayer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
		tmpLayer:setTouchEnabled(true)

		local heroInfo = DataManager.getHeroById(paraData.uhid)
		local equipmentInfo = DataManager.getEquipmentListByType(self._type,self.hero_info)
		local sprite=CreateCCSprite(ResourcesManager.getTool(self.equipment_info.equipId))
		sprite:setPosition(self.panel.title_bg_left:getPosition())
		-- self.panel.layer:addChild(sprite)
		local arr=CCArray:create()
		arr:addObject(CCEaseSineIn:create(CCOrbitCamera:create(1,1,0,0,1200,0,0)))
		arr:addObject(CCCallFunc:create(function()
			sprite:removeFromParentAndCleanup(true)
			local spritePre=CreateCCSprite(ResourcesManager.getTool(self.equipment_info.equipId))
			spritePre:setPosition(self.panel.title_bg_left:getPosition())
			self.panel.layer:addChild(spritePre)
			spritePre:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(2),
			CCCallFunc:create(
			function()
				--锻造成功
				LayerManager.jump("ArtifactForgingUIPanel","ZhuLingUIPanel",{ueid = self.equipment_info.userEquipID})
				-- spritePre:removeFromParentAndCleanup(true)
				-- tmpLayer:removeFromParentAndCleanup(true)
				-- local tmpCard = HeroCard:New()
				-- tmpCard:Init(self.perHeroBean)
				-- self.panel.layer:addChild(tmpCard.card)
				-- tmpCard.card:setPosition(self.panel.title_bg_left:getPosition())
				-- self.tmpCard = tmpCard.card
			end
			)))
			local outSprite,outAction=ActionHelper.createFrameAnim("hero_ghost_out")
			outSprite:setPosition(self.panel.title_bg_left:getPosition())
			self.panel.layer:addChild(outSprite)
			outSprite:runAction(CCSequence:createWithTwoActions(outAction,
			CCCallFunc:create(
			function()
				outSprite:removeFromParentAndCleanup(true)
			end
			)))
		end))
		self.panel.layer:addChild(sprite)
		sprite:runAction(CCSequence:create(arr))
		local inSprite,inAction=ActionHelper.createFrameAnim("hero_ghost_in")
		inSprite:setPosition(ccp(240,400))
		self.panel.layer:addChild(inSprite)
		inSprite:runAction(inAction)
	end

	 --打造
    function ArtifactForgingUIPanel_forge()
    	self:showWaiting()
    	NetReq.Deify_forge(paraData)
    end

    local white = ccc3(255,255,255)
    local green = ccc3(0,255,0)
    --打造预览
    function ArtifactForgingUIPanel_forgePreCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
	    	forgeData = msgObj.dt
	    	equi_name = msgObj.dt.nen or equi_name
	    	--需要条件
	    	self.panel.need_term_txt1:setString("装备140级"..equi_name.."："..forgeData.ina.."/1") --需要武器
	    	self.panel.need_term_txt2:setString(forgeData.ann.."："..forgeData.an.."/"..forgeData.han) --拥有灵气
	    	self.panel.need_term_txt3:setString("银币："..forgeData.cop.."/"..forgeData.hcop)--拥有银币
	    	self.panel.duanzao_btn_btn.item:registerScriptTapHandler(function() ArtifactForgingUIPanel_forge() end)
	    	if forgeData.ina > 0 then
	    		self.panel.need_term_txt1:setColor(green)
	    	else
	    		self.panel.need_term_txt1:setColor(white)
	    	end
	    	if forgeData.an >= forgeData.han then
	    		self.panel.need_term_txt2:setColor(green)
	    	else
	    		self.panel.need_term_txt2:setColor(white)
	    	end
	    	if forgeData.cop >= forgeData.hcop then
	    		self.panel.need_term_txt3:setColor(green)
	    	else
	    		self.panel.need_term_txt3:setColor(white)
	    	end


	    	local privewCardData = DataManager.getEquipmentBySystemEquipId(forgeData.did)
			local privewCard = EquipmentCard:New()
			privewCardData.equipLevel=0
			tmpCard:Init(privewCardData)
			tmpCard.card:setPosition(self.panel.title_bg_left:getPosition())
			self.panel.layer:addChild(tmpCard.card,2)
			self.privewCard = tmpCard.card
			local act_hero_per_card_1 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
			local act_hero_per_card_2 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
			local act_hero_per_card_3 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
			local act_hero_per_card_4 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
			local act_hero_per_card_5 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
			local act_hero_per_card_6 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
		    self.privewCard:runAction(act_hero_per_card_1)
		    self.privewCard.hero_name:runAction(act_hero_per_card_2)
			self.privewCard.eq:runAction(act_hero_per_card_3)
	        self.privewCard:runAction(act_hero_per_card_4)
	        self.privewCard.lv_txt:runAction(act_hero_per_card_5)
	        self.privewCard.att_bg:runAction(act_hero_per_card_6)
	    else
	    	Tips("server return error rc="..msgObj.rc)
	    end
    end

    --打造回调
    function ArtifactForgingUIPanel_forgeCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then --打造成功
    		Tips("锻造成功")
    		ArtifactForgingUIPanel_playAction()
    	elseif msgObj.rc == 2001 then
    		Tips("没有锻造需要的武器")
    	elseif msgObj.rc == 2002 then
    		Tips("银币不足")
    	elseif msgObj.rc == 2003 then
    		Tips("灵气不足")
    	else
    		Tips("server return error rc ="..msgObj.rc)
    	end
    end

    --back
    function ArtifactForgingUIPanel_back()
    	LayerManager.back("ArtifactForgingUIPanel","CampaignEliteUIPanel",para)
    end


    self:showWaiting()
    NetReq.Deify_forgePre(paraData)
    
    self.panel.button_back_btn.item:registerScriptTapHandler(function() ArtifactForgingUIPanel_back() end)
    return self.panel
end

--退出
function ArtifactForgingUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ArtifactForgingUIPanel:Hide()
	self.panel.layer:setVisible(false)
	
end

--显示
function ArtifactForgingUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function ArtifactForgingUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ArtifactForgingUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end