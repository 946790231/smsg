--Boss房间详情信息
--ted
--	在房间列表中点击加入，跳转到该界面后，隐藏Loading，并且保存传递过来的玩家数据
--	1.如果没有房间则显示创建房间按钮和标识，并灰掉快速加入按钮
--	2.如果房间都存在，则显示快速加入接口，并写快速加入模块
--	3.加入成功和加入失败的处理
--	4.加入成功进入到CampaignBossRoom文件中，加入失败根据产品要求作出相应处理
require("TimerTickLable")
require("ShowBattleArrayUIPanel")

local g_currentMapIdToShow = nil

CampaignBossRoomUIPanel = {
panel = nil,
waitingUIPanle,
}

function CampaignBossRoomUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function CampaignBossRoomUIPanel:Create(para)
    local p_name = "CampaignBossRoomUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    self:hideWaiting()

    if para.currentMapIdToShow then
        g_currentMapIdToShow = para.currentMapIdToShow
    end
    
    local idx = {
    	--玩家信息
        item_player_name = "userName",		--玩家名称
        item_attack_number = "power",       --玩家攻击力
    }
	
	function CampaignBossRoomUIPanel_PrepareToFightResult(rc)
		if rc == 1000 then
			self:showWaiting("战斗准备中，即将开始")
            self:endTimerTick()
			NetReq.Boss_ackPrepareToFight(g_currentMapIdToShow)
		else
			Tips("开始战斗异常")
		end
	end

	--初始化列表项
	local function OnItemShowCallback(scroll_view,item,data,i)
		--初始化踢出按钮
		item.tick_out_button:setVisible(false)
		item.tick_out_button_bg:setVisible(false)
        item.is_tick_out = false
		--快速更换队伍按钮
		item.quick_swapping_button:setVisible(false)
        item.quick_swapping_button_bg:setVisible(false)
		item.is_quick_swapping = false
		--显示列表数据
		if data.isCaptain then --如果是队长
			item.captain_img:setVisible(true)	
		else
            item.captain_img:setVisible(false)	
            if self:captainIsMe() then--如果我是队长，则在队员条目上显示“踢出”按钮
    			item.tick_out_button:setVisible(true)
				item.tick_out_button_bg:setVisible(true)
				item.is_tick_out = true
            else
                if data.playerId == DataManager.getUserPlayerId() then--如果是我
        			item.quick_swapping_button:setVisible(true)
					item.quick_swapping_button_bg:setVisible(true)
					item.is_quick_swapping = true
                end
            end

		end
		--初始化武将头像（设置6个武将头像）
		local heroList = data.heroList
		for i=1,#heroList do
			local heroIcon = GetHeadByIdType(heroList[i].systemHeroId,3001)
			item.itemLayer:addChild(heroIcon)
			heroIcon:setPosition(item["head_icon"..i]:getPosition())
			heroIcon:setScale(0.8)
			scroll_view:reorderChild(heroIcon,125)
		end
	end	
    
    --处理踢人网络回调
    function CampaignBossRoomUIPanel_boss_kickoutTeamMemberRq_callback(rc)
		self:hideWaiting()
        if rc == 1000 then
		    CampaignBossRoomUIPanel_freshList()
        else
            Tips("踢人失败！")
        end
    end
    
    function CampaignBossRoomUIPanel_boss_quickSwappingRq_callback(rc)
		self:hideWaiting()
        if rc == 1000 then
		    CampaignBossRoomUIPanel_freshList()
        elseif rc == 9015 then
            Tips("主公，没有可更换的队伍！")
		else
            Tips("切换队伍失败！")
        end
    end

	--列表点击回调
	function CampaignBossRoomUIPanel_ItemCall(item,x,y)
		local para = {}
		para.nickname = item.data.userName
		para.playerId = item.data.playerId
		para.userLevel = item.data.userLevel
		para.heroList = item.data.heroList
		
		local function showBattleArray()
			local tmpShowBattleArrayUIPanel = ShowBattleArrayUIPanel:New()
			local tmppanel = tmpShowBattleArrayUIPanel:Create(para)
			tmpShowBattleArrayUIPanel:Show()
			layer:addChild(tmppanel.layer,1)
		end
		
		if item.is_tick_out or item.is_quick_swapping then
			if x > 340 and x < 440 then
				if self:captainIsMe() and item.is_tick_out then--如果我是队长，则在队员条目上显示“踢出”按钮
					self:showWaiting()
					NetReq.Boss_kickoutTeamMember(para.playerId)
				elseif item.is_quick_swapping then
					self:showWaiting("匹配中")
					NetReq.Boss_quickSwapping(g_currentMapIdToShow)
				end
			else
				showBattleArray()
			end
		else
			showBattleArray()
		end	
		return
	end
	
	--刷新列表
	function CampaignBossRoomUIPanel_freshList() 
        self:hideWaiting()
		local data = DataManager.getBossTeamData().members
		self.data = data
        if self.panel then
		    self.panel:InitListView(data,idx,OnItemShowCallback,nil)
            
            if #data >=3 then
                self:startTimerTick()
            else
                self:endTimerTick()
            end
        end
		
		if self:captainIsMe() and #data > 1 then
			self.panel.start_battle_button_btn.item:setEnabled(true)
			self.panel.start_battle_button_btn.item:registerScriptTapHandler(function() 
				self:showWaiting()
				self:endTimerTick()
				-- 加地图id,点开始封印
				NetReq.Boss_challengeBoss(g_currentMapIdToShow)
    		end)
		else
			self.panel.start_battle_button_btn.item:setEnabled(false)
		end
	end
    
    --自己被踢出队伍的回调
    function CampaignBossRoomUIPanel_be_kickout_callback()
		Tips("主公，您被踢出了队伍")
        self:hideWaiting()
		LayerManager.jump("CampaignBossRoomUIPanel","CampaignBossRoomEntryUIPanel")
    end
	
	--离开队伍回调
	function CampaignBossRoomUIPanel_exitTeamRq_callback(rc) 	
		self:hideWaiting()
		if rc == 1000 then
			Tips("主公，您已离开了队伍")
			LayerManager.jump("CampaignBossRoomUIPanel","CampaignBossRoomEntryUIPanel")
		else
			Tips("主公，无法离开队伍 rc="..rc)
		end
	end
    
    --小队被强制解散
    function CampaignBossRoomUIPanel_boss_pushDismissTeam_callback(ca)
        self:hideWaiting()
        if ca == 1 then
        	DialogPanel.ShowMsg("挑战超时，队伍自动解散，请创建或加入新队伍继续挑战")
			LayerManager.jump("CampaignBossRoomUIPanel","CampaignBossRoomEntryUIPanel")
        else
        	--Tips("主公，您所在队伍已被强制解散")
			DialogPanel.ShowMsg("此次封魔入口已关闭，队伍自动解散，下回再继续挑战")
			LayerManager.jump("CampaignBossRoomUIPanel","CampaignEliteUIPanel")
		end
    end
	
	
	function CampaignBossRoomUIPanel_BossFightResult(rc,fightResult)
		self:hideWaiting()
		local result =  rc
		if result == 1000 then
			LayerManager.jump("CampaignBossRoomUIPanel","DevilFightPanel",{fightResult=fightResult})
			self:Hide()
			self:Release()
		else
			Tips("result"..result)
		end
	end
	
	function CampaignBossRoomUIPanel_ChallengeBossResult(rc) 
        self:hideWaiting()
		local result =  rc
		if result == 1000 then
            self:showWaiting("战斗准备中，即将开始")
            
		else
			Tips("请求战斗失败")
		end
	end
    
    function CampaignBossRoomUIPanel_isClickTeamItem(y)
		if #self.data >0 then
			local px,py = self.panel.scroll_view:getPosition()
			if self.panel.scroll_view.listview_items  then
				for k,v in pairs(self.panel.scroll_view.listview_items) do
					local item_x,item_y = v.itemLayer:getPosition()
					if y > item_y + py and y < item_y + py + self.panel.scroll_view.item_h then
						return v
					end
				end
			end
		end
		return nil
	end
	
	local touch_pos
	--处理列表中有按钮的情况
	function CampaignBossRoomUIPanel_Ontouch(et,x,y)
		if et == "began" then
			touch_pos={x=x,y=y}
		elseif et == "moved" then
			if touch_pos then
                if math.abs(touch_pos.x -x ) >10 or math.abs(touch_pos.y - y ) >10 then
                    touch_pos = nil
                end
            end
		else	
			if touch_pos then     
				if x>40 and x< 455 then
					local item = CampaignBossRoomUIPanel_isClickTeamItem(y)
					if item then
						CampaignBossRoomUIPanel_ItemCall(item,x,y)
					end
				end			
                touch_pos = nil
    		end
		end
		return true
	end

	--构建列表
	CampaignBossRoomUIPanel_freshList() 
    
	--离开按钮
	self.panel.leave_button_btn.item:registerScriptTapHandler(function() self:leave_button_click() end)

    return self.panel
