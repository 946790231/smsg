-- 排行 攻击
--
--
require("AnalyticsUmeng")
require("HeroInfoPanel3")

TopRankAttackUIPanel = {
panel = nil,
waitingUIPanle = nil,
corndata=nil,
}

function TopRankAttackUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function TopRankAttackUIPanel:Create(para)
   	local p_name = "TopRankAttackUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	
	local idx = {
        item_player_name="username",		
        item_attribute_value="attackValue",
		item_list_rank="rank",
        item_hero_name="heroName",
    }
	
	--列表item点击回调
	function TopRankAttackUIPanel_ItemCall(item,x,y)
		--在头像的区域内点击头像，则跳转到武将详情页面		
		if x>20 and x<110 then
			local heroBean = {}
			
			--得到武将的描述信息
			local hero = DataManager.getHeroBySystemHeroId(item.data.systemHeroId)
			hero.level = item.data.level
			hero.level_info=item.data.level.."/"..hero.maxLevel
			hero.physicalAttack=item.data.physicalAttack
			hero.physicalDefense=item.data.physicalDefense
			hero.life=item.data.life
			local tmpHeroInfo = HeroInfoPanel3:New()
	        local para = {}
	        para.heroBean = hero
			para.onlyShowCloseButton=true
			local tmppanel = tmpHeroInfo:Create(para)
			tmpHeroInfo:Show()
			LayerManager.getMainScene():addChild(tmppanel.layer)
		end
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHeadForHomePanel(data)
		item.itemLayer:addChild(hero)
		hero:setPosition(item.head_icon:getPosition())
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero
		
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
	function TopRankAttackUIPanel_freshList(t) 
		data = DataManager.getTopRankInfo(4) or {}	
		--显示无排行提示
		if #data <= 0 then
			TopRankUIPanel_showNoneRankCallBack(true)
			return
		else
			TopRankUIPanel_showNoneRankCallBack(false)
		end
		self.panel:InitListView(data,idx,OnItemShowCallback,TopRankAttackUIPanel_ItemCall)
	end

    TopRankAttackUIPanel_freshList()

    return self.panel
end


--退出
function TopRankAttackUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TopRankAttackUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function TopRankAttackUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function TopRankAttackUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TopRankAttackUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end