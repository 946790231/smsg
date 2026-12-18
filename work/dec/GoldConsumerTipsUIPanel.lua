-- 确认付费框
--LR
--
--
GoldConsumerTipsUIPanel = {
panel=nil,

}


function GoldConsumerTipsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--初始化入口
--create时，para（表）应该加入一个元宝数的参数和不同情况下的文字提示
function GoldConsumerTipsUIPanel:Create(para)
    local p_name = "GoldConsumerTipsUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local gold_num = para.gold_num or 0
    local detail = para.hero_detail or "主公，您确定消费？"
    self.panel.gold_num:setString(gold_num)
    self.panel.hero_detail:setString(detail)
    local size = self.panel.pop_bg:getContentSize()
    local dx,dy = self.panel.hero_detail:getPosition()
    local bx,by = self.panel.pop_bg:getPosition()
    self.panel.hero_detail:setPosition(bx/5+(size.width/2 - self.panel.hero_detail:getContentSize().width/2),dy)

    function GoldConsumerTipsUIPanel_Ontouch(e,x,y) 
        return true
    end
    
    function button_cancel_click()
       BtnSoundEffect()
       self:Hide() 
       self:Release() 
      
    end
    
     function button_quick_click()
       BtnSoundEffect()
       self:Hide() 
       self:Release() 
       para.btnCallback()
     
    end

    self.panel.button_extends_btn.item:registerScriptTapHandler(button_quick_click)
    self.panel.button_cancel_btn.item:registerScriptTapHandler(button_cancel_click)

     --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
    
	
    return self.panel
end




--退出
function GoldConsumerTipsUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function GoldConsumerTipsUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function GoldConsumerTipsUIPanel:Show()
	self.panel.layer:setVisible(true)
  self.panel.layer:registerScriptTouchHandler(GoldConsumerTipsUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
end