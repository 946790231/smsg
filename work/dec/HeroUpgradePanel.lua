--武将进阶逻辑
--wurui
--

HeroUpgradePanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--作为材料的武将id
}

function HeroUpgradePanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroUpgradePanel:Create(para)
	local p_name = "HeroUpgradeUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel
	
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
		ActionCallback(self.panel.pic_heroCard,sq,{
			time = fadein_t+delay_t+fadeout_t,
			onComplete=function()
				flushTxt()
			end
		})
	end
	
	if para then
		local heroBean = DataManager.getHeroById(self.userHeroId)
		
		if heroBean then 
			tmpCard = HeroCard:New()
			tmpCard:Init(heroBean)
			tmpCard.card:setPosition(self.panel.button_heroCardBox_btn:getPosition())
			self.panel.layer:addChild(tmpCard.card)	
            self.panel.button_heroCardBox_btn:setOpacity(0)
		end
		
	else
		flushTxt()
	end	


    function jumpSelectUpgradeHeroUIPanel()
        LayerManager.jump("HeroUpgradePanel","SelectUpgradeHeroUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
    end

    function jumpSelectMergeHeroPanel()
    	if self.userHeroId then
            LayerManager.jump("HeroUpgradePanel","SelectMergeHeroPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
    	else	
    		Tips("进阶失败，进阶武将不存在")
    	end	
    end
    
	WidgetHelper.createRotateFadeForever(self.panel.layer,240,340,'common/change_hero.png')	
	
    self.panel.button_upgradePro_btn.item:registerScriptTapHandler(function() jumpSelectMergeHeroPanel() BtnSoundEffect() end)
    self.panel.button_heroCardBox_btn.item:registerScriptTapHandler(function() jumpSelectUpgradeHeroUIPanel() BtnSoundEffect() end)  
	

    
    --注册帮助监听
	
	--帮助
	local help_btn =  WidgetHelper.createRaiders(3)
	self.panel.layer:addChild(help_btn)
	
    return self.panel
end

--退出
function HeroUpgradePanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroUpgradePanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
	end	
end

--显示
function HeroUpgradePanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
