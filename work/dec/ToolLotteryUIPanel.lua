-- 感恩节抽奖逻辑
--
--
require("AnalyticsUmeng")
require("LightBox")
require("ToolLotteryRankUIPanel")
require("GoodDetailUIPanel")
ToolLotteryUIPanel = {
panel = nil,
staticData = nil,
data = nil,
eventLayer = nil,
centerUIPanel,
}

function ToolLotteryUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function ToolLotteryUIPanel:Create(para)
   local p_name = "ToolLotteryUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)

	local tmpLayer = CCLayerColor:create(ccc4(0,0,0,0))
	tmpLayer:setContentSize(CCSize(480,800))
	self.panel.layer:addChild(tmpLayer,-1)
	tmpLayer:registerScriptTouchHandler(function(e,x,y)return true end,false,-129,true)
	tmpLayer:setTouchEnabled(false)
	tmpLayer:setVisible(false)
	self.eventLayer = tmpLayer


  --动态修改文字
  local descData = DataManager.getSystemActivityListItemById(10)
  if descData then
    self.panel.events_time_desc:setString(descData.title)
    self.panel.events_rule_desc:setString(descData.describe)
  end

	--静态数据
	--self.staticData = StaticDataManager.getActivityDrawTool()
	function updateUI()--更新UI界面                                        
			self:setLuakyPearlNumber((self.data.dt.ln or 0))-- 设置幸运珠的数量
			self:setScoreNumber((self.data.dt.sc or 0))--设置积分
	end
	--感恩节抽奖数据
	if not self.data then
		self:showWaiting()
		NetReq.ActivityDraw_drawData()--请求服务端数据
    NetReq.getMallList(1)
	else
		updateUI()--有数据在的话直接更新UI上的数据
	end

	function ToolLotteryUIPanel_drawDataRq(msgObj) --服务端返回抽奖数据后回调
		if msgObj['rc'] == 1000 then
			self.data = msgObj;
      initUI()
			updateUI()
		end
		if DataManager.getGoodList() then
			self:hideWaiting()
		end
	end

  function ToolLotteryUIPanel_maillRq(msgObj) --服务端返回商城信息
    if DataManager.getDrawData() then
      self:hideWaiting()
    end
  end

	function ToolLotteryUIPanel_drawRankRq(msgObj)--服务端返回排行榜消息
    self:hideWaiting()
		if msgObj['rc'] == 1000 then
      self:hideCenterPanel()
      local rankItemUIPanle = ToolLotteryRankUIPanel:New()
      local p = rankItemUIPanle:Create()
      self.centerUIPanel = rankItemUIPanle
      self.centerUIPanel:Show()
      self.panel.layer:addChild(p.layer)
		end
	end

  function ToolLotteryUIPanel_buyLucky()
     local num = DataManager.getToolById(11053).toolNum
     self.data.dt.ln = (num or 0)
  end


	--动画
   local runArray = CCArray:create()
   local move = CCMoveBy:create(0.2,ccp(3,0))
   local moveReves = move:reverse()
   runArray:addObject(move)
   runArray:addObject(moveReves)
   self.panel.my_action:runAction(CCRepeatForever:create(CCSequence:create(runArray)))

   local ligthCC = CreateCCSprite("toolLottery/dj_light.png")--创建出一个黄色的框，默认位置为100,100 缩放0.8 先暂时隐藏
   ligthCC:setPosition(100,100)
   ligthCC:setScale(0.8)
   ligthCC:setVisible(false)
   self.panel.layer:addChild(ligthCC)



   function  lottery(lotteryString)--抽奖调用
   		self:showWaiting()
   		if lotteryString == 'single' then
   			--判断幸运珠是不是够
   			self:judgeLuckyPear(1*DataManager.getDrawReduceTool())
   			NetReq.ActivityDraw_draw({time=1})--请求抽奖数据1次
   		elseif lotteryString == 'nine' then
   			--判断幸运珠是不是够
   			self:judgeLuckyPear(9*DataManager.getDrawReduceTool())
   			NetReq.ActivityDraw_draw({time=9})--请求抽奖数据10次
   		else
   			--do nothing
   		end

   end


   function ToolLotteryUIPanel_drawRq(msgObj)--点击抽奖后服务端返回后回调
   	   self:hideWaiting()
   	   if msgObj['rc'] == 1000 then
   	   	  self.data.dt.sc = msgObj.dt.sc
          ToolLotteryUIPanel_buyLucky()
   	   	  self:HideToolLotteryUIPanelEvents()
	   	   function onToolotteryActionOver()--动画播放完成后展示用户获得什么东西
             updateUI()
	   	   		 self:ShowToolLotteryUIPanelEvents() 
	   	   	   local cc1 = self:SLC_Layer(msgObj.dt.dr.dls)
	    		   self.panel.layer:addChild(cc1)
	   	   end
	   	   playToolLotteryAction(3,onToolotteryActionOver)--先播放动画
	   	elseif msgObj['rc'] == 2200 then
           Tips("活动已经停止")
      elseif msgObj['rc'] == 2103 then
           Tips("活动时间已过")
      elseif msgObj['rc'] == 2001 then
        	Tips("幸运珠不足")
	   	else
	   	end
   end


   function scoreRankClick()--点击排行榜调用
      self:showWaiting()
      NetReq.ActivityDraw_drawRank()--请求排行榜数据
   end

   --注册按钮事件
    self.panel.one_btn_btn.item:registerScriptTapHandler(function() lottery('single') end)
    self.panel.nine_btn_btn.item:registerScriptTapHandler(function() lottery('nine') end)
    self.panel.score_rank_btn_btn.item:registerScriptTapHandler(function() scoreRankClick() end)


    function combinationActivityInfoPos(value)--处理静态数据配置的位置， value值是一个十位数 return x_x
    	local singleDigit = value % 10
    	local tensDigit =  math.floor(value  / 10)
    	return(tensDigit..'_'..singleDigit)
    end

    --初始化界面
    function initUI()
         local giftList = DataTranslater.tranToolLottery(self.data.dt.drl or {})
         for i,v in ipairs(giftList) do
          local info = v
          local protypeName = 'goods_icon'..combinationActivityInfoPos(info.pos)
          local path = ResourcesManager.getHeadPathByIdType(info.toolId,info.toolType)
          local sprite = CreateCCSprite(path)
          self.panel[protypeName]:setTexture(sprite:getTexture())
          local protypeTxtName = 'goods_txt_'..combinationActivityInfoPos(info.pos)
          if not self.panel[protypeTxtName] then
            
          end
          if self.panel[protypeTxtName] and info.toolName then
            self.panel[protypeTxtName]:setString(info.toolName)
          end
        end
    end
    
    --抽奖动画
	function playToolLotteryAction(times , onComplete) -- 播放抽奖整个动画 times 次数 onComplete完成函数
   	 	local playTimes = 1 --播放次数
   	 	local index = 1     --记录数组递加到那个位置
   		local playList = {self.panel.goods_circle_icon1_1,self.panel.goods_circle_icon1_2,self.panel.goods_circle_icon1_3,self.panel.goods_circle_icon1_4,
					self.panel.goods_circle_icon1_5,self.panel.goods_circle_icon2_5,self.panel.goods_circle_icon3_5,self.panel.goods_circle_icon4_5,
					self.panel.goods_circle_icon4_4,self.panel.goods_circle_icon4_3,self.panel.goods_circle_icon4_2,self.panel.goods_circle_icon4_1,
					self.panel.goods_circle_icon3_1,self.panel.goods_circle_icon2_1}--播放列表
		function addLight(target,time,callback)--给单个对象添加框 target对象 time停留时间 callback完成后执行
   				if target then
   					ligthCC:setPosition(target:getPosition())
   					ligthCC:setVisible(true)
   					ActionCallback(target,nil,{
						time = time,
						onComplete=function()
							ligthCC:setVisible(false)
							if callback then
								callback()
							end
						end
					})
   				end
   		end
   		function play()
   			if index > 14 then
   				index = 1
   				playTimes = playTimes + 1
   			end
   			if playTimes > times then
				if onComplete then
					onComplete()
				end
				return
   			end
   			addLight(playList[index],0.05,play)
   			index = index + 1
   		end
   		play() --动作开始
   end

   function recoverLuckyCallback(i)
       if i ==1 then
       --弹出购买
      self:buyGoods()
       elseif i == 2 then
       --取消
      end
   end

   function rcoverLucky()
       DialogPanel.ShowMsg("幸运珠不足，是否确定购买?", 1, recoverLuckyCallback,nil,nil,"dialog/normal_title.png")
   end


    return self.panel
