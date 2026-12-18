require("ContestUnit")
require('MutliScrollView')
require('ButtonScrollView')
ContestTrainUIPanel={
	panel = nil,
	data = nil,
	containerLayer = nil,--这个是listView的一个层
	panelList = nil,
	index = 0,--表示有多少个panel
	multiScrollView = nil,
	multiScrollViewPanel = nil,
	mineMultiScollView = nil,
	mineMultiScollViewPanel = nil,
	isAction = 1,--打开哪一种数据播放动画
	showMine = false,--显示自己
	buttonLayer = nil,
	titleCC = nil,
    minePanelList = nil
}
function ContestTrainUIPanel:New(o)
	   o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function ContestTrainUIPanel:Create(para)
	local p_name = "ContestTrainUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    self.multiScrollView = MutliScrollView:New()--显示全部的页面
    self.multiScrollViewPanel = self.multiScrollView:Create({width = 480,height = 400})
    self.panel.layer:addChild(self.multiScrollViewPanel.layer,1)
    self.multiScrollViewPanel.layer:setVisible(true)
    self.multiScrollViewPanel.layer:setPosition(0,175)
    self.multiScrollView:setVis(true)
    self.mineMultiScollView = MutliScrollView:New()--显示自己本身的信息
    self.mineMultiScollViewPanel = self.mineMultiScollView:Create({width = 480,height = 400})
    self.panel.layer:addChild(self.mineMultiScollViewPanel.layer,1)
    self.mineMultiScollViewPanel.layer:setVisible(false)
    self.mineMultiScollView:setVis(false)
    self.mineMultiScollViewPanel.layer:setPosition(0,175)

    self.buttonLayer = CCLayer:create()
    self.panel.layer:addChild(self.buttonLayer,10)
	
    function setJieshuNum(num)--设置届数
    	self.panel.jieshu_txt:setString(num)
    end

    function setLunshuNum(num)--设置轮数
    	self.panel.lunshu_txt:setString(num)
    end

    --调用进入对战下注界面接口回调
    function ContestTrainUIPanel_netCall(msgObj)
    	self.hideWaiting()
    	self.data = msgObj.dt
    	ContestTrainUIPanel_initUI()
    end

    --初始化界面
    function ContestTrainUIPanel_initUI()
    	setJieshuNum(self.data.se)
    	setLunshuNum(self.data.st)
    	self.panelList = self:CreatePanelList(self:DealWithStatu(self.data.rid))
    	self.minePanelList = self:CreateMinePanelList(self:DealWithStatu(self.data.rid))
    end

    --刷新下注界面
    function ContestTrainUIPanel_refleshPourUI(msgObj)
    	self:updateData(msgObj.dt.tl)
    	for i,v in ipairs(self.panelList) do
    		if v.data.id == msgObj.dt.tl.id then --刷新下注界面
    			cclog("v.data.id",v.data.id)
    			v:reFleshUI(msgObj.dt.tl.pvl,false)
    		end
    	end
    end

    --请求战斗结果列表
    function ContestTrainUIPanel_callNetList(msgObj)
    	self:showWaiting()
    	if not self.data then return end  
    	if self.data.rid ==  msgObj.dt.nextRound then
    		isAction = 1
    	else
    		isAction = 2
    	end
    	self.data.rid = msgObj.dt.nextRound
    	NetReq.Contest_getRoundResult({round = msgObj.dt.round})
    end

    --刷新战报界面
    function ContestTrainUIPanel_refleshZhanUI(msgObj)
    	self:hideWaiting()
    	for i,v in ipairs(msgObj.dt.tls) do
    		self:updateData(v)
    	end
    	if #msgObj.dt.tls == 1 then--只有战报
    		for i,v in ipairs(self.panelList) do
    			for h,k in ipairs(msgObj.dt.tls) do
    				if v.data.id == k.id then --刷新战报界面
	    				v:reFleshUI(k,true)
	    			end
    			end
    		end
    	else
            self.minePanelList = {}
    		self.panelList = {}
    		self.multiScrollView:cleanUI()
    		self.mineMultiScollView:cleanUI()
    		self.panelList = self:CreatePanelList(self:DealWithStatu(self.data.rid))
    		self.minePanelList = self:CreateMinePanelList(self:DealWithStatu(self.data.rid))
    		--后续进行自动打开处理
    		if #self.panelList >= 1 then
    			self.panelList[isAction]:openUI()
    			if self.showMine == false then
    				self.panelList[isAction]:doAction()
    			end
    		end
    	end
    end


    function ContestTrainUIPanel_getUserInfoNet(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		self:ShowHerosInfo(DataTranslater.tranContestUserInfo(msgObj.dt))
    	end
    end

    --战报回调
    function ContestTrainUIPanel_reqReportCall(msgObj)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            if not msgObj.dt then cclog("function ContestTrainUIPanel_reqReportCall has a nil value(msgObj.dt)") return end
            local fightResult = DataTranslater.tranContestFightReport(msgObj.dt.bto)
            if not fightResult then cclog("function ContestTrainUIPanel_reqReportCall has a nil value(fightResult)") return end
            fightResult.comeFrom = "ContestMainUIPanel"
            LayerManager.jump("ContestMainUIPanel","FightPanel",{fightResult=fightResult})
        end
    end

    --请求战报
    function ContestTrainUIPanel_reqReport(data)
        local id = data
        if not id then cclog("function ContestTrainUIPanel_reqReport has a nil value(id)") return end
        self:showWaiting()
        NetReq.Contest_getReport({ctid = id})
    end

    
    self:showWaiting()
    NetReq.Contest_enterVersus()
    function btnClick()
    	self.showMine = (self.showMine == false)
    	self.mineMultiScollViewPanel.layer:setVisible(self.showMine)
        self.mineMultiScollView:setVis(self.showMine)
    	self.multiScrollViewPanel.layer:setVisible(self.showMine == false)
        self.multiScrollView:setVis(self.showMine == false)
    	self.mineMultiScollViewPanel.layer:setTouchEnabled(self.showMine)
    	self.multiScrollViewPanel.layer:setTouchEnabled(self.showMine == false)
    	if self.titleCC then
    		if self.showMine == true then
	    		path = "contest/show_all.png"
	    	else
	    		path = "contest/show_me.png"
	    	end
	    	local cc = CreateCCSprite(path)
	    	self.titleCC:setTexture(cc:getTexture())
    	end
        --自动打开处理
        if self.showMine == true then
            for i,v in ipairs(self.minePanelList) do 
                if  v.button.buttondata.canClick == true then
                    v.open = true
                    v:openUI()
                end
            end
        end
    end
    local title_btn = createMenuItem('contest/orange_nor.png', 'contest/orange_pres.png',240,136, btnClick, nil, 'contest/orange_nor.png')
    local titleCC = CreateCCSprite("contest/show_me.png")
    titleCC:setPosition(ccp(240,136))
    self.buttonLayer:addChild(title_btn)
    self.buttonLayer:addChild(titleCC)
    self.titleCC = titleCC
    return self.panel
end

--改变里面的东西
function ContestTrainUIPanel:changeCenElement()
	-- body
end

function ContestTrainUIPanel:tlog(t)
    for i,v in ipairs(self.data.tl) do
        cclog("#v.pvl......",#v.pvl,t)
    end
end

--更新数据
function ContestTrainUIPanel:updateData(msgObj)
	local info = msgObj
	local index = 0
	for i,v in ipairs(self.data.tl) do
		if info.id == v.id then
			self.data.tl[i] = info
		else
			index = index + 1 
		end
	end
	if index ==  #self.data.tl then
		table.insert(self.data.tl,info)
	end
end

--处理服务端返回当前状态
function ContestTrainUIPanel:DealWithStatu(statu)
	local index = 0--表示有多少个界面
	if statu == 0 then--128对战界面
		index = 1
	elseif statu == 1 then--64对战界面
		index = 2
	elseif statu == 2 then--32对战界面
		index = 3
	elseif statu == 3 then--16对战界面
		index = 4
	elseif statu == 4 then--下注界面
		index = 5
	elseif statu == 5 then--8对战界面
		index = 6
	elseif statu == 6 then--4对战界面
		index = 7
	elseif statu == 7 then--2对战界面
		index = 8
	elseif statu == 8 then--1对战界面
		index = 9
	end
	return index
end


--创建出panelList元素 func1 设置组可见不可见  func2设置下注可见  func3设置下注按钮可见 func4设置组名可见性
function ContestTrainUIPanel:CreatePanelList(indexs)
	local list = {}
	for i=1,indexs do
		local buttonScrollView = ButtonScrollView:New()
		buttonScrollView:Create({index = indexs - i + 1,data = self.data.tl})
		self.multiScrollView:addBtnScrollView(buttonScrollView)
		table.insert(list,buttonScrollView)
	end
	self.multiScrollView:initUI()
	return list
end

--创建出自己的信息
function ContestTrainUIPanel:CreateMinePanelList(indexs)
	local list = {}
	local data = self:CreateMineList()
	for i=1,indexs do
		if indexs - i + 1 ~= 5 then
			local buttonScrollView = ButtonScrollView:New()
			buttonScrollView:Create({index = indexs - i + 1,data = data ,mine = true})
			self.mineMultiScollView:addBtnScrollView(buttonScrollView)
			-- buttonScrollView.open = false
			-- buttonScrollView:openUI()
			table.insert(list,buttonScrollView)
		end
	end
	self.mineMultiScollView:initUI()
	return list
end

--返回自己的数据
function ContestTrainUIPanel:CreateMineList()
	local list = {}
	for i,v in ipairs(self.data.tl) do
		local info = DeepCopy(v)
		local infoList = {}
		for h,k in ipairs(info.pvl) do
			if k.atname == DataManager.getNickName() or k.dename == DataManager.getNickName() then
				table.insert(infoList,k)
			end
		end
		info.pvl = infoList
		table.insert(list , info)
	end
	return list
end

--刷新一下panelList界面
function ContestTrainUIPanel:refleshPanelList(index)
    
end


--显示用户信息
function ContestTrainUIPanel:ShowHerosInfo(data)
  local para = {}
  para.nickname = data.nickname
  para.playerId = data.playerId
  para.userLevel = data.level
  para.heroList = data.heroList

 require("ShowBattleArrayUIPanel")
  local tmpShowBattleArrayUIPanel = ShowBattleArrayUIPanel:New()
  local tmppanel = tmpShowBattleArrayUIPanel:Create(para)
  tmpShowBattleArrayUIPanel:Show()
  self.panel.layer:addChild(tmppanel.layer,10)  
end



--退出
function ContestTrainUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ContestTrainUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function ContestTrainUIPanel:Show()
	self.panel.layer:setVisible(true)
end


function ContestTrainUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ContestTrainUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end