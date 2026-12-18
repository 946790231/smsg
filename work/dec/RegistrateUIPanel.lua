-- 充值逻辑文件
--
--
require("AnalyticsUmeng")

RegistrateUIPanel = {
panel = nil,
waitingUIPanle = nil,
corndata=nil,
}

function RegistrateUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function RegistrateUIPanel:Create(para)
	
   	local p_name = "RegistrateUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	local data = {}
	self.data = DataManager.getCheckInDropList()
	self.checkinfo = DataManager.getCheckInInfo()
	idx = {
		item_head_icon ="icon",
		item_txt_level = "day",
    }
		self.panel.events_time_desc:setString("累计登录")

	local function CheckUp()
		local items_h = self.panel.scroll_view.listview_items
        --增加升级                            
        local arr = CCArray:create()
        local scale = CCScaleTo:create(0.1,2)
        local _delay = CCDelayTime:create(0.4)
        local scale2 = CCScaleTo:create(0.1,1)
        arr:addObject(scale)
        arr:addObject(_delay)
        arr:addObject(scale2)
        local sq = CCSequence:create(arr)
       -- cclog("............"..#items_h.."....................."..self.checkinfo.day)
        if self.checkinfo.day <= #items_h then
	        items_h[self.checkinfo.day].check_icon:runAction(sq)	
	    end
    end
    
	function RegistrateUIPanel_freshList()
		if not self.panel then return end
		self.checkinfo = DataManager.getCheckInInfo()
		self.panel.events_rule_desc:setString("积累登录会有奖励哦！下次奖励时间是"..(self.checkinfo and self.checkinfo.finishDay or 30).."天以后哦！")
		local sprite
		cclog("self.checkinfo.checkIn == 1----------"..self.checkinfo.checkIn)
		if self.checkinfo.checkIn == 1 then
			sprite = CreateCCSprite("events/registrated_img.png") 
			self.panel.pop_btn_todo_btn:setVisible(false)
			self.panel.pop_btn_todo_btn.item:setVisible(false)
			self.panel.pop_btn_todo:setTexture(sprite:getTexture())
			--self.panel.pop_btn_todo:setVisible(false)
		end
		
		self.data = DataManager.getCheckInDropList()
        if not self.data then return end	
		self.panel:InitListView(self.data,idx,nil,nil,nil,0)
		local items_h = self.panel.scroll_view.listview_items
		for i=1,#self.data do
			
			if self.data[i].isChechIn then
				items_h[i].check_icon:setVisible(true)
				if items_h[i+1] then
					x,y = items_h[i+1].check_icon:getPosition()
				end
			end
			local icon_sprite = CreateCCSprite(self.data[i].icon) 
			items_h[i].head_bg:setTexture(icon_sprite:getTexture())
			if self.data[i].toolType == 1 or self.data[i].toolType == 2 then
				cclog("self.data[i].toolNum"..self.data[i].toolNum)
				items_h[i].add_num:setVisible(true)
				items_h[i].add_num:setString(self.data[i].toolNum and "X"..self.data[i].toolNum or "")
			end
		end
	end
	
	function Awards_Layer(data)
		if not data then return nil end
		tip_pic = data.small_icon
		pic_icon = data.img
		txt = data.toolNum
		local winSize = DirectorGetWinSize()
		local layer = CCLayerColor:create(ccc4(0,0,0,180))
		local x = winSize.width/2
		local y = winSize.height/2
		local y_offset = 180
		layer:setContentSize(CCSize(winSize.width,winSize.height))

		--播放动画
		local animSprite,action = ActionHelper.createFrameAnim("receive")
		layer:addChild(animSprite)
		animSprite:setPosition(winSize.width/2,winSize.height/2)
		animSprite:runAction(action)


		function remove_self()
			DataManager.updateUserCheckInDropList(self.checkinfo.day+1)
			RegistrateUIPanel_freshList()
			CheckUp()
			animSprite:stopAction(action_shine)
			action_shine = nil
			layer:removeFromParentAndCleanup(true)
		end

		function ontouch(e,x,y)
			return true
		end

		layer:registerScriptTouchHandler(ontouch,false,-128,true)
		layer:setTouchEnabled(true)

		if data.toolType ~= 2001 and data.toolType ~= 3001 then
			local icon_sprite = CreateCCSprite(pic_icon)
			icon_sprite:setPosition(x,y)
			layer:addChild(icon_sprite)
		elseif data.toolType == 2001 then
			local tmpCard = EquipmentCard:New()
			equipment_info = DataManager.getEquipmentBySystemEquipId(data.toolId)
			tmpCard:Init(equipment_info)
			tmpCard.card:setPosition(x,y)
			-- tmpCard.card:setScale(0.8)
			layer:addChild(tmpCard.card)
		elseif data.toolType == 3001 then
			local tmpCard = HeroCard:New()	--取卡牌
			heroBean = DataManager.getHeroBySystemHeroId(data.toolId)
			tmpCard:Init(heroBean)
			tmpCard.card:setPosition(x,y)
			-- tmpCard.card:setScale(0.7)
			layer:addChild(tmpCard.card)
		end
		if tip_pic then
			local tip_sprite = CreateCCSprite(tip_pic)
			tip_sprite:setPosition(x-30,y-y_offset)
			layer:addChild(tip_sprite)
			local add_sprite = CreateCCSprite("events/add_img.png")
			add_sprite:setPosition(x,y-y_offset)
			layer:addChild(add_sprite)
			local txt_sprite = CCLabelBMFont:create(txt,"fnt/num_16_infor.fnt") 
			txt_sprite:setPosition(x+10,y-y_offset)
			txt_sprite:setAnchorPoint(ccp(0,0.5))
			layer:addChild(txt_sprite)
		end

		local btn_list = {
			{pic="events/receive_awards_img.png",n="common/button154_normal.png",p="common/button154_pressed.png",x=winSize.width/2,y=120,func=function() remove_self() end},
		}
		for k,v in ipairs(btn_list) do
			local btn = createMenuItem(v.n,v.p,v.x,v.y,v.func)
			layer:addChild(btn)
			local pic = CreateCCSprite(v.pic)
			pic:setPosition(v.x,v.y)
			layer:addChild(pic)
		end

		return layer
	end
	
	function RegistrateUIPanel_NetfreshList(_obj)
		local result = _obj.rc
		self:hideWaiting()	
		if result == 1000 then		
			if self.data[self.checkinfo.day].toolType ~= 0 then
				local awards_Layer = Awards_Layer(self.data[self.checkinfo.day])
				self.panel.layer:addChild(awards_Layer,1024)
			end
			
		elseif result == 2001 then
			Tips("当天已经签到")
		elseif result == 2002 then
			Tips("已经到达最大可领取天数")
		end
	end
	require("CardManager")
		--返回
	function RegistrateUIPanel_Btn_click()	
		self:showWaiting()
		NetReq.Activity_checkIn()
	end

	RegistrateUIPanel_freshList(0)
	self.panel.pop_btn_todo_btn.item:registerScriptTapHandler(function() RegistrateUIPanel_Btn_click() BtnSoundEffect() end)
	
    return self.panel
end


--退出
function RegistrateUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RegistrateUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function RegistrateUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function RegistrateUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function RegistrateUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end