--30天界面
OnThirtyDaysLoginUIPanel = {
panel=nil,
OnThirtyDaysStatuList = {},
OnThirtyDaysRewardList = {},
day = 0,
}


function OnThirtyDaysLoginUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function OnThirtyDaysLoginUIPanel:Create(para)
    local p_name = "OnThirtyDaysLoginUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    -- 点击位置
    function isSpriteClicked(sprit,x,y)
        local hx,hy = sprit:getPosition()
        hx = hx - 40 --x,y为相对于scroll_view的坐标，但sprit相对于屏幕
        hy = hy - 20
        local contentSize = sprit:getContentSize()
        return x > hx and x < hx + contentSize.width and y > hy and y < hy + contentSize.height
    end


    local idx = {
     		
	}

     --列表item点击回调
	local function OnThirtyDaysLoginUIPanel_ItemCall(item,x,y,data,i)
		--cclog(x.data)
		-- if isSpriteClicked(item.listItem_button) then
		-- 	getAward(i)
		-- end
	end

	function OnThirtyDaysLoginUIPanel_btnClick(offx,itemBtn)
		getAward(itemBtn.data.day or 0)
	end

    local function OnThirtyDaysLoginUIPanel_ShowCallback(scroll_view,item,data,i)
    	for j=1,3 do
            local has=data.list[j]~=nil
            item['listItem_good'..j]:setVisible(has)
            item['listItem_good1_bg'..j]:setVisible(has)
            item['good_num'..j]:setVisible(has)
            item['good_name'..j]:setVisible(has or (j==1 and #data.list==0))
            if not has and j==1 then item.good_name1:setString("待配置") end
        end
        local day = CreateCCSprite('events/'..data.day..'day.png')
    	item.cc_day:setTexture(day:getTexture())
    	if  data.list[1] and data.list[1].imageId then
    		local cc1 = CreateCCSprite(data.list[1].imageId)
    		item.listItem_good1:setTexture(cc1:getTexture())
    		local toolNum = data.list[1].toolNum
	    	local info = DataManager.getToolsInfoByToolTypeAndId({toolType = data.list[1].toolType , toolId = data.list[1].toolId})
	    	local name = info and info.name  and info.name or info and info.heroName and info.heroName or ""
	    	item.good_num1:setString("X"..toolNum)
	    	item.good_name1:setString(name)
	    	local path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor or 0) ..".png"
	    	local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
	    	item.listItem_good1_bg1:setTexture(bg_textture)
    	end
    	if data.list[2] and data.list[2].imageId then
    		local cc2 = CreateCCSprite(data.list[2].imageId)
    		item.listItem_good2:setTexture(cc2:getTexture())
    		local toolNum = data.list[2].toolNum
	    	local info = DataManager.getToolsInfoByToolTypeAndId({toolType = data.list[2].toolType , toolId = data.list[2].toolId})
	    	local name = info and info.name  and info.name or info and info.heroName and info.heroName or ""
	    	item.good_num2:setString("X"..toolNum)
	    	item.good_name2:setString(name)
	    	local path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor or 0) ..".png"
	    	local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
	    	item.listItem_good1_bg2:setTexture(bg_textture)
    	end
    	if data.list[3] and data.list[3].imageId then
    		local cc3 = CreateCCSprite(data.list[3].imageId)
    		item.listItem_good3:setTexture(cc3:getTexture())
    		local toolNum = data.list[3].toolNum
	    	local info = DataManager.getToolsInfoByToolTypeAndId({toolType = data.list[3].toolType , toolId = data.list[3].toolId})
	    	local name = info and info.name  and info.name or info and info.heroName and info.heroName or ""
	    	item.good_num3:setString("X"..toolNum)
	    	item.good_name3:setString(name)
	    	local path = "10.UIHelp/handbook_icon_frame_" .. (info.color or info.equipColor or 0) ..".png"
	    	local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
	    	item.listItem_good1_bg3:setTexture(bg_textture)
    	end
    	if data.statu and data.statu == 2 then--已经领取
    		item.listItem_award_text:setVisible(true)
    		item.listItem_button:setVisible(false)
    		item.listItem_button_btn:setVisible(false)
    		item.listItem_button_btn:setEnabled(false)
    		item.listItem_button_btn.item:setEnabled(false)
    	elseif data.statu and data.statu == 1 then
    		item.listItem_award_text:setVisible(false)
    		item.listItem_button:setVisible(true)
    		item.listItem_button_btn:setVisible(true)
    		item.listItem_button_btn:setEnabled(true)
    		item.listItem_button_btn.item:setEnabled(true)
    	else
    		item.listItem_award_text:setVisible(false)
    		item.listItem_button:setVisible(true)
    		item.listItem_button_btn:setVisible(true)
    		item.listItem_button_btn:setEnabled(false)
    		item.listItem_button_btn.item:setEnabled(false)
    	end
    	if StarterGuide.isStep(6) and data.day==1 and data.statu==1 then StarterGuide.pointAt(item.itemLayer,item.listItem_button_btn) end
        item.listItem_button_btn.item['data']=data
    	item.listItem_button_btn.item:registerScriptTapHandler(OnThirtyDaysLoginUIPanel_btnClick)
    end


	function getAward(i)
		self.day = i
		self:showWaiting()
		NetReq.Activity_receive30LoginReward({day = i})
	end

	function OnThirtyDaysLoginUIPanel_getAward(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			Tips("领取奖励成功")
			if self and self.panel and self.panel.layer then
				setLoacalStatu(2,self.day)
				OnThirtyDaysLoginUIPanel_Translater()--进行解析
				OnThirtyDaysLoginUIPanel_ReInit()--更新UI
				DataManager.savaGetUserLoginRewardInfo(msgObj.dt.gulri)
				if HomePanel_refresh_thirtyDay_box then
					HomePanel_refresh_thirtyDay_box()
				end
			end
		elseif msgObj.rc == 2001 then	
			Tips("不满足条件")
		elseif msgObj.rc == 2002 then
			Tips("已经领取过")
		elseif msgObj.rc == 2003 then
			Tips("传入参数不正确,day应该在1-30之间")
		elseif msgObj.rc == 2003 then
			Tips("获取奖励信息失败")
		end
	end

	function returnStatu(value)--返回是否领取状态
		local statu = 0
		for i,v in ipairs(self.OnThirtyDaysStatuList) do
			if value == v.day then
				if v['rs']  then statu = v.rs end
			end
		end
		return statu
	end

	function setLoacalStatu(statu,day)--本地更新状态
		for i,v in ipairs(self.OnThirtyDaysStatuList) do
			if day == v.day then
				if v['rs']  then v['rs'] = statu end
			end
		end
	end

	function getStatu()--返回当前领取到第几天
		local day = 0
		for i,v in ipairs(self.OnThirtyDaysRewardList) do --注明：该列表已经进行排序过
			if v.statu == 1 then
				day =  v.day
				break
			end
		end
		if day == 0 then
			for i,v in ipairs(self.OnThirtyDaysRewardList) do --注明：该列表已经进行排序过
				if v.statu == 2 then
					day =  v.day
				end
			end
			if day == 0 then
				day = 1
			end
		end
		return day
	end


	function OnThirtyDaysLoginUIPanel_Translater()--进行组合并且保存
		local dataList = DataManager.getThirtyDaysData()
		local useDataList = {}
		for i,v in ipairs(dataList) do
			v['statu'] = returnStatu(v.day)
			table.insert(useDataList,v)
		end
		local function sortFunc(a,b)--排序
			return a.day < b.day
		end
		self.OnThirtyDaysRewardList = useDataList
		table.sort(self.OnThirtyDaysRewardList, sortFunc)--排序
	end

	function OnThirtyDaysLoginUIPanel_ReInit()--初始化界面
		if LayerManager.getIsLayerActivePanelControl().onThirtyDaysLoginUIPanel then --确保该界面已经关闭
			local offy = 0
			local day = getStatu()
			local function countOfffY(day)--设置偏移量
				local days = 30 - 3 -day 
				if day <= 26  then
					return -125*days -68
				elseif day < 30 then
					return -45
				else
					return 0
				end
			end
			--新手引导固定领取第一天奖励
			if UserGuideManager.isFinish() then
				offy = countOfffY(day)
			else 
				offy = countOfffY(1)	
			end	
			if #self.OnThirtyDaysRewardList < 4 then offy = 0 end
            self.panel:InitListView(self.OnThirtyDaysRewardList,idx,OnThirtyDaysLoginUIPanel_ShowCallback,OnThirtyDaysLoginUIPanel_ItemCall,offy,0)
		end
	end

	function OnThirtyDaysLoginUIPanel_ThirtyDaysReward(msgObj)--获取奖励信息回调
		self:showWaiting()
		NetReq.Activity_get30LoginRewardInfo()--获取信息列表
	end

	function OnThirtyDaysLoginUIPanel_ThirtyDaysRewardInfo(msgObj)--获取奖励信息
		self:hideWaiting()
		self.OnThirtyDaysStatuList = msgObj.dt.ulri
		OnThirtyDaysLoginUIPanel_Translater()--进行解析已经翻译
		OnThirtyDaysLoginUIPanel_ReInit()
	end

	local thrityDaysData = nil
	if thrityDaysData == nil or #thrityDaysData < 1 then
		self:showWaiting()
		NetReq.Activity_get30LoginRewardGift()
	else
		self:showWaiting()
		NetReq.Activity_get30LoginRewardInfo()--获取信息列表
	end



    self.panel.button_close_btn.item:registerScriptTapHandler(function() self:Release() end)
	--加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
    return self.panel
end





function OnThirtyDaysLoginUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function OnThirtyDaysLoginUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function OnThirtyDaysLoginUIPanel:Release()
    self.panel.layer:removeFromParentAndCleanup(true)
    self.panel = nil
    StarterGuide.homeChanged()
    self = nil
end

--隐藏
function OnThirtyDaysLoginUIPanel:Hide()
    self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function OnThirtyDaysLoginUIPanel:Show()
    self.panel.layer:setVisible(true)
    self.panel.layer:setTouchEnabled(true)
end
