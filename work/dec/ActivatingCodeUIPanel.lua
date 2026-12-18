-- 激活码文件
--LR
--
require("AnalyticsUmeng")
require("LightBox")
ActivatingCodeUIPanel = {
panel = nil,

}

function ActivatingCodeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function ActivatingCodeUIPanel:Create(para)
  local p_name = "ActivatingCodeUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)

  function ActivatingCodeUIPanel_Ontouch(e,x,y) 
    -- cclog("ActivatingCodeUIPanel_Ontouch touch",e,x,y)
    return true
  end

	-- 领取礼包回调
   function ActivatingCodeUIPanel_receiveGiftBagRq(msgObj)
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

   -- 确定回调
	local function awardBtnClick()
      local code = self.panel.input_txt:getText()
      NetReq.Activity_receiveGiftBag(code)
	end

  -- 关闭窗口
  function button_cancel_click()
       BtnSoundEffect()
       self:Hide() 
       self:Release() 
      
  end

  self.panel.button_go_get_btn.item:registerScriptTapHandler(awardBtnClick)
  self.panel.button_cancel_btn.item:registerScriptTapHandler(button_cancel_click)

-- 设置输入框的优先级
  self.panel.input_txt:setTouchPriority(-130)

  -- 加黑色半透明层
  local tmpLayer = createTranslucentLayer()
  self.panel.layer:addChild(tmpLayer,-1)

  -- 屏蔽触摸事件
  self.panel.layer:registerScriptTouchHandler(ActivatingCodeUIPanel_Ontouch,false,-128,true)
  self.panel.layer:setTouchEnabled(true) 

  return self.panel

end



--退出
function ActivatingCodeUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ActivatingCodeUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function ActivatingCodeUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function ActivatingCodeUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ActivatingCodeUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
