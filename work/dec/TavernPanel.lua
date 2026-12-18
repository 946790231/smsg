-- 酒馆逻辑文件
-- wurui
--
require("RechargePopUI")
require("Inner_TavernUIPanel")
require("Inner_BussinessUIPanel")
require("Inner_VIPUIPanel")
require("RechargePanel")
require("HeroGoodUIPanel")
require("ToolGoodUIPanel")
require("VIPStoreUIPanel")

TavernPanel = {
panel=nil,
g_selectType=0,	--状态
current_select=0,
waitingUIPanle,
centerUIPanle,
}
 

function TavernPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end


--创建
function TavernPanel:Create(para)
	cclog("TavernPanel:Init")
    local p_name = "TavernUI"
    local panel = Panel:New()
    self.panel = panel
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local remain

    --隐藏返回按钮
    self.panel.btn_back_btn:setVisible(false)
    self.panel.btn_back:setVisible(false)

    --充值
    self.panel.menu_item_recharge_btn.item:registerScriptTapHandler(function() self:TavernRecharge() BtnSoundEffect() end)
    --酒馆
    self.panel.menu_item_encounter_btn.item:registerScriptTapHandler(function() self:TavernEncounter() BtnSoundEffect() end)
    --武将
    self.panel.menu_item_hero_btn.item:registerScriptTapHandler(function() self:TavernHero() BtnSoundEffect() end)
    --道具
	self.panel.menu_item_tool_btn.item:registerScriptTapHandler(function() self:TavernTool() BtnSoundEffect() end)
	--VIP
    self.panel.menu_item_feast_btn.item:registerScriptTapHandler(function() self:TavernFeast() BtnSoundEffect() end)
    --首冲
	self.panel.menu_first_charge_btn.item:registerScriptTapHandler(function() self:TavernFirstRecharge() BtnSoundEffect() end)
	--返回按钮
	self.panel.btn_back_btn.item:registerScriptTapHandler(function() self:TavernBackToFeast() BtnSoundEffect() end)

	function setDiscount() 
		--判断道具是否有打折信息
		local r = 0.6
		local runArray = CCArray:create()
		runArray:addObject(CCRotateBy:create(3/30*r,15))
		runArray:addObject(CCRotateBy:create(6/30*r,-30))
		runArray:addObject(CCRotateBy:create(6/30*r,30))
		runArray:addObject(CCRotateBy:create(6/30*r,-30))
		runArray:addObject(CCRotateBy:create(3/30*r,15))
		runArray:addObject(CCDelayTime:create(0.5))

		local runArray_tool = CCArray:create()
		runArray_tool:addObject(CCRotateBy:create(3/30*r,15))
		runArray_tool:addObject(CCRotateBy:create(6/30*r,-30))
		runArray_tool:addObject(CCRotateBy:create(6/30*r,30))
		runArray_tool:addObject(CCRotateBy:create(6/30*r,-30))
		runArray_tool:addObject(CCRotateBy:create(3/30*r,15))
		runArray_tool:addObject(CCDelayTime:create(0.5))
		--是否有武将打折
		--cclog("..........."..DataManager.getHeroGoodDiscountStatus().."......"..DataManager.getToolGoodDiscountStatus())
		if DataManager.getHeroGoodDiscountStatus() then
			self.panel.discounts_hero:setVisible(true)
			self.panel.discounts_hero:runAction(CCRepeatForever:create(CCSequence:create(runArray)))
		else
			self.panel.discounts_hero:setVisible(false)
		end
		--是否有道具打折
		if DataManager.getToolGoodDiscountStatus() then
			self.panel.discounts_tool:setVisible(true)
			self.panel.discounts_tool:runAction(CCRepeatForever:create(CCSequence:create(runArray_tool)))
		else
			self.panel.discounts_tool:setVisible(false)
		end
	end
	
	--判断是否是首充 
	function refreshAfterNetReq()
		if not (DataManager.isVipFirstChargeData() and Config.isOpenRecharge) then
			self.panel.menu_first_charge_btn:setVisible(false)	
		else
			self.panel.menu_first_charge_btn:setVisible(true)
            self.panel.menu_first_charge_btn.item:setAnchorPoint(ccp(0.5,0.5))
            self.panel.menu_first_charge_btn:setAnchorPoint(ccp(0.5,0.5))
            
            local r = 1.5
            local arr = CCArray:create()
            arr:addObject(CCScaleTo:create(2/30*r,1.2))
            arr:addObject(CCScaleTo:create(3/30*r,0.95))
            arr:addObject(CCScaleTo:create(3/30*r,1.1))
            arr:addObject(CCScaleTo:create(3/30*r,0.98))
            arr:addObject(CCScaleTo:create(3/30*r,1.05))
            arr:addObject(CCScaleTo:create(2/30*r,1))
            
            self.panel.menu_first_charge_btn.item:runAction(CCRepeatForever:create(CCSequence:create(arr)))	
		end
	end
	
	function TavernPanel_showCurCenterPanel()
		if para then
				if para.subPanelName and para.subPanelName == "TavernEncounter" then
					self:TavernEncounter()
				elseif para.subPanelName and para.subPanelName == "TavernHero" then
					self:TavernHero()
				elseif para.subPanelName and para.subPanelName == "TavernTool" then
					self:TavernTool()
				elseif para.subPanelName and para.subPanelName == "TavernFeast" then
					self:TavernFeast()
				else
					self:TavernEncounter()
				end
		end
	end
	
	local callIndex = 0
	function TavernPanel_CallBack(msgObj)
		callIndex = callIndex + 1
		if callIndex <= 1 then 
           return -- wait call 2 back
		end
		self:hideWaiting()
		setDiscount()
		if msgObj.rc == 1000 then    
			TavernPanel_showCurCenterPanel()
		else
			self:TavernEncounter()
		end
	end

	
	NetReq.Activity_getGiftBagStatus(1)
	refreshAfterNetReq()
	
	local idx = {
    }
	--if not DataManager.isCacheGoodList() then
		self:showWaiting()
		NetReq.getMallList(1)
		NetReq.getMallList(2)
	--else
		--TavernPanel_showCurCenterPanel()
	--end
	
	

    return self.panel
