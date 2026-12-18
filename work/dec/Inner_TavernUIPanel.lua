-- 充值逻辑文件
--
--
require("CardManager")
-- require("HeroInfoPanel")
require("AnalyticsUmeng")
require("RecruitOneHeroResult")
require("GoldConsumerTipsUIPanel")
Inner_TavernUIPanel = {
panel = nil,
waitingUIPanle = nil,
}



function Inner_TavernUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function Inner_TavernUIPanel:Create(para)
   	local p_name = "Inner_TavernUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
    
	function TavernPanel_Tick()
		self.panel.limit_cooltime_2:setString(""..self:GetFormatedCoolTime(1))
		self.panel.limit_cooltime_3:setString(""..self:GetFormatedCoolTime(2))

		--判断是否有免费招募
		--cclog("--------true"..self:GetFormatedCoolTime(1).."---"..self:GetFormatedCoolTime(2))
    end
	
	self.panel.item1_buy_btn.item:registerScriptTapHandler(function() self:TavernRecruit(1,1) BtnSoundEffect() end)
	self.panel.item2_buy_btn.item:registerScriptTapHandler(function() self:TavernRecruit(2,1) BtnSoundEffect() end)
	self.panel.item3_buy_btn.item:registerScriptTapHandler(function() self:TavernRecruit(3,1) BtnSoundEffect() end)
	self.panel.item1_buy10_btn.item:registerScriptTapHandler(function() self:TavernRecruit(1,9) BtnSoundEffect() end)
	self.panel.item2_buy10_btn.item:registerScriptTapHandler(function() self:TavernRecruit(2,9) BtnSoundEffect() end)
	self.panel.item3_buy10_btn.item:registerScriptTapHandler(function() self:TavernRecruit(3,9) BtnSoundEffect() end)
	
	function TavernPanel_freshData()
		local data_item = DataManager.getTavernData()
		self.data_item = data_item
		local sprite = nil
		
		if DataManager.getUserInfo().level < Config.freeHeroRec_level then
			self.panel.item2_low_level:setVisible(true)
			self.panel.item3_low_level:setVisible(true)
			self.panel.limit_cooltime_2:setVisible(false)
			self.panel.limit_cooltime_3:setVisible(false)
			self.panel.item2_limit_time:setVisible(false)
			self.panel.item3_limit_time:setVisible(false)
		
			--self.panel.item2_buy:setEnabled(false)
			self.panel.item2_buy_btn.item:setEnabled(false)
			--self.panel.item2_buy10:setEnabled(false)
			self.panel.item2_buy10_btn.item:setEnabled(false)
			--self.panel.item3_buy:setEnabled(false)
			self.panel.item3_buy_btn.item:setEnabled(false)
			--self.panel.item3_buy10:setEnabled(false)
			self.panel.item3_buy10_btn.item:setEnabled(false)

			sprite = CreateCCSprite("8.tavern/immediate_recruited_img.png") 
			self.panel.item2_buy:setTexture(sprite:getTexture())
			self.panel.item2_corn_1:setVisible(true)
			self.panel.gold2_ingot_1:setVisible(true)
			self.panel.x1_2:setVisible(true)
			sprite = CreateCCSprite("8.tavern/immediate_recruited_img.png") 
			self.panel.item3_buy:setTexture(sprite:getTexture())
			self.panel.item3_corn_1:setVisible(true)
			self.panel.gold3_ingot_1:setVisible(true)
			self.panel.x1_3:setVisible(true)
		else
			self.panel.item2_low_level:setVisible(false)
			self.panel.item3_low_level:setVisible(false)
			self.panel.limit_cooltime_2:setString(""..self:GetFormatedCoolTime(1))
			self.panel.limit_cooltime_3:setString(""..self:GetFormatedCoolTime(2))
			if self:GetFormatedCoolTime(1) == "00:00:00" then
				sprite = CreateCCSprite("8.tavern/free_recruited_img.png") 
				self.panel.item2_buy:setTexture(sprite:getTexture())
				self.panel.item2_corn_1:setVisible(false)
				self.panel.gold2_ingot_1:setVisible(false)
				self.panel.item2_corn_1:setVisible(false)
				self.panel.x1_2:setVisible(false)
			else
				sprite = CreateCCSprite("8.tavern/immediate_recruited_img.png") 
				self.panel.item2_buy:setTexture(sprite:getTexture())
				self.panel.item2_corn_1:setVisible(true)
				self.panel.gold2_ingot_1:setVisible(true)
				self.panel.x1_2:setVisible(true)
			end
			
			if self:GetFormatedCoolTime(2) == "00:00:00" then
				sprite = CreateCCSprite("8.tavern/free_recruited_img.png") 
				self.panel.item3_buy:setTexture(sprite:getTexture())
				self.panel.item3_corn_1:setVisible(false)
				self.panel.gold3_ingot_1:setVisible(false)
				self.panel.x1_3:setVisible(false)
			else
				sprite = CreateCCSprite("8.tavern/immediate_recruited_img.png") 
				self.panel.item3_buy:setTexture(sprite:getTexture())
				self.panel.item3_corn_1:setVisible(true)
				self.panel.gold3_ingot_1:setVisible(true)
				self.panel.x1_3:setVisible(true)
			end
		end
		
		if (self:GetFormatedCoolTime(1) == "00:00:00" or self:GetFormatedCoolTime(2) == "00:00:00") and DataManager.getUserInfo().level > Config.freeHeroRec_level  then
			DataManager.setHaveNewHero(true)
		else
			DataManager.setHaveNewHero(false)
		end
		NotificationManager.refreshMenuNotification()


		--处理tips中的信息
		local tips = DataManager.getTavernTips(2)
		self:setTips(tips)
	end
	
	function Inner_TavernUIPanel_freshList(rc,msgObj)
		self:hideWaiting()	
		if rc == 1000 then

         

			if msgObj.hs then 
				--更新冷却时间 获取酒馆对象 类型 设置值GetFormatedCoolTime(id)
				if #msgObj.hs == 1 then	
					local tmpHeroInfo = RecruitOneHeroResult:New()
                    
   
					local tmppanel = tmpHeroInfo:Create(DataManager.getHeroById(msgObj.hs[1].uhid))
					
					tmpHeroInfo:Show()
					self.panel.layer:addChild(tmppanel.layer)

                    
					local plist = 'particle/jgsj.plist'
					local pt_sprite 
					if plist and plist ~= '' then
						pt_sprite = CCParticleSystemQuad:create(plist)
						pt_sprite:setPosition(240,400)
						self.panel.layer:addChild(pt_sprite)
					end	
				else --10抽
					local slc_layer = self:SLC_Layer(msgObj.hs)	
                    self.panel.layer:addChild(slc_layer)
                    --以下代码为测试领取动画
