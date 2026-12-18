-- 新功能弹窗逻辑文件
--
--
NewPerformPopUIPanel = {
panel = nil,
}

function NewPerformPopUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function NewPerformPopUIPanel:Create(para)
   	local p_name = "NewPerformPopUI"
		self.panel = Panel:New()
		self.panel:InitPanel(p_name)
	local function NewPerformPopUIPanel_getCurType()
		local lock_data = DataManager.getBattleCardLevel(3)
		local cur_Perform = getCurPerform()
		-- if cur_Perform == Config.upgrade_min_level then
			-- _type = 1
		-- else
		if cur_Perform == Config.elite_min_level then
			_type = 2
		elseif cur_Perform == Config.activity_min_level then
			_type = 3
		elseif cur_Perform == Config.sweep_min_level then
			_type = 4
		elseif cur_Perform == Config.pk_min_level then
			_type = 5
		-- elseif cur_Perform == lock_data.level then
		-- 	_type = 6
		elseif cur_Perform == Config.freeHeroRec_level then
			_type = 7
		elseif cur_Perform == Config.openSkill_level then
			_type = 8
		elseif cur_Perform == Config.Faction_level then
			_type = 9			
		end
		return _type
	end
	
    local goto_type = NewPerformPopUIPanel_getCurType()
	cclog("para.gamePanel"..para.panelName)
	local targetPanelName =para.panelName
	local goto_targetPanelName
	
	local function ChangeCenter(_targetPanelName)   
		if targetPanelName == "CampaignDuplicateUIPanel" and (_targetPanelName == "CampaignUIPanel" or _targetPanelName == "CampaignEliteUIPanel" or _targetPanelName == "CampaignActivityUIPanel") then
			if targetPanelName ~= _targetPanelName then
				LayerManager.back(targetPanelName,_targetPanelName)		
			end
		else
			if _targetPanelName == "TavernPanel" then
				LayerManager.jump(targetPanelName,"TavernPanel")
			else
				LayerManager.jump(targetPanelName,_targetPanelName)
			end
		end
    end	
	
	-- if goto_type == 1 then 
		-- goto_targetPanelName = "HeroUpgradePanel"
		-- self.panel.txt_msg_1:setString("主公您的等级达到"..Config.upgrade_min_level.."级！")
		-- self.panel.txt_msg_2:setString("新功能武将进阶开启！")
	-- else
	if goto_type == 2 then
		goto_targetPanelName = "CampaignEliteUIPanel"
		self.panel.txt_msg_1:setString("主公您的等级达到"..Config.elite_min_level.."级！")
		self.panel.txt_msg_2:setString("主公，剧情关卡已经开启")
		ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step6)
	elseif goto_type == 3 then
		goto_targetPanelName = "CampaignActivityUIPanel"
		self.panel.txt_msg_1:setString("主公您的等级达到"..Config.activity_min_level.."级！")
		self.panel.txt_msg_2:setString("新功能活动副本开启！")
	elseif goto_type == 4 then
		goto_targetPanelName = "CampaignUIPanel"
		self.panel.txt_msg_1:setString("主公您的等级达到"..Config.sweep_min_level.."级！")
		self.panel.txt_msg_2:setString("新功能扫荡副本开启！")
	elseif goto_type == 5 then
		goto_targetPanelName = "PkUIPanel"
		self.panel.txt_msg_1:setString("主公您的等级达到"..Config.pk_min_level.."级！")
		self.panel.txt_msg_2:setString("我们的实力已经可以参与争霸了！")
	-- elseif goto_type == 6 then
	-- 	local lock_data = DataManager.getBattleCardLevel(3)
	-- 	goto_targetPanelName = "TaskPanel"
	-- 	self.panel.txt_msg_1:setString("华雄仰慕主公，希望成为合伙人")
	-- 	self.panel.txt_msg_2:setString("")
		--self.panel.txt_msg_1:setString("主公您的等级达到"..lock_data.level.."级！")
		--self.panel.txt_msg_2:setString("华雄仰慕主公，希望成为合伙人")
	elseif goto_type == 7 then
		goto_targetPanelName = "TavernPanel"
		self.panel.txt_msg_1:setString("主公您的等级达到"..Config.freeHeroRec_level.."级！")
		self.panel.txt_msg_2:setString("可以有机会免费招募武将了！")
	elseif goto_type == 8 then
		goto_targetPanelName = "SkillUIPanel"
		self.panel.txt_msg_1:setString("主公您的等级达到"..Config.openSkill_level.."级！")
		self.panel.txt_msg_2:setString("可以让满30级的合伙人学习技能啦！")	
	elseif goto_type == 9 then
		goto_targetPanelName = "FactionUIPanel"
		self.panel.txt_msg_1:setString("主公您的等级达到"..Config.Faction_level.."级！")
		self.panel.txt_msg_2:setString("可以加入帮会啦！")
	end

	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
    self.panel.button_txt_close_btn.item:registerScriptTapHandler(function() self:Release() BtnSoundEffect() end)
    self.panel.button_txt_goto_btn.item:registerScriptTapHandler(function() self:Release() ChangeCenter(goto_targetPanelName) BtnSoundEffect() end)
	
	function NewPerformPopUIPanel_Ontouch(e,x,y) cclog("NewPerformPopUIPanel_Ontouch touch",e,x,y)
		return true
	end

    return self.panel
end

--退出
function NewPerformPopUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function NewPerformPopUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function NewPerformPopUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(NewPerformPopUIPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end