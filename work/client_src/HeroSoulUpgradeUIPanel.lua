--武魂升级
--LR
--
HeroSoulUpgradeUIPanel = {
panel=nil,

}


function HeroSoulUpgradeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function HeroSoulUpgradeUIPanel:Create(para)
    local p_name = "HeroSoulUpgradeUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    self._para = para

    self:update()

    local function button_cancel_click()
       BtnSoundEffect()
       if self.upgradeCallback then
          self.upgradeCallback()
       end 
       self:Hide() 
       self:Release()
    end

    -- 升级返回
    function HeroSoulUpgradeUIPanel_upgradRq(msgObj)
      self:hideWaiting()
      if msgObj.rc == 1000 then
        local data = DataManager.getHeroSoulById(self._para and self._para.usid)

        if self._level < data.level then
            self:updateAction()
        end  
        self:update(true)
      elseif msgObj.rc == 2002 then
        Tips("武魂不存在")
      elseif msgObj.rc == 2003 then
        Tips("武魂经验不足")
      elseif msgObj.rc == 2004 then
        Tips("武魂已是最高级")   
      else
         Tips("服务端返回："..msgObj.rc)
      end  
    end
    
    -- 提升一级
    local function button_upgrade_click()
       BtnSoundEffect()
       self:showWaiting()
       NetReq.Soul_upgrad({usid=self._para.usid,tp=2}) 
    end

    -- 一键充入
    local function button_autoUpgrade_click()
       BtnSoundEffect()
       self:showWaiting()
       NetReq.Soul_upgrad({usid=self._para.usid,tp=1})  
    end
    self.panel.button_cancel_btn.item:registerScriptTapHandler(button_cancel_click)
    self.panel.btn_upgrade_btn.item:registerScriptTapHandler(button_upgrade_click)
    self.panel.btn_autoUpgrade_btn.item:registerScriptTapHandler(button_autoUpgrade_click)
    
    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)

    function HeroSoulUpgradeUIPanel_Ontouch(e,x,y) cclog("HeroSoulUpgradeUIPanel_Ontouch touch",e,x,y)
        return true
    end
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end

function HeroSoulUpgradeUIPanel:update(flag)
  if self._heroIcon then
     self._heroIcon:removeFromParentAndCleanup(true)
     self._heroIcon = nil 
  end

  if not flag then
     self._data = DataManager.getHeroSoulById(self._para and self._para.usid)
  end  
  local initExp,iniLevel = self._data.curExp,self._data.level --初始经验  
  self._data = DataManager.getHeroSoulById(self._para and self._para.usid)
  local endExp,endLevel = self._data.curExp,self._data.level --升级后的经验

  self._data = DataManager.getHeroSoulById(self._para and self._para.usid)
  self._level = self._data.level or 0
  -- 头像
  local icon = GetHeroSoulIcon(self._data)
  self._heroIcon = icon 
  icon:setPosition(self.panel.head_icon_2:getPosition())
  self.panel.layer:addChild(icon)
  self.panel.head_icon_2:setVisible(false)
  -- 属性
  local p = CreateCCSprite("heroSoul/"..self._data.attrType..".png")
  self.panel.property:setTexture(p:getTexture())
  self.panel.value:setString("+"..self._data.attrValue)
  -- 武魂经验
  self.panel.exp_num:setString(DataManager.getSoulExpNum())
  -- 经验
  if self._data.maxExp == "max" then
    self.panel.exp_value:setString("MAX")
    if not flag then
      self.panel.exp_bar_frontground:setPercentage(100)
    end  
    self.panel.exp_info:setString("当前武魂已满级")
  else
    local percentage  = self._data.curExp*100 / self._data.maxExp
    self.panel.exp_value:setString(self._data.curExp.."/"..self._data.maxExp)
    if not flag then
      self.panel.exp_bar_frontground:setPercentage(percentage)
    end
    self.panel.exp_info:setString("提升一级需要"..(self._data.maxExp-self._data.curExp).."经验")  
  end
  
  --经验条动画
  if flag then
     local top = 0
     if self._data.maxExp == "max" then
        top = 100
     else
        top = self._data.curExp*100 / self._data.maxExp   
     end 

     if endLevel > iniLevel and self._data.maxExp ~= "max" then
        local arr = CCArray:create()
        arr:addObject(CCProgressTo:create(0.3,100))
        arr:addObject(CCCallFuncN:create(function() self.panel.exp_bar_frontground:setPercentage(0) end))
        arr:addObject(CCProgressTo:create(0.3,top))
        self.panel.exp_bar_frontground:runAction(CCSequence:create(arr))
     else
        self.panel.exp_bar_frontground:runAction(CCProgressTo:create(0.3,top))
     end  
  end

end

function HeroSoulUpgradeUIPanel:setUpgradeCallback(callback)
    self.upgradeCallback = callback
end

function HeroSoulUpgradeUIPanel:updateAction()
  local sprite,action=ActionHelper.createFrameAnim("heroSoul_get")
  sprite:setPosition(self.panel.head_icon_2:getPosition())
  self.panel.layer:addChild(sprite,20)
  sprite:runAction(CCSequence:createWithTwoActions(action,
      CCCallFunc:create(function()
      sprite:removeFromParentAndCleanup(true)
  end)))      
end

--退出
function HeroSoulUpgradeUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
  HeroSoulUpgradeUIPanel_upgradRq = nil 
	self.panel = nil
	self = nil
end

--隐藏
function HeroSoulUpgradeUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function HeroSoulUpgradeUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(HeroSoulUpgradeUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
end

function HeroSoulUpgradeUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function HeroSoulUpgradeUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
