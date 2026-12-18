-- VIP逻辑文件
--
--
require("AnalyticsUmeng")
require("ListView2")
require("VipDetailUIPanel")
Inner_VIPUIPanel = {
panel = nil,
waitingUIPanle = nil,
vip_data = nil,
vipLevel = 0,
vip_index = 0,
parent = nil,
}

function Inner_VIPUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function Inner_VIPUIPanel:Create(para)
	self.parent = para.parent
    local SCROLL_VIEW_TOP_W = 300
    local SCROLL_VIEW_TOP_H = 65
	local SCROLL_VIEW_W = 340
    local SCROLL_VIEW_H = 205
	
	local SCROLL_VIEW_TOP_X = 25
    local SCROLL_VIEW_TOP_Y = 410
	local SCROLL_VIEW_X = 25
    local SCROLL_VIEW_Y = 128 
	
	local p_name = "Inner_VIPUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	local max_vip_level = DataManager.getMaxVipLevel()

	--箭头动画

	self.panel.arrow_left:runAction(ActionHelper.createMoveActionForever(-3,0))
	self.panel.arrow_right:runAction(ActionHelper.createMoveActionForever(3,0))
	
	function ShowVIPDetail(vip_detail,cont_w)	
		cont_w = cont_w-20
		local item_layer = CCLayer:create()
		--vip_detail = "你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好你好"
		local content_h = getLabelRowHeight(vip_detail,17,cont_w)

		local line = CreateLabel(vip_detail,nil,16,ccc3(255,255,255),kCCTextAlignmentLeft,CCSize(cont_w,content_h)) 
		--line:setColor(ccc3(92,54,33))
		--line:setDimensions(CCSize(cont_w,content_h))
		line:setHorizontalAlignment(0)
		--line:setAnchorPoint(ccp(0.5,0.5))
		line:setPosition(20,content_h/2)
		item_layer:addChild(line)

		item_layer:setContentSize(CCSizeMake(cont_w,content_h))
		return item_layer
	end
    
    function showNewsDetail(vip_detail,containerLayer,view_h,cont_w)
    	--清空所有内容
        containerLayer:removeAllChildrenWithCleanup(true)
		local total_height = 0
		
		local item_layer = ShowVIPDetail(vip_detail,cont_w)
        
		item_layer:setPosition(0,total_height)
		total_height = total_height + item_layer:getContentSize().height
		containerLayer:addChild(item_layer)
        
        --设置内容区域偏移
        containerLayer:setContentSize(CCSizeMake(cont_w,total_height))
        containerLayer:setPosition(0,view_h - total_height)
    end
	
	--详细信息查看
	function CreateNewsDetailInfo(view_w,view_h,x,y,s_type)
		local root_layer = CCLayer:create()
		local scroll_view = CCScrollView:create()
		scroll_view:setAnchorPoint(ccp(0,0))
		scroll_view:setViewSize(CCSizeMake(view_w,view_h))  
		scroll_view:setDirection(1) -- 方向
		scroll_view:setTouchEnabled(true)  
		scroll_view:setContentOffset(ccp(0,0))
		scroll_view:setPosition(x,y) 
		
		--被裁剪的层用于承载内容区域
		local containerLayer = CCLayer:create()
		containerLayer:setAnchorPoint(ccp(0,0))

		scroll_view:setContainer(containerLayer)
		if s_type == 1 then
			self.containerLayer_1 = containerLayer
		else
			self.containerLayer_2 = containerLayer
		end  
		scroll_view:setContentOffset(ccp(0,0))
		return scroll_view
	end
	

	
	function RefreshUIShow()	
		local user_info = DataManager.getUserInfo()
		self.vipLevel = user_info.vipLevel
		self.vip_index = self.vipLevel + 1
		if self.vip_index>11 then
			self.vip_index=11
		end
		
		local vip_info = DataManager.getVipData(1)

		self.panel.top_level_value:setString(self.vipLevel)
		local top_vip_data = DataManager.getVipByLevel(self.vipLevel>max_vip_level and max_vip_level or self.vipLevel)
		local vip_data = DataManager.getVipByLevel((self.vipLevel+1 > max_vip_level) and max_vip_level or (self.vipLevel+1))
		
		cclog("..........."..vip_data.needMoney)
		if user_info.payAmount > vip_data.needMoney then
			self.panel.txt_gold:setString((vip_data.needMoney).."/"..(vip_data.needMoney))
			self.panel.vip_gold_progress_frontground:setPercentage(vip_data.needMoney*100/vip_data.needMoney)
		else
			self.panel.txt_gold:setString((user_info.payAmount).."/"..(vip_data.needMoney))
			self.panel.vip_gold_progress_frontground:setPercentage(user_info.payAmount*100/vip_data.needMoney)
		end
        
        
		if user_info.vipLevel > 0 and (vip_info.status == 1 or vip_info.status == 2 )then
			self.panel.menu_charge:setVisible(false)
			self.panel.menu_charge_btn:setVisible(false)
			if vip_info.status == 1 then
				self.panel.menu_registrate:setVisible(true)
				self.panel.menu_registrate_btn:setVisible(true)
			elseif vip_info.status == 2 then
				self.panel.menu_registrate_btn:setEnabled(false)
				self.panel.menu_registrate_btn.item:setEnabled(false)
			end
		else
			self.panel.menu_registrate:setVisible(false)
			self.panel.menu_registrate_btn:setVisible(false)
			self.panel.menu_charge:setVisible(true)
			self.panel.menu_charge_btn:setVisible(true)
		end
		self.panel.layer:addChild(CreateNewsDetailInfo(SCROLL_VIEW_TOP_W,SCROLL_VIEW_TOP_H,SCROLL_VIEW_TOP_X,SCROLL_VIEW_TOP_Y,1),2)
		showNewsDetail(top_vip_data.reward,self.containerLayer_1,SCROLL_VIEW_TOP_H,SCROLL_VIEW_TOP_W)

	end
	--vip商城
	function Inner_VIPUIPanel:VIP_store()
		self:showWaiting()
		-- NetReq.getMallList(2) -- 请求获取vip商城数据
		self.parent:Show_VIPstore()

	end	

	self.panel.menu_registrate_btn.item:registerScriptTapHandler(function() self:ReceiveVipGiftBag() BtnSoundEffect() end)
	self.panel.menu_charge_btn.item:registerScriptTapHandler(function() self:TavernRecharge() BtnSoundEffect() end)
	self.panel.menu_VIP_store_btn.item:registerScriptTapHandler(function() self:VIP_store() BtnSoundEffect() end)

    
	function Inner_VIPUIPanel_freshList(msgObj)
		self:hideWaiting()			
		if msgObj.rc == 1000 then
			Tips("领取成功")
			RefreshUIShow()
			if msgObj.dt.dr then
				local dropList =  msgObj.dt.dr
				require('EffectUtils')
				EffectUtils.DropFlash(self.panel.layer,dropList)
			end	
		elseif msgObj.rc == 2001 then
			Tips("VIP等级不足")
		elseif msgObj.rc == 2002 then
			Tips("当天已经领取过")
		end
	end
	
	function Inner_VIPUIPanel_UserStatusCallback()
		local user_cur_viplevel = DataManager.getVipLevel()
		if self.vipLevel < user_cur_viplevel then
			RefreshUIShow()
		end
	end
	
	local function ListView2_CallBack(index)
		--RefreshUIShow()
	end
	RefreshUIShow()
	--点击滚动VIP图标时回调
	local function ListView2_ClickBack(index)
		cclog("---"..index)
		--可以继续购买
		local rf = VipDetailUIPanel:New()		
        local para={i=index}	
		local tempPanel=rf:Create(para)
	
        LayerManager.getMainScene():addChild(tempPanel,1000)  
		rf:Show()
		
       
	end
	
	local function vipSrollView()
		--滑动活动
		local cardArray = {} --

		local cache = CCSpriteFrameCache:sharedSpriteFrameCache()
    	cache:addSpriteFramesWithFile("particle/vip.plist", "particle/vip.png")

		for k=1,11 do
			--local tmpIcon = CreateCCSprite(string.format("8.tavern/v%d.png",k))
			--cardArray[k] = tmpIcon
			local tmpIcon = CCSprite:createWithSpriteFrameName(string.format("v%d.png",k))
			cardArray[k] = tmpIcon
		end
		local cardPara={
			data=cardArray,--精灵列表
			pos={x=240,y=115},--左下角坐标
			size={width=420,height=200},--大小
			bottomY=-50,--下标显示的位置
			ChangeCallBack=ListView2_CallBack,--切换回调
			ClickCallBack=ListView2_ClickBack,--点击回调
			index = self.vip_index,--标签
			isCover=true,--是否显示遮罩，不写则不显示遮罩
			highlight=nil,--对应精灵的高亮列表
			scale={minScale=1,maxScale=1},--缩放值
			padding=145,--间隔
		}
		self.cardView = ListView2:New()
		local cardLayer = self.cardView:Create(cardPara)
		self.panel.layer:addChild(cardLayer)
	end
	
	vipSrollView()

    return self.panel
end

--领取
function Inner_VIPUIPanel:ReceiveVipGiftBag()	
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"ReceiveVipGiftBag")
	NetReq.ReceiveVipGiftBag()
	self:showWaiting()
end

--充值
function Inner_VIPUIPanel:TavernRecharge()
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"TavernRecharge")
    --商城充值入口
    if not Config.isOpenRecharge then
        Tips("暂未开放")
        return
    end
    LayerManager.jump("TavernPanel","StoreUIPanel")	
end

--退出
function Inner_VIPUIPanel:Release()
	if self.panel then
		-- self:Hide()
		if self.cardView then
			self.cardView:Release()
		end
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function Inner_VIPUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function Inner_VIPUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function Inner_VIPUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function Inner_VIPUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end