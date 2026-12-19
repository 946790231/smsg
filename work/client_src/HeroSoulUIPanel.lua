-- 武魂逻辑
-- 武魂界面
-- LR

HeroSoulUIPanel = {
panel=nil,
}

require("HeroListSorter")
require("HeroSoulTipsUIPanel")
require("HeroSoulUpgradeUIPanel")

function HeroSoulUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function HeroSoulUIPanel:Create(para)
    local p_name = "HeroSoulUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    
    self._heroLayer = CCLayer:create()
    self.panel.layer:addChild(self._heroLayer)
   
    self.panel.menu_herosoul_btn:setEnabled(false)
    self.panel.menu_lianhun_btn.item:registerScriptTapHandler(function () LayerManager.jump("HeroSoulUIPanel","HeroSoulOutPutUIPanel") BtnSoundEffect() end)
    self.panel.menu_bag_btn.item:registerScriptTapHandler(function () LayerManager.jump("HeroSoulUIPanel","HeroSoulBagUIPanel") BtnSoundEffect() end)
    self.panel.btn_back_btn.item:registerScriptTapHandler(function () LayerManager.back("HeroSoulUIPanel","HomePanel") BtnSoundEffect() end)

    local function OnItemClickCallback(item,x,y)
       BtnSoundEffect()
       self.curHero = item.data
       self:updateHero()
    end

    local function OnItemShowCallback(scroll_view,item,data,i)
        local hero = GetHeroHead(item.data)
        hero:setScale(0.76)
        hero:setPosition(item.head_icon:getPosition())
        item.itemLayer:addChild(hero)
    end
    local idx = {
        item_hero_name = "heroName"
    }
    local heroList = DataManager.getFightHeros()
    HeroListSorter.PositionLevelStarColorDescRichSoldier(heroList)
    self.curHero = para.heroBean or heroList[1]
    self.panel:InitListView(heroList,idx,OnItemShowCallback,OnItemClickCallback)

    local function replaceCallback(data)
        LayerManager.jump("HeroSoulUIPanel","SelectHeroSoulUIPanel",{uhid=self.curHero.userHeroId,isReplace=data.attrType,pos=data.pos})
    end

    local function upgradeCallback(data)
        local tmpDialogPanel = HeroSoulUpgradeUIPanel:New()
        tmpDialogPanel:Create({usid = data})   
        tmpDialogPanel:Show()
        tmpDialogPanel:setUpgradeCallback(function ()
            self:updateHero()
        end)
        self.panel.layer:addChild(tmpDialogPanel.panel.layer,9999)
    end

    -- 武魂按钮
    local function btn_add_click(i)
        BtnSoundEffect()
        if not self.panel["add"..i].data then
            LayerManager.jump("HeroSoulUIPanel","SelectHeroSoulUIPanel",{uhid=self.curHero.userHeroId,pos=i}) 
        else
            local tmpDialogPanel = HeroSoulTipsUIPanel:New()
            tmpDialogPanel:Create(self.panel["add"..i].data)   
            tmpDialogPanel:Show()
            tmpDialogPanel:setReplaceCallback(replaceCallback)
            tmpDialogPanel:setUpgradeCallback(upgradeCallback)
            self.panel.layer:addChild(tmpDialogPanel.panel.layer,9999)    
        end    
    end

    for i=1,9 do
        self.panel["add"..i.."_btn"].item:registerScriptTapHandler(function () btn_add_click(i) end)
        self.panel["add"..i].data = nil 
    end
    self:updateHero()
    
	function HeroSoulUIPanelOntouch(e,x,y)
        return true
    end
    return self.panel
end

function HeroSoulUIPanel:updateHero()
    self._heroLayer:removeAllChildrenWithCleanup(true)
    -- 武将形象
    local tmpCard = HeroCard:New()  
    tmpCard:Init(self.curHero)
    tmpCard.card:setScale(0.67)
    tmpCard.card:setPosition(ccp(167,270))
    self._heroLayer:addChild(tmpCard.card)
    -- 武魂形象
    local list = DataManager.getHeroSoulListById(self.curHero.userHeroId) or {}
    for i=1,9 do
        if list[i] then
            local icon = GetHeroSoulRoundIcon(list[i],0.8)
            self.panel["add"..i].data = list[i]
            icon:setPosition(self.panel["add"..i.."_btn"]:getPosition())
            self._heroLayer:addChild(icon)
        else
            self.panel["add"..i].data = nil
        end 
    end
    --更新武魂属性加成
    self:updateProperty(list) 
end

--更新武魂属性加成
function HeroSoulUIPanel:updateProperty(list)
    for i=1,9 do
        self.panel["value_"..i]:setString("0")
    end
    for k,v in pairs(list) do
        if self.panel["value_"..v.attrType] then
            self.panel["value_"..v.attrType]:setString(v.attrValue)
        end    
    end
end

--退出
function HeroSoulUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function HeroSoulUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function HeroSoulUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HeroSoulUIPanelOntouch)
		self.panel.layer:setTouchEnabled(true)
	end
end