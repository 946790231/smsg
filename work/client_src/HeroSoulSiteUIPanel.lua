--武魂筛选
--LR
--

HeroSoulSiteUIPanel = {
panel=nil,

}


function HeroSoulSiteUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function HeroSoulSiteUIPanel:Create(para)
    local p_name = "HeroSoulSiteUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    
    self.selectIndex = ConfigManager.getLocalValueByKey(ConfigManager.heroSoul_site) or nil
    if not self.selectIndex then
        ConfigManager.saveLocal(ConfigManager.heroSoul_site,1)
        self.selectIndex = 1
    end
    self:changeStatus(self.selectIndex)    

    
    local function button_cancel_click()
       BtnSoundEffect()
       self:Hide() 
       self:Release()
    end
    
    local function button_sure_click()
       BtnSoundEffect()
       ConfigManager.saveLocal(ConfigManager.heroSoul_site,self.selectIndex)
       self:Hide() 
       self:Release() 
    end
    self.panel.button_sure_btn.item:registerScriptTapHandler(button_sure_click)
    self.panel.button_cancel_btn.item:registerScriptTapHandler(button_cancel_click)

    local function selectClick(index)
        self:changeStatus(index)
    end
    for i=1,4 do
        self.panel["btn_select_"..i.."_btn"].item:registerScriptTapHandler(function () BtnSoundEffect() selectClick(i) end)
        self.panel["btn_unselect_"..i.."_btn"].item:registerScriptTapHandler(function () BtnSoundEffect() selectClick(i) end)
    end    
    
   
    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)

    function HeroSoulSiteUIPanel_Ontouch(e,x,y) cclog("HeroSoulSiteUIPanel_Ontouch touch",e,x,y)
        return true
    end
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end


function HeroSoulSiteUIPanel:changeStatus(index)
    if index ~= self.selectIndex then
       self.selectIndex = index     
    end 
    for i=1,4 do
        if i == index then
           self.panel["btn_select_"..i.."_btn"]:setVisible(true)
           self.panel["btn_unselect_"..i.."_btn"]:setVisible(false)
        else
           self.panel["btn_select_"..i.."_btn"]:setVisible(false)
           self.panel["btn_unselect_"..i.."_btn"]:setVisible(true)
        end    
    end    
end


--退出
function HeroSoulSiteUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function HeroSoulSiteUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function HeroSoulSiteUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(HeroSoulSiteUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
end
