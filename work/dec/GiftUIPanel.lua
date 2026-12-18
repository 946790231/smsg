-- 体力逻辑文件
--
--
require("AnalyticsUmeng")
require("LightBox")
GiftUIPanel = {
panel = nil,

}

function GiftUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function GiftUIPanel:Create(para)
   local p_name = "GiftUI"
	 self.panel = Panel:New()
	 self.panel:InitPanel(p_name)

   --动态修改文字
  local descData = DataManager.getSystemActivityListItemById(4)
  if descData then
    self.panel.events_time_desc:setString("永久")
    self.panel.events_rule_desc:setString("主公，输入正确的礼包码就能领取一份新人大礼哟！")
  end

   --动画
   local runArray = CCArray:create()
   local move = CCMoveBy:create(0.3,ccp(5,-7))
   local moveReves = move:reverse()
   runArray:addObject(move)
   runArray:addObject(moveReves)
   self.panel.gift_icon:runAction(CCRepeatForever:create(CCSequence:create(runArray)))
	
   function GiftUIPanel_receiveGiftBagRq(msgObj)
         if msgObj.rc == 1000 then
            local dropList = msgObj.dt and msgObj.dt.dr
            --成功
            require('EffectUtils')
            EffectUtils.DropFlash(self.panel.layer,dropList)
		 elseif msgObj.rc == 2001 then 
            Tips('礼包码无效')
         elseif msgObj.rc == 2002 then
            Tips('已经领取过同类型的礼包')
         else
			Tips('领取礼包失败')
         end
	end 


	local function awardBtnClick()
      --Tips("hao")
      --self:AwardFlash()
      local code = self.panel.pop_bg:getText()
      NetReq.Activity_receiveGiftBag(code)
	end


	self.panel.go_get_btn.item:registerScriptTapHandler(awardBtnClick)
    return self.panel
end



--退出
function GiftUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function GiftUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function GiftUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function GiftUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function GiftUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