end

--我是否是队长
function CampaignBossRoomUIPanel:captainIsMe()
    local data = DataManager.getBossTeamData()
    return data and data.captainIsMe
end

--开始倒计时
function CampaignBossRoomUIPanel:startTimerTick()
    if self.timerTickLable then
        self:endTimerTick()
    end

    self.timerTickLable = TimerTickLable:New()
    self.timerTickLable:create(self.panel.timer_text,DataManager.getServerSystemTimeNow()+1000*30,1,"MM:SS")
    self.timerTickLable:setOnEndCallback(function()
        if self:captainIsMe() then
			self:showWaiting("自动解散队伍中")
            --网络请求，超时退出退伍
            NetReq.Boss_exitTeam()
        end
    end)
    self.timerTickLable:startTick()
end

--取消倒计时
function CampaignBossRoomUIPanel:endTimerTick()
    if self.timerTickLable then
        self.timerTickLable:endTick()
        self.timerTickLable:release()
        self.timerTickLable = nil
        self.panel.timer_text:setString("00:00")
    end
end

--离开按钮点击事件
function CampaignBossRoomUIPanel:leave_button_click()
	self:showWaiting()
	NetReq.Boss_exitTeam()
end


--退出
function CampaignBossRoomUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CampaignBossRoomUIPanel:Hide()
	if self.panel then
		cclog("CampaignBossRoomUIPanel Hide")
        self:endTimerTick()
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CampaignBossRoomUIPanel:Show()
	if self.panel then
		cclog("CampaignBossRoomUIPanel Show")
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(CampaignBossRoomUIPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end


function CampaignBossRoomUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignBossRoomUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
