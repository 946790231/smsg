--出征怪物部队
--looming
 require("SweepTipUIPanel")
CampaignGodUIPanel = {
panel = nil,
scene = nil,
sweep_info = {},
}
 
 function CampaignGodUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
 
function CampaignGodUIPanel:Create(para)
    local p_name = "CampaignGodUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local isOpenNewForce = para.isOpenNewForce
    local isGodMonster = para.isGodMonster or false
    local uhid = para.uhid
    sceneId = para.sceneId
    local scene = DataManager.getSceneById(sceneId)
    local data = DataManager.getOpenedForcesList(sceneId) or {}
    DataManager.saveBattleUhid(uhid)
    --战斗回调
    function CampaignGodUIPanel_fightRq(msgObj,fightResult)
        self:hideWaiting()
        if msgObj.rc == 1000 then
            LayerManager.jump("ChangeBattleArrayPanel","FightPanel",{fightResult=fightResult})
        elseif msgObj.rc == 2001 then
            Tips("攻打目标不存在")
        elseif msgObj.rc == 2003 then
            Tips("体力不足")
        elseif msgObj.rc == 2004 then
            Tips("挑战次数已满")
        elseif msgObj.rc == 2005 then
            Tips("装备背包已满")
        end
    end

    for i=1,#data do
        data[i].attackTimesLimit = data[i].times.."/"..data[i].timesLimit
        data[i].powerConsume=" -"..data[i].needPower
    end

    local idx = {
        item_campaign_name = "forcesName",
        item_attack_times_limit = "attackTimesLimit",
        item_power_consume = "powerConsume",
    }

    self.panel.button_duanzhao:setVisible(isGodMonster)
    self.panel.button_duanzhao_btn.item:setVisible(isGodMonster)
    
	--网络回调
    function CampaignGodUIPanel_resumePowerCallback(msgObj)
        local rc = msgObj.rc
        self:hideWaiting()
        if rc == 1000 then
            Tips("主公，您的体力恢复满了！")
        elseif rc == 2002 then
        	Tips("元宝不够啦，请充值！")
        elseif rc == 2003 then
            Tips("体力已经是满的咯！")
        elseif rc == 2004 then
            Tips("主公，够买体力次数已达上限！！")
        end
    end

	--体力恢复对话框回调
    function HpRecover(buttonOrder)
    	if buttonOrder==1 then --确定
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
	function CampaignGodUIPanel_BtnCallBack(i)
		if i ==1 then
			--确定
			HpRecoverPop()
		elseif i == 2 then
		--取消
		end
	end

    --开始扫荡回调
    function CampaignGodUIPanel_sweepCallback(msgObj)
        self:hideWaiting()
        --开始扫荡按钮被点击
        local rc = msgObj.rc
        if rc==1000 then
            DataManager.saveSweepData(msgObj.dt)
            DataManager.saveSweepStatus(0)
            --添加打怪次数
            DataManager.increaseFightTimes(msgObj.dt.fid,msgObj.dt.ts)

            LayerManager.jump("CampaignUIPanel","SweepInfoUIPanel",{forcesId=msgObj.dt.fid,times=msgObj.dt.ts,sceneId=sceneId})
        elseif rc == 2001 then
            Tips("该部队没有正常通过，无法扫荡")
        elseif rc == 2002 then
            LayerManager.jump("CampaignUIPanel","SweepInfoUIPanel",{forcesId=msgObj.dt.fid,times=msgObj.dt.ts,sceneId=sceneId})
        elseif rc == 2003 then
            DialogPanel.ShowMsg("体力不足，是否补充体力?", 2, CampaignGodUIPanel_BtnCallBack,"1.userInfoDetail/button_txt_hp.png",nil,"dialog/dialog_PowerTip_Label.png")
        elseif rc == 2004 then
            Tips("攻打次数超出上限！")  
        elseif rc == 2101 then
            --武将背包已满
            require("BagIsFullPanel")
            local tmpBagIsFull = BagIsFullPanel:New()
            local tmppanel = tmpBagIsFull:Create("hero","CampaignGodUIPanel")
            tmpBagIsFull:Show()
            self.panel.layer:addChild(tmppanel.layer)  
        elseif rc == 2102 then
            --装备背包已满
            require("BagIsFullPanel")
            local tmpBagIsFull = BagIsFullPanel:New()
            local tmppanel = tmpBagIsFull:Create(nil,"CampaignGodUIPanel")
            tmpBagIsFull:Show()
            self.panel.layer:addChild(tmppanel.layer)   
        end        
    end

    --确定进行扫荡
    function Sweep_BtnCallBack(item,forcesId)
		local currentPower = DataManager.getUserInfo().power    --获取当前体力值
		local needPower = item.data.needPower
		local monsterLimitTimnes = DataManager.getForcesFightTimesById(item.data.forcesId)         --怪物副本已经攻打次数
        local times = item.data.timesLimit - monsterLimitTimnes    --怪物副本剩余的攻打次数
		if times > 10 then  --扫荡最多为10次
            times = 10
		end
        self:showWaiting()
        NetReq.Scene_sweep(forcesId,math.floor(CalSweepTimes(item)))
    end

    --扫荡按钮被点击
    function Sweep_btn_click(item,forcesId)

        local ts = math.floor(CalSweepTimes(item))       --还可以进行扫荡的次数
        if ts == -1 then
            --武将背包已满
            require("BagIsFullPanel")
            local tmpBagIsFull = BagIsFullPanel:New()
            local tmppanel = tmpBagIsFull:Create("hero","CampaignGodUIPanel")
            self.panel.layer:addChild(tmppanel.layer)   
            -- tmpBagIsFull:Show()
        elseif ts == -2 then
            --装备背包已满
            require("BagIsFullPanel")
            local tmpBagIsFull = BagIsFullPanel:New()
            local tmppanel = tmpBagIsFull:Create(nil,"CampaignGodUIPanel")
            self.panel.layer:addChild(tmppanel.layer)   
            -- tmpBagIsFull:Show()
        elseif ts == -3  then
            --体力不足
            DialogPanel.ShowMsg("体力不足，是否补充体力?", 2, CampaignGodUIPanel_BtnCallBack,"1.userInfoDetail/button_txt_hp.png",nil,"dialog/dialog_PowerTip_Label.png")
        elseif ts == -4 then
            Tips("主公，这个副本被打穿啦！")
        else
            rf = SweepTipUIPanel:New()
            sweep_btn_click_para={sweepCall=function ()  Sweep_BtnCallBack(item,forcesId) end}
            local tempPanel=rf:Create(sweep_btn_click_para,math.floor(CalSweepTimes(item)),forcesId)
            self.panel.layer:addChild(tempPanel.layer)
            rf:Show()
        end
    end

    --计算扫荡次数
    function CalSweepTimes(item)
        local currentPower = DataManager.getUserInfo().power    --获取当前体力值
        local needPower = item.data.needPower                   --所需的体力数
        local monsterLimitTimnes = DataManager.getForcesFightTimesById(item.data.forcesId)         --怪物副本已经攻打次数
        local times = item.data.timesLimit - monsterLimitTimnes    --怪物副本剩余的攻打次数
        if times > 10 then  --扫荡最多为10次
            times = 10
        elseif times < 0 or times == 0 then
            return -4;  --表示不能在继续攻打了
        end
        if DataManager.isReachHeroBagLimit() then
            return -1   --表示武将背包已满
        elseif DataManager.isReachEquipBagLimit() then       
            return -2   --表示装备背包已满
        else
            if (currentPower/needPower) >= 1 then
                if (currentPower/needPower)>times then
                    return times
                else
                    return (currentPower/needPower)
                end
            else
                return -3   --体力值不够
            end
        end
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
        
        item.go_sweep:setVisible(false)

        -- 注册扫荡事件 判断是否大于15级
        if  DataManager.getUserLevel()>=Config.sweep_min_level then
            if (DataManager.getForcesIdMax() == data.forcesId ) and data.times == 0 then
            else
                if isGodMonster == false then
                    item.go_sweep:setVisible(true)
                end
            end
        end
        
        --显示new标记
        -- if isGodMonster == false then
            if (DataManager.getForcesIdMax() == data.forcesId) and data.times == 0 then
                item.icon_new:setVisible(true)
            else
                item.icon_new:setVisible(false)
            end
        -- end

	end	

    function CampaignGodUIPanel_ItemCallback(item,x,y)



        --不在scrollview的范围内直接返回
        -- if x > 320 and x < 420 then
        --      -- 注册扫荡事件 判断是否大于15级
        --     if  DataManager.getUserLevel()>=Config.sweep_min_level 
        --         and not DataManager.isInEliteCampaignScene(item.data.forcesId)
        --         then
        --         if DataManager.getForcesIdMax() == item.data.forcesId  and item.data.times == 0 then
        --         else
        --             Sweep_btn_click(item,item.data.forcesId)
        --             return
        --         end
        --     end
        -- end

        --检测x,y 不用触摸超过扫荡按钮
        --体力是否足够
        local function CampaignGodUIPanel_ItemNormalJump()
            if item.data.needPower > DataManager.getUserInfo().power then
                DialogPanel.ShowMsg("体力不足，是否补充体力?", 2, CampaignGodUIPanel_BtnCallBack,"1.userInfoDetail/button_txt_hp.png",nil,"dialog/dialog_PowerTip_Label.png")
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
                local tmppanel = tmpBagIsFull:Create(nil,"CampaignTroopUIPanel")
                tmpBagIsFull:Show()
                self.panel.layer:addChild(tmppanel.layer)   
                return
            end
            --是否武将背包已满
            if DataManager.isReachHeroBagLimit() then
                require("BagIsFullPanel")
                local tmpBagIsFull = BagIsFullPanel:New()
                local tmppanel = tmpBagIsFull:Create("hero","CampaignTroopUIPanel")
                tmpBagIsFull:Show()
                self.panel.layer:addChild(tmppanel.layer)   
                return
            end

            local function showTips()
                local data = {}
                data.uhid = uhid
                data.fid = item.data.forcesId
                self:showWaiting()
                NetReq.Deify_deifyBattle(data)
            end
            local name = item.data.forcesName
            DialogPanel.ShowMsg("是否确定攻打"..name.."？", 1, showTips,"dialog/rightNow_txt.png",nil,"dialog/fiaghtTips_title.png")
            -- LayerManager.jump("CampaignUIPanel","ChangeBattleArrayPanel",{forcesId=item.data.forcesId,isPk=false})
        end
        if isClickSprite(item.campaign_item_bg,x,y) then
            CampaignGodUIPanel_ItemNormalJump()    
        end 
    end
    
    self.panel:InitListView(data or {},idx,OnItemShowCallback,CampaignGodUIPanel_ItemCallback)
    if isGodMonster == true then --修改下位置
        self.panel.scroll_view:setPosition(ccp(59,110))
    end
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
    
    self.panel.button_duanzhao_btn.item:registerScriptTapHandler(function() 
        local hero = DataManager.getHeroById(uhid)
        local equipmentInfo = DataManager.getEquipmentByTypeAndHero(1,hero)
        if not equipmentInfo then Tips("武将需要穿戴武器才可以进行锻造") return end
        local define = StaticDataManager.getSystemDeifyDefineInfoByHeroId(hero.heroId)
        if not define then cclog("button_duanzhao has a nil value(define)") return end
        LayerManager.jump("CampaignEliteUIPanel","ArtifactForgingUIPanel",{uhid = uhid,urrentMapIdToShow = 7,godSceneId=define.forcesId})  
        end)
    return self.panel
end

function CampaignGodUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignGodUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function CampaignGodUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CampaignGodUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CampaignGodUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)
        --屏蔽触摸事件
    	self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end)
	end
end


