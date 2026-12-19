--武魂详情
--LR
--

HeroSoulTipsUIPanel = {
panel=nil,

}


function HeroSoulTipsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function HeroSoulTipsUIPanel:Create(para)
    local p_name = "HeroSoulTipsUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    self._data = para

    local icon = GetHeroSoulIcon(self._data)
    icon:setPosition(self.panel.head_icon:getPosition())
    self.panel.layer:addChild(icon)
    self.panel.head_icon:setVisible(false)

    local p = CreateCCSprite("heroSoul/"..self._data.attrType..".png")
    self.panel.property:setTexture(p:getTexture())
    self.panel.value:setString("+"..self._data.attrValue)

    -- 经验
    if self._data.maxExp == "max" then
      self.panel.exp_value:setString("MAX")
      self.panel.exp_bar_frontground:setPercentage(100)
    else
      local percentage  = self._data.curExp*100 / self._data.maxExp
      self.panel.exp_value:setString(self._data.curExp.."/"..self._data.maxExp)
      self.panel.exp_bar_frontground:setPercentage(percentage) 
    end  
    
    local function button_cancel_click()
       BtnSoundEffect()
       self:Hide() 
       self:Release()
    end
    
    local function button_replace_click()
       BtnSoundEffect()
       if self.replaceCallback then
          self.replaceCallback(self._data)
       end 
       self:Hide() 
       self:Release() 
    end

    local function button_upgrade_click()
       BtnSoundEffect()
       if self.upgradeCallback then
          self.upgradeCallback(self._data.userSoulId)
       end
       self:Hide() 
       self:Release()  
    end
    self.panel.button_cancel_btn.item:registerScriptTapHandler(button_cancel_click)
    self.panel.btn_replace_btn.item:registerScriptTapHandler(button_replace_click)
    self.panel.btn_upgrade_btn.item:registerScriptTapHandler(button_upgrade_click)

   
   
    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)

    function HeroSoulTipsUIPanel_Ontouch(e,x,y) cclog("HeroSoulTipsUIPanel_Ontouch touch",e,x,y)
        return true
    end
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end

function HeroSoulTipsUIPanel:setUpgradeCallback(callback)
    self.upgradeCallback = callback
end

function HeroSoulTipsUIPanel:setReplaceCallback(callback)
    self.replaceCallback = callback
end

--退出
function HeroSoulTipsUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function HeroSoulTipsUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function HeroSoulTipsUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(HeroSoulTipsUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
end
