-- 充值逻辑文件
--
--
RechargePanel = {
panel = nil,
}

function RechargePanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function RechargePanel:Create(para)
   	local p_name = "RechargePopUI"
		self.panel = Panel:New()
		self.panel:InitPanel(p_name)
        
	if para then 
		local sprite = CreateCCSprite("common/button_txt_sure.png") 
		self.panel.button_txt_recharge:setTexture(sprite:getTexture())
		self.panel.txt_msg:setString("补充满体力，需要花费20元宝！")
	end
		
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
    self.panel.button_txt_close_btn.item:registerScriptTapHandler(function() self:Release() BtnSoundEffect() end)
    self.panel.button_txt_recharge_btn.item:registerScriptTapHandler(function() RechargerechargeLayer() BtnSoundEffect() end)
	
	function RechargePanel_Ontouch(e,x,y) cclog("HeroInfoPanel_Ontouch touch",e,x,y)
		return true
	end

    return self.panel
end

--充值
function RechargerechargeLayer()
    --商城充值入口
    if not Config.isOpenRecharge then
         Tips("暂未开放")
         return
    end
   LayerManager.jump("HomePanel","StoreUIPanel")
end

--退出
function RechargePanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RechargePanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RechargePanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(RechargePanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end