-- 排行 关卡
--
--
require("AnalyticsUmeng")

TopRankPointsUIPanel = {
panel = nil,
waitingUIPanle = nil,
corndata=nil,
}

function TopRankPointsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function TopRankPointsUIPanel:Create(para)
   	local p_name = "TopRankPointsUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	
	local idx = {
        item_player_name="username",		
        item_attribute_value="passCount",
		item_list_rank="rank",
    }
	
	--列表item点击回调
	function TopRankPointsUIPanel_ItemCall(item,x,y)	
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
	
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
	function TopRankPointsUIPanel_freshList(t) 
		data = DataManager.getTopRankInfo(3)
		--显示无排行提示
		if #data <= 0 then
			TopRankUIPanel_showNoneRankCallBack(true)
			return
		else
			TopRankUIPanel_showNoneRankCallBack(false)
		end
		self.panel:InitListView(data,idx,OnItemShowCallback,TopRankPointsUIPanel_ItemCall)
	end

    TopRankPointsUIPanel_freshList()

    return self.panel
end


--退出
function TopRankPointsUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TopRankPointsUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function TopRankPointsUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function TopRankPointsUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TopRankPointsUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end