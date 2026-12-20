-- 武魂逻辑
-- 炼魂界面
-- LR
require("HeroSoulSiteUIPanel")
require("ActionSpriteBuilder")
HeroSoulOutPutUIPanel = {
panel=nil,
}

function HeroSoulOutPutUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function HeroSoulOutPutUIPanel:Create(para)
    local p_name = "HeroSoulOutPutUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    -- 取数据
    self.heroSoulData = DataManager.getHeroSoulData()
    if not self.heroSoulData then
        self:showWaiting()
        NetReq.Soul_enter()
    else
        self:init()    
    end
    function HeroSoulOutPutUIPanel_enterRq(msgObj)
       self:hideWaiting()
       if msgObj.rc == 1000 then
          self.heroSoulData = DataManager.getHeroSoulData()
          self:init()
       else
          Tips("服务端返回："..msgObj.rc)
       end 
    end   
    
	-- tab
    self.panel.menu_lianhun_btn:setEnabled(false)
    self.panel.menu_herosoul_btn.item:registerScriptTapHandler(function () LayerManager.jump("HeroSoulOutPutUIPanel","HeroSoulUIPanel") BtnSoundEffect() end)
    self.panel.menu_bag_btn.item:registerScriptTapHandler(function () LayerManager.jump("HeroSoulOutPutUIPanel","HeroSoulBagUIPanel") BtnSoundEffect() end)
    self.panel.btn_back_btn.item:registerScriptTapHandler(function () LayerManager.back("HeroSoulOutPutUIPanel","HomePanel") BtnSoundEffect() end)

    self.panel.site_btn.item:registerScriptTapHandler(function () --筛选
        BtnSoundEffect()
        local tmpDialogPanel = HeroSoulSiteUIPanel:New()
        tmpDialogPanel:Create()   
        tmpDialogPanel:Show()
        self.panel.layer:addChild(tmpDialogPanel.panel.layer,9999)
    end)

    ------------------------炼魂-----------------------
    local function clickMaster(i)
        BtnSoundEffect()
        self:showWaiting()
        NetReq.Soul_autoRefine({tp=1})
    end
    for i=1,5 do
        self.panel["master_"..i.."_btn"].item:registerScriptTapHandler(function ()
            clickMaster(i)
        end)
    end
    ------------------------炼魂-----------------------   
    function HeroSoulOutPutUIPanel_autoRefineRq(msgObj)
       self:hideWaiting()
       if msgObj.rc == 1000 then
          self:addHeroSoul(msgObj.dt.sls,msgObj.dt.mids)
       elseif msgObj.rc == 2001 then
          Tips("银币不足")
       elseif msgObj.rc == 2002 then
          Tips("炼魂已满")    
       else
          Tips("服务端返回："..msgObj.rc)
       end 
    end
    ------------------------------ 一键炼魂----------------------------------
    local function auto_putOut_click()
       self:showWaiting()
       NetReq.Soul_autoRefine({tp=2})
    end
    self.panel.auto_putOut_btn.item:registerScriptTapHandler(auto_putOut_click)
    ------------------------------ 一键炼魂----------------------------------

    ------------------------- 召唤-----------------------
    function HeroSoulOutPutUIPanel_callRq(rc)
        self:hideWaiting()
        if rc == 1000 then
            self:updateMasterStatus(4)
        elseif rc == 2002 then
            Tips("您的元宝不足")
        else
            Tips("服务端返回："..rc)
        end 
    end

    local function call_click()
        if DataManager.getUserInfoGold() < 100 then
            Tips("您的元宝不足")
            return 
        end
        if self.heroSoulData.masterId == 4 then
            Tips("该法师无需再次召唤")
            return
        end    
        self:showWaiting()
        NetReq.Soul_call()    
    end    
    self.panel.call_btn.item:registerScriptTapHandler(call_click)
    ------------------------- 召唤------------------------------------

    ----------------------一键拾取-------------------------------------
    function HeroSoulOutPutUIPanel_pickupRq(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            self:pickupAction()
        elseif msgObj.rc == 2001 then
           Tips("武魂背包满了，无法拾取")
        elseif msgObj.rc == 2002 then
           Tips("没有武魂可以拾取")      
        else
           Tips("服务端返回："..msgObj.rc) 
        end    
    end
    local function allGet_click()
        local list1 = DataManager.getHeroSoulListByType(1) --炼魂
        local list2 = DataManager.getHeroSoulListByType(2) --背包
        local color = ConfigManager.getLocalValueByKey(ConfigManager.heroSoul_site) or 1
        local index = 0
        for i=1,#list1 do
            if list1[i].color >= color then
                index = index + 1
            end 
        end
        
        if index + #list2 > 200 then
            Tips("武魂背包满了，无法拾取")
            return
        end      

        self:showWaiting()
        NetReq.Soul_pickup({cl=color})
    end
    self.panel.all_get_btn.item:registerScriptTapHandler(allGet_click)
    ----------------------一键拾取-------------------------------------
   
	function HeroSoulOutPutUIPanelOntouch(e,x,y)
        return true
    end
    return self.panel
end

function HeroSoulOutPutUIPanel:pickupAction()
   local color = ConfigManager.getLocalValueByKey(ConfigManager.heroSoul_site) or 1
   local list = self._heroSoulIconList 
   local function getAction(x,y)
        local actionMove = CCMoveTo:create(0.3,ccp(x,y))
        local actionScale = CCScaleTo:create(0.3,0)
        return CCSpawn:createWithTwoActions(actionMove,actionScale)
   end

   local posList = {}
   for i=1,#list do
        if list[i].data.color >= color then
           list[i]:runAction(getAction(390,569))
           posList[1]=ccp(390,569)
        elseif list[i].data.color == -1 then
           list[i]:runAction(getAction(272,713))
           posList[2]=ccp(272,713)
        else
           list[i]:runAction(getAction(46,321))
           posList[3]=ccp(46,321)
        end    
   end
   PerformWithDelay(nil,0.3,function ()
        self:initHeroSoulLayer()
        for k,v in pairs(posList) do
            local sprite,action=ActionHelper.createFrameAnim("heroSoul_get")
            sprite:setPosition(v)
            self.panel.layer:addChild(sprite)
            sprite:runAction(CCSequence:createWithTwoActions(action,
                CCCallFunc:create(function()
                sprite:removeFromParentAndCleanup(true)
            end)))      
        end

    end) 
end

function HeroSoulOutPutUIPanel:init()
    -- 初始化
    self._heroSoulLayer = CCLayer:create()
    self._heroSoulIconList = {}
    self.panel.layer:addChild(self._heroSoulLayer)
    self:initHeroSoulLayer()
    self:updateMasterStatus(self.heroSoulData and self.heroSoulData.masterId or 1)
end

-- 更新法师状态
function HeroSoulOutPutUIPanel:updateMasterStatus(mid)
    self.heroSoulData.masterId = mid
    for i=1,5 do
        if i ~= mid then
            self.panel["master_"..i.."_btn"].item:setEnabled(false)
        else
            self.panel["master_"..i.."_btn"].item:setEnabled(true)
        end    
    end     
end

-- 更新武魂层
function HeroSoulOutPutUIPanel:initHeroSoulLayer()
    self._heroSoulLayer:removeAllChildrenWithCleanup(true)
    self._heroSoulIconList = {}
    local list = DataManager.getHeroSoulListByType(1)
    self._soulNum = #list
    for i=1,self._soulNum do
        local t,b = 0,0
        if i-5 <= 0 then
            t,b=0,i
        else
            t,b=1,i-5
        end    
        local icon = GetHeroSoulRoundIcon(list[i]) --
        icon:setPosition(b*85-15,495-t*90)
        self._heroSoulLayer:addChild(icon)
        icon.data = list[i]
        table.insert(self._heroSoulIconList,icon)
    end   
    
    self.panel.soul_num:setString(DataManager.getSoulExpNum()) --更新武魂经验数据
end

--炼制武魂
function HeroSoulOutPutUIPanel:addHeroSoul(list,mlist)
     if not list then return end
     if not mlist then return end 
     local delay = 0
     local function action(i)
        CoverToShieldTouchEvent(self.panel.layer)
         -- 更新法师状态
         if mlist[i] then
            self:updateMasterStatus(mlist[i])
         end   
         -- 创建武魂icon
         self._soulNum = self._soulNum + 1
         local t,b = 0,0
         if self._soulNum-5 <= 0 then
            t,b=0,self._soulNum
         else
            t,b=1,self._soulNum-5
         end    
         local icon = GetHeroSoulRoundIcon(DataTranslater.tranHeroSoul(list[i]))
         icon:setPosition(b*85-15,495-t*90)
         self._heroSoulLayer:addChild(icon)
         icon.data = DataTranslater.tranHeroSoul(list[i])
         table.insert(self._heroSoulIconList,icon)

         icon:setVisible(false)
         local arr = CCArray:create()
         arr:addObject(CCDelayTime:create(6/30))
         arr:addObject(CCCallFuncN:create(function()
            icon:setVisible(true)
         end))
         icon:runAction(CCSequence:create(arr))
         -- 炼制动画
         local flare = CreateCCSprite("heroSoul/flare.png")
         flare:setPosition(b*85-15,495-t*90)
         self._heroSoulLayer:addChild(flare,10)
         local flare_arr = CCArray:create()
         flare_arr:addObject(CCScaleTo:create(1/30,0))
         flare_arr:addObject(CCScaleTo:create(1/30,1))
         flare_arr:addObject(CCScaleTo:create(3/30,1.25))
         local arr2 = CCArray:create()
         arr2:addObject(CCFadeOut:create(3/30))
         arr2:addObject(CCScaleTo:create(3/30,1.5))
         flare_arr:addObject(CCSpawn:create(arr2))
         flare_arr:addObject(CCCallFuncN:create(function()
            flare:removeFromParentAndCleanup(true)
            RemoveTouchMask(self.panel.layer)
         end))
         flare:runAction(CCSequence:create(flare_arr))
     end
     for i=1,#list do
        PerformWithDelay(nil,delay,function ()
            action(i)
        end)
        delay = delay + 10/30
     end   
end 

--退出
function HeroSoulOutPutUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function HeroSoulOutPutUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function HeroSoulOutPutUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HeroSoulOutPutUIPanelOntouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function HeroSoulOutPutUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function HeroSoulOutPutUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end