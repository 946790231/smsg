require("ContestUnit")
ButtonScrollView={
  btnHeight = nil,
  open = false,
  multiScrollView = nil,
  index =1,
  contentHeight=0,
  contentPanel = nil,
  buttonElement = nil,
  data = nil,
  name = nil,
  groupList = {},
  onlineTimerAnim = nil,
  onlineTimerAction = nil,
  cd = nil,--当前cd
  newData = nil,--新数据
  failList = {},--输了
  nameList = {},--名字背景
  betButtonList = {},--下注界面按钮数据
  trainReport = {} ,
  button = nil
}


function ButtonScrollView:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ButtonScrollView:Create(para)
  local panel = Panel:New()
  local p_name = "EmptyUI"
  self.panel = panel 
  self.panel:InitPanel(p_name)


  local index = para.index
  local tdata = para.data
  local mine = para.mine

  --获取data数据
  function ButtonScrollView_getData(id)
      for i,v in ipairs(tdata) do
         if v.id == id or v.id == tonumber(id..'01') or v.id == tonumber(id..'02') or v.id ==  tonumber(id..'03') or v.id ==  tonumber(id..'04') then
            return v
         end
      end
  end

  self.contentPanel = Panel:New()
  local function btnClick()
      self:clickHandler()
  end
  local contenName = "EmptyUI"
  local pic 
   if index == 1 then
       contenName = "ContestStrongOneHundredAndEightUI"
       -- self.contentPanel:InitPanel(contenName)
       self.contentHeight =  75 + 16 * 35 + 40
       pic = CreateCCSprite("contest/strong_128.png")
       self.name = "contest128"
       self.data = ButtonScrollView_getData(128)
    elseif index == 2 then 
      contenName = "ContestStrongSixtyFourUI"
      -- self.contentPanel:InitPanel(contenName)
      self.contentHeight = 75 + 32 * 36 + 20
      pic = CreateCCSprite("contest/strong_64.png")
      self.name = "contest64"
      self.data = ButtonScrollView_getData(64)
    elseif index == 3 then 
       contenName = "ContestStrongThirtyTwoUI"
       -- self.contentPanel:InitPanel(contenName)
       self.contentHeight = 75 + 16 * 36
       pic = CreateCCSprite("contest/strong_32.png")
       self.name = "contest32"
       self.data = ButtonScrollView_getData(32)
    elseif index == 5 then 
      contenName = "ContestPourUI"
       -- self.contentPanel:InitPanel(contenName)
       self.contentHeight  = 75 + 62 * 8
       pic = CreateCCSprite("contest/pour.png")
       self.name = "contest0"
       self.data = ButtonScrollView_getData(0)
    elseif index == 4 then 
      contenName = "ContestStrongSixteenUI"
       -- self.contentPanel:InitPanel(contenName)
       pic = CreateCCSprite("contest/strong_16.png")
       self.contentHeight = 75 + 8 * 36
       self.name = "contest16"
       self.data = ButtonScrollView_getData(16)
    elseif index == 6 then 
       contenName = "ContestStrongEightUI"
       -- self.contentPanel:InitPanel(contenName)
        pic = CreateCCSprite("contest/strong_8.png")
       self.contentHeight = 75 + 4 * 36
       self.name = "contest8"
       self.data = ButtonScrollView_getData(8)
    elseif index == 7 then 
       contenName = "ContestStrongFourUI"
       -- self.contentPanel:InitPanel(contenName)
        pic = CreateCCSprite("contest/strong_4.png")
       self.contentHeight = 75 + 2 * 36
       self.name = "contest4"
       self.data = ButtonScrollView_getData(4)
    elseif index == 8 then 
       contenName = "ContestStrongTwoUI"
       -- self.contentPanel:InitPanel(contenName)
        pic = CreateCCSprite("contest/strong_2.png")
       self.contentHeight = 75 + 1 * 36
       self.name = "contest2"
       self.data = ButtonScrollView_getData(2)
    elseif index == 9 then 
       contenName = "ContestStrongOneUI"
        pic = CreateCCSprite("contest/strong_1.png")
       self.contentHeight = 75 + 1 * 36
       self.name = "contest1"
       self.data = ButtonScrollView_getData(1)
    end
    if mine == true then --只显示自己的界面只有一条数据
       self.contentHeight = 75 + 1 * 36
       contenName = "ContestStrongOneUI"
    end
    self.contentPanel:InitPanel(contenName)
    -- local title_btn = createMenuItem('contest/group_nor.png', '',240,400, btnClick, nil, 'contest/group_dis.png')
    local buttondata = {y=400,x=240,n='contest/group_nor.png',p='contest/group_pre.png',d='contest/group_dis.png',func=btnClick,canClick = true}
    local title_btn = CreateCCSprite(buttondata.n)
    title_btn.buttondata = buttondata
    title_btn:setPosition(ccp(buttondata.x,buttondata.y))
    self.button = title_btn
    local time =  CCLabelBMFont:create("00:00:00","fnt/num22_yellow_img.fnt") 
    local timePic = CreateCCSprite("contest/daojishi.png")
    self.panel.layer:addChild(title_btn)
    self.panel.layer:addChild(timePic)
    self.panel.layer:addChild(time)
    self.panel.layer:addChild(pic)
    self.panel.layer:addChild(self.contentPanel.layer)
    self.contentPanel.layer:setVisible(false)
    self.btnHeight = 62
    self.index = index
    self.cd = self.data and self.data.cd or 0
    timePic:setPosition(ccp(243,400))
    pic:setPosition(ccp(136,400))
    time:setPosition(ccp(360,398))
    self.buttonElement = {}
    self.buttonElement.pic = pic
    self.buttonElement.time = time
    self.buttonElement.timePic = timePic
    self.buttonElement.title_btn = title_btn

    -- function ButtonScrollView_pourBtnCall(msgObj)
    --     if msgObj.rc == 1000 then
    --         Tips("下注成功")
    --     end
    -- end

    --初始化列表  并且放入到一个table中
    function ButtonScrollView_initPanelUI()
      
    end
    ButtonScrollView_initPanelUI()
    self:initUI()
    return self.panel  
