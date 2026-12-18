--阵容逻辑
--wurui
--

ShowBattleArrayUIPanel = {
panel = nil,
eplist_1 = nil,
eplist_2 = nil,
eplist_3 = nil,
eplist_4 = nil,
select_img = nil,
heroList,
nickname,
mSelectedFrameSprite = nil,
}



function ShowBattleArrayUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function ShowBattleArrayUIPanel:Create(para)
	local j=1
	local p_name = "ShowBattleArrayUI"
	local ShowBattleArrayUIPanel_Card
    
    
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
    local layer = panel.layer
    
    local tmpLayer = createTranslucentLayer()
	layer:addChild(tmpLayer,-1)
    
    self.heroList = para.heroList
    self.nickname = para.nickname
    
    
    panel.player_id_value:setString(para.playerId)
    panel.nickname_txt:setString(para.nickname)
    
    local data = para.heroList
	
    for i=1,6 do 
        if data[i] then
    		local hero = GetHeroHead(data[i])
    		hero:setScale(0.85)
    		panel.layer:addChild(hero)
    		hero:setPosition(panel["head_bg"..i]:getPosition())
            
            panel["head_bg"..i.."_btn"].item:registerScriptTapHandler(function() ShowBattleArrayUIPanel_ItemCall(i) end)
        else
            panel["head_bg"..i]:setVisible(false)
            panel["head_bg"..i.."_btn"]:setVisible(false)
        end
    end
    
    
	
	--列表绑定回调
	function ShowBattleArrayUIPanel_ItemCall(pos)	
		BtnSoundEffect()
        local heroBean = data[pos]
        if not self.mSelectedFrameSprite then
    		self.mSelectedFrameSprite = CreateCCSprite("1.home/head_img_clicked.png")
    		panel.layer:addChild(self.mSelectedFrameSprite,10)
        end

		--先清空数据
		if ShowBattleArrayUIPanel_Card then			
			ShowBattleArrayUIPanel_Card.card:removeFromParentAndCleanup(true)
			ShowBattleArrayUIPanel_Card = nil	
		end
        
        local herobg = panel["head_bg"..pos]
        local x,y = herobg:getPosition()
        self.mSelectedFrameSprite:setPosition(x,y+1)
        self.mSelectedFrameSprite:setVisible(true)
        panel.layer:reorderChild(self.mSelectedFrameSprite,3)
				

		local tmpComSkill = DataManager.getHeroCombinationSkillList(heroBean.heroId) or {}

		panel.jineng_1:setString(tmpComSkill[1] and tmpComSkill[1].skillName and tmpComSkill[1].skillName or "")
		panel.jineng_2:setString(tmpComSkill[2] and tmpComSkill[2].skillName and tmpComSkill[2].skillName or "")
		panel.jineng_3:setString(tmpComSkill[3] and tmpComSkill[3].skillName and tmpComSkill[3].skillName or "")
		panel.jineng_4:setString(tmpComSkill[4] and tmpComSkill[4].skillName and tmpComSkill[4].skillName or "")
		panel.jineng_5:setString(tmpComSkill[5] and tmpComSkill[5].skillName and tmpComSkill[5].skillName or "")
		
		ShowBattleArrayUIPanel_Card = HeroCard:New()
		ShowBattleArrayUIPanel_Card:Init(heroBean)
		ShowBattleArrayUIPanel_Card.card:setPosition(panel["hero_card_bg"]:getPosition())
		panel.layer:addChild(ShowBattleArrayUIPanel_Card.card)
        panel["hero_card_bg"]:setOpacity(0)
        
		panel.level_value:setString(heroBean.level_info)
		panel.blood_value:setString(heroBean.life)			
		panel.fight_value:setString(heroBean.physicalAttack)
		panel.attect_value:setString(heroBean.physicalDefense)
	end

	
	--触摸回调
	function ShowBattleArrayUIPanel_Ontouch(e,x,y)
		return true
	end
	
    
    local function PkResultFailedUIPanel_Callback_on_button_sure_clicked()
       BtnSoundEffect() 
       self:Hide()
       self:Release()
    end

    panel.button_txt_sure_btn.item:registerScriptTapHandler(PkResultFailedUIPanel_Callback_on_button_sure_clicked)
    panel.button_txt_sure_btn:setHandlerPriority(-128)
	
	ShowBattleArrayUIPanel_ItemCall(1)
	
    return panel	
end



--退出
function ShowBattleArrayUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ShowBattleArrayUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ShowBattleArrayUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(ShowBattleArrayUIPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end