--                    local dropList = {}
--                    dropList.hls = msgObj.hs
--                    require("EffectUtils")
--                    EffectUtils.DropFlash(self.panel.layer,dropList)
				end
                 
                ---抽取到五星将的分享
                for i,v in ipairs(msgObj.hs) do
                	local vhero = DataManager.getHeroById(v.uhid)
                	if vhero.heroStar >= 5 then 
                       require("ShowOffUIPanel")
                       local sp = ShowOffUIPanel:New()
                       local panel = sp:Create({head="今日人品爆发，在《神魔三国》的酒馆中招募到五星武将"..vhero.heroName.."，超强成长，超炫技能！！"})
                       self.panel.layer:addChild(panel.layer)
                       break
                	end
                end


			end
			if msgObj.ti then 
				cclog(msgObj.ti.cd)
				TavernPanel_freshData()
			end
		elseif rc == 2002 then
			local tmpRechargeInfo = RechargePanel:New()
			local tmppanel = tmpRechargeInfo:Create()
			tmpRechargeInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)	
		elseif rc == 2001 then
			Tips("银币不够了，无法招募武将！")
		elseif rc == 2003 then
			Tips("指定数量不对")
		elseif rc == 2101 then
			Tips("武将背包已满")
		elseif rc == 2102 then
			Tips("装备背包已满")
        else
            Tips("招募失败 rc="..rc)
		end
	end
	
	function Inner_TavernUIPanel_Ontouch(e,x,y)
		return true
	end
	TavernPanel_freshData()

	self.parent = para.parent
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step14)

    return self.panel
end

