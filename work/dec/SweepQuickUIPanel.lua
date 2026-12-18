--争霸战斗结果逻辑
--looming
--

SweepQuickUIPanel = {
panel=nil,

}


function SweepQuickUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--初始化入口
function SweepQuickUIPanel:Create(para,altimes)
    local p_name = "SweepQuickUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    -- if(altimes<=0){
    --   altimes = -1;
    -- }
    self.panel.gold_num:setString(altimes*10) -- +1 

    local layer = self.panel.layer
   
   
    function SweepQuickUIPanel_Ontouch(e,x,y) cclog("SweepQuickUIPanel_Ontouch touch",e,x,y)
        return true
    end
    
    function button_cancel_click()
       self:Hide() 
       self:Release() 
      
    end
    
     function button_quick_click()
       self:Hide() 
       self:Release() 
       para.quickCall()
     
    end

    self.panel.button_quick_btn.item:registerScriptTapHandler(button_quick_click)
    self.panel.button_cancel_btn.item:registerScriptTapHandler(button_cancel_click)

    --self.panel.button_txt_sure_btn:setHandlerPriority(-130)

     --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
    
	
    return self.panel
end




--退出
function SweepQuickUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SweepQuickUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
end

--显示
function SweepQuickUIPanel:Show()
	self.panel.layer:setVisible(true)
  self.panel.layer:registerScriptTouchHandler(SweepQuickUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
end
