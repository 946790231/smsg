--武将魔化
--wurui
--

HeroGhostPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
sameNum,
}


function HeroGhostPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroGhostPanel:Create(para)
	local p_name = "HeroGhostUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    
	local tmpCard
	
	-- 文字渐变
	-- local function flushTxt()
		    -- 出现后消失
		-- local fadein_t = 0.8
		-- local delay_t = 0.1
		-- local fadeout_t = 0.8
		-- local fadein = CCFadeIn:create(fadein_t)
		-- local delay = CCDelayTime:create(delay_t)
		-- local fadeout = CCFadeOut:create(fadeout_t)
		-- local arr = CCArray:create()
		-- arr:addObject(fadein)
		-- arr:addObject(delay)
		-- arr:addObject(fadeout)
		-- local sq = CCSequence:create(arr)
		-- ActionCallback(self.panel.task_panel2,sq,{
			-- time = fadein_t+delay_t+fadeout_t,
			-- onComplete=function()
				-- flushTxt()
			-- end
		-- })
	-- end
	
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
			
			--读取转生数据
			local reData=DataManager.getRegenerateFilterByUserHeroId(self.userHeroIdToDel.systemHeroId)
			if reData then
			self.sameNum=reData.heroNum
			--当前转生丹数量
			local pillNum=DataManager.getToolById(Constant.tool_id_ghost).toolNum or 0
			--当前契约数量
			local contractNum=DataManager.getToolById(Constant.tool_id_ghost_fragment).toolNum or 0
			--相同武将数量
			local sameNum=#DataManager.getGhostSameHeros(self.userHeroIdToDel)
			--等级
			self.panel.txt_hero_lv:setString(self.userHeroIdToDel.level.."/"..(100))
			--转生丹
			self.panel.txt_goods_num:setString(pillNum.."/"..(reData.pillNum))
			--契约
			self.panel.txt_contractNum:setString(contractNum.."/"..(reData.contractNum))
			--相同武将数量
			self.panel.txt_same_heros:setString(sameNum.."/"..(reData.heroNum))
			else
			Tips("读取转生数据错误！")
			end

		end
		WidgetHelper.createRotateFadeForever(self.panel.layer,240,390,'common/change_hero.png')
		
		
	else
		-- flushTxt()
	end		
	

	--契约按钮绑定
	self.panel.button_select_btn.item:registerScriptTapHandler(function() LayerManager.jump("HeroGhostPanel","HeroGhostPreviewPanel",{userHeroId = para.userHeroId}) end)
	--相同武将
	self.panel.button_same_select_btn.item:registerScriptTapHandler(function() LayerManager.jump("HeroGhostPanel","SelectGhostMaterialPanel",{userHeroId = para.userHeroId,sameNum=self.sameNum}) end)
	
	-- self.panel.back_btn_btn.item:registerScriptTapHandler(function() LayerManager.back("HeroGhostPanel","SelectGhostHeroUIPanel") end)

	self.panel.button_heroCardBox_btn.item:registerScriptTapHandler(function() LayerManager.back("HeroGhostPanel","SelectGhostHeroUIPanel")  end)
	

    return self.panel
end

--退出
function HeroGhostPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroGhostPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
	end	
end

--显示
function HeroGhostPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
