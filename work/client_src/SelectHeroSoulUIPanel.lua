-- 武魂逻辑
-- 选择武魂界面
-- LR

SelectHeroSoulUIPanel = {
panel=nil,
}

require("HeroSoulListSorter")

function SelectHeroSoulUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function SelectHeroSoulUIPanel:Create(para)
    local p_name = "SelectHeroSoulUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local uhid = para and para.uhid or nil
    local isReplace = para.isReplace or false --是更换还是直接穿戴(更换的话传原始类型)
    if uhid then
        self._heroBean = DataManager.getHeroById(para.uhid)
    end 

    self.panel.btn_back_btn.item:registerScriptTapHandler(function () LayerManager.back("SelectHeroSoulUIPanel","HeroSoulUIPanel",{heroBean=self._heroBean or nil}) BtnSoundEffect() end)

    local list = DataManager.getHeroSoulListById(uhid)
    self.data = DataManager.getHeroSoulFilterList(list)

    function SelectHeroSoulUIPanel_dressRq(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            LayerManager.back("SelectHeroSoulUIPanel","HeroSoulUIPanel",{heroBean=self._heroBean or nil})
        elseif msgObj.rc == 2002 then
            Tips("不能佩戴多个同种类武魂") 
        elseif msgObj.rc == 2003 then
            Tips("武魂不存在")
        elseif msgObj.rc == 2004 then
            Tips("武魂装备超过上限")  
        else
            Tips("服务端返回："..msgObj.rc)
        end    
    end
    
    local idx = {
       item_item_name = "name",
       item_hero_name = "heroName"
    }

    local function OnItemClickCallback(item,x,y)
       if self:filter(list,isReplace,item.data.attrType) then
            Tips("不能佩戴多个同种类武魂")
            return
       end
       if x>315 and x<415 and y>5 and y<55 then
          BtnSoundEffect()
          self:showWaiting()
          NetReq.Soul_dress({pos=para.pos,uhid=para.uhid,usid=item.data.userSoulId})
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
        else
            item.desc:setVisible(false)
        end    
    end
    if self.data and #self.data > 0 then
        self.panel.show_none_txt:setVisible(false)
    else
        self.panel.show_none_txt:setVisible(true)    
    end
    HeroSoulListSorter.PositionLevelStarColorDesc(self.data)  
    self.panel:InitListView(self.data,idx,OnItemShowCallback,OnItemClickCallback,self.g_listView_offy)
    
   
	function SelectHeroSoulUIPanelOntouch(e,x,y)
        return true
    end
    return self.panel
end

-- 排除同类型
function SelectHeroSoulUIPanel:filter(list,isReplace,_type)
    for k,v in pairs(list) do
        if not isReplace and v.attrType == _type then
            return true
        end

        if isReplace then
            if isReplace == _type then
                return false
            end
            
            if v.attrType == _type then
                return true 
            end    
        end    
    end
    return false
end    

--退出
function SelectHeroSoulUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SelectHeroSoulUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function SelectHeroSoulUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectHeroSoulUIPanelOntouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function SelectHeroSoulUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function SelectHeroSoulUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end