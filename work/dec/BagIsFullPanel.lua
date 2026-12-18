-- 充值逻辑文件
--
--
BagIsFullPanel = {
panel = nil,
}

function BagIsFullPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function BagIsFullPanel:Create(para,panelname)
   	local p_name = "BagIsFullPopUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
		
	cclog("BagIsFullPopUI  create")
	if para then 
		local hy = 358
		local sprite = CreateCCSprite("dialog/normal_title.png") 
		self.panel.title_recharge:setTexture(sprite:getTexture())
		self.panel.txt_msg:setString("将军，武将背包满了！")
		
		
		-- self.panel.merge_hero_btn:setVisible(true)
		-- self.panel.merge_hero:setVisible(true)
		-- self.panel.merge_hero_btn:setPosition(227,hy)
		-- self.panel.merge_hero:setPosition(227,hy)
		-- self.panel.sell_out_btn:setPosition(113,hy)
		-- self.panel.sell_out:setPosition(113,hy)
		-- self.panel.button_buy_bag_btn:setPosition(357,hy)
		-- self.panel.button_buy_bag:setPosition(357,hy)
		-- self.panel.merge_hero_btn.item:registerScriptTapHandler(function() self:JumpToSell(panelname,"HeroUpdatePanel") BtnSoundEffect() end)
		
		self.panel.sell_out_btn:setVisible(false)
		self.panel.sell_out:setVisible(false)
		
		self.panel.close_btn.item:registerScriptTapHandler(function() self:Release() BtnSoundEffect() end)
		-- self.panel.sell_out_btn.item:registerScriptTapHandler(function() self:JumpToSell(panelname,"HeroSellPanel")  end)
		self.panel.engulf_hero_btn.item:registerScriptTapHandler(function() self:JumpToSell(panelname,"HeroUpdatePanel")  end)
		self.panel.sell_hero_out_btn.item:registerScriptTapHandler(function() self:JumpToSell(panelname,"HeroSellPanel")  end)
		self.panel.button_buy_bag_btn.item:registerScriptTapHandler(function() self:JumptoBusiness(panelname) end)
	else 
		-- self.panel.merge_hero_btn:setVisible(false)
		-- self.panel.merge_hero:setVisible(false)
		local sprite = CreateCCSprite("8.1.Recharge/equipment_bag_title.png") 
		self.panel.title_recharge:setTexture(sprite:getTexture())
		self.panel.txt_msg:setString("将军，装备背包满了！")
		self.panel.close_btn.item:registerScriptTapHandler(function() self:Release() BtnSoundEffect() end)
		self.panel.sell_out_btn.item:registerScriptTapHandler(function() self:JumpToSell(panelname,"EquimentSellPanel")  end)
		self.panel.button_buy_bag_btn.item:registerScriptTapHandler(function() self:JumptoBusiness(panelname) end)
		
		self.panel.button_buy_bag_btn:setPositionX(329)
		self.panel.button_buy_bag:setPositionX(329)
		
		self.panel.sell_hero_out_btn:setVisible(false)
		self.panel.sell_hero_out:setVisible(false)
		self.panel.engulf_hero_btn:setVisible(false)
		self.panel.engulf_hero:setVisible(false)
	end
		
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
	
	-- local function BagIsFullPanel_Ontouch(e,x,y) cclog("BagIsFullPanel_Ontouch touch",e,x,y)
		-- return true
	-- end
	
	self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)

    return self.panel
end

--购买背包
function BagIsFullPanel:JumptoBusiness(parm)	
	cclog("JumptoBusiness")
	self:Release()
	LayerManager.jump(parm,"TavernPanel",{subPanelName="TavernTool"}) 
	BtnSoundEffect()
end

--跳转
function BagIsFullPanel:JumpToSell(parm,jump_to)
	self:Release()
	LayerManager.jump(parm,jump_to) 
	BtnSoundEffect()
end

--退出
function BagIsFullPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function BagIsFullPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function BagIsFullPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		-- self.panel.layer:registerScriptTouchHandler(BagIsFullPanel_Ontouch,false,-128,true)
		-- self.panel.layer:setTouchEnabled(true)
	end
end