function Inner_TavernUIPanel:SLC_Layer(data,id)

    local winSize = DirectorGetWinSize()
    local layer = CCLayerColor:create(ccc4(0,0,0,128))
    layer:setContentSize(CCSize(winSize.width,winSize.height))

    local elementLayer = CCLayer:create()
    layer:addChild(elementLayer,100)
    
    local function remove_self()
        layer:removeFromParentAndCleanup(true)
    end
    --dagangmang
    -- local dagangmang = CreateCCSprite("8.tavern/dagangmang.png")
    -- dagangmang:setPosition(winSize.width/2,winSize.height/2)
    -- layer:addChild(dagangmang)
    local width = winSize.width
    local height = winSize.height
    local card_hight 
    local card_width 
    local offset_y 
    local offset_x 
    local posList = {}
    local _data = {
    }
    for k,v in ipairs(data) do
        local _v = DataManager.getHeroById(v.uhid)
        table.insert(_data,_v)
    end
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
                			local tmpHeroInfo = HeroInfoPanel3:New()
                            local para = {}
                            para.heroBean = _data[k]
                            para.onlyShowCloseButton = true
                			local tmppanel = tmpHeroInfo:Create(para)
                    		tmpHeroInfo:Show()
                    		self.panel.layer:addChild(tmppanel.layer)	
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
            {pic="8.tavern/againX1.png",n="common/button194_normal.png",p="common/button194_pressed.png",x=winSize.width/4,y=120,func=function() remove_self() Inner_TavernUIPanel_go_on_recruit_hero(1) end},
            {pic="8.tavern/againX9.png",n="common/button194_normal.png",p="common/button194_pressed.png",x=3*winSize.width/4,y=120,func=function()remove_self() Inner_TavernUIPanel_go_on_recruit_hero(9) end},
        }
        for k,v in ipairs(btn_list) do
            local btn = createMenuItem(v.n,v.p,v.x,v.y,v.func)
            elementLayer:addChild(btn)
            if v.pic then
	            local pic = CreateCCSprite(v.pic)
	            pic:setPosition(v.x,v.y)
	            elementLayer:addChild(pic)
	        end
        end
        fire_finish = true         
    end

    --计算位置 return list
    function countPositon(card_h,card_w)
    	local basePos = ccp(240,400)--center点的位置
    	local posList = {basePos}
    	local coordinateList = {ccp(1,1),ccp(1,0),ccp(1,-1),ccp(0,-1),ccp(-1,-1),ccp(-1,0),ccp(-1,1),ccp(0,1)}--八个位置均衡排列，使用坐标系进行运算
    	for i,v in ipairs(coordinateList) do--进行循环
    		local x = 1
    		local y = 1
    		if i%2 == 0 then--轴上的点
    			x = 240 + (v.x * 1.5 * card_w)
    			y = 400 + (v.y * 1.5 * card_h)
    		else
    			x = 240 + (v.x * 1.25 * card_w)
    			y = 400 + (v.y * 1.25 * card_h)
    		end 
    		table.insert(posList,ccp(x,y))
    	end
    	return posList
    end
    function showCard()
	    local delay = 0
	    local scale = 0.5

	    for k,v in ipairs(data) do
	        local card = HeroCard:New() --big
	        card:Init(v,1) 
	        if #posList <= 0 then
	        	posList = countPositon(card.card:getContentSize().height/2,card.card:getContentSize().width/2)
	        end
	        local x = posList[k].x
	        local y = posList[k].y 
	        card.card:setPosition(posList[1].x,posList[1].y)
	        card.info = v
	        card.white2 = white
	        table.insert(all_cards,card.card)
	        card.card:setScale(0.5)
	        card.card:setVisible(true)
	        local _t = 0.3
	        local mv = CCMoveTo:create(_t,ccp(x,y))
	        card.card:runAction(mv)
	        local cctmp = CCLayerColor:create(ccc4(255,255,255,255))
	        cctmp:setContentSize(CCSizeMake(106.5,115.5))	
	        cctmp:setPosition(posList[1].x - 53.25 ,posList[1].y-57.75)
	        local b_mv = CCMoveTo:create(_t,ccp(x-53.25,y-57.75))
	        local fade = CCFadeOut:create(1)
	        cctmp:runAction(b_mv)
	        cctmp:runAction(fade)
	        local hero_info = DataManager.getHeroBySystemHeroId(v.shid)
	        if hero_info then
	        	local heroStar = hero_info.heroStar or 0 
	        	if heroStar >= 4 then--need add effect
	        		local needSprite,needAction = ActionHelper.createFrameAnim("needEffect_anim")
	        		layer:addChild(needSprite)
	        		needSprite:setPosition(ccp(posList[k].x-2,posList[k].y-12))
	        		needSprite:runAction(needAction)
	        		needSprite:setVisible(false)
	        		ActionCallback(needSprite,nil,{
			            time = 0.9,
			            delay = 0,
			            onComplete=function()
			              needSprite:setVisible(true)
			            end
			        })
	        	end
	        end
	        elementLayer:addChild(card.card)
	        elementLayer:addChild(cctmp)
	    end
    end

    local plist = 'nineCard_anim'
    if plist and plist ~= '' then
    	local pt_sprite,action = ActionHelper.createFrameAnim(plist)
    	pt_sprite:setPosition(width/2,height/2)
    	layer:addChild(pt_sprite)
    	pt_sprite:runAction(CCSequence:createWithTwoActions(action,CCCallFunc:create(function() particle_finish()   end)))
		PerformWithDelay(nil,0.9, showCard)
    end
    return layer
end

