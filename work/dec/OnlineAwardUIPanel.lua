--道具详情页面
OnlineAwardUIPanel = {
panel=nil,
needOnlineTime=0,   --在线时长
isTimeToGetAward = 0,  --是否可以领奖 0 不可以，1可以
onlineTimerAnim = nil,      --计时器Anim
onlineTimerAction = nil,    --计时器Action
clickType = 0,              --按钮点击类型  0表示关闭，1表示领奖
}


function OnlineAwardUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function OnlineAwardUIPanel:Create(para)
   
    local p_name = "OnlineAwardUI"
    local panel = Panel:New()
    local user_info = DataManager.getUserInfo()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    function OnlineAwardUIPanel_Ontouch(e,x,y)
        return true
    end

    --领取奖励回调函数
    function OnlineAwardUIPanel_NetResponseCallBack(msgObj)
        --隐藏网络请求界面
        self:hideWaiting()
        --将奖品进行保存
        if msgObj.rc == 1000 then
            --保存返回的在线礼包信息
            DataManager.saveOnlineAwardInfo(msgObj.dt.olgb) 
            --保存奖励道具
            if msgObj and msgObj.dt.dr then
                local heroList = msgObj.dt.dr.hls --获得的武将列表
                local equipList = msgObj.dt.dr.eqs--获得的装备列表
                local toolList = msgObj.dt.dr.tls--获得的材料列表
                if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
                if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
                if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
            end
            --领取奖励后刷新宝箱界面
            if HomePanel_refresh_gold_box then
                HomePanel_refresh_gold_box()
            end
            Tips("恭喜您，领取奖励成功！")
            --关闭详情页面
            self:Hide() 
            self:Release() 
        else
            Tips("还未到奖励领取时间！")
            --关闭详情页面
            self:Hide() 
            self:Release() 
        end
    end

    --领取奖励按钮被点击
    function button_getAward_click()
        self:showWaiting()
        NetReq.Activity_receiveOnlineGiftBag()
    end

    --关闭按钮被点击
    function button_close_click()     
        self:Hide() 
        self:Release() 
    end

    self.needOnlineTime = para.needOnlineTime --剩余领奖时间
    if self.needOnlineTime <= 0 then --表示可以领奖
        self.isTimeToGetAward = 1
    else
        self.isTimeToGetAward = 0
    end
    --初始化在线礼包
    self:initOLGB()
    --初始化主界面
    self:initMainPageView()
    --注册按钮点击事件
    self.panel.button_img_btn.item:registerScriptTapHandler(button_getAward_click)
    self.panel.button_close_btn.item:registerScriptTapHandler(button_close_click)

    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--初始化显示礼包内容
function OnlineAwardUIPanel:initOLGB()
    local info = DataManager.getOnlineAwardInfo()
    local subType = info.subType  --获取礼包ID
    --获取礼包详情tab
    local gifts = DataManager.getGiftInfo(subType)
    for i=1,#gifts do
        --设置礼品描述
        self.panel["good_txt"..i]:setString("X"..gifts[i].toolNum)
        self.panel["good_name"..i]:setString(gifts[i].name)
         --toolType 1代表金币，2代表银币，只有这两个是需要特殊处理
        if gifts[i].toolType == 1 or gifts[i].toolType == 2 
            or gifts[i].toolType == 6 or gifts[i].toolType == 7 then
            if gifts[i].toolType == 1 then --金币
                --设置礼物图片
                local icon_sprite = CreateCCSprite(gifts[i].icon) 
                self.panel["good_bg"..i]:setTexture(icon_sprite:getTexture())
            elseif gifts[i].toolType == 2 then --银币
                --设置礼物图片
                local icon_sprite = CreateCCSprite(gifts[i].icon) 
                self.panel["good_bg"..i]:setTexture(icon_sprite:getTexture())
            elseif gifts[i].toolType == 6 then --武将背包
                --设置礼物图片
                local icon_sprite = CreateCCSprite(gifts[i].icon) 
                self.panel["good_bg"..i]:setTexture(icon_sprite:getTexture())
            elseif gifts[i].toolType == 7 then --装备背包
                --设置礼物图片
                local icon_sprite = CreateCCSprite(gifts[i].icon) 
                self.panel["good_bg"..i]:setTexture(icon_sprite:getTexture())
            end
        else
			local icon_sprite = CreateCCSprite(gifts[i].icon) 
            self.panel["good_bg"..i]:setTexture(icon_sprite:getTexture())
        end
    end
