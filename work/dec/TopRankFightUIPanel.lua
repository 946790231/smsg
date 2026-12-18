-- 排行 战斗力
--
--
require("AnalyticsUmeng")

TopRankFightUIPanel = {
panel = nil,
waitingUIPanle = nil,
corndata=nil,
}

function TopRankFightUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function TopRankFightUIPanel:Create(para)
   	local p_name = "TopRankFightUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	
	local idx = {
        item_player_name="username",		
        item_fight_value="power",
        item_win_value="winPercent",
		item_list_rank="rank",
    }
	
	--列表item点击回调
	function TopRankFightUIPanel_ItemCall(item,x,y)	
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
	
		--如果胜率为0则显示无
		-- if data.winPercent == "0%" then
			-- item.win_value:setVisible(false)
		-- end

		if data.rank<= 4 then
			--local sprite = CreateCCSprite("toprank/listindex_"..data.rank..".png")
			--item.top_rank_des:setTexture(sprite:getTexture())
			----item.top_rank_des:setVisible(false)
			item.top_rank_cup:setVisible(false)
			if data.rank == 1 then
				local sprite_cup = CreateCCSprite("toprank/gold_cup_img.png") 
				item.top_rank_cup:setTexture(sprite_cup:getTexture())
				item.top_rank_cup:setVisible(true)
			elseif data.rank == 2 then
				local sprite_cup = CreateCCSprite("toprank/sliver_cup_img.png") 
				item.top_rank_cup:setTexture(sprite_cup:getTexture())
				item.top_rank_cup:setVisible(true)
			elseif data.rank == 3 then
				local sprite_cup = CreateCCSprite("toprank/bronze_cup_img.png") 
				item.top_rank_cup:setTexture(sprite_cup:getTexture())
				item.top_rank_cup:setVisible(true)
			end
		else 
			--item.top_rank_des:setVisible(false)
			item.top_rank_cup:setVisible(false)	
		end
	end	
	
	--列表刷新
	function TopRankFightUIPanel_freshList(t) 
		data = DataManager.getTopRankInfo(1)
		--显示无排行提示
		if #data <= 0 then
			TopRankUIPanel_showNoneRankCallBack(true)
			return
		else
			TopRankUIPanel_showNoneRankCallBack(false)
		end
		self.panel:InitListView(data,idx,OnItemShowCallback,TopRankFightUIPanel_ItemCall)
	end

    TopRankFightUIPanel_freshList()

    return self.panel
end


--退出
function TopRankFightUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TopRankFightUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function TopRankFightUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function TopRankFightUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TopRankFightUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end