end


function ButtonScrollView:isClick(sprite,x,y)
  local contentSize = sprite:getContentSize()
  local pos_x,pos_y = sprite:getPosition() 
  pos_y = pos_y + self.panel.layer:getPositionY() + self.mutliScrollView.containerLayer:getPositionY() + self.mutliScrollView.panel.layer:getPositionY()
  local mid_w = contentSize.width/2*sprite:getScaleX()
  local mid_h = contentSize.height/2*sprite:getScaleY()

  if math.abs(x-pos_x) <mid_w and math.abs(y-pos_y)<mid_h then
    return true
  end
  return false
end

function ButtonScrollView:isClickThis(k,x,y)
   local offy =  y 
   return self:isClick(k,x,offy)
end

--点击之后回调
function ButtonScrollView:clickNameBG(cc)
   if cc.id == nil or cc.id == "" then
     cclog("has not id")
   else
     self:showWaiting()
     NetReq.Contest_getUserInfo({userId = cc.id})
   end
end

--刷新下注界面
function ButtonScrollView:reFleshUI(pvl,needAction)
  cclog("self.data.id",self.data.id)
  self.data.pvl = pvl
  ButtonScrollView_initPanelUI()
  self:initUI()
  if needAction == true then
     self:doAction()
  end
end

function ButtonScrollView:initUI()
  if not self.data then cclog("has not data") return end
      if self.data.id == QINGLONG_ID or self.data.id ==BAIHU_ID or self.data.id == ZHUQUE_ID or self.data.id == XUANWU_ID then 
         if self.contentPanel.group_name then
            local path = "contest/"..self.data.id..".png"
            local cc = CreateCCSprite(path)
            self.contentPanel.group_name:setTexture(cc:getTexture())
         end
      elseif self.data.id == XIAZHU_ID then --下注界面
         cclog("enter xiazhu panel")
         self:pourButton(true)
         self:pourButtonAddEvent()
      end
      self.failList  = {}
      self.nameList = {}
      self.betButtonList = {}
      self.trainReport = {}
      if not self.data.pvl then cclog("has not data.pvl") return end
      if self.data and self.data.pvl then
        for i,v in ipairs(self.data.pvl) do
           local group = {}
            if self.contentPanel["user_group"..i.."_name1"] and v.atid then 
               self.contentPanel["user_group"..i.."_name1"].id = v.atid
               table.insert(self.nameList,self.contentPanel["user_group"..i.."_name1"])
            end
            if self.contentPanel["user_group"..i.."_name2"] and v.deid then 
               self.contentPanel["user_group"..i.."_name2"].id = v.deid
               table.insert(self.nameList,self.contentPanel["user_group"..i.."_name2"])
            end
            if self.contentPanel["user_group"..i.."_name1_txt"] then 
               self.contentPanel["user_group"..i.."_name1_txt"]:setString(v.atname or "")
            end
            -- cclog("v.dename",v.dename)
            if self.contentPanel["user_group"..i.."_name2_txt"] then
               self.contentPanel["user_group"..i.."_name2_txt"]:setString(v.dename or "")
            end
            group.id = v.id
            group.data = v

            if self.contentPanel['user_group'..i] then
              if self["play_btn"..i] == nil then
                  local x1,y1 = self.contentPanel['user_group'..i]:getPosition()
                  local play_btn = CreateCCSprite("contest/play.png")
                  self.contentPanel.layer:addChild(play_btn,2)
                  play_btn:setPosition(ccp(x1,y1))
                  self["play_btn"..i] = play_btn
              end

              if group.data ~= nil then
                 self["play_btn"..i].data = v.id
                 self["play_btn"..i]:setVisible(true)
                 table.insert(self.trainReport , self["play_btn"..i])
              else
                 self["play_btn"..i]:setVisible(false)
              end
            end

            if v.rt and v.rt == 1 then--进攻方赢
              if self.contentPanel["user_group"..i.."_name2"]  and self.contentPanel["user_group"..i.."_name2_txt"] then
                self:setFailTxt(self.contentPanel["user_group"..i.."_name2"],self.contentPanel["user_group"..i.."_name2_txt"])
                table.insert(self.failList,self.contentPanel.fail)
                local fail = CreateCCSprite("contest/ko.png")
                self.contentPanel.layer:addChild(fail,3)
                fail:setVisible(true)
                fail:setPosition(ccp(self.contentPanel["user_group"..i.."_name2_txt"]:getPositionX(),self.contentPanel["user_group"..i.."_name2_txt"]:getPositionY())) 
              end
            elseif v.rt and v.rt == 2 then --防守方赢
              if self.contentPanel["user_group"..i.."_name1"] and self.contentPanel["user_group"..i.."_name1_txt"] then
                self:setFailTxt(self.contentPanel["user_group"..i.."_name1"],self.contentPanel["user_group"..i.."_name1_txt"])
                local fail = CreateCCSprite("contest/ko.png")
                self.contentPanel.layer:addChild(fail,3)
                fail:setVisible(true)
                fail:setPosition(ccp(self.contentPanel["user_group"..i.."_name1_txt"]:getPositionX(),self.contentPanel["user_group"..i.."_name1_txt"]:getPositionY()))
                table.insert(self.failList,self.contentPanel.fail)
              end
            end


            if v.icu and v.icu == 1 then --进攻方是当前玩家
              if self.contentPanel["user_group"..i.."_name1"] then
                   self:setMineTxt(self.contentPanel["user_group"..i.."_name1"])
              end
            elseif v.icu and v.icu == 2 then--防守方是玩家
              if self.contentPanel["user_group"..i.."_name2"] then
                self:setMineTxt(self.contentPanel["user_group"..i.."_name2"])
              end
            end


            if self.data.id == XIAZHU_ID then --当前是下注界面
               if self.contentPanel["group"..i.."_button_1"] then
                  -- self.contentPanel["group"..i.."_button_1"].data = {id = v.atid}
                  self.contentPanel["group"..i.."_button_1"].data = {id = v.atid}
                  if v.isBet == 0 then
                    table.insert(self.betButtonList,self.contentPanel["group"..i.."_button_1"])
                  end
               end
               if self.contentPanel["group"..i.."_button_2"] then
                self.contentPanel["group"..i.."_button_2"].data = {id = v.deid}
                if v.isBet == 0 then
                    table.insert(self.betButtonList,self.contentPanel["group"..i.."_button_2"])
                end
                  -- self.contentPanel["group"..i.."_button_2_btn"].item.data = {id = v.deid}
               end
              if self.contentPanel["user_group"..i.."_pour1_txt"] then
                 self.contentPanel["user_group"..i.."_pour1_txt"]:setString(v.abn)
              end
              if self.contentPanel["user_group"..i.."_pour2_txt"] then
                 self.contentPanel["user_group"..i.."_pour2_txt"]:setString(v.dbn)
              end

              --隐藏play按钮
              for i,v in ipairs(self.trainReport) do 
                  v:setVisible(false)
              end
              self.trainReport = {}
            end

            if v.isBet == 0 then
                self:pourButton(true)
            else
               self:pourButton(false)
            end
            table.insert(self.groupList , group)

        end
      end

      self:stopOnlineTimer() 
      if self:calOnlineTimeReduce() > 0 then --这里是有时间进行倒计时倒计时
         --开始倒计时
        self:startOnlineTimer()
        self:timeNotEndDo()
      else
        self:timeEndDo()
      end
      if self.data.id == XIAZHU_ID then --下注界面不限制按钮点击
         self.buttonElement.title_btn.buttondata.canClick = true
      end
