--Boss房间详情信息
--looming
--
--	在房间列表中点击加入，跳转到该界面后，隐藏Loading，并且保存传递过来的玩家数据
--	1.如果没有房间则显示创建房间按钮和标识，并灰掉快速加入按钮
--	2.如果房间都存在，则显示快速加入接口，并写快速加入模块
--	3.加入成功和加入失败的处理
--	4.加入成功进入到CampaignBossRoom文件中，加入失败根据产品要求作出相应处理
require("TimerTickLable")
require("ShowBattleArrayUIPanel")

local g_currentMapIdToShow = nil

CampaignBossRoomEntryUIPanel = {
panel = nil,
waitingUIPanle,
}

function CampaignBossRoomEntryUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function CampaignBossRoomEntryUIPanel:Create(para)
    local p_name = "CampaignBossRoomEntryUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    
    if para.currentMapIdToShow then
        g_currentMapIdToShow = para.currentMapIdToShow
    end

-- 请求获取队列列表
    NetReq.Boss_getTeams(g_currentMapIdToShow)
    self.showWaiting()

    local idx = {
        --队伍信息
        item_player_name = "captainName",      --队长名称
        item_attack_number = "captainPower",   --队长攻击力
        item_people_number = "teamNum",      --队伍人数
    }

    -- item点击回调
    function CampaignBossRoomEntryUIPanel_ItemCall(item,x,y,data,i)
        if isSpriteClicked(item.head_icon,x,y) and item.icon_click then
            ShowHerosInfo(item)  
        elseif isSpriteClicked(item.join_bg,x,y) and item.join_click then
            -- 加入队伍
            self:showWaiting()
            NetReq.Boss_joinTeam(item.data.teamId)
        end    
    end

    --初始化列表项
    local function OnItemShowCallback(scroll_view,item,data,i)
        local heroList = item.data.heroList
        if not heroList then return end
        local j= 1
        local hero
        local heroIcon
        if heroList[j] then
            heroIcon = GetHeroHead(heroList[j])
            -- hero = DataManager.getHeroBySystemHeroId(heroList[j].shid)
            -- heroIcon = GetHeroHead(hero)
            item.icon_click = true
            item.join_click = true
        else
            heroIcon = GetEmptyHeroHead()
            item.icon_click = false
            item.join_click = false
        end
        item.itemLayer:addChild(heroIcon)
        heroIcon:setPosition(item.head_icon:getPosition())
        
        item.head_icon:setScale(57/heroIcon:getContentSize().width)
        
        scroll_view:reorderChild(heroIcon,125)
        item["hero_sprit"] = heroIcon

    end
    
    -- 点击头像显示武将列表
    function ShowHerosInfo(item)
        local para = {}
        para.nickname = item.data.captainName
        para.playerId = item.data.captainId
        para.userLevel = item.data.captainLv 
        para.heroList = item.data.heroList
        
        local tmpShowBattleArrayUIPanel = ShowBattleArrayUIPanel:New()
        local tmppanel = tmpShowBattleArrayUIPanel:Create(para)
        tmpShowBattleArrayUIPanel:Show()
        layer:addChild(tmppanel.layer)  
    end

    -- 点击位置
    function isSpriteClicked(sprit,x,y)
        local hx,hy = sprit:getPosition()
        hx = hx - 40 --x,y为相对于scroll_view的坐标，但sprit相对于屏幕
        hy = hy - 20
        local contentSize = sprit:getContentSize()
        return x > hx and x < hx + contentSize.width and y > hy and y < hy + contentSize.height
    end

    -- 加入指定队伍网络回调
    function CampaignBossRoomEntryUIPanel_Boss_joinTeamRq_callback(rc)
        self:hideWaiting()
        if rc == 1000 then
            LayerManager.jump("CampaignBossRoomEntryUIPanel","CampaignBossRoomUIPanel",{currentMapIdToShow=g_currentMapIdToShow})
        elseif rc == 9006 then
            Tips("队伍不存在！")
        elseif rc == 9007 then
            Tips("队伍达到最大人数！")
        end
    end
    
    --刷新列表
    function CampaignBossRoomEntryUIPanel_freshList() 
        self:hideWaiting()
        -- 清空item
        local data = {}
        if self.panel then
            self.panel:InitListView(data,idx,OnItemShowCallback,CampaignBossRoomEntryUIPanel_ItemCall)
        end    
        data = DataManager.getBossTeamList()
        if data == nil or #data == 0 then 
            ImgTips("boss/no_team_text.png")
            return
        end     
        self.data = data
        if self.panel then
            self.panel:InitListView(data,idx,OnItemShowCallback,CampaignBossRoomEntryUIPanel_ItemCall)
        end
    end
    --构建列表
    -- CampaignBossRoomEntryUIPanel_freshList() 
     
	-- 离开按钮
	self.panel.leave_button_btn.item:registerScriptTapHandler(function() 
		LayerManager.jump("CampaignBossRoomEntryUIPanel","CampaignEliteUIPanel",{currentMapIdToShow=g_currentMapIdToShow})
	end)
                
	-- 创建队伍按钮
	self.panel.create_team_btn.item:registerScriptTapHandler(function() 
        self:showWaiting()
        NetReq.Boss_createTeam(g_currentMapIdToShow)
    end)

    -- 快速加入
    self.panel.join_button_btn.item:registerScriptTapHandler(function() 
        self:showWaiting()
        NetReq.Boss_quickStart(g_currentMapIdToShow)--快速匹配参战
    end)
    
    
    -- Boss快速加入网络回调
    function CampaignBossRoomEntryUIPanel_boss_quickstart_callback(rc)
    	self:hideWaiting()
    	if rc == 1000 then
    		LayerManager.jump("CampaignBossRoomEntryUIPanel","CampaignBossRoomUIPanel",{currentMapIdToShow=g_currentMapIdToShow})
        elseif rc == 9012 then
            Tips("主公，暂无可加入的队伍！")
    	else
    		Tips("组队失败！")
    	end
    end
    
    --Boss创建队伍网络回调
    function CampaignBossRoomEntryUIPanel_boss_createTeamRq_callback(rc)
    	self:hideWaiting()
    	if rc == 1000 then
    		LayerManager.jump("CampaignBossRoomEntryUIPanel","CampaignBossRoomUIPanel",{currentMapIdToShow=g_currentMapIdToShow})
    	else
    		Tips("创建队伍失败！")
    	end
    end
    -- local bossData = DataManager.getBossData()
    local bossData = DataManager.getBossListDataByMapID(g_currentMapIdToShow)
    if bossData and bossData.bossDisappearTime then 
        self.timerTickLable = TimerTickLable:New()
        self.timerTickLable:create(self.panel.boss_disappear_remain_time,bossData.bossDisappearTime)
        self.timerTickLable:setOnEndCallback(function()
            -- 清空队伍列表
            DataManager.cleanBossTeamData()
            --禁用创建队伍 和 快速开始按钮
            self.panel.create_team_btn.item:setEnabled(false)
            self.panel.join_button_btn.item:setEnabled(false)
			DialogPanel.ShowMsg("此次封魔入口已关闭，队伍自动解散，下回再继续挑战")
			LayerManager.jump("CampaignBossRoomEntryUIPanel","CampaignEliteUIPanel",{currentMapIdToShow=g_currentMapIdToShow})
        end)
    else
        --禁用创建队伍 和 快速开始按钮
        self.panel.create_team_btn.item:setEnabled(false)
        self.panel.join_button_btn.item:setEnabled(false)
    end
    
	--处理列表中有按钮的情况
	function CampaignBossRoomEntryUIPanel_Ontouch(e,x,y)
		return true
	end

    local help_btn =  WidgetHelper.createRaiders(11)
    self.panel.layer:addChild(help_btn)

    return self.panel
end




--退出
function CampaignBossRoomEntryUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CampaignBossRoomEntryUIPanel:Hide()
	if self.panel then
        if self.timerTickLable then self.timerTickLable:endTick() self.timerTickLable:release() end
		self.panel.layer:setVisible(false)
        self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CampaignBossRoomEntryUIPanel:Show()
	if self.panel then
        if self.timerTickLable then self.timerTickLable:startTick() end
		self.panel.layer:setVisible(true)
		-- self.panel.layer:registerScriptTouchHandler(CampaignBossRoomEntryUIPanel_Ontouch,false,-128,true)
        self.panel.layer:registerScriptTouchHandler(CampaignBossRoomEntryUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end


function CampaignBossRoomEntryUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignBossRoomEntryUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
