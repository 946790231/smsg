--国战排行
--zhc
--
WarRankUIPanel = {
panel = nil,
data = nil,
}

function WarRankUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function WarRankUIPanel:Create(para)
    local p_name = "WarRankUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)


    function WarRankUIPanel_ontouch()
    	return true
    end
    --数据回调后初始化UI
    function reinitUI()
		local idx = {
	    }
	    
	    local function WarRankUIPanel_ItemCall(item,x,y)
	    	-- cclog(x,y)
	     --     if item.data and item.data.status == 1 then

	     --     	 if x > 90 and x < 190 then --领取奖励
	     --     	 	self:showWaiting()
	     --     	 	NetReq.War_receive()
	     --     	 end
	     --     end
	    end

	    local function WarRankUIPanel_clickCall(offx,itemBtn)
	    	if itemBtn.data and itemBtn.data.status == 1 then
	    		self:showWaiting()
	         	 NetReq.War_receive()
	    	end
	    end

	    local function OnItemShowCallback(scroll_view,item,data,i)
	    	item.data = data
	     	item.list_user_rank:setString(data.rank..'') --名次
	     	item.list_user_nickname:setString(data.nickname..'')--名字
	     	item.list_user_level:setString("LV."..data.userLevel..'')--等级
	     	item.list_user_totalRank:setString(data.attackNum..'')--击杀人数
	     	item.list_rank_bg:setVisible(false) --圈圈设置不可见
	     	item.vip_level:setVisible(false)
	     	if data.userVipLevel and data.userVipLevel > 0 then	 --vip等级
				local vip_shine = WidgetHelper.createVipLevelForever(data.userVipLevel)
				vip_shine:setPosition(item.vip_level:getPosition())
				item.itemLayer:addChild(vip_shine)			
				item.vip_shine = vip_shine			
			end

			if data.rank<= 3 then --排行信息设置
				item.list_rank_bg:setVisible(true)
				local sprite = CreateCCSprite("pk/"..i..".png") 
				item.list_rank_bg:setTexture(sprite:getTexture())
			elseif data.rank >=10 then
				item.list_rank_bg:setVisible(false)
			else 
				item.list_rank_bg:setVisible(true)
				local sprite = CreateCCSprite("pk/4.png") 
				item.list_rank_bg:setTexture(sprite:getTexture())
			end

			--头像信息
			local heroInfo = DataManager.getHeroBySystemHeroId(data.systemHeroID)
			local heroIcon = GetHeroHead(heroInfo)
			item.itemLayer:addChild(heroIcon)
			heroIcon:setPosition(item.icon_hero1:getPosition())
			--是否可以领取奖励
			if data.status and data.status == 1 then
				item.item_btn_getAward:setVisible(true)
				item.item_btn_getAward_btn:setVisible(true)
			else
				item.item_btn_getAward:setVisible(false)
				item.item_btn_getAward_btn:setVisible(false)
			end
			item.item_btn_getAward_btn.item['data']=data
    		item.item_btn_getAward_btn.item:registerScriptTapHandler(WarRankUIPanel_clickCall)
	    end
	    self.panel:InitListView(self.data,idx,OnItemShowCallback,WarRankUIPanel_ItemCall)
	end

	--设置状态为已领取
	function WarRankUIPanel_localSet()
		for i,v in ipairs(self.data) do
			self.data[i].status = 2
		end
	end

	--领取奖励回调
	function WarRankUIPanel_getAwardCall(msg)
		self:hideWaiting()
		if msg.rc == 1000 then
			Tips("领取击杀奖励成功")
			WarRankUIPanel_localSet()
			reinitUI()
		elseif msg.rc == 2001 then
			Tips("没有奖励可以领取")
		end
	end

	--回调
	function WarRankUIPanel_netCallRankList(msg)
		self:hideWaiting()
		self.data = msg
		reinitUI()
	end

	--请求数据
	self:showWaiting()
	NetReq.War_getAttackRankList()
	self.panel.score_get_detail:setString("每周日晚上19：30以后可领取周统计前10奖励，周三开始前重置")
	self.panel.button_back_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() end)
    return self.panel
end





--退出
function WarRankUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function WarRankUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function WarRankUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(WarRankUIPanel_ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function WarRankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function WarRankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end