end

--判断幸运珠是不是够
function ToolLotteryUIPanel:judgeLuckyPear(value)
	local ln = self.data.dt.ln - value
	if ln >= 0 then
    DataManager.removeToolListAfterMerge(11053,value)
	else--弹出是否需要购买
    rcoverLucky()
		return
	end
end

--购买道具
function ToolLotteryUIPanel:buyGoods()
   local tools  = (DataManager.getGoodList())  --获取商品列表  
   local productData
   for i,v in ipairs(tools) do --找到ID为11053的道具
     if v.tool_Id == 11053 then
        productData = v
        break
     end
   end
   if not productData then
      Tips("道具商城没有进行出售")
   end
   local rf = GoodDetailUIPanel:New()
   
   local para={refresh=function () ToolLotteryUIPanel_buyLucky() updateUI() end, product=productData} 
   local tempPanel=rf:Create(para)
   self.panel.layer:addChild(tempPanel.layer)  
   rf:Show()
end


--设置积分
function ToolLotteryUIPanel:setScoreNumber(value)
  if self and self.panel and self.panel.my_score_num then
	   self.panel.my_score_num:setString(value)
   end
end


--设置幸运珠的数量
function ToolLotteryUIPanel:setLuakyPearlNumber(value)
  if self and self.panel and self.panel.lucky_bead_num then
	   self.panel.lucky_bead_num:setString(value)
  end
