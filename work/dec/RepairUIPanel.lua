--化神塔
--zhc（Gavin）
RepairUIPanel = {
	panel = nil,
	onlineTimerAnim = nil,      --计时器Anim
	onlineTimerAction = nil,    --计时器Action
	data = nil,
    mindNum = nil,
}
require("RepairDelayUIPanel")
function RepairUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function RepairUIPanel:Create(para)
	local p_name = "RepairUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

    --设置神魂数量
    function RepairUIPanel_setGodNum(num)
    	self.panel.txt_godNum:setString(num)
    end

    --设置时间
    function RepairUIPanel_setTime(value)
    	self.panel.txt_endTime:setString(value)
    end

    --停止修炼
    function RepairUIPanel_stopRepair()
    	self.panel.practiceing_no:setVisible(true)
    	self.panel.practiceing:setVisible(false)
    	self.panel.xiushen_txt:setVisible(false)
        -- self.panel.add_pair:setVisible(false)
        self.panel.add_pair_btn.item:setVisible(false)
    end

    --正在修炼
    function RepairUIPanel_repairing(repairID)
        if not repairID then cclog("function RepairUIPanel_repairing has a nil value(repairid)") return end
    	self.panel.practiceing_no:setVisible(false)
    	self.panel.practiceing:setVisible(true)
    	self.panel.xiushen_txt:setVisible(true)
    	--后续根据ID替换xiushen_txt
    	local titlePath = "Repair/"..StaticDataManager.getSystemDeifyTowerById(repairID).practiceImg..".png"
    	local texture = CCTextureCache:sharedTextureCache():addImage(titlePath)
    	self.panel.xiushen_txt:setTexture(texture)
        -- self.panel.add_pair:setVisible(true)
        self.panel.add_pair_btn.item:setVisible(true)
    end

    function RepairUIPanel_enterRoom(id)
        local towerInfo = StaticDataManager.getSystemDeifyTowerById(id)
        if DataManager.getUserInfo().level >= towerInfo.openLevel then
            self:showWaiting()
            NetReq.Deify_checkLevel({twid = id})
        else
            Tips(towerInfo.openLevel.."级开放")
        end
    end

    function RepairUIPanel_enterRoomCallback(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            DataManager.saveCurRepairTowerID(msgObj.dt.twid)
            LayerManager.jump("RepairUIPanel","RepairRoomUIPanel")
        elseif msgObj.rc == 2001 then
            Tips("没有达到开放等级")
        elseif msgObj.rc == 2002 then
            Tips("每天"..Config.Repair_towerOpenTime.."可进入修炼室修炼")
        end
    end
   
    --初始化panel
    function RepairUIPanel_initUIPanel()
        self.data = DataManager.getRepairUserInfo()
    	if not self.data then cclog("function RepairUIPanel_initUIPanel has a nil value(self.data)") return end
    	local list = DataManager.getRepairTowerData() --塔信息动态数据
    	local hasGodNum = self.mindNum --拥有神魂数量
    	RepairUIPanel_setGodNum(hasGodNum) --设置神魂的数量
    	if self:calOnlineTimeReduce() <= 0 then --是否开始倒计时 是否修炼
    		self:stopOnlineTimer()
    		RepairUIPanel_setTime("00:00")
    		--停止修炼
    		RepairUIPanel_stopRepair()
    	else
    		self:startOnlineTimer()
    		if not self.data.utid then cclog("function RepairUIPanel_initUIPanel has a nil value(self.data.utid)") return end
    		RepairUIPanel_repairing(self.data.utid)
    	end
    	--拼数据
    	local function pingData(list)
    		local function getListInfo(id)
    			return StaticDataManager.getSystemDeifyTowerById(id)
    		end
    		for i,v in ipairs(list) do
	    		v.dataInfo = getListInfo(v.id)
	    	end
	    	return list
    	end
    	local dataList = pingData(list)
    	--初始化列表
    	local function RepairUIPanel_ItemCall(item,x,y)
    		local data = item.data
            if not data then cclog("function RepairUIPanel_ItemCall has a nil(data)") return end
            if not data.id then cclog("function RepairUIPanel_ItemCall has a nil(data.id)") return end
            RepairUIPanel_enterRoom(data.id)
    	end

    	local function RepairUIPanel_OnItemShowCallback(scroll_view,item,data,i)
    		--title
    		local titlePath = "Repair/"..data.dataInfo.img..".png"
    		local titleTextTure = CCTextureCache:sharedTextureCache():addImage(titlePath)
    		item.listItem_towerName:setTexture(titleTextTure)

    		--产出
    		local addNum = data.dataInfo.output
    		item.item_txt_godNum:setString(addNum)

    		--修炼室占有
    		local txt = data.ern.."/"..data.rmn
    		item.item_txt_room:setString(txt)

            item.wuxianzhi:setVisible(false)
            if data.rmn == 0 then
                item.wuxianzhi:setVisible(true)
                item.item_txt_room:setVisible(false)
            end
    	end
    	self.panel:InitListView(dataList,{},RepairUIPanel_OnItemShowCallback,RepairUIPanel_ItemCall)
    end

    --获取塔的列表信息
    function RepairUIPanel_getTowerListCall(msgObj)
        self:hideWaiting()
    	if msgObj.rc == 1000 then
            self.mindNum = DataManager.getMind()
    		RepairUIPanel_initUIPanel()
    	else
    		LayerManager.back("RepairUIPanel","HomePanel")
            Tips("等级不足")
    	end
    end

    require("RepairReportUIPanel")
    local reportPanel = RepairReportUIPanel:New()
    local reportLayer = reportPanel:Create({comeFrom = "RepairUIPanel"})
    self.panel.layer:addChild(reportLayer.layer)

    function RepairUIPanel_refleshReport()
        reportPanel:update()
        RepairUIPanel_initUIPanel()
    end

    function RepairUIPanel_refleshTower(msgObj)
        self.mindNum = DataManager.getMind()
        RepairUIPanel_initUIPanel()
    end

    --刷新用户信息
    function RepairUIPanel_refleshUserInfo()
        self.mindNum = DataManager.getMind()
        RepairUIPanel_initUIPanel()
    end

    function RepairUIPanel_buyPairTimeCall(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            RepairUIPanel_initUIPanel()
        elseif msgObj.rc ==2001 then
            Tips("元宝不足")
        elseif msgObj.rc == 2002 then
            Tips("已经购买过延长修炼")
        end
    end

    function RepairUIPanel_buyPairTime()
        local function enterOk(i)
             local towerData = StaticDataManager.getSystemDeifyTowerById(DataManager.getRepairUserInfo().utid)
            if not towerData then cclog("function RepairRoomUIPanel_protectedEnter has a nil value(towerData)") return end
            local type=0
            if i == 1 then
                type=2
            elseif i == 2 then
                type=1
            else 
                return
            end
            self:showWaiting()
            NetReq.Deify_buyDeifyTime({type=type})
        end
        local towerData = StaticDataManager.getSystemDeifyTowerById(DataManager.getRepairUserInfo().utid)
        if not towerData then cclog("function RepairRoomUIPanel_protectedEnter has a nil value(towerData)") return end
        local price = towerData.buyDeifyTimePrice
        RepairDelayUIPanel:Create({parent = self.panel.layer ,msg="每一次修炼只能开启一次延长修炼，请选择开启时长",callback = enterOk , gold1 = price ,gold2 = price * 2.6  })
    end

	-- 测试时候专用
	-- local list = StaticDataManager.getSystemDeifyTower()
 --    self.panel:InitListView(list,{},nil,nil)
    self:showWaiting()
    NetReq.Deify_getTowerList()
    self.panel.button_god_btn.item:registerScriptTapHandler(function() 
        if Config.RepairGod_level > DataManager.getUserInfo().level then
            Tips(Config.RepairGod_level.."级开放化神")
        else
            LayerManager.jump("RepairUIPanel","SelectGodHeroUIPanel") 
        end
        end)
    self.panel.add_pair_btn.item:registerScriptTapHandler(function() 
        RepairUIPanel_buyPairTime()
     end)
    self.panel.show_none_txt:setString("品质更高的塔收益更高")
    return self.panel
end

--启动在线计时（倒计时）
function RepairUIPanel:startOnlineTimer()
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
function RepairUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

--计算在线时长（倒计时）
function RepairUIPanel:calOnlineTimeReduce()
    --使用当前的系统时间减去启动时的系统时间
    if not self.data then cclog("function RepairUIPanel:calOnlineTimeReduce has a nil value(self.data)") return end
    local currentTime = os.time()
    local time =  self.data.cd --cd时间
    local restTime = (time - DataManager.getServerSystemTimeNow())/1000 + os.time()
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--刷新在线时间
function RepairUIPanel:updateTime()
   local time = self:calOnlineTimeReduce()
   RepairUIPanel_setTime(self:time_tostring(time))
   if time <= 0 then
   		RepairUIPanel_stopRepair()
   		self:stopOnlineTimer()
   end
end

--时间转换 remainTime为秒数
function RepairUIPanel:time_tostring(remainTime)
    local m = math.floor(remainTime/60)
    local s = math.floor(remainTime) % 60
    return string.format("%02d:%02d",m,s)
end

--退出
function RepairUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RepairUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RepairUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function RepairUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function RepairUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