end

--初始化界面
function OnlineAwardUIPanel:initMainPageView()
    if self.isTimeToGetAward == 1 then 
        --显示可以领取奖励界面
        self:getAwardView()
    else
        --显示不可以领取奖励界面
        self:waitForGetAwardView()
    end
end

--显示领取奖励的界面
function OnlineAwardUIPanel:getAwardView()
    --设置按钮点击类型
    self.clickType = 1  --表示领奖

    self.panel.online_txt:setVisible(true)
    self.panel.fen_zhong_le_img:setVisible(true)
    -- self.panel.online_btn_txt:setVisible(true)
    self.panel.time_txt:setVisible(true)

    self.panel.need_online_txt:setVisible(false)
    self.panel.canAward_txt_img:setVisible(false)
    -- self.panel.close_btn_txt:setVisible(false)
    self.panel.need_time_txt:setVisible(false)
    self:enableButton()

    --显示已经在线的时间
    local info = DataManager.getOnlineAwardInfo()
    if info == nil then 
        info = {} 
        info.time = 0
    end
    self.panel.time_txt:setString(""..info.time)
end

--显示时间未到的界面
function OnlineAwardUIPanel:waitForGetAwardView()
    --设置按钮点击类型
    self.clickType = 0  --表示关闭

    self.panel.online_txt:setVisible(false)
    self.panel.fen_zhong_le_img:setVisible(false)
    -- self.panel.online_btn_txt:setVisible(false)
    self.panel.time_txt:setVisible(false)

    self.panel.need_online_txt:setVisible(true)
    self.panel.canAward_txt_img:setVisible(true)
    -- self.panel.close_btn_txt:setVisible(true)
    self.panel.need_time_txt:setVisible(true)
    --时间未到，则将按钮变黑
    self:disableButton()
    --启动计时器，显示倒计时
    self:startOnlineTimer()
end

--时间未到不可领取奖励，修改按钮状态
function OnlineAwardUIPanel:disableButton(  )
    local sprite = CreateCCSprite("common/button154_disable.png") 
    self.panel.button_img:setTexture(sprite:getTexture())
    self.panel.button_img_btn:setTouchEnabled(false)
end

--可领取奖励，修改按钮状态
function OnlineAwardUIPanel:enableButton(  )
    local sprite = CreateCCSprite("common/button154_normal.png") 
    self.panel.button_img:setTexture(sprite:getTexture())
    self.panel.button_img_btn:setEnabled(true)
end

--启动在线计时（倒计时）
function OnlineAwardUIPanel:startOnlineTimer()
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
function OnlineAwardUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

--计算在线时长（倒计时）
function OnlineAwardUIPanel:calOnlineTimeReduce()
    --使用当前的系统时间减去启动时的系统时间
    local currentTime = os.time()
    local restTime = DataManager.getGameResetTime() --剩余时间
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--刷新在线时间
function OnlineAwardUIPanel:updateTime()
    self.needOnlineTime = self:calOnlineTimeReduce()
    self.panel.need_time_txt:setString(self:time_tostring(self.needOnlineTime))
    if self.needOnlineTime <= 0 then
        --可以领奖 0代表不能领奖  1代表可以领奖
        self.isTimeToGetAward = 1     
        --停止计时器，直到领取奖励回调后，如果还有奖励再开始计时
        self:stopOnlineTimer()
        --显示可以领取奖励界面
        self:getAwardView()
    end
end

--时间转换 remainTime为秒数
function OnlineAwardUIPanel:time_tostring(remainTime)
    local h = math.floor(remainTime/60/60)
    local m = math.floor(remainTime/60) % 60
    local s = math.floor(remainTime) % 60
    return string.format("%02d:%02d:%02d",h,m,s)
end

function OnlineAwardUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function OnlineAwardUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function OnlineAwardUIPanel:Release()
    self.panel.layer:removeFromParentAndCleanup(true)
    self.panel = nil
    self = nil
end

--隐藏
function OnlineAwardUIPanel:Hide()
    self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function OnlineAwardUIPanel:Show()
    self.panel.layer:setVisible(true)
    self.panel.layer:setTouchEnabled(true)
end
