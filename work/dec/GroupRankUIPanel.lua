--组排行前10
--looming
--
--require("ShowBattleArrayUIPanel")
require("CardManager")

GroupRankUIPanel = {
panel = nil,
waitingUIPanle,
}

function GroupRankUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function GroupRankUIPanel:Create(para)
    local p_name = "GroupRankUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local panel = self.panel
    local gid = para.gid or 1
    
    local function HistoryHandler()
        require("PkHistoryUIPanel")
        local rf = PkHistoryUIPanel:New()
        local panel = rf:Create()
        rf:Show()
        self.panel.layer:addChild(panel.layer,101)
    end
    
    local rank = DataManager.getRank() --获取排行

    local sprite = CreateCCSprite("pk/group_"..gid..".png") 

    self.panel.group:setTexture(sprite:getTexture())
    self.panel.layer:reorderChild(self.panel.group,100)

    local idx = {
        item_list_user_nickname = "nickname",
        item_list_user_totalRank = "totalRank",
    }
    
    
    function GroupRankUIPanel_ItemCall(item,x,y)
       -- donothings
    end
   
   	local function OnItemShowCallback(scroll_view,item,data,i)
	    item.list_user_rank:setString(i..'')
		item.list_rank_bg:setVisible(false)
		if data.vipLevel and data.vipLevel > 0 then	
			local vip_shine = WidgetHelper.createVipLevelForever(data.vipLevel)
			vip_shine:setPosition(item.vip_level:getPosition())
			item.itemLayer:addChild(vip_shine)			
			item.vip_shine = vip_shine			
		end
		if i<= 3 then
			item.list_rank_bg:setVisible(true)
			local sprite = CreateCCSprite("pk/"..i..".png") 
			item.list_rank_bg:setTexture(sprite:getTexture())
		elseif i >=10 then
			item.list_rank_bg:setVisible(false)
		else 
			item.list_rank_bg:setVisible(true)
			local sprite = CreateCCSprite("pk/4.png") 
			item.list_rank_bg:setTexture(sprite:getTexture())
		end

		if rank == data.totalRank then 
            local sprite = CreateCCSprite("pk/my_item_light.png") 
            item.listItem_bg:setTexture(sprite:getTexture())
        end

		local heroList = data.heroList
		local icon_hero_list = {}
		table.insert(icon_hero_list,item.icon_hero1)
		local j=1
		local heroIcon = GetHeroHead(heroList[j])
		item.itemLayer:addChild(heroIcon)
		item.vip_level:setVisible(false)
		heroIcon:setPosition(icon_hero_list[j]:getPosition())
		item["hero_sprit"] = heroIcon
		item.list_user_level:setString("Lv."..data.level)
		if data.vipLevel and data.vipLevel > 0 then
			local vip_shine = WidgetHelper.createVipLevelForever(data.vipLevel)
			vip_shine:setPosition(item.vip_level:getPosition())
			item.itemLayer:addChild(vip_shine)	
			item.vip_shine = vip_shine
		end

	end	
    

    function GroupRankUIPanel_showGroupTenRq(rc,my_group_rank,playerList)
        self:hideWaiting()
        if rc == 1000 then
        	self.panel.my_group_rank:setString(my_group_rank..'')
            if playerList then 
            	--显示
                self.panel:InitListView(playerList,idx,OnItemShowCallback,GroupRankUIPanel_ItemCall)
			else
                Tips("读取排行数据出错")
			end
        else
            Tips("读取排行数据出错 rc="..(rc or -1))
        end
    end
    
    self.panel.button_history_btn.item:registerScriptTapHandler(HistoryHandler)
    
    self.panel.button_back_btn.item:registerScriptTapHandler(function() LayerManager.back("GroupRankUIPanel","RankUIPanel") end)

    --显示等待界面
    self:showWaiting()
    NetReq.Pk_showGroupTen(gid)

    return self.panel
end



--退出
function GroupRankUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function GroupRankUIPanel:Hide()
	if self.panel then
		cclog("GroupRankUIPanel Hide")
		self.panel.layer:setVisible(false)		
	end	
end

--显示
function GroupRankUIPanel:Show()
	if self.panel then
		cclog("GroupRankUIPanel Show")
		self.panel.layer:setVisible(true)
	end
end

function GroupRankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function GroupRankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end