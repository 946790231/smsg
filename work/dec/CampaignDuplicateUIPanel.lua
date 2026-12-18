--出征怪物部队
--looming
require("NewPerformPopUIPanel")
 
CampaignDuplicateUIPanel = {
panel = nil,
scene = nil,
}
 
 function CampaignDuplicateUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
 
function CampaignDuplicateUIPanel:Create(para)
    local p_name = "CampaignDuplicateUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local sceneId = para.sceneId
    local scene = DataManager.getSceneById(sceneId)
    local data = DataManager.getOpenedForcesList(sceneId) or {}
    for i=1,#data do
        data[i].attackTimesLimit = data[i].times.."/"..data[i].timesLimit
        data[i].powerConsume="-"..data[i].needPower
    end
    
    local idx = {
        item_campaign_name = "forcesName",
        item_attack_times_limit = "attackTimesLimit",
        item_power_consume = "powerConsume",
    }
    
	--网络回调
    function CampaignDuplicateUIPanel_resumePowerCallback(msgObj)
        local rc = msgObj.rc
        self:hideWaiting()
        if rc == 1000 then
            Tips("主公，您的体力恢复满了！")
        elseif rc == 2002 then
        	Tips("元宝不够啦，请充值！")
        elseif rc == 2003 then
            Tips("体力已经是满的咯！")
        elseif rc == 2004 then
            Tips("主公，够买体力次数已达上限！")
        end
    end
	
	--体力恢复对话框回调
    function HpRecover(buttonOrder)
        cclog("HpRecover="..buttonOrder)
    	if buttonOrder==1 then --确定
            cclog("确定")
            self:showWaiting()
            NetReq.User_resumePower()
            --发送补充体力的请求
        end
    end
    
    --体力恢复二次确认框
    function HpRecoverPop()
    	DialogPanel.ShowMsg("补充满体力，需要花费"..DataManager.getNextBuyPowerCostMoney().."元宝", 2, HpRecover,"1.userInfoDetail/button_txt_hp.png",nil,"dialog/dialog_PowerTip_Label.png")
    end
	
	--二次确认框回调
	function CampaignDuplicateUIPanel_BtnCallBack(i)
		if i ==1 then
			--确定
			HpRecoverPop()
		elseif i == 2 then
		--取消
		end
	end
	
	function needShowNewTag(forcesId)
        if scene.sceneType == 1 then
            return forcesId ==DataManager.getForcesIdMax() 
        end
        
        if  scene.sceneType == 2 then
            return forcesId ==DataManager.getEliteForcesIdMax() 
        end    
        return false
    end
	
    function CampaignDuplicateUIPanel_ItemCallback(item,x,y)
	
		if needShowNewTag(item.data.forcesId) then
			item.new_icon:setVisible(true)
		else
			item.new_icon:setVisible(false)
		end
		
        --体力是否足够
        if item.data.needPower > DataManager.getUserInfo().power then
            DialogPanel.ShowMsg("体力不足，是否补充体力?", 2, CampaignDuplicateUIPanel_BtnCallBack,"1.userInfoDetail/button_txt_hp.png",nil,"dialog/dialog_PowerTip_Label.png")
            return
        end
       
        --是否达到攻打上限
        if  item.data.timesLimit <=item.data.times then
            Tips("主公，这个副本被打穿啦！")
            return
        end
        
        --是否装备背包已满
        if DataManager.isReachEquipBagLimit() then
			require("BagIsFullPanel")
			local tmpBagIsFull = BagIsFullPanel:New()
			local tmppanel = tmpBagIsFull:Create(nil,"CampaignDuplicateUIPanel")
			tmpBagIsFull:Show()
			self.panel.layer:addChild(tmppanel.layer)	
            return
        end

        --是否武将背包已满
        if DataManager.isReachHeroBagLimit() then
			require("BagIsFullPanel")
			local tmpBagIsFull = BagIsFullPanel:New()
			local tmppanel = tmpBagIsFull:Create("hero","CampaignDuplicateUIPanel")
			tmpBagIsFull:Show()
			self.panel.layer:addChild(tmppanel.layer)	
            return
        end
    
		--跳转到换阵页
        LayerManager.jump("CampaignDuplicateUIPanel","ChangeBattleArrayPanel",{forcesId=item.data.forcesId,isPk=false})
        
    end
    
    --返回
    function CampaignDuplicateUIPanel_Back()
        BtnSoundEffect()
        if scene.sceneType == 1 then
            LayerManager.back("CampaignDuplicateUIPanel","CampaignUIPanel")
        elseif scene.sceneType == 2 then
            LayerManager.back("CampaignDuplicateUIPanel","CampaignEliteUIPanel")
        elseif  scene.sceneType == 3 then
            LayerManager.back("CampaignDuplicateUIPanel","CampaignActivityUIPanel")
        else
            Tips("主公，这个副本被打穿啦！")
        end
    end
    
    self.panel:InitListView(data or {},idx,nil,CampaignDuplicateUIPanel_ItemCallback)
    
    self.panel.back_btn_btn.item:registerScriptTapHandler(function() CampaignDuplicateUIPanel_Back() end)
    
    local scene = DataManager.getSceneById(sceneId)
    local title = scene and scene.sceneName or ""
    self.panel.title_txt:setString(title)

    local touch_pos
    local mv_limit = 10
	local function ontouch(e,x,y)
        return true
    end
	
    self.panel.layer:registerScriptTouchHandler(ontouch)
    self.panel.layer:setTouchEnabled(true)

    return self.panel
end

--补满体力
function CampaignDuplicateUIPanel:BuyFullPower()	
	cclog("BuyFullPower")
	   --体力恢复对话框回调
    UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"BuyFullPower")
    
	self:showWaiting()
	NetReq.User_resumePower()
end

--退出
function CampaignDuplicateUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CampaignDuplicateUIPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CampaignDuplicateUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function CampaignDuplicateUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignDuplicateUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end


