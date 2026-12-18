--金币转承结果逻辑
--LR
--

HeroGoldExtendsUIPanel = {
panel=nil,

}


function HeroGoldExtendsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--初始化入口
function HeroGoldExtendsUIPanel:Create(para)
    local p_name = "HeroGoldExtendsUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local string = ""
    if  para.guiNum ~= 0 and  para.gold_num ~= 0 then
        string = "【魔之合约+".."元宝"..para.gold_num.."】"
    elseif  para.guiNum == 0 and  para.gold_num ~= 0 then
        string = "【元宝"..para.gold_num.."】"
    elseif  para.guiNum ~= 0 and  para.gold_num == 0 then
        string = "【魔之合约】"
    else
       BtnSoundEffect()
       self:Hide() 
       self:Release() 
       para.btnCallback()
       return nil
    end

    local tips = ""
    if para.tp == 0 then
        tips = "主公,传承需要花费"
    else
        tips = "主公,元宝传承需要花费"
    end 

    self.panel.hero_detail:setString(tips)
    self.panel.hero_need:setString(string)
    function HeroGoldExtendsUIPanel_Ontouch(e,x,y) cclog("HeroGoldExtendsUIPanel_Ontouch touch",e,x,y)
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
function HeroGoldExtendsUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function HeroGoldExtendsUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function HeroGoldExtendsUIPanel:Show()
	self.panel.layer:setVisible(true)
  self.panel.layer:registerScriptTouchHandler(HeroGoldExtendsUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
end
