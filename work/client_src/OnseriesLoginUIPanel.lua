--道具详情页面
OnseriesLoginUIPanel = {
panel=nil,
cclight = nil,
elementList = {},
toolList = {},--道具列表
statuList = {},--状态列表
day  = nil,--0表示今天已经领取过，1到7中的任何一个数字表示领取对应那天的奖励
}


function OnseriesLoginUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function OnseriesLoginUIPanel:Create(para)
   
    local p_name = "OnseriesLoginUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    function createAwardItem(day)--创建出Item
        local layer = CCLayer:create()
        local ccItemBG = CreateCCSprite('events/onlogin_bg.png')                --背景
        local ccItemKuang = CreateCCSprite('common/head_color_01.png')  --道具框
        ccItemKuang:setScale(0.8)
        local ccItemGood = CreateCCSprite('events/icon_frame_img.png')          --道具
        ccItemGood:setScale(1.01)
        local dayPath = 'events/'..day..'day.png'
        local ccItemDay = CreateCCSprite(dayPath)                               --天数
        local ccItemOver = CreateCCSprite('events/onlogin_receive.png')         --已领取
        local nameBG = CreateCCSprite('events/goods_maxname_bg.png')  			--名字bg
        local name =  CreateLabel("",nil,12) 						--名字
        local ccNum = CCLabelBMFont:create("","fnt/num_16_infor.fnt") --数量
        layer:addChild(ccNum,3)--num
        layer:addChild(name,2)--name
   		layer:addChild(nameBG,1)--bg图片
        layer:addChild(ccItemBG,0)--bg图片
        layer:addChild(ccItemKuang,1)--道具框
        layer:addChild(ccItemGood,1)--道具
        layer:addChild(ccItemDay,1)--天数
        layer:addChild(ccItemOver,2)--已经领取
        function adjustUI()--排列位置
        	--ccNum:setPositionY(-30)
        	name:setPosition(ccp(0,-51))
        	nameBG:setPosition(ccp(0,-51))
            ccItemBG:setPosition(ccp(0,0))
            ccItemDay:setPosition(ccp(0,49))
            ccItemKuang:setPosition(ccp(0,-3))
            ccItemGood:setPosition(ccp(0,-3))
            ccItemOver:setPosition(ccp(1,9))
        end
        adjustUI()
        layer['good'] = ccItemGood
        layer['over'] = ccItemOver
        layer['name'] = name
        layer['num'] = ccNum
        
        layer['kuang'] = ccItemKuang
        layer:setContentSize(ccItemBG:getContentSize())
        return layer
    end


	function countAwardItemPosition(index,maxRows)--计算奖励Item的位置
		local pos = ccp(0,0)
		local start = ccp(74,470)
		local index_x = 110
		local index_Y = 160
		local row = math.floor((index/maxRows))    --向下取整,第几行
		local col = math.fmod(index,maxRows) 	  --余数，第几列   如果是等于0，则为最后一列
		if col == 0 then
			row = row -1 
			col = 4
		end
		pos.y = 470 - row  * index_Y
		pos.x = 74 + (col -1) * index_x 
		return pos
	end


	function replaceCCsprite(cclayer,path)--替换ccsprite
		local ccItem =  cclayer['good']
		if ccItem then
			local sprite = CreateCCSprite(path) 
			ccItem:setTexture(sprite:getTexture())
		end
	end

	function replaceCircle(ccs,path)--替换外边框
		local bg_textture = CCTextureCache:sharedTextureCache():addImage(path)
		ccs:setTexture(bg_textture)
	end

	function addNumber(cclayer,number)--添加数量
		local  ccItem = cclayer['num']
		if ccItem and number then
			ccItem:setString("X"..number)
		end
	end

	function addName(cclayer,name)--添加名字
		local  ccItem = cclayer['name']
		if ccItem and name then
			ccItem:setString(name)
		end
	end

	function adjustNumberPos(cclayer)
		local ccItem = cclayer['num']
		local kuangCcItem = cclayer['good']
		local sz = ccItem:getContentSize()
		local kuangSz = kuangCcItem:getContentSize()
		local ccItemX = kuangSz.width - sz.width - 15
		ccItem:setPosition(ccp(ccItemX,-30))
	end


	function addLight(cclayer)--添加光圈闪烁效果
		if self.cclight then
		   self.cclight = nil
		end
		self.cclight=WidgetHelper.createRotateFadeForever(cclayer,0,0,'events/onlogin_bg_light.png')
	end

	function OnseriesLoginUIPanel_remove()
		if not self.elementList then return end
		while #self.elementList > 0 do
			local ele = table.remove(self.elementList,1)
			if ele then
				ele:removeAllChildrenWithCleanup(true)
				ele:removeFromParentAndCleanup(true)
				ele = nil
			end
		end
	end

	function OnseriesLoginUIPanel_reflesh()--刷新界面信息
		OnseriesLoginUIPanel_remove()
		local isAdd = true
		--界面初始化完成
		for i,v in ipairs(self.toolList) do
			local cclayer = createAwardItem(i)
			local ccpos = countAwardItemPosition(i,4)
			if v.pending then
                addName(cclayer,"待配置")
                cclayer.good:setVisible(false)
                cclayer.num:setVisible(false)
            else
                local toolInfo = DataManager.getToolsInfoByToolTypeAndId({toolType = v.toolType , toolId = v.toolId})
			local name = toolInfo and toolInfo.name or ""
			local path = "10.UIHelp/handbook_icon_frame_" .. (toolInfo.color or toolInfo.equipColor or 0) ..".png"
			replaceCCsprite(cclayer,v.imageId)
			addNumber(cclayer,v.toolNum)
			replaceCircle(cclayer["kuang"],path)
			addName(cclayer,name)
			adjustNumberPos(cclayer)
			end
            panel.layer:addChild(cclayer)
			cclayer:setPosition(ccpos)
			cclayer.info = v
			if v['statu'] == 1 then
				cclayer['over']:setVisible(true)
			else
				cclayer['over']:setVisible(false)
			end
			if self.day and self.day ~= 0 then--没有领取连续登陆礼包的时候
				if isAdd and i==self.day then--需要添加效果
					addLight(cclayer)
					isAdd = false
				end
			else
				if self.cclight then
		   			self.cclight = nil
				end
			end
			table.insert(self.elementList,cclayer)
		end
	end

	function OnseriesLoginUIPanel_refleshBtnStatu()--处理按钮状态
		if self.day and self.day == 0 then--没有领取的状态
			panel.getAward_btn:setVisible(false)
			panel.isok_btn:setVisible(true)
			panel.getAward_btn_btn:setVisible(false)
			panel.isok_btn_btn:setVisible(true)
		else
			panel.getAward_btn:setVisible(true)
			panel.isok_btn:setVisible(false)
			panel.getAward_btn_btn:setVisible(true)
			panel.isok_btn_btn:setVisible(false)
		end
	end

	function transLaterAndDeal()--翻译一下服务端传过来的东西,并且进行处理
		local ccList = {}
		for i,v in ipairs(self.toolList) do
			 local toolType = v.tt or v.toolType
			 local toolId = v.tid or v.toolId
			 local toolNum = v.cnt or v.toolNum
			 local statu = self.statuList[i] or 0
			 local tool = {}
			 tool['toolType'] = tostring(toolType)
			 tool['toolId'] = tonumber(toolId)
			 tool['toolNum'] = tonumber(toolNum)
			 tool.pending = v.pending
             local imageId = not v.pending and ResourcesManager.getHeadPathByIdType(toolId,toolType)
			 tool['imageId'] = imageId
			 tool['statu'] = statu
			 table.insert(ccList,tool)
		end
		self.toolList = ccList
	end



	function getAwradfunc()--领取奖励
		self:showWaiting()
		NetReq.Activity_getLoginReward({date=self.claimDate})
	end


	function OnseriesLoginUIPanel_NetResponseCallBack(msgObj)--回调
		self:hideWaiting()
		self.toolList = msgObj.tls
		self.statuList = msgObj.sts
		self.day = msgObj.day
        self.claimDate=msgObj.date
		transLaterAndDeal()
		OnseriesLoginUIPanel_reflesh()
		OnseriesLoginUIPanel_refleshBtnStatu()
	end

	function OnseriesLoginUIPanel_NetGetRewadCallBack(msgObj)--回调领取
		self:hideWaiting()
		if msgObj.rc == 1000 then--领取奖励成功
			Tips('领取成功')
			self.day = 0
			self.toolList[msgObj.dt.day]['statu'] = 1
			OnseriesLoginUIPanel_reflesh()
			OnseriesLoginUIPanel_refleshBtnStatu()
			--前端自己处理
			DataManager.savaLoginRewardInfo(1)
			if HomePanel_refresh_sevenDays_box then
				HomePanel_refresh_sevenDays_box()
			end
		elseif msgObj.rc == 2001 then
			Tips('当前没有可领取的登录奖励')
            NetReq.Activity_getLoginRewardList()
		elseif msgObj.rc == 2002 then
			Tips('已经领取过')
		else
			Tips('服务器返回：'..msgObj.rc)
		end
	end

	self:showWaiting()
	NetReq.Activity_getLoginRewardList()



	panel.getAward_btn_btn.item:registerScriptTapHandler(function() getAwradfunc() end)
	panel.isok_btn_btn.item:registerScriptTapHandler(function() self:Release() end)
	--加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    
    function OnseriesLoginUIPanel_Ontouch(e,x,y) cclog("CreateUserNamePanel_Ontouch touch",e,x,y)
        
		if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(x-touch_pos.x)> 10 or math.abs(y-touch_pos.y)>10 then
                    touch_pos = nil
                end
            end
        else 
        	cclogtab{x=x,y=y}
    		if touch_pos then
                 local click = false
    			 for i,v in ipairs(self.elementList) do
        	          if isClickSprite(v,touch_pos.x,touch_pos.y) then
	                      click = true
	                  end
                 end

                 if click then 
                    
                 else
                    self:Release()
                 end
    		end
        end
		return true
	
	end


    --屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(OnseriesLoginUIPanel_Ontouch,false,-128,true)
    self.panel.layer:setTouchEnabled(true)
    return self.panel
end





function OnseriesLoginUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function OnseriesLoginUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function OnseriesLoginUIPanel:Release()
	OnseriesLoginUIPanel_remove()
    self.panel.layer:removeFromParentAndCleanup(true)
    self.elementList = nil
    self.panel = nil
    StarterGuide.homeChanged()
    self.cclight = nil
    self = nil
end

--隐藏
function OnseriesLoginUIPanel:Hide()
    self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
end

--显示
function OnseriesLoginUIPanel:Show()
    self.panel.layer:setVisible(true)
    self.panel.layer:setTouchEnabled(true)
end
