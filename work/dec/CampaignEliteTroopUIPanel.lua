--出征怪物部队

require("SweepResultUIPanel")
require("EffectUtils")

CampaignEliteTroopUIPanel = {
panel = nil,
scene = nil,
sweep_info = {},
}
 
 function CampaignEliteTroopUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
 
function CampaignEliteTroopUIPanel:Create(para)
    local p_name = "CampaignEliteTroopUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local isOpenNewForce = para.isOpenNewForce
    sceneId = para.sceneId
    local scene = DataManager.getSceneById(sceneId)
    local data = DataManager.getOpenedForcesList(sceneId) or {}
	local assault_list = DataManager.getAssaultEliteScene(sceneId)
    for i=1,#data do
        data[i].attackTimesLimit = data[i].times.."/"..data[i].timesLimit
        data[i].powerConsume=" -"..data[i].needPower
    end
	self.data = data

    local idx = {
        item_campaign_name = "forcesName",
        item_attack_times_limit = "attackTimesLimit",
        item_power_consume = "powerConsume",
    }
    local dropList
	function CampaignEliteTroopUIPanel_on_received_net_response(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 and msgObj.dt then
			local dt = msgObj.dt
			local dropList = dt.dr
			if dropList then
				--保存掉落武将及装备
				if dropList.hls then DataManager.insertHerosWithoutTranslate(dropList.hls) end
				if dropList.eqs then DataManager.insertEquipmentsWithoutTranslate(dropList.eqs) end
				if dropList.tls then DataManager.insertToolsWithoutTranslate(dropList.tls) end
			end
            self.dropList = dropList
            if para.refreshFunc then
                local refresh_parent = para.refreshFunc
                refresh_parent()
            end
			EffectUtils.showAssaultEliteAction(self.assault_list,self.panel.scroll_view,self.panel.layer,nil,#self.data,CampaignEliteTroopUIPanel_showSweepResultUIPanel)  
		elseif msgObj.rc == 2001 then --没有可突击的部队 
			Tips("没有可突击的部队!")
		elseif msgObj.rc == 2002 then --突击令不足 
			Tips("突击令不足!")
		else
			Tips("突击失败!")
		end
	end
    
    function CampaignEliteTroopUIPanel_showSweepResultUIPanel()
		if not self.dropList then return end
		DataManager.ResetAssaultEliteScene(sceneId)
		DataManager.removeToolListAfterMerge(Constant.tool_id_assault_elite,1)
        local rf = SweepResultUIPanel:New()
		local tempPanel=rf:Create({dropList=self.dropList,sceneId = sceneId})
		rf:Show()
		self.panel.layer:addChild(tempPanel.layer)
    end
    
	
    --是否是精英副本
    function isEliteCampaignScene(forcesId)
        return DataManager.isInEliteCampaignScene(forcesId)
    end
	
    function CampaignEliteTroopUIPanel_ItemCallback(item,x,y)
        --体力是否足够
		local function CampaignEliteTroopUIPanel_ItemNormalJump()
			--是否达到攻打上限
			if  item.data.timesLimit <=item.data.times then
				Tips("主公，这个副本被打穿啦！")
				return
			end
			--是否装备背包已满
			if DataManager.isReachEquipBagLimit() then
				require("BagIsFullPanel")
				local tmpBagIsFull = BagIsFullPanel:New()
				local tmppanel = tmpBagIsFull:Create(nil,"CampaignEliteTroopUIPanel")
				tmpBagIsFull:Show()
				self.panel.layer:addChild(tmppanel.layer)	
				return
			end
			--是否武将背包已满
			if DataManager.isReachHeroBagLimit() then
				require("BagIsFullPanel")
				local tmpBagIsFull = BagIsFullPanel:New()
				local tmppanel = tmpBagIsFull:Create("hero","CampaignEliteTroopUIPanel")
				tmpBagIsFull:Show()
				self.panel.layer:addChild(tmppanel.layer)	
				return
			end
			--跳转到换阵页
			if isEliteCampaignScene(item.data.forcesId) then --如果是普通副本，则以普通副本的作为跳转来源页
				LayerManager.jump("CampaignEliteUIPanel","ChangeBattleArrayPanel",{forcesId=item.data.forcesId,isPk=false})
			end
		end
		CampaignEliteTroopUIPanel_ItemNormalJump()     
    end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		--头像
        local heroIcon = CreateCCSprite(data.icon or "")
        local herobg_contentSize = heroIcon:getContentSize()
        --品质
        local frame = CreateCCSprite("10.UIHelp/handbook_icon_frame_0.png")
        frame:setPosition(herobg_contentSize.width/2,herobg_contentSize.height/2)
        heroIcon:addChild(frame)
        
        item.itemLayer:addChild(heroIcon)
        heroIcon:setPosition(item.icon_hero_bg:getPosition())
		item["hero_sprit"] = heroIcon
        
        --显示new标记
        if (DataManager.getEliteForcesIdMax() == data.forcesId) and data.times == 0 and DataManager.canGoOnInEliteScene() then
            item.icon_new:setVisible(true)
        else
            item.icon_new:setVisible(false)
        end
		item.hole_item = item
	end	
    
    self.panel:InitListView(data or {},idx,OnItemShowCallback,CampaignEliteTroopUIPanel_ItemCallback,nil,nil,nil,nil,nil,true)

    local scroll_view = self.panel.scroll_view
    
    if isOpenNewForce then--以动画的形式显示新增加的条目
        self.panel.layer:setTouchEnabled(false)
        local x,y = scroll_view.container_layer:getPosition()
        scroll_view:setContentOffset(ccp(0,y+scroll_view.item_h))
        
        local arr = CCArray:create()
        arr:addObject(CCDelayTime:create(0.3))
        arr:addObject(CCMoveBy:create(0.3, ccp(0,-scroll_view.item_h-10)))
        arr:addObject( CCMoveBy:create(0.1, ccp(0,10)))
        arr:addObject( CCCallFuncN:create(function() self.panel.layer:setTouchEnabled(true) end))
        
        local anim = CCSequence:create(arr)
        self.isShowingNewForceAnim = true
        scroll_view.container_layer:runAction(anim)
    end
	--组合可行列表
	local assault_list = DataManager.getAssaultEliteScene(sceneId)
    self.assault_list = assault_list
	
	local tool = DataManager.getToolById(Constant.tool_id_assault_elite)
	local assault_value = tool and tool.toolNum or 0
	
	self.panel.go_assault_btn.item:registerScriptTapHandler(function() self:StartScene_assault(sceneId) end)
	if assault_value > 0 and #self.assault_list > 0 then
		self.panel.go_assault_btn:setTouchEnabled(true)
		self.panel.go_assault_btn.item:setEnabled(true)
		self.panel.go_assault_value:setString("快速突击x"..assault_value)
    else
		self.panel.go_assault_btn:setTouchEnabled(false)
		self.panel.go_assault_btn.item:setEnabled(false)
		self.panel.go_assault_value:setString("快速突击x"..assault_value)
	end
	--半透明背景
	
    return self.panel
end

--开始突击
function CampaignEliteTroopUIPanel:StartScene_assault(sceneId)
	--是否装备背包已满
	if DataManager.isReachEquipBagLimit() then
		require("BagIsFullPanel")
		local tmpBagIsFull = BagIsFullPanel:New()
		local tmppanel = tmpBagIsFull:Create(nil,"CampaignEliteTroopUIPanel")
		tmpBagIsFull:Show()
		self.panel.layer:addChild(tmppanel.layer)	
		return
	end
	--是否武将背包已满
	if DataManager.isReachHeroBagLimit() then
		require("BagIsFullPanel")
		local tmpBagIsFull = BagIsFullPanel:New()
		local tmppanel = tmpBagIsFull:Create("hero","CampaignEliteTroopUIPanel")
		tmpBagIsFull:Show()
		self.panel.layer:addChild(tmppanel.layer)	
		return
	end
	NetReq.Scene_assault(sceneId)
	self:showWaiting()
end

function CampaignEliteTroopUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignEliteTroopUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function CampaignEliteTroopUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CampaignEliteTroopUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CampaignEliteTroopUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)
        --屏蔽触摸事件
    	self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end)
	end
end