end


--创建出9连抽的动画
function ToolLotteryUIPanel:SLC_Layer(msgObj,id)
    local effict = {}--缓动动画列表，用来删除
    local winSize = DirectorGetWinSize()
    local layer = CCLayerColor:create(ccc4(0,0,0,128))
    layer:setContentSize(CCSize(winSize.width,winSize.height))
    
    local function remove_self()
      for i,v in ipairs(effict) do
         layer:removeChild(v,true)
      end
      effict = nil
      layer:removeFromParentAndCleanup(true)
    end
    --dagangmang
    local dagangmang = CreateCCSprite("8.tavern/dagangmang.png")
    dagangmang:setPosition(winSize.width/2,winSize.height/2)
    layer:addChild(dagangmang)
    local width = winSize.width
    local height = winSize.height
    local card_hight 
    local card_width 
    local offset_y 
    local offset_x 
    local fire_finish = false
    local all_cards = {}
	
    local function ontouch(e,x,y)
        if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(x-touch_pos.x)> 10 or math.abs(y-touch_pos.y)>10 then
                    touch_pos = nil
                end
            end
        else cclogtab{x=x,y=y}
    		if touch_pos then
                local find = false
                if fire_finish then
    	            for k,v in ipairs(all_cards) do
                        if isClickSprite(v,x,y) then
                            find = true
                        end
                    end
                end
                if not find and fire_finish then
                    layer:removeFromParentAndCleanup(true)
                end
            end
        end
        return true
    end
    layer:registerScriptTouchHandler(ontouch,false,-128,true)
    layer:setTouchEnabled(true)
    
    local function particle_finish()
        local btn_list = {
            {n="common/button_close_normal.png",p="common/button_close_pressed.png",x=440,y=745,func=remove_self},
            {pic="toolLottery/btn_txt_1time.png",n="common/button194_normal.png",p="common/button194_pressed.png",x=winSize.width/4,y=120,func=function() remove_self() lottery('single')  end},
            {pic="toolLottery/btn_txt_9time.png",n="common/button194_normal.png",p="common/button194_pressed.png",x=3*winSize.width/4,y=120,func=function() remove_self() lottery('nine')  end},
        }
        for k,v in ipairs(btn_list) do
            local btn = createMenuItem(v.n,v.p,v.x,v.y,v.func)
            layer:addChild(btn)
            if v.pic then
	            local pic = CreateCCSprite(v.pic)
	            pic:setPosition(v.x,v.y)
	            layer:addChild(pic)
	        end
        end
        fire_finish = true    
    end

    local plist = 'particle/slc.plist'
    local pt_sprite 
    if plist and plist ~= '' then
    	pt_sprite = CCParticleSystemQuad:create(plist)
		local plistDuration = pt_sprite:getDuration()
    	pt_sprite:setPosition(width/2,height/2)
    	layer:addChild(pt_sprite)
		PerformWithDelay(pt_sprite,plistDuration, particle_finish)
    end
    
    local delay = 0
    local scale = 0.5 
    local allList = {}
    for k,v in ipairs(msgObj) do
        local card
        if v.tlt == 3001 then --武将
           card = HeroCard:New()
           card:Init({systemHeroId = v.tid},v.tid)
        else
          card = IdTypeCard:New() --big
          card:Init(v.tid,v.tlt) 
        end
        if not card_hight then
            local card_c = card.card:getContentSize()
            card_hight = card_c.height*scale
            card_width = card_c.width*scale
            offset_y = math.floor(((height - card_hight*4))/5)
            offset_x = math.floor((width-(card_width*3))/4)
        end
        local x = (math.floor((k-1)%3)+1)*offset_x+card_width*((k-1)%3+0.5)
        local y = winSize.height - ((math.floor((k-1)/3)+0.5)*card_hight+ (math.floor((k-1)/3)+1)*offset_y) -50

        if #msgObj == 1 then --如果是一张的话直接显示在中间  特殊处理
        	x = 239.75
        	y = 442.75
        end
        card.card.numIndex = k
        card.card:setPosition(width/2,height/2)
        card.info = v
        card.white2 = white
        table.insert(all_cards,card.card)
        local arry = CCArray:create()
        card.card:setScale(0)
        local _t = math.sqrt((x-width/2)*(x-width/2)+(y-height/2)*(y-height/2))/2000
        cclog("_t".._t)
        local mv = CCMoveTo:create(_t,ccp(x,y))
        local scaleto = CCScaleTo:create(_t,1*scale)
        ActionCallback(card.card,scaleto,{
            time = _t,
            delay = delay
        })
        ActionCallback(card.card,mv,{
            time = _t,
            delay = delay,
            onComplete=function()
                if k==#msgObj then
                    --particle_finish()
                end
            end
        })
        delay = delay+_t
        layer:addChild(card.card)
        local num_txt = CCLabelBMFont:create("X"..(card.info.cnt or 1) .."","fnt/num_18.fnt") 
    		num_txt:setAnchorPoint(ccp(1,0.5))
    		num_txt:setPosition(ccp(x+50,y-46))
        num_txt:setVisible(false)
        ActionCallback(num_txt,nil,{
            time = _t,
            delay = delay,
            onComplete=function()
              num_txt:setVisible(true)
            end
        })
    		layer:addChild(num_txt)

        if card.info.ifh == 1 then --需要添加光
          local changetext1=WidgetHelper.createRotateFadeForever(layer,124,397,'toolLottery/tool_light.png')
          changetext1:setScale(0.5)
          changetext1:setPosition(x,y)
          changetext1:setVisible(false)
          ActionCallback(changetext1,nil,{
            time = _t,
            delay = delay,
            onComplete=function()
              changetext1:setVisible(true)
            end
          })
          table.insert(effict,changetext1)
        end
    end
    return layer
end

--屏蔽抽奖面板事件
function ToolLotteryUIPanel:HideToolLotteryUIPanelEvents()
	self.eventLayer:setVisible(true)
	self.eventLayer:setTouchEnabled(true)
end

--释放面板事件
function ToolLotteryUIPanel:ShowToolLotteryUIPanelEvents()
	self.eventLayer:setVisible(false)
	self.eventLayer:setTouchEnabled(false)
end

--退出
function ToolLotteryUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
    self.staticData = nil
    self.data = nil
    self.eventLayer = nil
    self.centerUIPanel = nil
		self = nil
	end
end

--隐藏
function ToolLotteryUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function ToolLotteryUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function ToolLotteryUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ToolLotteryUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

function ToolLotteryUIPanel:hideCenterPanel()
	if  self.centerUIPanel then
		self.centerUIPanel:Hide()
		self.centerUIPanel:Release()
	end
end
