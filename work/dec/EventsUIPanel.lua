-- 活动逻辑文件
-- Erica
--
require("AddStrengthUIPanel")
require("RegistrateUIPanel")
require("IndentureUIPanel")
require("GiftUIPanel")
require("PayAwardUIPanel")
require("ActLevelUIPanel")
require("TotalRechargeUIPanel")
require("AddUpRechargeUIPanel")
require("SingleRechargeUIPanel")
require("ExchangeGoodsUIPanel")
require("ToolLotteryUIPanel")
require("InvitePartnersUIPanel")
require("DailyConsumptionRebateUIPanel")
require("TheCumulativeConsumptionRebateUIPanel")
require("DailyRecruitmentRebateUIPanel")
require("TheCumulativeRecruitmentRebateUIPanel")
require("ListView2")
require("AddFunsUIPanel")
EventsUIPanel = {
panel=nil,
g_selectType=0,	--状态
current_select=0,
centerUIPanle,
itemList={},
}
 

function EventsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end


--创建
function EventsUIPanel:Create(para)
	cclog("EventsUIPanel:Init")
    local p_name = "EventsUI"
    local panel = Panel:New()
    self.panel = panel
    self.panel:InitPanel(p_name)

    -- 拉活动列表
    NetReq.Activity_getDisplayAcitvity()
    
    local layer = self.panel.layer
	self.selectPos = 1
	local idx = {
		item_icon_bg ="icon",
    }

   



	local moveLeftAction = ActionHelper.createMoveActionForever(3,0)
	self.panel.arrow_left:runAction(moveLeftAction)
	self.panel.arrow_left:setVisible(false)
	local moveRightAction = ActionHelper.createMoveActionForever(-3,0)
	self.panel.arrow_right:runAction(moveRightAction)
	local function ListView2_CallBack(index)
		self:showCenterPanel(self.data[index],index)
	end
	
	local function ListView2_ClickBack(index)
		self:showCenterPanel(self.data[index],index)
	end
	
	function EventsUIPanel_freshList() 
		self.data = DataManager.getEvents()
		-- if DataManager.isVipFirstChargeData() and Config.isOpenRecharge then
		if DataManager.isGetVipFirstCharge() and Config.isOpenRecharge then
			self.data = DataManager.getSystemActivityList()
		else
			self.data = DataManager.getSystemActivityListByFilter(5)
		end
		if para.index then
			for i=1,#self.data do
				if self.data[i].eventsId == para.index then
					self.selectPos = i
				end
			end
		end
		--滑动活动
		local cardArray = {} --
		local card_sel_Array = {} --
		for i=1,#self.data do
			local tmpIcon = CreateCCSprite(self.data[i].icon)
			local tmpIcon_sel = CreateCCSprite("events/icon_light_img.png")
			cardArray[i] = tmpIcon
			card_sel_Array[i] = tmpIcon_sel
		end
		local cardPara={
			data=cardArray,--精灵列表
			pos={x=240,y=490},--左下角坐标
			size={width=480,height=190},--大小
			bottomY=10,--下标显示的位置
			ChangeCallBack=ListView2_CallBack,--切换回调
			ClickCallBack=ListView2_ClickBack,--点击回调
			index = self.selectPos,--标签
			isCover=true,--是否显示遮罩，不写则不显示遮罩
			highlight=card_sel_Array,--对应精灵的高亮列表
			scale={minScale=0.65,maxScale=1},--缩放值
			padding=190,--间隔
		}
		local cardView = ListView2:New()
		local cardLayer = cardView:Create(cardPara)
		self.cardView = cardView
		self.panel.layer:addChild(cardLayer)
	end
	EventsUIPanel_freshList()

	--查询活跃度完成列表
	self:showWaiting()
	NetReq.Activity_getActivityTaskList()

	function EventsUIPanel_TaskList_CallBack()
		self:hideWaiting()
		if self.centerUIPanle and self.g_selectType == 6 then
			self.centerUIPanle:ActLevelUIPanel_TaskList()
		end
	end

	--单笔充值列表
	NetReq.SingleRecharge_getList()
	--累计充值列表
	NetReq.TotalRecharge_getList()

	--新手引导
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step20)
    return self.panel
end

