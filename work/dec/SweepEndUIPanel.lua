--争霸战斗结果逻辑
--looming
--

SweepEndUIPanel = {
panel=nil,

}


function SweepEndUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function SweepEndUIPanel:Create(para)
    local p_name = "SweepEndUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    
    
   
    function SweepEndUIPanel_Ontouch(e,x,y) cclog("SweepEndUIPanel_Ontouch touch",e,x,y)
        return true
    end
    
    function button_cancel_click()
       self:Hide() 
       self:Release() 
      
    end
    
     function button_end_click()
       self:Hide() 
       self:Release() 
       para.endCall()
     
    end
    

    self.panel.button_end_btn.item:registerScriptTapHandler(button_end_click)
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
function SweepEndUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SweepEndUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
end

--显示
function SweepEndUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(SweepEndUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
   
    
end
