-- 武魂逻辑
-- 武魂背包界面
-- LR
require("HeroSoulListSorter")
require("HeroSoulUpgradeUIPanel")
HeroSoulBagUIPanel = {
panel=nil,
}

function HeroSoulBagUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function HeroSoulBagUIPanel:Create(para)
    local p_name = "HeroSoulBagUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    
    self.panel.menu_bag_btn:setEnabled(false)
    self.panel.menu_lianhun_btn.item:registerScriptTapHandler(function () LayerManager.jump("HeroSoulBagUIPanel","HeroSoulOutPutUIPanel") BtnSoundEffect() end)
    self.panel.menu_herosoul_btn.item:registerScriptTapHandler(function () LayerManager.jump("HeroSoulBagUIPanel","HeroSoulUIPanel") BtnSoundEffect() end)
    self.panel.btn_back_btn.item:registerScriptTapHandler(function () LayerManager.back("HeroSoulBagUIPanel","HomePanel") BtnSoundEffect() end)

    self._sellList = {}
    self._sellNum = 0
    -- 出售返回
    function HeroSoulBagUIPanel_sellRq(msgObj)
        self.g_listView_offy = self.panel:getListViewOffY()
        self:hideWaiting()
        if msgObj.rc == 1000 then
            Tips("武魂经验+"..self._sellNum)
            for k,v in pairs(self._sellList) do
                DataManager.removeHeroSoul(v)
            end
            freshList()
        elseif msgObj.rc == 2002 then
            Tips("武魂不存在")
        elseif msgObj.rc == 2003 then
            Tips("已装备的武魂不能转为经验")           
        else
            Tips("服务端返回："..msgObj.rc)
        end    
    end

    -- 卸下返回
    function HeroSoulBagUIPanel_unloadRq(msgObj)
        self.g_listView_offy = self.panel:getListViewOffY()
        self:hideWaiting()
        if msgObj.rc == 1000 then
           freshList()
        elseif msgObj.rc == 2002 then
           Tips("武魂不存在")
        elseif msgObj.rc == 2003 then
           Tips("武魂没有穿在武将身上")
        else
            Tips("服务端返回："..msgObj.rc)
        end
    end

    local idx = {
       item_item_name = "name",
       item_hero_name = "heroName"
    }

    local function OnItemClickCallback(item,x,y)
       if x>315 and x<415 and y>5 and y<55 then --升级
          BtnSoundEffect()
          self.g_listView_offy = self.panel:getListViewOffY()
          local tmpDialogPanel = HeroSoulUpgradeUIPanel:New()
          tmpDialogPanel:Create({usid = item.data.userSoulId})
          tmpDialogPanel:setUpgradeCallback(freshList)  
          tmpDialogPanel:Show()
          self.panel.layer:addChild(tmpDialogPanel.panel.layer,9999)
       end
       if x>219 and x<314 and y>5 and y<55 then --转为经验、卸下
            BtnSoundEffect()
            if item.sell then
                self:showWaiting()
                self._sellNum = item.data.sellExp + (item.data.curExp or 0)
                self._sellList = {item.data.userSoulId}
                NetReq.Soul_sell({usids=self._sellList})
            else
               self:showWaiting()
               NetReq.Soul_unload({usid=item.data.userSoulId}) 
            end    
       end
    end

    local function OnItemShowCallback(scroll_view,item,data,i)
        -- 头像
        local icon = GetHeroSoulIcon(data)
        icon:setPosition(item.head_icon:getPosition())
        item.head_icon:setVisible(false)
        item.itemLayer:addChild(icon)

        -- 属性
        local p = CreateCCSprite("heroSoul/"..data.attrType..".png")
        item.property:setTexture(p:getTexture())
        -- 属性值
        item.value:setString("+"..data.attrValue)
        -- 装备于
        if data.heroName ~= "" then
            item.desc:setVisible(true)
            item.sell = false
            item.unload_txt:setVisible(true)
            item.sell_txt:setVisible(false)
        else
            item.desc:setVisible(false)
            item.sell = true
            item.unload_txt:setVisible(false)
            item.sell_txt:setVisible(true)
        end    
    end

    function freshList()
        self.data = DataManager.getHeroSoulListByType(2)
        if self.data and #self.data > 0 then
            self.panel.show_none_txt:setVisible(false)
            self.panel.info_value:setString(#self.data.."/200")
        else
            self.panel.show_none_txt:setVisible(true)
            self.panel.info_value:setString("0/200")
        end    
        HeroSoulListSorter.PositionLevelStarColorDesc(self.data)
        self.panel:InitListView(self.data,idx,OnItemShowCallback,OnItemClickCallback,self.g_listView_offy)
    end 

    freshList()   
   
	function HeroSoulBagUIPanelOntouch(e,x,y)
        return true
    end
    return self.panel
end

--退出
function HeroSoulBagUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function HeroSoulBagUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function HeroSoulBagUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HeroSoulBagUIPanelOntouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function HeroSoulBagUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function HeroSoulBagUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end