--退出
function EventsUIPanel:Release()
	if self.cardView then
		self.cardView:Release()
		self.cardView = nil
	end
	
	self:hideCenterPanel()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function EventsUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function EventsUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function EventsUIPanel:DoBtn_click(i)
	cclog("DoBtn_click")
	if i == 1 then
		self.panel.pic_encounter:setPosition(self.panel.menu_item_encounter_title:getPosition())
	elseif  i == 2 then
		self.panel.pic_encounter:setPosition(self.panel.menu_item_sns_title:getPosition())
	elseif  i == 3 then
		self.panel.pic_encounter:setPosition(self.panel.menu_item_feast_title:getPosition())
	end
end

function EventsUIPanel:showCenterPanel(data,index)
	if data.panel_name == "" then
		Tips("敬请期待")
		return false
	end
	DataManager.setEventTagToDone(data.eventsId)
	DataManager.saveEventsPanelCurSlect(data.eventsId)
	local centerUIPanle = nil
	current_select = data.eventsId
	if index == 1 then
		self.panel.arrow_left:setVisible(false)
		self.panel.arrow_right:setVisible(true)
	elseif index == #self.data then 
		self.panel.arrow_left:setVisible(true)
		self.panel.arrow_right:setVisible(false)
	else
		self.panel.arrow_left:setVisible(true)
		self.panel.arrow_right:setVisible(true)
	end

	if current_select == self.g_selectType then
		return
	else
		self:hideCenterPanel()
		local id = current_select
		if id == 1 then
			centerUIPanle = AddStrengthUIPanel:New()
		elseif  id == 2 then
			centerUIPanle = RegistrateUIPanel:New()
			
	    elseif  id == 3 then
			centerUIPanle = IndentureUIPanel:New()  
		elseif  id == 4 then
		    centerUIPanle = GiftUIPanel:New()
		elseif  id == 5 then 
		    centerUIPanle = PayAwardUIPanel:New()  
		elseif  id == 6 then 
		    centerUIPanle = ActLevelUIPanel:New() 
			centerUIPanle:SetEventsPanel(self,DataManager.getEvents()[1])
		elseif id == 7 then
			centerUIPanle = ExchangeGoodsUIPanel:New() 
		elseif id == 8 then
			centerUIPanle = SingleRechargeUIPanel:New() 
		elseif id == 9 then
			centerUIPanle = TotalRechargeUIPanel:New() 
		elseif id == 10 then
			centerUIPanle = ToolLotteryUIPanel:New()
		elseif id == 11 then
			centerUIPanle = InvitePartnersUIPanel:New()
		elseif id == 12 then
			centerUIPanle = AddUpRechargeUIPanel:New()
		elseif id == 13 then
			centerUIPanle = AddFunsUIPanel:New()
		elseif id == 25 then --每日招募返利
			centerUIPanle = DailyRecruitmentRebateUIPanel:New()
		elseif id == 26 then--累计招募返利
			centerUIPanle = TheCumulativeRecruitmentRebateUIPanel:New()
		elseif id == 27 then --每日消耗返利
			centerUIPanle = DailyConsumptionRebateUIPanel:New()
		elseif id == 28 then --累计消耗返利
			centerUIPanle = TheCumulativeConsumptionRebateUIPanel:New()
		elseif  data.panel_name == "" then
			return
		end
		local p = centerUIPanle:Create()
		self.centerUIPanle = centerUIPanle
		self.centerUIPanle:Show()
		self.panel.layer:addChild(p.layer,2)	
		self.g_selectType = current_select
	end
	return true
end


function EventsUIPanel:showAddStrengthUIPanel(data)
	local index = 0
	local events = DataManager.getEvents() 
	self:showCenterPanel(data)
	for k,v in pairs(events) do
		if v.eventsId == data.eventsId then
			index = k
		end
	end
	
	for i=1,#self.itemList do
		if index == i then
           self.itemList[i].select_bg:setVisible(true)
		else
			self.itemList[i].select_bg:setVisible(false)
		end
	end 
end

function EventsUIPanel:hideCenterPanel()
	if  self.centerUIPanle then
		self.centerUIPanle:Hide()
		self.centerUIPanle:Release()
	end
end

function EventsUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function EventsUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end