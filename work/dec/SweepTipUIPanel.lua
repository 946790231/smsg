--争霸战斗结果逻辑
--looming
--

SweepTipUIPanel = {
panel=nil,
}


function SweepTipUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function SweepTipUIPanel:Create(para,times,forcesId)
    local needPower = DataManager.getForcesById(forcesId).needPower
    local p_name = "SweepTipUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    local layer = panel.layer
  
    local layer = self.panel.layer
   
    function SweepTipUIPanel_Ontouch(e,x,y)
        return true
    end
    
    function button_cancel_click()
       self:Hide() 
       self:Release() 
    end
    
    function button_quick_click()
       self:Hide() 
       self:Release() 
       para.sweepCall()
    end
    self.panel.txt_sweep_num:setString(times)
    self.panel.txt_hp:setString(times * math.floor(needPower))
    self.panel.txt_time:setString(times*2)

    self.panel.button_quick_btn.item:registerScriptTapHandler(button_quick_click)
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
function SweepTipUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SweepTipUIPanel:Hide()
	self.panel.layer:setVisible(false)
  self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
end

--显示
function SweepTipUIPanel:Show()
	self.panel.layer:setVisible(true)
  self.panel.layer:registerScriptTouchHandler(SweepTipUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
    
    
end
