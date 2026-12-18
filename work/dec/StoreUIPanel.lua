--商品列表
--looming
require("NetHttpRequestHelper")
require("AppStoreReChargeScene")
require("Config")

local osTarget = CCApplication:sharedApplication():getTargetPlatform() 
StoreUIPanel = {
panel = nil,
key =nil,
}


function StoreUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function StoreUIPanel:Create(para)
    self.panel = Panel:New()
    self.panel:InitPanel("StoreUI")
    self.key = para.key
   function buy(money,title,id)
      self:showWaiting()
      NetHttpReq.getTradeOrder(money,title,id)
	end
  
  --点击购买之后回调
  function StoreUIPanel_buyCallbackForOrder(code,tag,data)
		self:hideWaiting()
		local dataObj = Json.Decode(data)
		if dataObj then
		  if dataObj.rc == 1000 then
			if osTarget == kTargetIphone or osTarget == kTargetIpad then
				--appstore购买
                local orderData = Json.Decode(dataObj.data)
				AppStoreReChargeScene.initPay()
				AppStoreReChargeScene.actionReCharge(orderData)
			else
                  --清理缓存资源
                  CCSpriteFrameCache:sharedSpriteFrameCache():removeUnusedSpriteFrames()
                  CCTextureCache:sharedTextureCache():removeUnusedTextures()
                  --打开支付sdk
				  startPay(dataObj.data)
			end
		  else
			Tips("商品订单创建失败")
		  end
		else
			Tips("Error")
		end
	end
	
    --app store购买成
    function StoreUIPanel_buyCallbackForAppStore(code,tag,data)
        self:hideWaiting()
		local dataObj = Json.Decode(data)
		if dataObj then
		  if dataObj.errcode == "success" then
            Tips("购买成功")
		  end
		else
			Tips("Error")
		end
    end

	function StoreUIPanel_UserStatusCallbackForOrder()
		local st = DataManager.getVipData(2).status
		local payAmount = DataManager.getPayAmount()
		if st == 0 and payAmount > 0 then
			DataManager.saveVipFirstChargeData(1)
			LayerManager.refreshCurrentPanel()
		end
	end
	
	--0 未充值 1 已经充值 2 已领取
	local st = DataManager.getVipData(2).status 
    self:setUIStatus(st)
	--cclog("=====st========================"..st)
	function StoreUIPanel_receiveFirstPayGiftBagRq(msgObj)
   	   self:hideWaiting()
       if msgObj.rc == 2001 then 
           Tips("没有充过值")
       elseif msgObj.rc == 2002 then 
           Tips("已经领取")
       else 
            --成功
           local dropList =  msgObj.dt.dr
           require('EffectUtils')          
           EffectUtils.DropFlash(self.panel.layer,dropList,function() LayerManager.refreshCurrentPanel() end)
       end 
   end
   
	function backToEvent()
		local isFirst = DataManager.isVipFirstChargeData()
		if isFirst then
			LayerManager.jump("StoreUIPanel",self.key,{index=5})
		else
			LayerManager.jump("StoreUIPanel",self.key,{index=1})
		end	
	end

   if self.key then 
      self.panel.back_btn_btn.item:registerScriptTapHandler(function() backToEvent() end)
   else
     self.panel.back_btn_btn.item:registerScriptTapHandler(function() LayerManager.jump("StoreUIPanel","TavernPanel") end)
   end

    return self.panel
end



