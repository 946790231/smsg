ContestRankUIPanel = {
	panel = nil,
	data = nil,
}
function ContestRankUIPanel:New(o)
	 o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ContestRankUIPanel:Create(para)
	local p_name = "ContestRankUI"
    local panel = Panel:New()
    self.panel = panel
    self.panel:InitPanel(p_name)

    local idx = {
        item_item_player_name="username",	
       -- level_info_value="userLevel"	
    }

    --初始化列表信息
    function ContestRankUIPanel_itemShow(scroll_view,item,data,i)
    	if data.userHero then --添加英雄对象
	    	local hero = GetHeroHead(data.userHero)
			item.itemLayer:addChild(hero)
			local x,y = item.head_icon:getPosition()
			hero:setPosition(x,y)
		end
		--设置等级
		if data.userLevel then
			item.level_info_value:setString("Lv."..data.userLevel)
		end
		--用户VIP等级
		if data.vipLevel and data.vipLevel >0 then
			item.vip_level:setVisible(true)
			local path = "toprank/v"..data.vipLevel..".png"
			local texTure = CCTextureCache:sharedTextureCache():addImage(path)
			item.vip_level:setTexture(texTure)
		else
			item.vip_level:setVisible(false)
		end
		item.rank:setVisible(false)
		--设置用户rank
		if data.rank then
			local xa,ya = item.rank:getPosition()
			local path = "contest/rank"..data.rank..".png"
			local c =CreateCCSprite(path)
			item.itemLayer:addChild(c)
			c:setPosition(ccp(xa,ya))
		end
    end
    local function ContestRankUIPanel_ItemCall()
	    	
	end

    --网络回调函数
    function ContestRankUIPanel_netCall(msgObj)
    	self:hideWaiting()
    	self.data = DataTranslater.tranContestRank(msgObj.dt.rl)
    	table.sort(self.data,function(v1,v2) return v1.rank < v2.rank end) --排序
    	self.panel:InitListView(self.data,idx,ContestRankUIPanel_itemShow,ContestRankUIPanel_ItemCall)
    end

    self:showWaiting()
    NetReq.Contest_getLastSessionRank()
    self.panel.back_btn_btn.item:registerScriptTapHandler(function() LayerManager.back("ContestRankUIPanel","ContestMainUIPanel")  end)

    return self.panel
end

--退出
function ContestRankUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ContestRankUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function ContestRankUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function ContestRankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ContestRankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end