end

--退出
function TavernPanel:Release()
	self:hideCenterPanel()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function TavernPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function TavernPanel:Show()
	self.panel.layer:setVisible(true)
end

--首次充值
function TavernPanel:TavernFirstRecharge()
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"TavernFirstRecharge")
    
    LayerManager.jump("TavernPanel","EventsUIPanel",{index=5})	
end

--充值
function TavernPanel:TavernRecharge()
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"TavernRecharge")
    --商城充值入口
   if not Config.isOpenRecharge then
       Tips("暂未开放")
       return
   end
    LayerManager.jump("TavernPanel","StoreUIPanel")	
end


--市井偶遇
function TavernPanel:TavernEncounter()
	cclog("click TavernEncounter")	
	--改变table状态
	self:showCenterPanel(1)
	self:DoBtn_click(1)
	
end

--武将道具
function TavernPanel:TavernHero()
	cclog("click TavernHero")
	--改变table状态
	self:showCenterPanel(2)
	self:DoBtn_click(2)
end

--道具
function TavernPanel:TavernTool()
	--改变table状态
	self:showCenterPanel(3)
	self:DoBtn_click(3)
end

--大摆筵席
function TavernPanel:TavernFeast()
	cclog("click TavernFeast")
	--改变table状态
	self:showCenterPanel(4)
	self:DoBtn_click(4)
end

function TavernPanel:DoBtn_click(i)
	cclog("DoBtn_click")
	
	self.g_selectType = i
	if i == 1 then
		self.panel.menu_item_encounter_btn.item:setEnabled(false)
		self.panel.menu_item_hero_btn.item:setEnabled(true)
		self.panel.menu_item_tool_btn.item:setEnabled(true)
		self.panel.menu_item_feast_btn.item:setEnabled(true)
	elseif  i == 2 then
		self.panel.menu_item_encounter_btn.item:setEnabled(true)
		self.panel.menu_item_hero_btn.item:setEnabled(false)
		self.panel.menu_item_tool_btn.item:setEnabled(true)
		self.panel.menu_item_feast_btn.item:setEnabled(true)
	elseif  i == 3 then
		self.panel.menu_item_encounter_btn.item:setEnabled(true)
		self.panel.menu_item_hero_btn.item:setEnabled(true)
		self.panel.menu_item_tool_btn.item:setEnabled(false)
		self.panel.menu_item_feast_btn.item:setEnabled(true)
	elseif  i == 4 then
		self.panel.menu_item_encounter_btn.item:setEnabled(true)
		self.panel.menu_item_hero_btn.item:setEnabled(true)
		self.panel.menu_item_tool_btn.item:setEnabled(true)
		self.panel.menu_item_feast_btn.item:setEnabled(false)

	end

	if i ~=4 then
		
	end
end
--  显示vip商城
function TavernPanel:Show_VIPstore()
	self.panel.menu_item_encounter_btn.item:setVisible(false)
	self.panel.menu_item_hero_btn.item:setVisible(false)
	self.panel.menu_item_tool_btn.item:setVisible(false)
	self.panel.menu_item_feast_btn.item:setVisible(false)
	self.panel.vip_store_title:setVisible(true)
	self.panel.btn_back_btn:setVisible(true)
    self.panel.btn_back:setVisible(true)
    self:showCenterPanel(5)
end	

--从vip商城返回vip界面
function TavernPanel:TavernBackToFeast()
	self.panel.menu_item_encounter_btn.item:setVisible(true)
	self.panel.menu_item_hero_btn.item:setVisible(true)
	self.panel.menu_item_tool_btn.item:setVisible(true)
	self.panel.menu_item_feast_btn.item:setVisible(true)
	self.panel.vip_store_title:setVisible(false)
	self.panel.btn_back_btn:setVisible(false)
    self.panel.btn_back:setVisible(false)
    self:showCenterPanel(4)
end 

function TavernPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function TavernPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

function TavernPanel:showCenterPanel(current_select)
	local centerUIPanle = nil
	if current_select == self.g_selectType then
		return
	else
		self.g_selectType = current_select
		self:hideCenterPanel()
		local id = current_select
		if id == 1 then
			centerUIPanle = Inner_TavernUIPanel:New()
		elseif  id == 2 then	--武将道具
			centerUIPanle = HeroGoodUIPanel:New()
		elseif  id == 3 then	--道具
			centerUIPanle = ToolGoodUIPanel:New()
		elseif  id == 4 then
			centerUIPanle = Inner_VIPUIPanel:New()
		elseif  id == 5 then 
			centerUIPanle = VIPStoreUIPanel:New()	
		end
		local p = centerUIPanle:Create({parent=self})
		self.centerUIPanle = centerUIPanle
		self.centerUIPanle:Show()
		self.panel.layer:addChild(p.layer)
	end
end

function TavernPanel:hideCenterPanel()
	if  self.centerUIPanle then
		self.centerUIPanle:Hide()
		self.centerUIPanle:Release()
	end
end