function StoreUIPanel:setUIStatus(st)
    self.panel.layer:removeFromParentAndCleanup(true)
	local max_vip_level = DataManager.getMaxVipLevel()
	--0 未充值 1 已经充值 2 已领取
  
    if st == 2 then 
       self.panel:InitPanel("StoreBnUI")
       --设置花费
	   local vip_level = DataManager.getVipLevel()
	   if vip_level >= max_vip_level then
			--self.panel.icon_vip2:setVisible(false)
			self.panel.vip3_value:setVisible(false)
			self.panel.take_num:setVisible(false)
			self.panel.recharge_txt10:setVisible(true)
			self.panel.recharge_txt2:setVisible(false)
	   else 
			--self.panel.icon_vip2:setVisible(true)
			self.panel.vip3_value:setVisible(true)
			self.panel.take_num:setVisible(true)
			self.panel.recharge_txt2:setVisible(true)
			self.panel.recharge_txt10:setVisible(false)
	   end
	   
       local nextLevel = vip_level+1
	   local take_money = DataManager.getNeedMoneyByLevel(nextLevel)- DataManager.getPayAmount() 
       self.panel.take_num:setString(DataManager.getNeedMoneyByLevel(nextLevel)-DataManager.getPayAmount())
       --设置当前VIP等级
       self.panel.vip2_value:setString(vip_level)
       --设置下一个等级
       self.panel.vip3_value:setString(nextLevel)
    else
       self.panel:InitPanel("StoreAnUI")
       function receiveFirstPayGiftBag()
  		  self:showWaiting()
  		  NetReq.Activity_receiveFirstPayGiftBag()
       end
		--0 未充值 1 已经充值 2 已领取
       if st == 1 then 
          self.panel.rechage_get_btn:setTouchEnabled(true)
          self.panel.rechage_get_btn.item:setEnabled(true)
          self.panel.rechage_get_btn.item:registerScriptTapHandler(receiveFirstPayGiftBag)
       else 
          self.panel.rechage_get_btn:setTouchEnabled(false)
          self.panel.rechage_get_btn.item:setEnabled(false) 
       end 

    end

    self.panel.see_vip_btn.item:registerScriptTapHandler(function() LayerManager.jump("StoreUIPanel","TavernPanel",{subPanelName='TavernFeast'}) end)
    
   if self.key then 
      self.panel.back_btn_btn.item:registerScriptTapHandler(function() LayerManager.jump("StoreUIPanel",self.key,{index=5}) end)
   else
      self.panel.back_btn_btn.item:registerScriptTapHandler(function() LayerManager.jump("StoreUIPanel","TavernPanel") end)
   end

    self:ShowList()

    function StoreUIPanel_serverRefleshCall()
      self:ShowList()
    end

end

function StoreUIPanel:ShowList()
  self.data = DataManager.getGoldSetList()
  self.mc = DataManager.getMonthlyCard()

  -- 如果充值金额是30元，则要判断是不是在30天月卡套餐期间，如果不是，则更换标题和描述
  for _, k in pairs(self.data) do
    if k["money"] == 30 then
      k["img"] = "8.1.Recharge/recharge_icon_6.png"
    end

    if self.mc["isb"] == 0 and k["money"] ==30 then
      k["title"] = "300元宝月度礼包"
      k["description"] = "可连续30天领取150元宝"
      k["img"] = "8.1.Recharge/recharge_act2_icon.png"
    end
  end

  local idx = {
      item_item_name = "title",
      item_item_desc = "description",
	    item_item_value = "money"
  }
    
    --触摸回调 双倍返利
	function StoreUIPanel_ItemCall(item,x,y)
    -- 充值功能
    -- Tips("充值暂未开放")
    -- return

    local pos_x,pos_y = item.rechage_do:getPosition()
    local contentSize = item.rechage_do:getContentSize()
    if math.abs(x-pos_x) <contentSize.width/2 then 
		if item.data.money < Config.max_payment_money and DataManager.isVipFirstChargeData() then
		   require("FirstPaymentUIPanel")
		   local  first_panel = FirstPaymentUIPanel:New()
		   local first_layer = first_panel:Create(item.data)
		   self.panel.layer:addChild(first_layer)
	   else
			buy(item.data.money,item.data.title,item.data.id)
	   end
    end

	end
  

	local function OnItemShowCallback(scroll_view,item,data,i)
		item.item_value:setString(data.description or '')
        item.item_name:setString(data.title)
        item.item_money:setString(data.money.."元")
        
        local color = i
        local frame = nil
        if color == 1 then 
            frame = CreateCCSprite("10.UIHelp/handbook_icon_frame_6.png")
        else
            frame = CreateCCSprite("10.UIHelp/handbook_icon_frame_0.png")
        end
       
        item.head_frame:setTexture(frame:getTexture())

        local head = i
        if head > 10 then head = 10 end
        --cclog(".........." .. data.rr)
        local headFrame = CreateCCSprite("8.1.Recharge/recharge_icon_"..math.mod(head-1,10)..".png")
        item.task_icon:setTexture(headFrame:getTexture())
        if data.money == 30 then
           local headFrame = CreateCCSprite(data["img"])
           item.task_icon:setTexture(headFrame:getTexture())
        end
        if data.rr and data.rr > 0 then
           local double = CreateCCSprite("8.1.Recharge/title_double.png")
           item.head_frame:addChild(double)
           local size = item.head_frame:getContentSize()
           double:setPosition(ccp(size.width/2,size.height/2))
        end
	end	
    self.panel:InitListView(self.data,idx,OnItemShowCallback,StoreUIPanel_ItemCall)
    
end



function StoreUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function StoreUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end


--退出
function StoreUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function StoreUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function StoreUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end