end

--播放动画
function ButtonScrollView:doAction()
   function createAction()
      local arr = CCArray:create()
      local scale = CCScaleTo:create(0.1,2)
      local _delay = CCDelayTime:create(0.4)
      local scale2 = CCScaleTo:create(0.1,1)
      arr:addObject(scale)
      arr:addObject(_delay)
      arr:addObject(scale2)
      local sq = CCSequence:create(arr)
      return sq
   end

   --创建出需要跑动画的列表
   function createRunActionList()
      return self.failList
   end

   --播放动画
   function runAction(action,actionList)
      local time = 0.4
       for i,v in ipairs(actionList) do
          ActionCallback(v, action, {
                                        time = time,onComplete=function()
                                        
                                        end})
          --time = time  + 0.6
       end
   end

   if self.open == true then

     local action = createAction()

     local runActionList = createRunActionList()
     
     runAction(action,runActionList)

   end

end

--下注界面特殊处理
function ButtonScrollView:pourButton(visible)
  for i=1,index or 8 do
    if self.contentPanel["group"..i.."_button_1"] then
      self.contentPanel["group"..i.."_button_1"]:setVisible(visible)
      self.contentPanel["group"..i.."_button_1_txt"]:setVisible(visible)
    end
    if self.contentPanel["group"..i.."_button_2"] then
      self.contentPanel["group"..i.."_button_2"]:setVisible(visible)
      self.contentPanel["group"..i.."_button_2_txt"]:setVisible(visible)
      -- self.contentPanel["group"..i.."_button_2_btn"].item:setVisible(true)
    end
  end