--招募
function Inner_TavernUIPanel:TavernRecruit(id,times)
    --再次一轮，一次或9次
    function Inner_TavernUIPanel_go_on_recruit_hero(times)
        local id = self.tavernRecruit_id
        self:TavernRecruit(id,times)
    end



    --买将请求
    local function BuyRequest()
	    --self:showWaiting()
	    --Tips("-----进去啦-----"..id..times)
    	NetReq.LoadTavernDrawOnline(id,times)
      
	end
	--根据id和times判断花费的金钱
	local function cost()
		if id == 2 and times ==1 then
			return self.panel.gold2_ingot_1:getString()
		elseif id == 2 and times ==9 then
			return self.panel.gold2_ingot_2:getString()
		elseif id == 3 and times ==1 then
			return self.panel.gold3_ingot_1:getString()
		else
			return self.panel.gold3_ingot_2:getString()
		end
		--Tips("____________________"..gold_num)
	end
	--面板展示

	local function ShowTip()
		rf = GoldConsumerTipsUIPanel:New()
		local para={gold_num = cost(),btnCallback=BuyRequest, hero_detail="主公,招兵买马需要花费"}
		local tempPanel=rf:Create(para)
 	    rf:Show()
	    self.panel.layer:addChild(tempPanel.layer)
	end 


	local function IfCoolTimezero( i )
		if "00:00:00" == self:GetFormatedCoolTime(i) then
			return true
		else 
			return false
		end
	end
	local function buyHero()
		local userGold=DataManager.getUserInfoGold()
		local cost = tonumber(cost())
		--Tips("--------cost---------"..cost)
    	if id == 1 then
        	NetReq.LoadTavernDrawOnline(id,times)
    	elseif id == 2 and times == 1 and IfCoolTimezero(1) == true then
    		NetReq.LoadTavernDrawOnline(id,times)		
    		--Tips(IfCoolTimezero(1))
		elseif id == 3 and times == 1 and IfCoolTimezero(2)==true then
			NetReq.LoadTavernDrawOnline(id,times)	
			--Tips(IfCoolTimezero(1))
		elseif userGold >= cost then
			--Tips("..."..userGold)
			ShowTip()
		else 
			NetReq.LoadTavernDrawOnline(id,times)	
		--	ShowTip()
		end
	end 

	if times > 1 then
		if DataManager.getHeroBagLimit() < (DataManager.getHeroBagNum()+times) then
			-- Tips("武将背包满啦！")
			require("BagIsFullPanel")
			local tmpBagIsFull = BagIsFullPanel:New()
			local tmppanel = tmpBagIsFull:Create("hero","TavernPanel")
			tmpBagIsFull:Show()
			self.panel.layer:addChild(tmppanel.layer)	
		end
	else
		if DataManager.isReachHeroBagLimit() then
			-- Tips("武将背包满啦！")
			require("BagIsFullPanel")
			local tmpBagIsFull = BagIsFullPanel:New()
			local tmppanel = tmpBagIsFull:Create("hero","TavernPanel")
			tmpBagIsFull:Show(id,time)
			self.panel.layer:addChild(tmppanel.layer)	
		end
	end
            --self:showWaiting()
            --Tips("-----进去啦-----"..id..times)
    	buyHero()

	--self.panel.startExtend_btn.item:registerScriptTapHandler(function() startExtneds() BtnSoundEffect() end)
    self.tavernRecruit_id = id --再次抽时使用
	UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"TavernRecruit_"..id.."_"..times)
end


function Inner_TavernUIPanel:GetFormatedCoolTime(id)
    local coolTime = self.data_item[id].coolTime
    if coolTime==0 then return "00:00:00" end
    local serverTime = DataManager.getServerSystemTimeAtStart()
    local clientTime = DataManager.getClientSystemTimeAtStart()
    local delta = os.time()*1000 - clientTime
    local remainTime =  coolTime-serverTime-delta
    --cclogtab{serverTime=serverTime,coolTime=coolTime,clientTime=clientTime,remainTime=remainTime}
    remainTime = remainTime>0 and remainTime or 0
	self.remain = remainTime
    local h = math.floor(remainTime/1000/60/60)
    local m = math.floor(remainTime/1000/60) % 60
    local s = math.floor(remainTime/1000) % 60
    return string.format("%02d:%02d:%02d",h,m,s)

end



--启动冷却倒计时
function Inner_TavernUIPanel:StartTimer()
    self.tickHandler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function() TavernPanel_Tick() end, 1, false)
end

--关闭冷却倒计时
function Inner_TavernUIPanel:CancelTimer()
    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickHandler)
end


--退出
function Inner_TavernUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--设置底部tip的提醒
function Inner_TavernUIPanel:setTips(str)
	--self.panel.show_info_txt:setString(str or "")
end

--隐藏
function Inner_TavernUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self:CancelTimer()
	end	
end

--显示
function Inner_TavernUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self:StartTimer()
	end
end

function Inner_TavernUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function Inner_TavernUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end