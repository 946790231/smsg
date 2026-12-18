--wolfer
--
require("LayerHelper")

PKEntranceUIPanel = {
panel=nil,
staticData = nil,
battleStartBOList = nil,--战斗活动对象
onlineTimerAnim = nil,--ccs  用来计时器
onlineTimerAction = nil,--ccaction 用来计时器的action
noticeList = {}
}

function PKEntranceUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function PKEntranceUIPanel:Create(para)
    local p_name = "PKEntranceUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
   
    --代码创建一分静态数据,用来控制活动
    function PKEntranceUIPanel_createStaticData()
        self.staticData = {}
        local static = {}
        local act1 =  {pvpID = 1 , panel = "PkUIPanel"} --争霸赛
        local act2 =  {pvpID = 2 ,  panel = "PVP"} --百人斩
        local act3 =  {pvpID = 3 ,  panel = "ContestMainUIPanel"} --擂台赛
        local act4 =  {pvpID = 4 , panel = "TheCountryWarFightUIPanel"} --国战
        local act5 =   {pvpID = 5 , panel = "RepairUIPanel"} --未开放
        static['act1'] = act1
        static['act2'] = act2
        static['act3'] = act3
        static['act4'] = act4
        static['act5'] = act5
        self.staticData = static
    end

    PKEntranceUIPanel_createStaticData()

    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    tmpLayer:setPosition(ccp(0,0))
    self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) 
        --点击空白区域  动画退出
        
            local arrayAction = CCArray:create()

            local move = CCMoveBy:create(0.5,ccp(0,-196))
            local inOut = CCEaseInOut:create(move, 3)
            arrayAction:addObject(CCCallFunc:create(function() 
                tmpLayer:setVisible(false)
            end))
            arrayAction:addObject(inOut)
            arrayAction:addObject(CCCallFunc:create(function() 
                self:Hide()
                self:Release()
                --parentLayer:setTouchEnabled(true)
            end))

            self.panel.layer:runAction(CCSequence:create(arrayAction))
        
        return true
    end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)

    local upAction = CCArray:create()
    self.panel.layer:setPosition(ccp(0,-392))  
    local move = CCMoveTo:create(0.5,ccp(0,0))
    local inOut = CCEaseInOut:create(move, 3)
    
    upAction:addObject(CCCallFunc:create(function() 
        tmpLayer:setVisible(false)
    end))
    upAction:addObject(inOut)
    upAction:addObject(CCCallFunc:create(function() 
        tmpLayer:setVisible(true)
    end))

    --获取位置
    function PKEntranceUIPanel_getPosition(pos)
        if pos == 1 then
            return  self.panel.wenIcon1_btn:getPosition()
        elseif pos == 2 then
            return  self.panel.wenIcon2_btn:getPosition()
        elseif pos == 3 then
            return  self.panel.wenIcon3_btn:getPosition()
        elseif pos == 4 then
            return  self.panel.wenIcon4_btn:getPosition()
        elseif pos == 5 then
            return  self.panel.wenIcon5_btn:getPosition()
        else
            return 0,0
        end
    end


    --根据ID创建出按钮
    function PKEntranceUIPanel_createButton(act,index)
        local button
        local positonX,positonY = PKEntranceUIPanel_getPosition(index)
        local function clickPanel(off,btnItem)
            self:changeCent(btnItem.data.panel)
        end
        if act.pvpID == 1 then
            button = createMenuItem('pkenter/pk_btn_nor.png', 'pkenter/pk_btn_pre.png',positonX,positonY, nil, nil,nil)
        elseif act.pvpID == 2 then
            button = createMenuItem('pkenter/pvp_btn_nor.png', 'pkenter/pvp_btn_nor_pre.png',positonX,positonY, nil, nil,nil)
        elseif act.pvpID == 3 then
             button = createMenuItem('pkenter/contest_btn_pre.png', 'pkenter/contest_btn_pre.png',positonX,positonY, nil, nil,nil)
        elseif act.pvpID == 4 then
             button = createMenuItem('pkenter/war_btn_nor.png', 'pkenter/war_btn_pre.png',positonX,positonY, nil, nil,nil)
        elseif act.pvpID == 5 then
            button = createMenuItem('pkenter/Repair_god_nor.png', 'pkenter/Repair_god_pre.png',positonX,positonY, nil, nil,nil)
        end
        button.item.data = act
        button.item:registerScriptTapHandler(clickPanel)
        button['noticer'] , button['action'] = NotificationManager.createNotification(1)
        button['noticer']:setPosition(ccp(positonX+30,positonY+30))
        return button
    end

    --争霸赛
    local button1 = PKEntranceUIPanel_createButton(self.staticData.act1,1)
    self.panel.layer:addChild(button1.noticer,3)
    self.panel.layer:addChild(button1,2)
    self.staticData.act1.button = button1 
    button1.noticer:runAction(button1.action)
    button1.noticer:setVisible(false)

    --百人斩
    local button2 = PKEntranceUIPanel_createButton(self.staticData.act2,2)
    self.panel.layer:addChild(button2.noticer,3)
    self.panel.layer:addChild(button2,2)
    self.staticData.act2.button = button2 
    button2.noticer:runAction(button2.action)
    button2.noticer:setVisible(false)

    --擂台赛
   -- local button3 = PKEntranceUIPanel_createButton(self.staticData.act3,3)
    --self.panel.layer:addChild(button3.noticer,3)
    --self.panel.layer:addChild(button3,3)
    --self.staticData.act3.button = button3 
    --button3.noticer:runAction(button3.action)
    --button3.noticer:setVisible(false)

    --国战
    local button4 = PKEntranceUIPanel_createButton(self.staticData.act4,3)
    self.panel.layer:addChild(button4.noticer,3)
    self.panel.layer:addChild(button4,2)
    self.staticData.act4.button = button4 
    button4.noticer:runAction(button4.action)
	button4.noticer:setVisible(false)

    --化神
    local button5 = PKEntranceUIPanel_createButton(self.staticData.act5,5)
    self.panel.layer:addChild(button5.noticer,3)
   self.panel.layer:addChild(button5,2)
    self.staticData.act5.button = button5 
    button5.noticer:runAction(button5.action)
   button5.noticer:setVisible(false)

    self.panel.layer:runAction(CCSequence:create(upAction))
    self.panel.wenIcon1_btn.item:registerScriptTapHandler(function() Tips("尚未开放") end)
    self.panel.wenIcon2_btn.item:registerScriptTapHandler(function() Tips("尚未开放") end)
    self.panel.wenIcon3_btn.item:registerScriptTapHandler(function() Tips("尚未开放") end)
    self.panel.wenIcon4_btn.item:registerScriptTapHandler(function() Tips("尚未开放") end)
    self.panel.wenIcon5_btn.item:registerScriptTapHandler(function() Tips("尚未开放") end)

    --国战
    local bact1 = DataManager.getBattleStartBOLisInfoByID(1)
    if bact1 and bact1.isStart == 1 then
        button4.noticer:setVisible(true)
    end
    --百人斩
    local bact2 = DataManager.getBattleStartBOLisInfoByID(2)
    if bact2 and bact2.isStart == 1 then
        button2.noticer:setVisible(true)
    end

    --修神
    local bact4 = DataManager.getBattleStartBOLisInfoByID(4)
     if bact4 and bact4.isStart == 1 then
        button5.noticer:setVisible(true)
    end
    --进入百人斩
    function PKEntranceUIPanel_Arena_enter(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            self:Hide()
            self:Release()
            LayerManager.jump("HomePanel","PVPUIPanel",{isHome=true})
        elseif msgObj.rc == 2001 or msgObj.rc == 2002 then
            Tips("每日20:00--20:30活动开启")
        end
    end
    --self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--跳转页面
function PKEntranceUIPanel:changeCent(targetName)
    if targetName == nil then Tips("未开放") return end
    if targetName == "PkUIPanel" and DataManager.getUserInfo().level < Config.pk_min_level then
        Tips(Config.pk_min_level.."级后才能参与争霸")
        return
    elseif targetName == "PVP" then
        if DataManager.getUserLevel() >= 35 then --35级才能进入百人斩
            self:showWaiting()
            DataManager.clearPvpData()
            NetReq.Arena_enter() 
        else
            Tips("35级可进入")
        end
        return
    elseif targetName == "ContestMainUIPanel" then
         if DataManager.getUserLevel() < Config.Contest_level then --30级才能进入百人斩
            Tips(Config.Contest_level.."级可进入擂台赛")
            return
         end
    elseif targetName == "TheCountryWarFightUIPanel" and  DataManager.getUserInfo().level < Config.war_level then
        Tips(Config.pk_min_level.."级后才能参与国战")
        return
    elseif targetName == "RepairUIPanel" and DataManager.getUserInfo().level < Config.Repair_level then
        Tips(Config.Repair_level.."级后才能进入修神")
        return
    end
    self:Hide()
    self:Release()
    LayerManager.jump("HomePanel",targetName)  
    -- LayerManager.jump("HomePanel","PkUIPanel")  
    -- LayerManager.jump("HomePanel","TheCountryWarSignUpUIPanel")
end

--退出
function PKEntranceUIPanel:Release()
    if self.panel then
        self.panel.layer:removeFromParentAndCleanup(true)
        self.panel = nil
        self = nil
    end
end

--隐藏
function PKEntranceUIPanel:Hide()
    if self.panel then
        self.panel.layer:setVisible(false)      
        self.panel.layer:setTouchEnabled(false)
    end 
end

--显示
function PKEntranceUIPanel:Show()
    if self.panel then
        self.panel.layer:setVisible(true)
        self.panel.layer:setTouchEnabled(true)
    end
end

function PKEntranceUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function PKEntranceUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
