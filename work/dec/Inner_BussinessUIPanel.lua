-- 充值逻辑文件
--
--
require("AnalyticsUmeng")

Inner_BussinessUIPanel = {
panel = nil,
waitingUIPanle = nil,
corndata=nil,
}

function Inner_BussinessUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function Inner_BussinessUIPanel:Create(para)
   	local p_name = "Inner_BussinessUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)

	self.panel.b_item1_buy_btn.item:registerScriptTapHandler(function() self:BuyHeroBag() BtnSoundEffect() end)
	self.panel.b_item2_buy_btn.item:registerScriptTapHandler(function() self:BuyEquipmentBag() BtnSoundEffect() end)
	self.panel.b_item3_buy_btn.item:registerScriptTapHandler(function() self:BuyFullPower() BtnSoundEffect() end)
	self.panel.b_item4_buy_btn.item:registerScriptTapHandler(function() self:BuyCorn() BtnSoundEffect() end)
	self.corndata = DataManager.getBgCopperInfo()

    function refreshBgCopperInfo()
        --刷新购买银币配置
        local bgCopperInfo = DataManager.getBgCopperInfo()
        self.panel.txt_gold:setString(bgCopperInfo.nextConsume or "0")
        self.panel.txt_silver:setString(bgCopperInfo.nextCopper or "0")
    end
    
    function refershNextBuyPowerCostMoney()
        --刷新购买体力的价格
        self.panel.txt_hp:setString(DataManager.getNextBuyPowerCostMoney() or "0")
    end
    
    refreshBgCopperInfo()
    refershNextBuyPowerCostMoney()

	function Inner_BussinessUIPanel_freshHeroBag(rc,dt_obj)
		self:hideWaiting()	
		if rc == 1000 then
            refreshBgCopperInfo()
			Tips("您的武将背包已扩展"..dt_obj.num.."个")
		elseif rc == 2002 then
			local tmpRechargeInfo = RechargePanel:New()
			local tmppanel = tmpRechargeInfo:Create()
			tmpRechargeInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)
		end
	end
	function Inner_BussinessUIPanel_freshEquBag(rc,dt_obj)
		self:hideWaiting()	
		if rc == 1000 then
            refreshBgCopperInfo()
			Tips("您的装备背包已扩展"..dt_obj.num.."个")
		elseif rc == 2002 then
			local tmpRechargeInfo = RechargePanel:New()
			local tmppanel = tmpRechargeInfo:Create()
			tmpRechargeInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)
		end
	end
	function Inner_BussinessUIPanel_freshPower(rc,dt_obj)
		self:hideWaiting()	
		if rc == 1000 then
			refershNextBuyPowerCostMoney()
		elseif rc == 2002 then
			local tmpRechargeInfo = RechargePanel:New()
			local tmppanel = tmpRechargeInfo:Create()
			tmpRechargeInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)
		elseif rc == 2003 then
			Tips("主公，体力已经是满的咯！")	
		end
	end
	function Inner_BussinessUIPanel_freshCopper(rc,dt_obj)
		self:hideWaiting()	
		if rc == 1000 then
            refreshBgCopperInfo()
			Tips("主公，您的银币增加了"..dt_obj.co)
		elseif rc == 2002 then
			local tmpRechargeInfo = RechargePanel:New()
			local tmppanel = tmpRechargeInfo:Create()
			tmpRechargeInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)
		end
	end
	
    return self.panel
end

--购买武将背包
function Inner_BussinessUIPanel:BuyHeroBag()	
	cclog("BuyHeroBag")
	NetReq.BuyUserBag(1)
	self:showWaiting()
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"BuyHeroBag")
end

--购买装备背包
function Inner_BussinessUIPanel:BuyEquipmentBag()	
	cclog("BuyEquipmentBag")
	NetReq.BuyUserBag(2)
	self:showWaiting()
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"BuyEquipmentBag")
end

--补满体力
function Inner_BussinessUIPanel:BuyFullPower()	
	cclog("BuyFullPower")
	   --体力恢复对话框回调
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"BuyFullPower")
    
	self:showWaiting()
	NetReq.User_resumePower()
end

--购买银币
function Inner_BussinessUIPanel:BuyCorn()	
	cclog("BuyCorn")
	NetReq.BuyUserCorn()
	self:showWaiting()
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"BuyCorn")
end


--退出
function Inner_BussinessUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function Inner_BussinessUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function Inner_BussinessUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function Inner_BussinessUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function Inner_BussinessUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end