-- 国战界面
--
--
require("MarqueeWar")
require("TheCountryWarUnit")
require("DialogTwoButtonUIPanel")
require("TheCountryWarRefightUIPanel")
TheCountryWarFightUIPanel = {
panel = nil,
onlineTimerAnim = nil,--ccs  用来计时器
onlineTimerAction = nil,--ccaction 用来计时器的action
endTime = 0,--结束时间
awardCD = 0,--领奖时间
actionCD = 0,--行动时间
inspireCD = 0,--鼓舞倒计时
liftCD = 0,--复活cd
startTime = 0,--开始时间
warInfo = nil,--国战对象
warIsStart = false,--国战是否开始
staticWarCity = nil,--systemwarcity静态数据
cityLayer = nil,--城池层
cityList = nil,--城池列表
canFightLayer = {},--可以攻打的城
canListernList = {},--可以接收事件的城池
liftLayer=nil,
selfFightLayer = nil,--self.panel使用的战报层
liftFightLayer = nil,--复活层使用的战报层
seePersonNum=false,--是否显示人数
needCallEnter = true,--需要调用国战入口
reFightPanel = nil,
notice = nil,
alertDialog = nil,
}

function TheCountryWarFightUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function TheCountryWarFightUIPanel:Create(para)
    local p_name = "TheCountryWarFightUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    self.panel.layer:addChild(MarqueeWar.Init())
    
    if para and para.needCallEnter == false then
        self.needCallEnter = para.needCallEnter
    end

    self.cityLayer = CCLayer:create()
    self.panel.layer:addChild(self.cityLayer)
   
    self.staticWarCity = StaticDataManager.getSystemWarCity()

    

    --禁用和恢复各种事件
    function TheCountryWarFightUI_embedAllEvent(boolean)
        self.panel.button_reduce_cd_btn.item:setEnabled(boolean)
        self.panel.button_coin_inspire_btn.item:setEnabled(boolean)
        self.panel.button_coin_look_btn.item:setEnabled(boolean)
    end

    --复活层回调
    function TheCountryWarFightUIPanel_layerOntouch(e,x,y)
        return true
    end

    self.selfFightLayer = CCLayer:create()
    self.selfFightLayer:setContentSize(CCSizeMake(480,800))
    self.panel.layer:addChild(self.selfFightLayer)

    local touch_pos
    function TheCountryWarFightUIPanel_Ontouch(e,x,y)
        if e == "began" then
            if self.warIsStart == false then return end
            touch_pos={x=x,y=y} 
            if self.canListernList then
                local index = #self.canListernList
                local layer = self.canListernList[index]
                if layer then
                    local boolean = isClickSprite(layer.city_award,touch_pos.x,touch_pos.y)
                    if boolean and self:calTimeReduce(self.awardCD) == 0 and self:canGetAward() then
                        self:showWaiting()
                        NetReq.War_drawStay({po=layer.data.cityId})
                        return true
                    end
                end
                for i,v in ipairs(self.canListernList) do
                    if i == index then return end --最后一个不进行检测
                    local boolean = isClickSprite(self.canListernList[i].city_guang,touch_pos.x,touch_pos.y)
                    if boolean then
                        self:showWaiting()
                        NetReq.War_attackCity({po=self.canListernList[i].data.cityId})
                        return true
                    end
                end
            end
        elseif e == "moved" then
            if touch_pos then
            end
        else    
            if touch_pos then           
                touch_pos = nil
            end
        end
        return true
    end

    

    --领取奖励回调
    function TheCountryWarFightUIPanel_getAwardNetCall(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            Tips("领取奖励成功")
            self:GetThing(msgObj.dt.dr.re)
        elseif msgObj.rc == 2003 then
            Tips("国战没开始")
        elseif msgObj.rc == 2008 then
            Tips("时间没到")
        else
            Tips("服务端返回："..msgObj.rc)
        end
    end

    --战斗回调
    function TheCountryWarFightUIPanel_fightCityCall(msgObj,fightResult)
        self:hideWaiting()
        if msgObj.rc == 1000  then
            if self.seePersonNum == true then self.seePersonNum = false end
            --数据处理
            local info = DataTranslater.updateCityWarInfo(msgObj.dt.uws,DataManager.getCurUserWarInfo())
            DataManager.setCurUserWarInfo(info)
            if fightResult then
                LayerManager.jump("TheCountryWarFightUIPanel","FightPanel",{fightResult=fightResult})
                MarqueeWar.Close()
                -- if UserInfoUIPanel_setMarQueen then
                --     UserInfoUIPanel_setMarQueen()
                -- end
            else
                TheCountryWarFightUIPanel_initUI()
            end
        elseif msgObj.rc == 2009 then
            Tips("城池选择错误")
            TheCountryWarFightUIPanel_initUI()
        elseif msgObj.rc == 3001 then
            Tips("行动cd冷却中")
        else
            Tips("服务器返回："..msgObj.rc)
        end
    end

    --声望刷新
    function TheCountryWarFightUIPanel_popReflesh()
        TheCountryWarFightUIPanel_setShengWang(DataManager.getPop())
    end

    --结束提醒
    function TheCountryWarFightUIPanel_warEndCall()
        self:endNotice()
    end

    --战报回调后刷新界面
    function TheCountryWarFightUIPanel_fightRefleshData()
        TheCountryWarFightUIPanel_netRefleshData()
    end

    --创建出战报信息
    function TheCountryWarFightUIPanel_fightResultCall()
        self.selfFightLayer:removeAllChildrenWithCleanup(true)
        local fight = DataManager.getFight()--获取战报
        local selfList = {}
        for i,v in ipairs(fight) do
            local selfJian = self:createJian(fight[i])
            table.insert(selfList,selfJian)
        end
        local offx = 300
        local offy = 610
        for i,v in ipairs(selfList) do
            self.selfFightLayer:addChild(selfList[i])
            selfList[i]:setPosition(ccp(offx+i*45,offy))
        end
    end
    TheCountryWarFightUIPanel_fightResultCall()

    --设置国家
    function TheCountryWarFightUIPanel_setCountry(countruyID)
        if countruyID == TheCountryWarUnit_Qunxiong_ID then self.panel.country_name_img:setTexture(CCTextureCache:sharedTextureCache():addImage("war/country_qun.png"))
        elseif countruyID == TheCountryWarUnit_Weiguo_ID then self.panel.country_name_img:setTexture(CCTextureCache:sharedTextureCache():addImage("war/country_wei.png"))
        elseif countruyID == TheCountryWarUnit_Shuguo_ID then self.panel.country_name_img:setTexture(CCTextureCache:sharedTextureCache():addImage("war/country_shu.png"))
        elseif countruyID == TheCountryWarUnit_Wuguo_ID then self.panel.country_name_img:setTexture(CCTextureCache:sharedTextureCache():addImage("war/country_wu.png"))
        end
    end

    --设置title上面的东西
    function TheCountryWarFightUIPanel_setTitle(path)
        self.panel.war_time_txt:setTexture(CCTextureCache:sharedTextureCache():addImage(path))
    end

    --设置个人防御次数
    function TheCountryWarFightUIPanel_setDefWinTimes(times)
        self.panel.personal_de_win:setString("个人防御胜利:"..times.."/10")
    end

    --设置个人胜利次数
    function TheCountryWarFightUIPanel_setPersonWinTimes(times)
        self.panel.personal_at_win:setString("个人攻击胜利:"..times)
    end

    --设置复活时间
    function TheCountryWarFightUIPanel_setLiftTimes(times)
        if self.reFightPanel and self.reFightPanel.liftText then
            self.reFightPanel.liftText:setString(times)
        end
    end

    --设置鼓舞次数
    function TheCountryWarFightUIPanel_setInspireTimes(times)
        self.panel.inspire_cd:setString("鼓舞次数:"..times.."/10")
    end

    --设置领奖cd
    function TheCountryWarFightUIPanel_setAwardCD(cd)
        self.panel.award_cd:setString("领奖冷却中 "..cd)
    end

    --设置鼓舞cd
    function TheCountryWarFightUIPanel_setInspireCD(cd)
        self.panel.inspire_cd:setString("鼓舞冷却中 "..cd)
    end

    --设置行动cd
    function TheCountryWarFightUIPanel_setActionCD(cd)
        self.panel.action_cd:setString(cd)
    end

    --设置国战结束cd
    function TheCountryWarFightUIPanel_setWarEndCD(cd)
        self.panel.war_end_time:setString(cd)
    end

    --设置声望个数
    function TheCountryWarFightUIPanel_setShengWang(value)
        self.panel.shengwang_txt:setString(value)
    end

    TheCountryWarFightUIPanel_setShengWang(DataManager.getPop())


    --退出国战
    function TheCountryWarFightUIPanel_exitWarPanel()
        -- DataManager.clearWarData() --不用清除数据
        NetReq.War_exitWar()
        LayerManager.back("TheCountryWarFightUIPanel","HomePanel")
        MarqueeWar.Close()
        -- if UserInfoUIPanel_setMarQueen then
        --  UserInfoUIPanel_setMarQueen()
        -- end
    end

    --用户操作回调该函数  参数为一个字符串
    function TheCountryWarFightUIPanel_userActCall(key)
        if key == "button_coin_inspire" then --鼓舞
            self:inspire()
        elseif key == "button_coin_look" then --查看
            self:look()
        elseif key == "button_reduce_cd" then --减cd
            self:removeActionCD()
        elseif key == "exchange" then
            require("WarExchangeUIPanel")
            local p = WarExchangeUIPanel:New()
            local panel1 =p:Create()
            p:Show()
            self.panel.layer:addChild(panel1.layer) 
        elseif key == "rank" then
            require("WarRankUIPanel")
            local p = WarRankUIPanel:New()
            local panel1 =p:Create()
            p:Show()
            self.panel.layer:addChild(panel1.layer) 
        end
    end

    --刷新data数据
    function TheCountryWarFightUIPanel_reFreshData()
        self.warInfo = DataManager.getWarInfo()
        self.endTime = self.warInfo.warEndTime
        self.startTime = self.warInfo.warStartTime
        local showWarInfo = nil
        if self.warIsStart == true then
            showWarInfo = self.warInfo.curUserWarInfo
        else
            showWarInfo = self.warInfo.lastUserWarInfo
        end
        if showWarInfo then 
            self.awardCD = showWarInfo.drawTime
            self.inspireCD = showWarInfo.inspireCD
            self.actionCD = showWarInfo.actionTime
            self.liftCD = showWarInfo.liftTime
        end
    end

    --是否需要弹出报名界面
    function TheCountryWarFightUIPanel_needToSignUp()
        if self.warIsStart == true and self.warInfo.curUserWarInfo == nil then
            self:Hide()
            self:Release()
            LayerManager.jump("TheCountryWarFightUIPanel","TheCountryWarSignUpUIPanel",{endTime = self.endTime , cannotSignUpList = self.warInfo.cannotSignUpList})
            MarqueeWar.Close()
        end
    end

    --清除ui
    function TheCountryWarFightUIPanel_clearUI()
        for i,v in ipairs(self.cityList) do
            local layer = self.cityList[i]
            layer.city_guang:setVisible(false)
            layer.city_award:setVisible(false)
            layer.city_country:setVisible(false)
            layer.mine:setVisible(false)
        end
        TheCountryWarFightUI_embedAllEvent(true)
    end

    --初始化界面
    function TheCountryWarFightUIPanel_reInitUI()
        --关闭并且启动计时器
        self:stopOnlineTimer()
        self:startOnlineTimer()
        --初始化用户信息
        local showWarInfo = nil
        local city = nil
        if self.warIsStart == true then
            TheCountryWarFightUI_embedAllEvent(true)
            TheCountryWarFightUIPanel_setTitle("war/war_end_time.png")
            showWarInfo = self.warInfo.curUserWarInfo
            city = self.warInfo.allCityStatu
        else
            TheCountryWarFightUI_embedAllEvent(false)
            TheCountryWarFightUIPanel_setTitle("war/war_start_time.png")
            showWarInfo = self.warInfo.lastUserWarInfo
            city = self.warInfo.lastAllCityStatu
        end
        if showWarInfo then
            TheCountryWarFightUIPanel_setCountry(showWarInfo.countryID)
            TheCountryWarFightUIPanel_setDefWinTimes(showWarInfo.myDefenseNum)
            TheCountryWarFightUIPanel_setPersonWinTimes(showWarInfo.myAttackNum)
            TheCountryWarFightUIPanel_setInspireTimes(showWarInfo.inspireNum)

            --当前用户在那个城池
            local layer = self:getCountryLayerByCountryID(showWarInfo.point)
            self:setMine(layer)
            local list = self:getCanFightListByCountryID(showWarInfo.point)
            local layerList = self:getLayerList(list)
            self:setCanFight(layerList)
            table.insert(layerList,layer) --最后一个层为点击奖励层
            self.canListernList = {}
            self.canListernList = layerList
        end
        if city then --所以城池处理
            self:setCountryHas(city,self.seePersonNum)
        end
    end

    --初始化UI
    function TheCountryWarFightUIPanel_initUI()
        self.warIsStart = self:calTimeReduce(DataManager.getWarInfo().warStartTime) == 0 --距离开始倒计时没有时间的时候就国战开始了
        TheCountryWarFightUIPanel_reFreshData()
        TheCountryWarFightUIPanel_clearUI()
        TheCountryWarFightUIPanel_reInitUI()
        TheCountryWarFightUIPanel_needToSignUp()
    end

    --进入国战回调
    function TheCountryWarFightUIPanel_enterNetCall(msg)
        self:hideWaiting()
        if msg.rc == 1000 then
            TheCountryWarFightUIPanel_initUI()
        elseif msg.rc == 2006 then
            Tips("等级不够")
            LayerManager.back("TheCountryWarFightUIPanel","HomePanel")
            MarqueeWar.Close()
        else
           Tips("服务端返回："..msg.rc)
            NetReq.War_exitWar()
            LayerManager.back("TheCountryWarFightUIPanel","HomePanel")
            MarqueeWar.Close()
        end
    end

    --每次操作需刷新整个页面数据
    function TheCountryWarFightUIPanel_netRefleshData()
        self:showWaiting()
        NetReq.War_getCDAndAttackNum()
    end

    --刷新页面回调
    function TheCountryWarFightUIPanel_netRefleshCall(msgObj)
        self:hideWaiting()
        TheCountryWarFightUIPanel_initUI()
    end

    --鼓舞后回调
    function TheCountryWarFightUIPanel_netInspireCD(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then --鼓舞成功
            Tips("鼓舞成功")
            TheCountryWarFightUIPanel_netRefleshData()
        elseif msgObj.rc == 2004 then --元宝不足
            Tips("元宝不足")
        elseif msgObj.rc == 2007 then --鼓舞次数已达到上限
            Tips("鼓舞次数已达到上限")
        elseif msgObj.rc == 3002 then
            Tips("鼓舞cd中")
        else
            Tips("服务器返回："..msgObj.rc)
        end
    end

    --查看回调
    function TheCountryWarFightUIPanel_lookCall(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            Tips("查看成功")
            self.seePersonNum = true
            TheCountryWarFightUIPanel_initUI()
        elseif msgObj.rc == 2004 then
            Tips("元宝不足")
        else 
            Tips("服务端返回："..msgObj.rc)
        end
    end

    --清楚复活cd
    function TheCountryWarFightUIPanel_clearLimitCDCall(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            Tips("清除cd成功")
            TheCountryWarFightUIPanel_netRefleshData()
        elseif msgObj.rc == 2004 then
            Tips("元宝不足")
        elseif msgObj.rc == 2010 then
            Tips("当前没有可以结束的行动CD")
        else
            Tips("服务器返回："..msgObj.rc)
        end
    end

    --清除活动cd回调
    function TheCountryWarFightUIPanel_clearCdNetCall(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            Tips("清除cd成功")
            TheCountryWarFightUIPanel_netRefleshData()
        elseif msgObj.rc == 2004 then 
            Tips("元宝不足")
        elseif msgObj.rc == 2005 then
            Tips("银币不足")
        elseif msgObj.rc == 3006 then
            Tips("银币清空次数已用完")
        elseif msgObj.rc == 2010 then
            Tips("当前没有可以结束的行动CD")
        else
            Tips("服务器返回："..msgObj.rc)
        end
    end

    --刷新所有城池
    function TheCountryWarFightUIPanel_refleshAllCity()
        TheCountryWarFightUIPanel_initUI()
    end

    --刷新防御胜利次数
    function TheCountryWarFightUIPanel_refleshDefNum()
        TheCountryWarFightUIPanel_initUI()
    end

    --初始化城池
    function TheCountryWarFightUIPanel_initCity()
        self.cityList = {}
        for i,v in ipairs(self.staticWarCity) do 
            local layer = self:createCity(self.staticWarCity[i])
            self.cityLayer:addChild(layer)
            table.insert(self.cityList,layer)
        end
    end

    --所有按钮注册事件
    function TheCountryWarFightUIPanel_registerScript()
        self.panel.button_coin_inspire_btn.item:registerScriptTapHandler(function() TheCountryWarFightUIPanel_userActCall("button_coin_inspire") end)
        self.panel.button_coin_look_btn.item:registerScriptTapHandler(function() TheCountryWarFightUIPanel_userActCall("button_coin_look") end)
        self.panel.button_exit_war_btn.item:registerScriptTapHandler(function() TheCountryWarFightUIPanel_exitWarPanel() end)
        self.panel.button_reduce_cd_btn.item:registerScriptTapHandler(function() TheCountryWarFightUIPanel_userActCall("button_reduce_cd") end)
        self.panel.button_exchange_btn.item:registerScriptTapHandler(function() TheCountryWarFightUIPanel_userActCall("exchange") end)
        self.panel.button_rank_btn.item:registerScriptTapHandler(function() TheCountryWarFightUIPanel_userActCall("rank") end)
    end
    TheCountryWarFightUIPanel_registerScript()
    TheCountryWarFightUIPanel_initCity()
    local helper = WidgetHelper.createRaiders(13,6,550) --添加帮助按钮 帮助信息需要修改JSON文件
    helper:setScale(0.8)
    self.panel.layer:addChild(helper)
    if self.needCallEnter == true then
        self:showWaiting()
        NetReq.War_enter()
    else
        TheCountryWarFightUIPanel_netRefleshData()
    end
    self.cityLayer:registerScriptTouchHandler(TheCountryWarFightUIPanel_Ontouch,false,-128,true)
    self.cityLayer:setTouchEnabled(true)
    
    -- if UserInfoUIPanel_setMarQueen then
    --     UserInfoUIPanel_setMarQueen(self.panel.layer)
    -- end

    --创建一个notice
    self.notice = self:createEndNotice()
    self.panel.layer:addChild(self.notice)
    self.notice:setVisible(false)
    return self.panel
end

function TheCountryWarFightUIPanel:getLayerList(listID)
    local list = {}
    for i,v in ipairs(listID) do
        local a = self:getCountryLayerByCountryID(listID[i])
        table.insert(list,a)
    end
    return list
end

--创建出剑的
function TheCountryWarFightUIPanel:createJian(data)
     local function jian_click()
         local data = data
         self:createFightResult(data)
     end
     local button = createMenuItem('war/jian_nor.png', 'war/jian_pre.png',240,400, jian_click, nil,"war/jian_dis.png")
     return button
end

--设置自己的位置  传入一个layer对象  该对象是个整体的国家对象
function TheCountryWarFightUIPanel:setMine(layer,lastLayer)
    if layer then
        layer['mine']:setVisible(true)
    end
    if lastLayer then
        lastLayer['mine']:setVisible(false)
    end
end

--设置可以攻打城池  上一次的重置回去
function TheCountryWarFightUIPanel:setCanFight(layerList,lastLayerList)
    if lastLayerList then
        for i,v in ipairs(lastLayerList) do
            local layer = lastLayerList[i]
            layer.canFight = false
            layer['city_guang']:setVisible(false)
        end
    end
    if layerList then
        for i,v in ipairs(layerList) do
            local layer = layerList[i]
            layer.canFight = true
            layer['city_guang']:setVisible(true)
        end
    end
end

--清楚所有的国家国旗信息信息
function TheCountryWarFightUIPanel:clearAllCountry()
    for i,v in ipairs(self.cityList) do 
        local layer = self.cityList[i]
        layer['city_country']:setVisible(false)
    end
end

--设置国家国旗
function TheCountryWarFightUIPanel:setLayerCountry(layer,countruyID)
    if layer then
        layer['city_country']:setVisible(true)
        if countruyID == TheCountryWarUnit_Qunxiong_ID then layer['city_country']:setTexture(CCTextureCache:sharedTextureCache():addImage("war/qun_flag.png"))
        elseif countruyID == TheCountryWarUnit_Weiguo_ID then layer['city_country']:setTexture(CCTextureCache:sharedTextureCache():addImage("war/wei_flag.png"))
        elseif countruyID == TheCountryWarUnit_Shuguo_ID then layer['city_country']:setTexture(CCTextureCache:sharedTextureCache():addImage("war/shu_flag.png"))
        elseif countruyID == TheCountryWarUnit_Wuguo_ID then layer['city_country']:setTexture(CCTextureCache:sharedTextureCache():addImage("war/wu_flag.png"))
        else
            layer['city_country']:setVisible(false)
        end
    end
end

--设置那个国家占领
function TheCountryWarFightUIPanel:setCountryHas(list,boolean)
    for i,v in ipairs(list) do
        local layer = self:getCountryLayerByCountryID(list[i].point)
        if layer then
            self:setLayerCountry(layer,list[i].countryID)
            layer['city_pn']:setVisible(boolean)
            local num = layer.data.cityFull
            local personNum =  tonumber(DataManager.getLookCityInfoByPoint(list[i].point) or 0)
            if num < personNum then
                layer['city_pn']:setString(num.."+")
            else
                layer['city_pn']:setString(personNum)
            end
        end
    end
end

--创建一个city     此city包含一个国家整体对象  城池图标  城池名图标  国旗  奖励图标  当前我的位置
function TheCountryWarFightUIPanel:createCity(info)
    local layer = CCLayer:create()
    layer['data'] = info
    layer.canFight = false
    local city = CreateCCSprite("war/"..info.cityImg) --城池图标
    city:setPosition(ccp(info.centerXPoint,info.centerYPoint))
    local city_guang = CreateCCSprite("war/guang_"..info.cityImg) --城池发光图标
    city_guang:setPosition(ccp(info.centerXPoint,info.centerYPoint))
    local city_name = CreateCCSprite("war/cityname/"..info.cityNameImg) --名字
    city_name:setPosition(ccp(info.centerXPoint + info.nameRelativeXPoint,info.centerYPoint + info.nameRelativeYPoint)) --名字位置
    local city_country = CreateCCSprite("war/wu_flag.png") --国家国旗
    city_country:setPosition(ccp(info.centerXPoint + info.bannerRelativeXPoint, info.centerYPoint +  info.bannerRelativeYPoint))
    local city_award = CreateCCSprite("war/shang.png") --奖励图标
    city_award:setPosition(ccp(info.centerXPoint,info.centerYPoint))
    local mine = CreateCCSprite("war/minePositon.png") --我的位置
    mine:setPosition(ccp(info.centerXPoint + info.markRelativeXPoint, info.centerYPoint +info.markRelativeYPoint))
    -- local city_pn =  CreateLabel("0人",nil,13,ccc3(0,31,86))
    local city_pn = CCLabelBMFont:create("","fnt/num_16_white_new.fnt") 
    city_pn:setPosition(ccp(info.centerXPoint - 8,info.centerYPoint + 20))
    layer:addChild(city_pn,3)
    layer:addChild(city,0)
    layer:addChild(city_guang,1)
    layer:addChild(city_award,1)
    layer:addChild(city_country,1)
    layer:addChild(city_name,2)
    layer:addChild(mine,2)
    --展示需要隐藏
    city_guang:setVisible(false)
    city_award:setVisible(false)
    city_country:setVisible(false)
    mine:setVisible(false)
    city_pn:setVisible(false)
    layer['city_guang'] = city_guang
    layer['city_award'] = city_award
    layer['city_country'] = city_country
    layer['city'] = city
    layer['mine'] = mine
    layer['city_pn'] = city_pn
    return layer
end

--根据城池ID 获取可攻打城池
function TheCountryWarFightUIPanel:getCanFightListByCountryID(id)
    for i,v in ipairs(self.staticWarCity) do 
        if tonumber(self.staticWarCity[i].cityId) == id or tostring(self.staticWarCity[i].cityId) == id then
            local data = Split(self.staticWarCity[i].attackCity,",")
            return data
        end
    end
end

--根据城池ID获取城池的层
function TheCountryWarFightUIPanel:getCountryLayerByCountryID(id)
    for i,v in ipairs(self.cityList) do 
        if tonumber(self.cityList[i].data.cityId) == id or tostring(self.cityList[i].data.cityId) == id then
            return self.cityList[i]
        end
    end
end

--获取东西显示
function TheCountryWarFightUIPanel:GetThing(num)
    TheCountryWarFightUIPanel_netRefleshData()
    local function enterYes(num)
    end
    self.alertDialog = DialogPanel.ShowMsg("恭喜您获得"..(num or 0).."点声望，您是守护本城的功臣！",1,enterYes,nil,nil,nil)
end

--结束提醒
function TheCountryWarFightUIPanel:createEndNotice()
    local function endCall() 
        self.notice:setVisible(false)
    end
    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(480,800))
    local cc1 = CreateCCSprite("war/lift_kuang.png")
    local cc2 = CreateCCSprite("war/end_txt.png")
    local button = createMenuItem('common/button174_normal.png', 'common/button174_pressed.png',0,0, endCall, nil,nil)
    local cc3 = CreateCCSprite("common/button_txt_sure.png") 
    layer:addChild(cc1)
    layer:addChild(cc2)
    layer:addChild(button)
    layer:addChild(cc3)
    cc1:setPosition(ccp(240,400))
    cc2:setPosition(ccp(240,430))
    button:setPosition(ccp(240,360))
    cc3:setPosition(ccp(240,360))
    return layer
end

--结束提醒
function TheCountryWarFightUIPanel:endNotice()
    MarqueeWar.Close()
    Tips("国战结束")
    self.notice:setVisible(true)
    if LayerManager.getWiderLayer() then
        LayerManager.getWiderLayer():Hide()
        LayerManager.getWiderLayer():Release()
    end
    LayerManager.back("TheCountryWarFightUIPanel","HomePanel")
    -- if UserInfoUIPanel_setMarQueen then
    --     UserInfoUIPanel_setMarQueen()
    -- end
    -- DialogPanel.ShowMsg("国战已结束！",1,endCall,nil,nil,nil)
end

--消除行动冷切cd窗口创建
function TheCountryWarFightUIPanel:removeActionCD()
    local function removecd(callNum)
        if callNum == 1 then
            self:showWaiting()
            NetReq.War_clearActionCD({ct = 1})
        elseif callNum == 2 then
            self:showWaiting()
            NetReq.War_clearActionCD({ct = 0})
        end
    end
    self.alertDialog = DialogTwoButtonUIPanel.ShowMsg("选择消除行动时间的方式冷却",2,removecd,"war/remove_30.png","war/remove_all.png","war/okPay.png")
end
--侦查消费提醒
function TheCountryWarFightUIPanel:look()
    local function lookAll()
        self:showWaiting()
        NetReq.War_look()
    end
    self.alertDialog = DialogPanel.ShowMsg("是否消耗元宝进行侦查？只显示当时城池数。",1,lookAll,"war/coin_10.png",nil,"war/okPay.png")
end

--元宝鼓舞
function TheCountryWarFightUIPanel:inspire()
    local function inspireCall()
        self:showWaiting()
        NetReq.War_inspire()
    end
    self.alertDialog = DialogPanel.ShowMsg("是否消耗元宝进行鼓舞？",1,inspireCall,"war/coin_20.png",nil,"war/okPay.png")
end

--点击战报的时候
function TheCountryWarFightUIPanel:createFightResult(data)
    DataManager.removeFight(data)
    if LayerManager.getWiderLayer() then
        LayerManager.getWiderLayer():Hide()
        LayerManager.getWiderLayer():Release()
    end
    TheCountryWarFightUIPanel_fightResultCall()
    local function clickFight()
        local fightResult =  DataTranslater.tranWarFight(data)
        MarqueeWar.Close()
        LayerManager.jump("TheCountryWarFightUIPanel","FightPanel",{fightResult=fightResult})
    end
    local value = ""
    local function getCountry()
        if tonumber(data.acid) == TheCountryWarUnit_Shuguo_ID then value = "蜀国"
        elseif tonumber(data.acid) == TheCountryWarUnit_Wuguo_ID then value = "吴国"
        elseif tonumber(data.acid) == TheCountryWarUnit_Qunxiong_ID then value = "群雄"
        elseif tonumber(data.acid) == TheCountryWarUnit_Weiguo_ID then value = "魏国"
        end
    end
    getCountry() 
    local country = value
    local name = data.aun
    if  data.isc == 0 then --必须是防守方才能收到战报
        if data.rf == 1 then 
            self.alertDialog = DialogPanel.ShowMsg("你被"..country.."玩家"..name.."打败了，被送回大本营!",1,clickFight,"war/chakan.png")
        else
            self.alertDialog = DialogPanel.ShowMsg(country.."玩家"..name.."攻打了你，你赢了，城池安然无恙",1,clickFight,"war/chakan.png")
        end
    else
        Tips("战报错误")
    end
end


--更新时间
function TheCountryWarFightUIPanel:updateTime()
  local time = self.warIsStart and self.endTime or self.startTime
  local warEndTimeTime = self:calTimeReduce(time) --结束时间
  -- local warInspireCD = self:calTimeReduce(self.inspireCD)       --鼓舞倒计时
  local warAwardCD = self:calTimeReduce(self.awardCD) --领奖倒计时
  local warActionCD = self:calTimeReduce(self.actionCD) --行动倒计时
  local warLiftCD = self:calTimeReduce(self.liftCD) --复活cd
  TheCountryWarFightUIPanel_setWarEndCD(TheCountryWarFightUIPanel.time_tostring(warEndTimeTime))
  TheCountryWarFightUIPanel_setActionCD(TheCountryWarFightUIPanel.time_tostring_else(warActionCD))
  -- TheCountryWarFightUIPanel_setInspireCD(TheCountryWarFightUIPanel.time_tostring_else(warInspireCD))
  TheCountryWarFightUIPanel_setAwardCD(TheCountryWarFightUIPanel.time_tostring_else(warAwardCD))
  TheCountryWarFightUIPanel_setLiftTimes(TheCountryWarFightUIPanel.time_tostring(warLiftCD))
  if warLiftCD > 0 then
    self:closeAllDialog()
     if self.reFightPanel == nil then
        self.reFightPanel = TheCountryWarRefightUIPanel:New()
        local pp = self.reFightPanel:Create()
        self.reFightPanel:Show()
        self.panel.layer:addChild(self.reFightPanel.panel.layer)
    end
  else
    if self.reFightPanel then
        self.reFightPanel:Hide()
        self.reFightPanel:Release()
        self.reFightPanel = nil
    end
  end
  --可以领奖了
  if warAwardCD <= 0 and self.warIsStart == true then
      if self:canGetAward() then
            self:getCountryLayerByCountryID(self.warInfo.curUserWarInfo.point)['city_award']:setVisible(true)
      else
            self:getCountryLayerByCountryID(self.warInfo.curUserWarInfo.point)['city_award']:setVisible(false)
      end
  end
  if warEndTimeTime == 0 and self.warIsStart == false then
        self:showWaiting()
        NetReq.War_enter()
  end
end

--关闭所有窗口
function TheCountryWarFightUIPanel:closeAllDialog()
    if self and self.alertDialog then
         self.alertDialog:Release()
    end
end


--是否属于领奖城池
function TheCountryWarFightUIPanel:canGetAward()
    if self.warIsStart == false then return false end
    if self.warInfo.curUserWarInfo and  tonumber(self.warInfo.curUserWarInfo.point) ~= 11 and tonumber(self.warInfo.curUserWarInfo.point) ~=  15 and tonumber(self.warInfo.curUserWarInfo.point) ~=  51 and tonumber(self.warInfo.curUserWarInfo.point) ~= 55 then
        return true
    end
    return false
end


--启动在线计时
function TheCountryWarFightUIPanel:startOnlineTimer()
    self.onlineTimerAnim = CreateBlankCCSprite()
    local animation = CCAnimation:createWithSpriteFrames(nil,1)
    local arr = CCArray:create()
    arr:addObject(CCAnimate:create(animation))
    arr:addObject(CCDelayTime:create(0.1))
    arr:addObject(CCCallFunc:create(function() self:updateTime() end))
    self.onlineTimerAction = CCRepeatForever:create(CCSequence:create(arr))
    self.panel.layer:addChild(self.onlineTimerAnim)
    self.onlineTimerAnim:runAction(self.onlineTimerAction)
end

--停止在线计时
function TheCountryWarFightUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

--计算结束倒计时
function TheCountryWarFightUIPanel:calTimeReduce(time)
    --使用当前的系统时间减去启动时的系统时间
    local currentTime = DataManager.getServerSystemTimeNow() / 1000
    local restTime = time / 1000
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--时间转换 remainTime为秒数
function TheCountryWarFightUIPanel.time_tostring(remainTime)
  local h = math.floor(remainTime/60/60)
  local m = math.floor(remainTime/60) % 60
  local s = math.floor(remainTime) % 60
  return string.format("%02d:%02d:%02d",h,m,s)
end

--时间转换2
function TheCountryWarFightUIPanel.time_tostring_else(remainTime)
  local m = math.floor(remainTime/60) % 60
  local s = math.floor(remainTime) % 60
  return string.format("%02d:%02d",m,s)
end

--退出
function TheCountryWarFightUIPanel:Release()
    self:closeAllDialog()
    self:hideWaiting() --导致卡死的问题修复
    if self.panel then
        self:Hide()
        self.panel.layer:removeFromParentAndCleanup(true)
        self.panel = nil
        self = nil
    end
end

--隐藏
function TheCountryWarFightUIPanel:Hide()
    if self.panel then
        self.panel.layer:setVisible(false)
        self.panel.layer:setTouchEnabled(false)
    end 
end

--显示
function TheCountryWarFightUIPanel:Show()
    if self.panel then
        self.panel.layer:setVisible(true)
        -- self.panel.layer:registerScriptTouchHandler(TheCountryWarFightUIPanel_Ontouch,false,-128,true)
        self.panel.layer:registerScriptTouchHandler(function(e,x,y)return true end,false,-128,true)
        self.panel.layer:setTouchEnabled(true)
    end
end

function TheCountryWarFightUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)    
end

function TheCountryWarFightUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end