--武将升级逻辑
--wurui
--

HeroUpdatePanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
}


function HeroUpdatePanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroUpdatePanel:Create(para)
	local p_name = "HeroUpdateUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	 
	local tmpCard
	
	--文字渐变
	local function flushTxt()
		    --出现后消失
		local fadein_t = 0.8
		local delay_t = 0.1
		local fadeout_t = 0.8
		local fadein = CCFadeIn:create(fadein_t)
		local delay = CCDelayTime:create(delay_t)
		local fadeout = CCFadeOut:create(fadeout_t)
		local arr = CCArray:create()
		arr:addObject(fadein)
		arr:addObject(delay)
		arr:addObject(fadeout)
		local sq = CCSequence:create(arr)
		ActionCallback(self.panel.task_panel2,sq,{
			time = fadein_t+delay_t+fadeout_t,
			onComplete=function()
				flushTxt()
			end
		})
	end
	
	if para and para.userHeroId then
		self.userHeroId = para.userHeroId
		self.userHeroIdToDel = DataManager.getHeroById(self.userHeroId)
		
		require("CardManager")
		--取武将卡牌
		if self.userHeroIdToDel then
			tmpCard = HeroCard:New()
			tmpCard:Init(self.userHeroIdToDel)
			tmpCard.card:setPosition(self.panel.button_heroCardBox_btn:getPosition())
			self.panel.layer:addChild(tmpCard.card)
            self.panel.button_heroCardBox_btn:setOpacity(0)
		end
	else
		flushTxt()
	end		
	
	-- if  self.userHeroIdToDel.level ~= self.userHeroIdToDel.maxLevel or (para.from~="HeroUpdatePerviewUIPanel" or para.from~="SelectMergeHeroPanel") then
		-- self.panel.button_upgradePro:setVisible(false)
		-- self.panel.button_upgradePro_btn:setVisible(false)
		-- self.panel.continue_txt:setVisible(false)
		-- self.panel.continue_txt_btn:setVisible(false)
	-- else
		-- self.panel.button_select_hero_to_eat:setVisible(false)
		-- self.panel.button_select_hero_to_eat_btn:setVisible(false)
	-- end
	-- para.from=="SelectMergeHeroPanel" or 
	if self.userHeroIdToDel then
	if para.from=="HeroInfoPanel" or self.userHeroIdToDel.level~=self.userHeroIdToDel.maxLevel then
		self.panel.button_upgradePro:setVisible(false)
		self.panel.button_upgradePro_btn:setVisible(false)
		self.panel.continue_txt:setVisible(false)
		self.panel.continue_txt_btn:setVisible(false)
	else
		self.panel.button_select_hero_to_eat:setVisible(false)
		self.panel.button_select_hero_to_eat_btn:setVisible(false)
	end
	
	if self.userHeroIdToDel.level==self.userHeroIdToDel.maxLevel then
		self.panel.continue_txt_btn.item:setEnabled(false)
		self.panel.continue_txt_btn.item:setVisible(false)
		self.panel.continue_txt:setVisible(false)
		self.panel.button_upgradePro:setPositionX(240)
		self.panel.button_upgradePro_btn:setPositionX(240)
	end
	
	--红色武将100级提示消息
	if self.userHeroIdToDel.level==self.userHeroIdToDel.maxLevel and self.userHeroIdToDel.color>=5 then
		self.panel.button_upgradePro:setVisible(false)
		self.panel.button_upgradePro_btn:setVisible(false)
		self.panel.continue_txt:setVisible(false)
		self.panel.continue_txt_btn:setVisible(false)
		self.panel.button_select_hero_to_eat:setVisible(false)
		self.panel.button_select_hero_to_eat_btn:setVisible(false)
		self.panel.tip_bg:setVisible(true)
		if self.userHeroIdToDel.heroStar==5 and self.userHeroIdToDel.color==5 then
			self.panel.tip_ghost_hero:setVisible(true)
		else
			self.panel.tip_hero:setVisible(true)
		end
		
		
	end
	
	WidgetHelper.createRotateFadeForever(self.panel.layer,240,340,'common/change_hero.png')	
	else
		self.panel.button_upgradePro:setVisible(false)
		self.panel.button_upgradePro_btn:setVisible(false)
		self.panel.continue_txt:setVisible(false)
		self.panel.continue_txt_btn:setVisible(false)
	end
	
	function HeroUpdatePanel_jumpToSelectEngulfHeroPanel()
        if not self.userHeroId then
            Tips("请先选择要升级的武将！")
        else
            LayerManager.jump("HeroUpdatePanel","SelectEngulfHeroPanel",{userHeroId = self.userHeroId})
        end
    end
	

	--按钮绑定
	self.panel.button_heroCardBox_btn.item:registerScriptTapHandler(function() LayerManager.jump("HeroUpdatePanel","SelectUpdateHeroUIPanel",{userHeroId = self.userHeroId}) end)
	self.panel.button_select_hero_to_eat_btn.item:registerScriptTapHandler(HeroUpdatePanel_jumpToSelectEngulfHeroPanel)
	self.panel.button_upgradePro_btn.item:registerScriptTapHandler(function() LayerManager.jump("HeroUpdatePanel","SelectMergeHeroPanel",{userHeroId = self.userHeroId,isHeroUpdateUI=true}) end)
	
	self.panel.continue_txt_btn.item:registerScriptTapHandler(HeroUpdatePanel_jumpToSelectEngulfHeroPanel)
	
	
	--注册帮助监听
	--帮助
	local help_btn =  WidgetHelper.createRaiders(2)
	self.panel.layer:addChild(help_btn)

	
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step17)

    return self.panel
end

--退出
function HeroUpdatePanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroUpdatePanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
	end	
end

--显示
function HeroUpdatePanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
