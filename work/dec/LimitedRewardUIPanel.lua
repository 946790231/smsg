--fileStart
--道具详情页面
LimitedRewardUIPanel = {
panel=nil,
needOnlineTime=0,   --在线时长
isTimeToGetAward = 0,  --是否可以领奖 0 不可以，1可以
onlineTimerAnim = nil,      --计时器Anim
onlineTimerAction = nil,    --计时器Action
clickType = 0,              --按钮点击类型  0表示关闭，1表示领奖
}


function LimitedRewardUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function LimitedRewardUIPanel:Create(para)
   
    local p_name = "LimitedRewardUI"
    local panel = Panel:New()
    local user_info = DataManager.getUserInfo()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    function LimitedRewardUIPanel_Ontouch(e,x,y)
        return true
    end

    --领取奖励回调函数
    function LimitedRewardUIPanel_NetResponseCallBack(msgObj)
        --隐藏网络请求界面
        self:hideWaiting()
        --将奖品进行保存
        if msgObj.rc == 1000 then
            Tips("恭喜您，领取奖励成功！")
            --关闭详情页面
            self:Hide() 
            self:Release() 
            DataManager.saveLimOnlineReward({rt = os.time(),st = 0})--本地设置
            if HomePanel_refresh_limited_box then--如果UI存在则更新UI
				HomePanel_refresh_limited_box()
			end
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
        NetReq.Activity_getLimOnlineReward()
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

    function initUI()
    	--初始化在线礼包
	    self:initOLGB()
	    --初始化主界面
	    self:initMainPageView()
    end

    function LimitedRewardUIPanel_netCallBack()
    	self:hideWaiting()
    	initUI()
    end
    
    self:showWaiting()
    NetReq.Activity_getLimOnlineRewardList()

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
function LimitedRewardUIPanel:initOLGB()
    local limitedRewardList = DataManager.getLimitedRewardList()
    if limitedRewardList then
    	for i,v in ipairs(limitedRewardList) do
    		local icon_sprite = CreateCCSprite(v['imageId' or ''])
            local  info  = DataManager.getToolsInfoByToolTypeAndId({toolType=v.toolType , toolId = v.toolId})
    		if v['imageId'] then
    			self.panel["good_bg"..i]:setTexture(icon_sprite:getTexture())
    		end
            if v['toolNum'] then
                self.panel["good_txt"..i]:setString("X"..v['toolNum'])
            end
            if info and (info.name or info.heroName) then
                self.panel["good_name"..i]:setString(info.name or info.heroName or "")
            end
    	end
    end
end

--初始化界面
function LimitedRewardUIPanel:initMainPageView()
    if self.isTimeToGetAward == 1 then 
        --显示可以领取奖励界面
        self:getAwardView()
    else
        --显示不可以领取奖励界面
        self:waitForGetAwardView()
    end
end

--显示领取奖励的界面
function LimitedRewardUIPanel:getAwardView()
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
    local info = DataManager.getLimOnlineReward()
    if info == nil then 
        info = {} 
        info.time = 0
    end
    self.panel.time_txt:setString(""..60)--这个写死，后续进行修改
end

--显示时间未到的界面
function LimitedRewardUIPanel:waitForGetAwardView()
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
function LimitedRewardUIPanel:disableButton(  )
    local sprite = CreateCCSprite("common/button154_disable.png") 
    self.panel.button_img:setTexture(sprite:getTexture())
    self.panel.button_img_btn:setTouchEnabled(false)
end

--可领取奖励，修改按钮状态
function LimitedRewardUIPanel:enableButton(  )
    local sprite = CreateCCSprite("common/button154_normal.png") 
    self.panel.button_img:setTexture(sprite:getTexture())
    self.panel.button_img_btn:setEnabled(true)
end

--启动在线计时（倒计时）
function LimitedRewardUIPanel:startOnlineTimer()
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
function LimitedRewardUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

--计算在线时长（倒计时）
function LimitedRewardUIPanel:calOnlineTimeReduce()
   --使用当前的系统时间减去启动时的系统时间
    local currentTime = DataManager.getServerSystemTimeNow() / 1000
    local restTime = DataManager.getLimOnlineReward().rt / 1000 --领取奖励时间
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--刷新在线时间
function LimitedRewardUIPanel:updateTime()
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
function LimitedRewardUIPanel:time_tostring(remainTime)
    local h = math.floor(remainTime/60/60)
    local m = math.floor(remainTime/60) % 60
    local s = math.floor(remainTime) % 60
    return string.format("%02d:%02d:%02d",h,m,s)
end

function LimitedRewardUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function LimitedRewardUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function LimitedRewardUIPanel:Release()
    self.panel.layer:removeFromParentAndCleanup(true)
    self.panel = nil
    self = nil
end

--隐藏
function LimitedRewardUIPanel:Hide()
    self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function LimitedRewardUIPanel:Show()
    self.panel.layer:setVisible(true)
    self.panel.layer:setTouchEnabled(true)
end

--fileend