end

--点击下注按钮
function ButtonScrollView:pourBtnClick(itemId)
    if itemId and itemId ~= "" then
        local function localCall()
          self:showWaiting()
          NetReq.Contest_bet({buid = itemId})
        end
        local tips = "是否确定消耗88W银币下注该玩家？"
        DialogPanel.ShowMsg(tips,1, localCall)
    else
      cclog("function ButtonScrollView:pourBtnClick has a nil value")
       -- Tips("下注失败")
       return 
    end
end



--注册事件
function ButtonScrollView:pourButtonAddEvent()
  for i=1, 8 do
    if self.contentPanel["group"..i.."_button_1"] then
      -- self.contentPanel["group"..i.."_button_1_btn"].item:registerScriptTapHandler(function(offy,itemBtn)self:pourBtnClick(itemBtn)end)
    end
    if self.contentPanel["group"..i.."_button_2"] then
      -- self.contentPanel["group"..i.."_button_2_btn"].item:registerScriptTapHandler(function(offy,itemBtn)self:pourBtnClick(itemBtn)end)
    end
  end
end

--设置new的data数据
function ButtonScrollView:setNewData(value)
   self.newData = value
   self:refleshPanelUI()
end


--设置输的哪一方状态
function ButtonScrollView:setFailTxt(ccs,ccl)
   ccs:setTexture(CreateCCSprite("contest/contest_fail.png"):getTexture())
   --ccl:setColor(ccc3(128,128,128))
end

--设置自己的状态
function ButtonScrollView:setMineTxt(ccs)
   ccs:setTexture(CreateCCSprite("contest/contest_mine.png"):getTexture())
end

--刷新状态
function ButtonScrollView:refleshPanelUI()
  function refleshContent()
    for i,v in ipairs(self.groupList) do
       local data = self:getNewData(v.id)
       if data then
         self.groupList[i] = data

         if v.rt and v.rt == 1 then--进攻方赢
            if self.contentPanel["user_group"..i.."_name2"]  and self.contentPanel["user_group"..i.."2_txt"] then
              self.setFailTxt(self.contentPanel["user_group"..i.."_name2"],self.contentPanel["user_group"..i.."2_txt"])
            end
          elseif v.rt and v.rt == 2 then --防守方赢
            if self.contentPanel["user_group"..i.."_name1"] and self.contentPanel["user_group"..i.."1_txt"] then
              self.setFailTxt(self.contentPanel["user_group"..i.."_name1"],self.contentPanel["user_group"..i.."1_txt"])
            end
         end
      end
    end
  end
  refleshContent()
