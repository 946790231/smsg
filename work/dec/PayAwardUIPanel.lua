-- 体力逻辑文件
--
--
require("AnalyticsUmeng")

PayAwardUIPanel = {
panel = nil,

}

function PayAwardUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function PayAwardUIPanel:Create(para)
   	local p_name = "PayAwardUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)

	-- 首次礼包领取请求
	function receiveFirstPayGiftBag()
  		  self:showWaiting()
  		  NetReq.Activity_receiveFirstPayGiftBag()
    end

    -- 首次礼包领取返回
    function PayAwardUIPanel_receiveFirstPayGiftBagRq(msgObj)
   	   self:hideWaiting()
       if msgObj.rc == 2001 then 
           Tips("没有充过值")
       elseif msgObj.rc == 2002 then 
           Tips("已经领取")
       else 
            --成功
           local dropList =  msgObj.dt.dr
           require('EffectUtils')          
           EffectUtils.DropFlash(self.panel.layer,dropList,function() LayerManager.refreshCurrentPanel() end)
       end 
   end

  function PayAwardUIPanel_UserStatusCallbackForOrder()
    local st = DataManager.getVipData(2).status
    local payAmount = DataManager.getPayAmount()
    if st == 0 and payAmount > 0 then
      DataManager.saveVipFirstChargeData(1)
      LayerManager.refreshCurrentPanel()
    end
    local st = DataManager.getVipData(2).status 
    setUIStatus()
  end
  
  function setUIStatus(st)
      local st = DataManager.getVipData(2).status 
      if st == 1 then 
          self.panel.get_award:setVisible(true)
          self.panel.get_award_btn:setVisible(true)
          self.panel.get_award_btn.item:registerScriptTapHandler(receiveFirstPayGiftBag)
          self.panel.go_get:setVisible(false)
          self.panel.go_get_btn:setVisible(false)
      else 
          self.panel.get_award:setVisible(false)
          self.panel.get_award_btn:setVisible(false) 
          self.panel.go_get:setVisible(true)
          self.panel.go_get_btn:setVisible(true)
      end 
  end

  
  
  setUIStatus()

  local function payJump()
      cclog('payjump')
      LayerManager.jump("EventsUIPanel","StoreUIPanel",{key='EventsUIPanel'})
  end
    


	self.panel.go_get_btn.item:registerScriptTapHandler(payJump)
  return self.panel
end



--退出
function PayAwardUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function PayAwardUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function PayAwardUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function PayAwardUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function PayAwardUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
