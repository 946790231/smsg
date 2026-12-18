--总排行
--looming
--
require("ShowBattleArrayUIPanel")
require("CardManager")

TotalRankUIPanel = {
panel = nil,
waitingUIPanle,
}

function TotalRankUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function TotalRankUIPanel:Create(para)
    local p_name = "TotalRankUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local panel = self.panel
    local rank = DataManager.getRank()
    
    
    self.panel.layer:reorderChild(self.panel.totalRank_tag,100)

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
          --item.list_score_add:setString("+0") 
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
    

    function TotalRankUIPanel_showTotalTenRq(rc,my_total_rank,playerList)
        self:hideWaiting()
        if rc == 1000 then
        	self.panel.my_total_rank:setString(my_total_rank..'')
            if playerList then 
            	panel.score_get_detail:setString("保留在当前排名10分钟获得积分"..DataManager.getRankSocre(DataManager.getRank()))
                self.panel:InitListView(playerList,idx,OnItemShowCallback,GroupRankUIPanel_ItemCall)
			else
                Tips("读取排行数据出错")
			end
        else
            Tips("读取排行数据出错 rc="..(rc or -1))
        end
    end

    self.panel.button_back_btn.item:registerScriptTapHandler(function() LayerManager.back("TotalRankUIPanel","RankUIPanel") end)

    --显示等待界面
    self:showWaiting()
    --请求排行列表
    NetReq.Pk_showTotalTen()

    return self.panel
end



--退出
function TotalRankUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TotalRankUIPanel:Hide()
	if self.panel then
		cclog("TotalRankUIPanel Hide")
		self.panel.layer:setVisible(false)		
	end	
end

--显示
function TotalRankUIPanel:Show()
	if self.panel then
		cclog("TotalRankUIPanel Show")
		self.panel.layer:setVisible(true)
	end
end

function TotalRankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TotalRankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end