end

function ButtonScrollView:refleshCd(cd)
  self.cd = cd
  if self:calOnlineTimeReduce() > 0 then --这里是有时间进行倒计时倒计时
       --开始倒计时 
     self:startOnlineTimer()
  else
     self:timeEndDo()
  end
end

--获取新data
function ButtonScrollView:getNewData(id)
  if self.newData.pvl then
     for i,v in ipairs(self,newData.pvl) do
        if v.id == id then
          return v
        end
     end
  end
  return nil
end

--启动在线计时
function ButtonScrollView:startOnlineTimer()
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
function ButtonScrollView:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

function ButtonScrollView:updateTime()
  local needOnlineTime = self:calOnlineTimeReduce()
  self.buttonElement.time:setString(ButtonScrollView.time_tostring(needOnlineTime))
  if needOnlineTime <= 0 then
      self:stopOnlineTimer()
      self:timeEndDo()
      if self.data.id ~= XIAZHU_ID then
       self:showWaiting("战报数据请求中...")
      end
      cclog("wait for server data")
  end
end


function ButtonScrollView:timeNotEndDo()
   -- self.buttonElement.title_btn:setEnabled(false)
   -- self.buttonElement.title_btn.item:setEnabled(false)
   self.buttonElement.title_btn.buttondata.canClick = false
   local cc = CreateCCSprite(self.buttonElement.title_btn.buttondata.d)
   self.buttonElement.title_btn:setTexture(cc:getTexture())
   self.buttonElement.timePic:setPosition(ccp(243,400))
   self.buttonElement.pic:setPosition(ccp(136,400))
   self.buttonElement.time:setPosition(ccp(360,398))
end

--倒计时完成
function ButtonScrollView:timeEndDo()
   -- cclog(needOnlineTime)
  -- self.buttonElement.title_btn:setEnabled(true)
  -- self.buttonElement.title_btn.item:setEnabled(true)
  self.buttonElement.title_btn.buttondata.canClick = true
  local cc = CreateCCSprite(self.buttonElement.title_btn.buttondata.n)
  self.buttonElement.title_btn:setTexture(cc:getTexture())
  self.buttonElement.pic:setVisible(true)
  self.buttonElement.time:setVisible(false)
  self.buttonElement.timePic:setVisible(false)
  self.buttonElement.pic:setPosition(ccp(240,400))
end

--计算在线时长（倒计时）
function ButtonScrollView:calOnlineTimeReduce()
    --使用当前的系统时间减去启动时的系统时间
    local currentTime = DataManager.getServerSystemTimeNow() / 1000
    local restTime = self.cd / 1000
   -- local restTime = 1390398967
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--时间转换 remainTime为秒数
function ButtonScrollView.time_tostring(remainTime)
  local h = math.floor(remainTime/60/60)
  local m = math.floor(remainTime/60) % 60
  local s = math.floor(remainTime) % 60
  return string.format("%02d:%02d:%02d",h,m,s)
end

function ButtonScrollView:getContentLayer()
  return self.contentPanel.layer
end

function ButtonScrollView:setMultiScrollView(multiScrollView)
   self.mutliScrollView = multiScrollView
end


function ButtonScrollView:clickHandler()
    self.open = self.open == false
    self:getContentLayer():setVisible(self.open)
    self.mutliScrollView:refreshUI()
end

--打开界面
function ButtonScrollView:openUI()
   self.open = true
   self:getContentLayer():setVisible(self.open)
   self.mutliScrollView:refreshUI()
end

--关闭界面
function ButtonScrollView:closeUI()
   self.open = false
   self:getContentLayer():setVisible(self.open)
end


function ButtonScrollView:getBtnHeight()
    return self.btnHeight
end


function ButtonScrollView:getContentHeight()
   if self.open then
     return self.contentHeight
   else
     return self.btnHeight
   end
end


function ButtonScrollView:getContent()
   return self.panel.layer
end

function ButtonScrollView:showWaiting(msg)
  WaitingUIPanel_Show(msg)
end

function ButtonScrollView:hideWaiting()
    WaitingUIPanel_Hide()
end