-- 排行 财富
--
--
require("AnalyticsUmeng")

ToolLotteryRankUIPanel = {
panel = nil,
data = nil,
}

function ToolLotteryRankUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function ToolLotteryRankUIPanel:Create(para)
   	local p_name = "ToolLotteryRankUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	
	local idx = {
		item_player_name="un",		
        item_attribute_value="sc",
		item_list_rank="rk",
    }

    self.panel.button_txt_sure_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
    
    function setHasNotManOnRank(value)
    	self.panel.show_none_txt:setVisible(value)
    end
	
	--列表item点击回调
	function ToolLotteryRankUIPanel_ItemCall(item,x,y)
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		if data.rk<= 4 then
			--local sprite = CreateCCSprite("toprank/listindex_"..data.rank..".png")
			--item.top_rank_des:setTexture(sprite:getTexture())
			----item.top_rank_des:setVisible(false)
			item.top_rank_cup:setVisible(false)
			if data.rk == 1 then
				local sprite_cup = CreateCCSprite("toprank/gold_cup_img.png") 
				item.top_rank_cup:setTexture(sprite_cup:getTexture())
				item.top_rank_cup:setVisible(true)
			elseif data.rk == 2 then
				local sprite_cup = CreateCCSprite("toprank/sliver_cup_img.png") 
				item.top_rank_cup:setTexture(sprite_cup:getTexture())
				item.top_rank_cup:setVisible(true)
			elseif data.rk == 3 then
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
	function ToolLotteryRankUIPanel_freshList(t) 
		data = self.data.dt.sr
		for i,v in ipairs(data) do
			data[i].sc = '积分:'..data[i].sc
		end
		--显示无排行提示
		if #data <= 0 then	
			setHasNotManOnRank(true)
		else
			setHasNotManOnRank(false)
		end
		self.panel:InitListView(data,idx,OnItemShowCallback,ToolLotteryRankUIPanel_ItemCall,nil,0)
	end

	--获取保存数据，不存在请求服务端
    self.data = DataManager.getDrawRank()
    if self.data then
    	ToolLotteryRankUIPanel_freshList()
    else
    	
    end 

    function ToolLotteryRankUI_Ontouch(e,x,y)
		return true
	end

 	--加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(ToolLotteryRankUI_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)

    return self.panel
end


--退出
function ToolLotteryRankUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self.data = nil
		self = nil
	end
end

--隐藏
function ToolLotteryRankUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function ToolLotteryRankUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function ToolLotteryRankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ToolLotteryRankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end