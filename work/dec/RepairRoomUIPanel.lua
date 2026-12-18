--修炼室
--zhc(Gavin)

RepairRoomUIPanel = {
	panel = nil,
	onlineTimerAnim = nil,      --计时器Anim
	onlineTimerAction = nil,    --计时器Action
}
require("RepairPayUIPanel")
require("RepairDelayUIPanel")
function RepairRoomUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function RepairRoomUIPanel:Create(para)
	local p_name = "RepairRoomUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

    function RepairRoomUIPanel_setTitle(id)
    	if not id then cclog("RepairRoomUIPanel_setTitle has a nil value(id)") return end
    	local dataInfo = StaticDataManager.getSystemDeifyTowerById(id)
    	local titlePath = "Repair/"..dataInfo.img.."_title.png"
    	local texture = CCTextureCache:sharedTextureCache():addImage(titlePath)
    	self.panel.repair_title:setTexture(texture)
    end

    --设置神魂数量
    function RepairRoomUIPanel_setGodNum(num)
    	self.panel.txt_godNum:setString(num)
    end

    --设置时间
    function RepairRoomUIPanel_setTime(value)
    	self.panel.txt_endTime:setString(value)
    end

    --停止修炼
    function RepairRoomUIPanel_stopRepair()
    	self.panel.practiceing_no:setVisible(true)
    	self.panel.practiceing:setVisible(false)
    	self.panel.xiushen_txt:setVisible(false)
        self.panel.add_pair_btn.item:setVisible(false)
    end

    --正在修炼
    function RepairRoomUIPanel_repairing(repairID)
    	self.panel.practiceing_no:setVisible(false)
    	self.panel.practiceing:setVisible(true)
    	self.panel.xiushen_txt:setVisible(true)
    	--后续根据ID替换xiushen_txt
    	local titlePath = "Repair/"..StaticDataManager.getSystemDeifyTowerById(repairID).practiceImg..".png"
    	local texture = CCTextureCache:sharedTextureCache():addImage(titlePath)
    	self.panel.xiushen_txt:setTexture(texture)
        self.panel.add_pair_btn.item:setVisible(true)
    end

     --占领修炼室
    function RepairRoomUIPanel_holdRoom()
    	local function enterOk()
	    	self:showWaiting()
	    	NetReq.Deify_occupy({twid = DataManager.getCurRepairTowerID(),rid = DataManager.getCurRepairRoomID()})
	    end
	    local data = StaticDataManager.getSystemDeifyTowerById(DataManager.getCurRepairTowerID())
	    local num = data.copper
	    local tip = ""
	    local tip1 = "是否消耗"..num.."银币，尝试占领当前修炼室？"
	    local tip2 = "是否消耗"..num.."银币5体力，尝试占领当前修炼室？"
	    if DataManager.getRepairRoomHasPersonByRoomId(DataManager.getCurRepairRoomID()) then
	    	tip = "是否消耗"..num.."银币，尝试占领当前修炼室？"
	    else
	    	tip = "是否消耗"..num.."银币5体力，尝试占领当前修炼室？"
	    end
	    DialogPanel.ShowMsg(tip, 1, enterOk,nil,nil,"dialog/dialog_pay.png")
    end

    --二次确认
    function RepairRoomUIPanel_twoTimesOk(num)
    	local function enterOk()
    		RepairRoomUIPanel_holdRoom()
    	end
    	DialogPanel.ShowMsg("当前你正在修炼，是否停止当前修炼,可以获得"..num.."神魂", 1, enterOk,nil,nil,nil)
    end

    --开启保护
    function RepairRoomUIPanel_openProtected(type)
    	self:showWaiting()
    	local data = {}
    	data.type = type
    	NetReq.Deify_protect(data)
    end

    --开启双倍
    function RepairRoomUIPanel_openDouble(type)
    	self:showWaiting()
    	local data = {}
    	data.type = type
    	NetReq.Deify_doubleProfit(data)
    end

    --二次保护确定
    function RepairRoomUIPanel_twoProtectedEnter(goldNum,tp)
    	local function enterOk()
    		RepairRoomUIPanel_openProtected(tp)
    	end
    	DialogPanel.ShowMsg("你确定消耗"..goldNum.."元宝开启"..tp.."小时开启修炼保护？",1,enterOk)
    end

    --二次双倍确定
    function RepairRoomUIPanel_twoDoubleEnter(goldNum,tp)
    	local function enterOk()
    		RepairRoomUIPanel_openDouble(tp)
    	end
    	DialogPanel.ShowMsg("你确定消耗"..goldNum.."元宝开启"..tp.."小时开启双倍收益？",1,enterOk)
    end

    --保护确认
    function RepairRoomUIPanel_protectedEnter()
    	local function enterOk(i)
            local towerData = StaticDataManager.getSystemDeifyTowerById(DataManager.getCurRepairTowerID())
            if not towerData then cclog("function RepairRoomUIPanel_protectedEnter has a nil value(towerData)") return end
    		local price = tonumber(towerData.protectTimePrice)
            if i == 1 then
    			RepairRoomUIPanel_twoProtectedEnter(price * 2 * 0.9,2)
    		elseif i == 2 then
    			RepairRoomUIPanel_twoProtectedEnter(price,1)
    		end
    	end
        local towerData = StaticDataManager.getSystemDeifyTowerById(DataManager.getCurRepairTowerID())
        if not towerData then cclog("function RepairRoomUIPanel_protectedEnter has a nil value(towerData)") return end
        local price = tonumber(towerData.protectTimePrice)
    	RepairPayUIPanel:Create({parent = self.panel.layer ,msg="每一次修炼只能开启一次修炼保护，请选择开启时长",callback = enterOk ,  gold1 = price ,gold2 =price * 2 * 0.9 ,min1 = 1,min2 = 2 })
    end

    --双倍确定
    function RepairRoomUIPanel_doubleEnter()
    	local function enterOk(i)
            local towerData = StaticDataManager.getSystemDeifyTowerById(DataManager.getCurRepairTowerID())
            if not towerData then cclog("function RepairRoomUIPanel_doubleEnter has a nil value(towerData)") return end
            local price = tonumber(towerData.doubleOutputPrice)
    		if i == 1 then
    			RepairRoomUIPanel_twoDoubleEnter(price * 2 * 0.95,2)
    		elseif i == 2 then
    			RepairRoomUIPanel_twoDoubleEnter(price,1)
    		end
    	end
        local towerData = StaticDataManager.getSystemDeifyTowerById(DataManager.getCurRepairTowerID())
        if not towerData then cclog("function RepairRoomUIPanel_protectedEnter has a nil value(towerData)") return end
        local price = tonumber(towerData.doubleOutputPrice)
    	RepairPayUIPanel:Create({parent = self.panel.layer,msg="每一次修炼只能开启一次双倍收益，请选择开启时长",callback = enterOk , gold1 = price ,gold2 =price * 2 * 0.95 ,min1 = 1,min2 = 2 })
    end


    --占领修炼室回调
    function RepairRoomUIPanel_holdRoomCallback(msgObj)
    	self:hideWaiting()
    	self.g_listView_offy = self.panel:getListViewOffY()
    	if msgObj.rc == 1000 then
    		local fightResult = DataTranslater.tranRepairerReport(msgObj.dt)
    		if fightResult.reportData ~= nil  then
    			LayerManager.jump("RepairRoomUIPanel","FightPanel",{fightResult=fightResult})
    		else
    			Tips("占领成功")
    			RepairRoomUIPanel_initUIPanel()
    		end
    	elseif msgObj.rc == 2001 then
    		Tips("银币不足")
    	elseif msgObj.rc == 2002 then
    		Tips("体力不足")
    	elseif msgObj.rc == 2003 then
    		Tips("玩家在修炼保护时间，不可以进行占领")
        elseif msgObj.rc == 2004 then
            Tips("只有每天的8:00到24:00可以修炼")
    	else
    		Tips("server return rc="..msgObj.rc)
    	end
    end

    --状态回调
    function RepairRoomUIPanel_getStatuCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		if msgObj.dt.st == 1 then
    			RepairRoomUIPanel_twoTimesOk(msgObj.dt.snum)
    		elseif msgObj.dt.st == 0 then
    			RepairRoomUIPanel_holdRoom()
    		end
    	else
    		Tips("server return error rc="..msgObj.rc)
    	end
    end

    --初始化界面
    function RepairRoomUIPanel_initUIPanel()
    	RepairRoomUIPanel_setGodNum(DataManager.getMind()) --神魂数量
    	local data = DataManager.getRepairUserInfo()
    	if self:calOnlineTimeReduce(data.cd) <= 0 then --是否开始倒计时 是否修炼
    		self:stopOnlineTimer()
    		RepairRoomUIPanel_setTime("00:00")
    		--停止修炼
    		RepairRoomUIPanel_stopRepair()
    	else
    		self:startOnlineTimer()
    		if not data.utid then cclog("function RepairRoomUIPanel_initUIPanel has a nil value(data.utid)") return end
    		RepairRoomUIPanel_repairing(data.utid)
    	end

    	local dataList = DataManager.getRepairRoomInfo()

    	local function RepairRoomUIPanel_ItemCall(item,x,y)
    		local itemData = item.data
    		local towerID = DataManager.getCurRepairTowerID()
    		local roomID = itemData.rid
    		if not itemData then cclog("function RepairRoomUIPanel_ItemCall has a nil value(itemData)") return end
    		if not towerID then cclog("function RepairRoomUIPanel_ItemCall has a nil value(towerID)") return end
    		if not roomID then cclog("function RepairRoomUIPanel_ItemCall has a nil value(roomID)") return end
    		DataManager.saveCurRepairRoomID(roomID)
    		if itemData.ilu == 1 then
    			if x > 130 and x < 230 and y > 20 and y < 80 then --点击了双倍收益
    				if itemData.isd == 2 then
    					RepairRoomUIPanel_doubleEnter()
    				end
    			elseif x > 265 and x < 375 and y > 20 and y < 80 then --点击了修炼保护
    				if itemData.isp == 2 then
    					RepairRoomUIPanel_protectedEnter()
    				end
    			end
    		elseif itemData.ilu == 2 then
    			if x > 300 and x < 417 and y > 20 and y < 100 then --点击占领
    				if itemData.isc == 1 then
    					self:showWaiting()
    					NetReq.Deify_getDeifyStatus()
    				else
    					cclog("itemData.isc == "..itemData.isc)
    				end
    			end
    		else
    			if x > 300 and x < 417 and y > 20 and y < 100 then --点击占领
    				self:showWaiting()
    				NetReq.Deify_getDeifyStatus()
    			end
    		end
    	end

    	local function RepairRoomUIPanel_OnItemShowCallback(scroll_view,item,data,i)
    		-- head_icon --头像
    		-- vip_level --VIP
    		-- name_bg --名字底框
    		-- yijingxiulian --已经修炼多久的字体图
    		-- capture_btn--占领按钮文字
    		-- capture_btn_btn.item --占领按钮
    		-- capture_txt_big_img --占领文字大
    		-- capture_txt_small_img --占领文字小
    		-- listItem_minGet --每分钟获得
    		-- listItem_shenhun --神魂icon
    		-- listItem_mine_minGet --每分钟获得（自己）
    		-- listItem_mine_shenhun --神魂icon（自己）
    		-- double_btn--双倍收益按钮
    		-- procted_btn--保护按钮
    		-- doubleing--双倍中
    		-- procteding--保护中
    		-- list_user_level--用户等级
    		-- list_user_name --用户名
    		-- list_user_min --用户已经修炼多少分钟
    		-- txt_protected_time --保护cd
    		-- item_txt_godNum --每分钟获得神魂txt
    		-- item_txt_mine_godNum --每分钟获得神魂txt（自己）
    		-- txt_mine_double_time --自己双倍时间
    		-- txt_mine_protected_time --自己保护时间
    		-------全部设置为false-------
    		-- item.itemLayer.head_icon:setVisible(false)
			    		item.vip_level:setVisible(false)
			    		item.name_bg:setVisible(false)
			    		item.yijingxiulian:setVisible(false)
			    		item.capture_btn:setVisible(false)
			    		item.capture_btn_btn:setVisible(false)
			    		item.capture_txt_big_img:setVisible(false)
			    		item.capture_txt_small_img:setVisible(false)
			    		item.listItem_minGet:setVisible(false)
			    		item.listItem_shenhun:setVisible(false)
			    		item.listItem_mine_shenhun:setVisible(false)
			    		item.listItem_mine_minGet:setVisible(false)
			    		item.double_btn:setVisible(false)
			    		item.procted_btn:setVisible(false)
			    		item.doubleing:setVisible(false)
			    		item.procteding:setVisible(false)
			    		item.list_user_level:setVisible(false)
			    		item.list_user_name:setVisible(false)
			    		item.list_user_min:setVisible(false)
			    		item.txt_protected_time:setVisible(false)
			    		item.item_txt_godNum:setVisible(false)
			    		item.item_txt_mine_godNum:setVisible(false)
			    		item.txt_mine_double_time:setVisible(false)
			    		item.txt_mine_protected_time:setVisible(false)
			    		local blankSprite = CreateBlankCCSprite()
			    		item.itemLayer:addChild(blankSprite)
			    		local action = nil
			    		local towerData = StaticDataManager.getSystemDeifyTowerById(DataManager.getCurRepairTowerID())
			    		local roomData = StaticDataManager.getSystemDeifyRoomInfoById(data.rid,DataManager.getCurRepairTowerID())
			    		if not towerData then cclog("RepairRoomUIPanel_OnItemShowCallback has a nil value(towerData)") return end
			    		if not roomData then cclog("RepairRoomUIPanel_OnItemShowCallback has a nil value(roomData)") return end
			    		data.towerData = towerData
			    		data.roomData = roomData
			    		--修炼室的名字
						item.list_room_name:setString(roomData.roomName)
						data.isc = 2
						--set头像
						local function setHeadIcon(id)
			    			local heroIcon = GetHeadByIdType(id,3001)
							item.itemLayer:addChild(heroIcon)
							heroIcon:setPosition(item["head_icon"]:getPosition())
							scroll_view:reorderChild(heroIcon,125)
						end

						--初始化自己的ui
						local function reIninMineUI(data,item)
							setHeadIcon(data.sidl[1])
							--每分钟获得
							item.listItem_mine_minGet:setVisible(true)
							item.listItem_mine_shenhun:setVisible(true)
							item.item_txt_mine_godNum:setVisible(true)
							local output = data.towerData.output
							--是否开启双倍
							if data.isd == 1 then
								item.double_btn:setVisible(false)
			    				item.doubleing:setVisible(true)
			    				item.item_txt_mine_godNum:setString(output * 2)
							else
								item.double_btn:setVisible(true)
			    				item.doubleing:setVisible(false)
			    				item.item_txt_mine_godNum:setString(output * 1)
							end 
							--是否开启保护
							if data.isp == 1 then
								item.procteding:setVisible(true)
								item.procted_btn:setVisible(false)
							else
								item.procteding:setVisible(false)
								item.procted_btn:setVisible(true)
							end

                            if DataManager.getCurRepairTowerID() == 4 then
                                item.procteding:setVisible(false)
                                item.procted_btn:setVisible(false)
                                item.txt_mine_protected_time:setVisible(false)
                                data.isp = 1
                            end
			    		end

			    		--保护和双倍时间回调函数
						local function RepairRoomUIPanel_callBackFunc(data,item,blankSprite)
							local ptime = self:calOnlineTimeReduce(data.ptm)
							local dtime = self:calOnlineTimeReduce(data.dptm)
							item.txt_mine_protected_time:setString(self:time_tostring(ptime))
							item.txt_mine_double_time:setString(self:time_tostring(dtime))
							if dtime <= 0 then
								item.txt_mine_double_time:setVisible(false)
								item.doubleing:setVisible(false)
								item.double_btn:setVisible(true)
			    				data.isd = 2
							else
								item.txt_mine_double_time:setVisible(true)
								item.doubleing:setVisible(true)
								item.double_btn:setVisible(false)
                                data.isd = 1
							end
							if ptime <= 0 then
								item.txt_mine_protected_time:setVisible(false)
								item.procteding:setVisible(false)
								item.procted_btn:setVisible(true)
			    				data.isp = 2
							else
								item.procteding:setVisible(true)
								item.procted_btn:setVisible(false)
								item.txt_mine_protected_time:setVisible(true)
                                data.isp = 1
							end
                            if DataManager.getCurRepairTowerID() == 4 then
                                item.procteding:setVisible(false)
                                item.procted_btn:setVisible(false)
                                item.txt_mine_protected_time:setVisible(false)
                                data.isp = 1
                            end
							if ptime <= 0  and dtime <= 0 then
								if blankSprite then blankSprite:stopAllActions() end
							end
						end

						--初始化别的用户的UI
						local function reIninOtherUI(data,item) --初始化别人UI
							setHeadIcon(data.sidl[1]) --头像
							--用户名
							item.name_bg:setVisible(true)
							item.list_user_name:setVisible(true)
							item.list_user_name:setString(data.name)

							--vip
							if data.vip > 0 then
								item.vip_level:setVisible(true)
								local path = "toprank/v"..data.vip..".png"
								local texture = CCTextureCache:sharedTextureCache():addImage(path)
								item.vip_level:setTexture(texture)
							else
								item.vip_level:setVisible(false)
							end
							--level
							item.list_user_level:setString("Lv."..data.level)
							--
							item.capture_btn:setVisible(false)
							item.capture_btn_btn:setVisible(false)
							--修炼了多少分钟
							item.yijingxiulian:setVisible(true)
							item.list_user_min:setVisible(true)
							item.list_user_min:setString("0")
			    		end

			    		--修炼多少时间和保护时间回调函数
			    		local function RepairRoomUIPanel_pairTimeCallBack(data,item,blankSprite)
			    			local ptime = self:calOnlineTimeReduce(data.ptm)
			    			item.txt_protected_time:setString(self:time_tostring(ptime))
			    			local havaPairTime = self:calOnRepairTime(data.dstm) --开始了多久
			    			local min = math.floor(havaPairTime/60)
			    			item.list_user_min:setString(min)
			    			if ptime <= 0 then
			    				data.isc = 1
			    				item.capture_txt_small_img:setVisible(false)
			    				item.capture_txt_big_img:setVisible(true)
			    				item.txt_protected_time:setVisible(false)
			    				item.capture_btn:setVisible(true)
			    				item.capture_btn_btn:setVisible(false)
			    				if havaPairTime * 1000 + data.dstm >= data.dtm then
			    					if blankSprite then blankSprite:stopAllActions() end
			    				end
			    			else
			    				data.isc = 2
			    				item.capture_txt_small_img:setVisible(true)
			    				item.capture_txt_big_img:setVisible(false)
			    				item.txt_protected_time:setVisible(true)
			    				item.capture_btn:setVisible(false)
			    				item.capture_btn_btn:setVisible(true)
			    			end
			    		end

			    		--初始化空房间
			    		local function reInitBlankRoom(data,item)
			    			item.listItem_minGet:setVisible(true)
							item.listItem_shenhun:setVisible(true)
			    			item.item_txt_godNum:setVisible(true)
			    			item.item_txt_godNum:setString(data.towerData.output)
			    			item.capture_btn:setVisible(true)
			    			item.capture_btn_btn:setVisible(false)
			    			item.capture_txt_big_img:setVisible(true)
			    		end
			    		if data.ilu == 1 then --自己
			    			reIninMineUI(data,item) --初始化一次
							action = self:createTimeAction(RepairRoomUIPanel_callBackFunc,data,item,blankSprite)
			    		elseif data.ilu == 2 then --别人的修炼室
			    			reIninOtherUI(data,item)
			    			action = self:createTimeAction(RepairRoomUIPanel_pairTimeCallBack,data,item,blankSprite)
			    		else --空修炼室
			    			reInitBlankRoom(data,item)
			    			action = nil
			    		end
			    		if action then
			    			blankSprite:runAction(action)
			    		end
    	end
    	self.panel:InitListView(dataList,{},RepairRoomUIPanel_OnItemShowCallback,RepairRoomUIPanel_ItemCall,self.g_listView_offy)
    end

    --刷新用户信息
    function RepairRoomUIPanel_refleshUserInfo()
        RepairRoomUIPanel_initUIPanel()
    end

    --双倍回调
    function RepairRoomUIPanel_doubleCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		RepairRoomUIPanel_initUIPanel()
    	elseif msgObj.rc == 2001 then
    		Tips("元宝不足")
    	elseif msgObj.rc == 2002 then
    		Tips("一场修炼只能开启一次双倍修炼")
    	else
    		Tips("server return rc="..msgObj.rc)
    	end
    end

    --开启保护
    function RepairRoomUIPanel_protectedCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		RepairRoomUIPanel_initUIPanel()
    	elseif msgObj.rc == 2001 then
    		Tips("元宝不足")
    	elseif msgObj.rc == 2002 then
    		Tips("一场修炼只能开启一次修炼保护")
    	else
    		Tips("server return rc="..msgObj.rc)
    	end
    end
  
    --回调修炼室
    function RepairRoomUIPanel_callRoomInfo(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		RepairRoomUIPanel_initUIPanel()
    	else
    		Tips("server return rc"..msgObj.rc)
    	end
    end

    require("RepairReportUIPanel")
    local reportPanel = RepairReportUIPanel:New()
    local reportLayer = reportPanel:Create({comeFrom = "RepairRoomUIPanel"})
    self.panel.layer:addChild(reportLayer.layer)

    function RepairRoomUIPanel_refleshReport()
        reportPanel:update()
        RepairRoomUIPanel_initUIPanel()
    end

    function RepairRoomUIPanel_refleshRoomList()
    	RepairRoomUIPanel_initUIPanel()
    end

    function RepairRoomUIPanel_buyPairTimeCall(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            RepairRoomUIPanel_initUIPanel()
        elseif msgObj.rc ==2001 then
            Tips("元宝不足")
        elseif msgObj.rc == 2002 then
            Tips("已经购买过延长修炼")
        end
    end

    function RepairRoomUIPanel_buyPairTime()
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
        RepairDelayUIPanel:Create({parent = self.panel.layer ,msg="每一次修炼只能开启一次延长修炼，请选择开启时长",callback = enterOk ,  gold1 = price ,gold2 = price * 2.6   })
    end

    RepairRoomUIPanel_setTitle(DataManager.getCurRepairTowerID()) --设置title
	self:showWaiting()
	NetReq.Deify_getRoomList({twid = DataManager.getCurRepairTowerID()})
    self.panel.add_pair_btn.item:registerScriptTapHandler(function() 
        RepairRoomUIPanel_buyPairTime()
     end)
	self.panel.back_btn_btn.item:registerScriptTapHandler(function()LayerManager.back("RepairRoomUIPanel","RepairUIPanel") end)
    self.panel.show_none_txt:setString("主公每天有16个小时的修炼时间")
    return self.panel
end

--创建时间动作 para 参数为一个函数，每一次动作完成后都会回调该函数
function RepairRoomUIPanel:createTimeAction(func,data,item,blankSprite)
	local animation = CCAnimation:createWithSpriteFrames(nil,1)
	local arr = CCArray:create()
    arr:addObject(CCAnimate:create(animation))
    arr:addObject(CCDelayTime:create(0.1))
    arr:addObject(CCCallFunc:create(function() func(data,item,blankSprite) end))
    local action = CCRepeatForever:create(CCSequence:create(arr))
	return action
end

--启动在线计时（倒计时）
function RepairRoomUIPanel:startOnlineTimer()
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
function RepairRoomUIPanel:stopOnlineTimer()
    if self.onlineTimerAnim ~= nil and self.onlineTimerAction ~= nil then
        self.onlineTimerAnim:stopAction(self.onlineTimerAction)
        self.onlineTimerAnim:setVisible(false)
        self.onlineTimerAnim = nil
        self.onlineTimerAction = nil
    end
end

--计算修炼多久 转化为分钟
function RepairRoomUIPanel:calOnRepairTime(startTime)
	local currentTime = os.time()
    local time =  startTime
    local restTime = (time - DataManager.getServerSystemTimeNow())/1000 + os.time()
    local alreadyTime = currentTime - restTime
    if alreadyTime <= 0 then
        alreadyTime = 0 
    end
    return alreadyTime
end

--计算在线时长（倒计时）
function RepairRoomUIPanel:calOnlineTimeReduce(time)
    --使用当前的系统时间减去启动时的系统时间
    local currentTime = os.time()
    local time =  time
    local restTime = (time - DataManager.getServerSystemTimeNow())/1000 + os.time()
    local alreadyTime = restTime-currentTime
    if alreadyTime <= 0 then alreadyTime = 0 end
    return alreadyTime
end

--刷新在线时间
function RepairRoomUIPanel:updateTime()
   local data = DataManager.getRepairUserInfo()
   local time = self:calOnlineTimeReduce(data.cd)
   RepairRoomUIPanel_setTime(self:time_tostring(time))
   if time <= 0 then
   	   RepairRoomUIPanel_stopRepair()
   	   self:stopOnlineTimer()
   end
end

--时间转换 remainTime为秒数
function RepairRoomUIPanel:time_tostring(remainTime)
    local m = math.floor(remainTime/60) 
    local s = math.floor(remainTime) % 60
    return string.format("%02d:%02d",m,s)
end

--退出
function RepairRoomUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RepairRoomUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RepairRoomUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function RepairRoomUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function RepairRoomUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end


