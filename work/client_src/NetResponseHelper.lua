--网络响应处理包装
--looming

require("DataManager")
require("VirtualServer")
require("FightPer")
require("DialogPanel")

 local Callback = {}

local function saveAllUserData(dt)
	if dt then
		--用户信息
		DataManager.saveUserInfo(dt.uinfo)
		
		--武将列表
		DataManager.saveHeroList(dt.hls)
		
		--装备列表
		DataManager.saveEquipmentList(dt.eqs)
		
		--材料列表
		DataManager.saveToolList(dt.tls)
		
		--当前开放的关卡最大部队id
		DataManager.saveForcesIdMax(dt.fid)
		
		--当前抽奖消耗幸运珠数量
		DataManager.setDrawReduceTool(dt.drt)
        
		--当前开放的关卡最大部队id，是否已被打赢过
		DataManager.saveForcesIdMaxSucc(dt.adf==1)
        
		--当前开放的精英关卡最大部队id
		DataManager.saveEliteForcesIdMax(dt.efid)
        
		--当前开放的精英关卡最大部队id，是否已被打赢过
		DataManager.saveEliteForcesIdMaxSucc(dt.eadf==1)
		
		--任务列表
		DataManager.saveTaskData(dt.tks)
        
        --金币充值套餐
		
        DataManager.saveGoldSetList(dt.gss)
		
		--系统时间戳，长整形
		DataManager.saveServerSystemTimeAtStart(dt.st)
        
        --用户配置信息
        DataManager.saveUserConfig(dt.uc)

        --公告URL
        DataManager.saveNoteUrl(dt.nurl)
        
        --兑奖奖品列表
        DataManager.saveAwardList(dt.awd)
        
        --活动配置
		DataManager.saveActivityConfigs(dt.ac)
		
		--活动配置
		DataManager.saveSystemActivityList(dt.acl)

        --下次购买体力需要的元宝
		DataManager.saveNextBuyPowerCostMoney(dt.nbpc)
		
		--酒馆数据
		DataManager.saveTavernData(dt.tis)
		
		--活动数据 activityList
		DataManager.saveActivityList(dt.acs)
		
		--吃包子时间段数据 recivePowerList
		DataManager.saveRecivePowerList(dt.rpl)
		
		--签到数据 checkInInfo
		DataManager.saveCheckInInfo(dt.ciif)
		
		--奖励对象数据 checkInDropList
		DataManager.saveCheckInDropList(dt.cidr)

        DataManager.saveSweepData(dt.swp)
		--争霸信息对象 pkInfo
		DataManager.saveUserPkInfo(dt.pkif)
		--重置副本次数
		DataManager.saveResetForcesTimes(dt.rsft)
		--首充礼包状态
		DataManager.saveVipFirstChargeData(dt.fps)
		--保存在线礼包的奖励信息
		DataManager.saveOnlineAwardInfo(dt.olgb)
		--武将技能列表
		DataManager.saveHeroSkillLists(dt.hskls)
		--百人斩配置
		DataManager.savePvpArenaConfig(dt.arc)
        --系统配置
        DataManager.saveSystemConfig(dt.scfg)
		
		DataManager.saveUserGuideKey(dt.rgs)
		--是否有打折信息
		DataManager.saveUserToolDiscounts(dt.dis)
		
		--是否有新邮件 
		if dt.emst==1 then DataManager.setNewEmail(true) end
		--背包最大容量
		DataManager.saveMaxBagNum(dt.scfg.hbmx)

		--30天登陆奖励信息
		DataManager.savaGetUserLoginRewardInfo(dt.gulri)

		--7天登陆奖励状态
		DataManager.savaLoginRewardInfo(dt.lri)

		--时限礼包状态
		DataManager.saveLimOnlineReward(dt.lor)

		--保存战斗活动对象
		DataManager.saveBattleStartBOList(dt.bsb)

		--保存最高充值奖励信息
		DataManager.saveMaxPayment(dt.mxp)

		-- 保存是否购买30天月卡信息
		DataManager.saveMonthlyCard(dt.mc)
		-- 保存武魂列表
		if dt.sls then DataManager.saveHeroSoulList(dt.sls) end
	end
end

--登录后第一次推送数据包
function Callback.User_pushUserData(msgObj)
	NetHttpReq.sendDot(10)
    saveAllUserData(msgObj.dt)
	--Main_CreateUserName()
	Main_LoadingFinish()
end

--午夜12点推送数据包
function Callback.User_pushMidnightData(msgObj)
	if msgObj.dt then
		--用户信息
		DataManager.saveUserInfo(msgObj.dt.uinfo)
		if msgObj.dt.sls then DataManager.saveHeroSoulList(msgObj.dt.sls) end
		if msgObj.dt.fs then
			--普通场景怪物部队已攻打次数列表
			DataManager.saveForcesList(msgObj.dt.fs)
		end
		if msgObj.dt.pkif then
			--争霸信息对象 pkInfo
			DataManager.saveUserPkInfo(msgObj.dt.pkif)
			require('PkUIPanel') 
			if PkUIPanel_refreshTopUserInfoList and LayerManager.IsLayerActive("PkUIPanel") then
				PkUIPanel_refreshTopUserInfoList()
			end
		end
		
		if msgObj.dt.cidr then
			--奖励对象数据 checkInDropList
			DataManager.saveCheckInDropList(msgObj.dt.cidr)
		end
		
		if msgObj.dt.ciif then
			--签到数据 checkInInfo
			DataManager.saveCheckInInfo(msgObj.dt.ciif)
			require('EventsUIPanel') 
			if RegistrateUIPanel_freshList and LayerManager.IsLayerActive("EventsUIPanel") then
				RegistrateUIPanel_freshList()
			end
		end
		
		--重置副本次数
		if msgObj.dt.rsft then
			DataManager.saveResetForcesTimes(msgObj.dt.rsft)
		end
		
		--百人斩配置
		if msgObj.dt.arc then
			DataManager.savePvpArenaConfig(msgObj.dt.arc)
		end

		if msgObj.dt.lor then
			DataManager.saveLimOnlineReward(msgObj.dt.lor)
			if HomePanel_refresh_limited_box and LayerManager.IsLayerActive("HomePanel")  then--如果UI存在则更新UI
				HomePanel_refresh_limited_box()
			end
		end

		if msgObj.dt.bsb then
			Main_freshMenuData()
		end
	end
end

--吃包子信息对象接口
function Callback.Activity_getReciveInfoRq(msgObj)
	require('AddStrengthUIPanel')  
	AddStrengthUIPanel_freshReciveInfo(msgObj)
end


  -- dt: {
  --   dr: {
  --    hls:[...],
  --    ts:[...],
  --    eqs:[...],
  --    }
  -- 
 -- 收取
 function Callback.Activity_receiveGiftBagRq(msgObj)
    if msgObj.rc == 1000 then
		local dropList = msgObj.dt and msgObj.dt.dr
		
		if dropList then
			local heroList = dropList.hls --掉落武将列表
			local equipList = dropList.eqs--掉落装备列表
			local toolList = dropList.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
    end 
   
    require("GiftUIPanel")
    require("ActivatingCodeUIPanel")
    if LayerManager.IsLayerActive("EventsUIPanel") and GiftUIPanel_receiveGiftBagRq then
    	GiftUIPanel_receiveGiftBagRq(msgObj)
    end
    
    if LayerManager.IsLayerActive("HelpUIPanel") and ActivatingCodeUIPanel_receiveGiftBagRq then
    	ActivatingCodeUIPanel_receiveGiftBagRq(msgObj)
    end	
end
function Callback.Activity_receiveFirstPayGiftBagRq(msgObj)
  
  if msgObj.rc == 1000 then
		local dropList = msgObj.dt.dr
		if dropList then
			local heroList = dropList.hls --掉落武将列表
			local equipList = dropList.eqs--掉落装备列表
			local toolList = dropList.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
		DataManager.saveVipFirstChargeData(2)
    end 
    require('StoreUIPanel')
    if StoreUIPanel_receiveFirstPayGiftBagRq then
    	StoreUIPanel_receiveFirstPayGiftBagRq(msgObj)
    end	
    require('PayAwardUIPanel')
    if PayAwardUIPanel_receiveFirstPayGiftBagRq then
    	PayAwardUIPanel_receiveFirstPayGiftBagRq(msgObj)
    end	
end

--领取礼包状态
function Callback.Activity_getGiftBagStatusRq(msgObj)
	if msgObj.dt then
		DataManager.saveVipData(msgObj.dt)
        if msgObj.dt.tp==1 and Inner_VIPGiftStatusChanged then Inner_VIPGiftStatusChanged() end
	end
	if msgObj.dt and msgObj.dt.tp == 2 and LayerManager.IsLayerActive("StoreUIPanel") and StoreUIPanel_getGiftBagStatusRq then
		require('StoreUIPanel')  
		StoreUIPanel_getGiftBagStatusRq(msgObj)
	end
end

--领取体力接口
function Callback.Activity_recivePowerRq(msgObj)
	require('AddStrengthUIPanel')  
	AddStrengthUIPanel_freshPower(msgObj)
end

-- 请求武将兑换返回
function Callback.Activity_getHeroExchangeListRq(msgObj)
   require('IndentureUIPanel')
   --转换格式
   --保存数据  注意12点 更新
    DataManager.saveHeroExchangeList(msgObj.dt.hels)
	if IndentureUIPanel_heroExchangeListRq then
		IndentureUIPanel_heroExchangeListRq(msgObj)
	end	
end
-- 元宝刷新武将返回
function Callback.Activity_refreshHeroListRq(msgObj)
   require('IndentureUIPanel')
    DataManager.saveHeroExchangeList(msgObj.dt.hels)
    IndentureUIPanel_refreshHeroListRq(msgObj)
end


--兑换武将回调
function Callback.Activity_heroExchangeRq(msgObj)
   require('IndentureUIPanel')
   local rc=msgObj.rc
   if rc~=2001 then 
     DataManager.insertHero(msgObj.dt.hero)
   end

   -- 保存 获取的武将

   IndentureUIPanel_exchangeHeroRq(msgObj)
end



--签到接口
function Callback.Activity_checkInRq(msgObj)
	local dropList = msgObj.dt and msgObj.dt.dr
	if dropList then
		local heroList = dropList.hls --掉落武将列表
		local equipList = dropList.eqs--掉落装备列表
		local toolList = dropList.tls--掉落材料列表
		
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	require('RegistrateUIPanel') 
	RegistrateUIPanel_NetfreshList(msgObj)
end

--点赞奖励
function Callback.Activity_commentRq(msgObj)
    -- donothings
end

--武将进阶
function Callback.Hero_upgradeRq(msgObj)
    --进阶成功
    if msgObj.rc == 1000 then
        local dt = msgObj.dt
        if dt then
            if dt.uhids then
        		for i=1, #dt.uhids do				
        			DataManager.RemoveHeroById(dt.uhids[i])
        		end
            end
            DataManager.UpdateHeroInfo(dt.hero)
        end
	end
    
    --非100%进阶，概率性失败。材料卡将失去
    if msgObj.rc == 2005 then
        local dt = msgObj.dt
        if dt then
            if dt.uhids then
        		for i=1, #dt.uhids do				
        			DataManager.RemoveHeroById(dt.uhids[i])
        		end
            end
        end
	end
       
	if LayerManager.IsLayerActive("HeroUpgradePerviewPanel")then
		HeroUpgradePerviewPanel_UpgradeCallBack(msgObj.rc)
	end	
end

--武将进阶预览
function Callback.Hero_UpgradePreRq(msgObj)
	if LayerManager.IsLayerActive("HeroUpgradePerviewPanel") then
		HeroUpgradePerviewPanel_UpgradePreCallBack(DataTranslater.tranHero(msgObj.dt.hero))
	else
		cclog("HeroUpgradePerviewPanel not active")
	end		
end

--吞噬武将
function Callback.Hero_devourRq(msgObj)
    if msgObj.rc == 1000 and StarterGuide then StarterGuide.refresh() end
    if msgObj.rc == 1000 or msgObj.rc == 1001 then
        local dt = msgObj.dt
        
		--升级成功		
		if dt.hero then
			DataManager.UpdateHeroInfo(dt.hero)
		end 
		
		--删除被吞噬的武将列表
		if dt.uhids then
			for i=1, #dt.uhids do				
				DataManager.RemoveHeroById(dt.uhids[i])
			end
		end	
    end

	if LayerManager.IsLayerActive("HeroUpdatePerviewUIPanel") then
		HeroUpdatePerviewUIPanel_updateCallBack(msgObj.rc, msgObj.dt)	
	end	
	
end

--吞噬预览武将
function Callback.Hero_devourPreRq(msgObj)
	--更新ui（如有需要）  
	if LayerManager.IsLayerActive("HeroUpdatePerviewUIPanel")then
        local hero = msgObj.dt and msgObj.dt.hero and DataTranslater.tranHero(msgObj.dt.hero)
        local silver = msgObj.dt and msgObj.dt.co
		HeroUpdatePerviewUIPanel_updatePreCallBack(msgObj.rc, hero, silver)	
	end	
	
end

--出售武将
function Callback.Hero_sellHerosRq(msgObj)
	-- --更新ui（如有需要）  
	if LayerManager.IsLayerActive("HeroSellPanel")then
		HeroSellPanel_sellCallBack(msgObj.rc, msgObj.dt)	
	end	
end


--兑换武将碎片
function Callback.Hero_exchangeShardRq(msgObj)
	if LayerManager.IsLayerActive("ExchangeHeroFragmentsUIPanel")then
		ExchangeHeroFragmentsUIPanel_ExchangeHeroFragmentsRq(msgObj.rc, msgObj.dt)	
	end	
end

--换阵
function Callback.Embattle_changeRq(msgObj)
    if msgObj.rc == 1000 and StarterGuide then StarterGuide.refresh() end
	--检验并保存数据
	if msgObj.dt and msgObj.dt.hl then
		for i=1, #msgObj.dt.hl do
			DataManager.UpdateHeroInfo(msgObj.dt.hl[i])
		end	
        --更新装备
        if msgObj.dt.ueids then
            -- DataManager.dressDownEquipmentByIdList(msgObj.dt.ueids)	
			--穿上装备
			DataManager.UpdateHeroInfoAndEquipment(msgObj.dt.ueids)
        end
        if msgObj.dt.usids then
            for j=1,#msgObj.dt.usids do
                local info = DataManager.getHeroSoulById(msgObj.dt.usids[j].usid)
                if info then
                    info.userHeroId = msgObj.dt.usids[j].uhid or ""
                    if not info.userHeroId or info.userHeroId == "" then
                        DataManager.unloadHeroSoul(msgObj.dt.usids[j].usid)
                    else
                        DataManager.dressHeroSoul(info)
                    end
                end
            end
        end
	end
	-- --更新ui（如有需要）  
	if LayerManager.IsLayerActive("ReplaceHeroUIPanel")then
		ReplaceHeroUIPanel_upgradeCallBack(msgObj.rc)	
	elseif LayerManager.IsLayerActive("HomePanel") and BattleHeroInfoUIPanel_upgradeCallBack then
		BattleHeroInfoUIPanel_upgradeCallBack(msgObj.rc)	
	end	
	
	--武器更换不符合武将职业提示
	if msgObj.dt.st==1 then
		Tips("武将武器不匹配，自动放入背包")
	end
end

function Callback.User_loginRq(msgObj)
	--TODO 仅处理登录失败的情况
	if msgObj.rc == 2001 then
		local para = {}
		para.id = 1
		cclog("Main_CreateUserGuide")
		Main_CreateUserGuide(para)
		NetHttpReq.sendDot(10)
    elseif msgObj.rc == 3000 then
        NetEventHandler.onErrorMsg("登录失败,rc=3000")
    elseif msgObj.rc == 2002 then
    	NetEventHandler.onErrorMsg("用户已被封号")
	end
end

function Callback.User_reLoginRq(msgObj)
    --隐藏等待提示
    WaitingUIPanel_Hide()
    local rc = msgObj.rc
    local usedFallback = false
    if WaitingUIPanel_OnRecoverReply then
        usedFallback = WaitingUIPanel_OnRecoverReply(rc)
    end
	if rc == 2001 then
		Main_CreateUserName()
    elseif rc == 3000 then
        cclog("User.reLogin failed rc=3000")
        if WaitingUIPanel_RestoreUI then
            WaitingUIPanel_RestoreUI("relogin-rc3000")
        end
        DialogPanel.ShowMsg("同步进度失败，请点击确定重试", 1, function()
            if WaitingUIPanel_RequestResync then
                WaitingUIPanel_RequestResync()
            end
        end)
    elseif rc == 1000 then
        --重连成功，刷新用户数据
        local ok, err = pcall(saveAllUserData, msgObj.dt)
        if not ok then
            cclog("User.reLogin saveAllUserData error: "..tostring(err))
        end
        if usedFallback then
            --本地兜底已重建过页面，这里只刷新顶部资源栏，避免连续重建页面
            if Main_freshUserInfo then
                pcall(Main_freshUserInfo)
            end
        elseif WaitingUIPanel_RestoreUI then
            WaitingUIPanel_RestoreUI("relogin-ok")
        else
            LayerManager.refreshCurrentPanel(true)
        end
	end
end

--获取装备列表
function Callback.Equipment_loadEquipmentsRq(msgObj)
	--检验并保存数据
	DataManager.saveEquipmentList(msgObj.dt.eql)
end

--出售装备列表
function Callback.Equipment_sellRq(msgObj)
	--检验并保存数据
	if msgObj.rc == 1000 then
		--出售成功	
		if msgObj.dt then
			DataManager.removeEquipmentSellListAfterSell(msgObj.dt)
		end
	end
	if LayerManager.IsLayerActive("EquimentSellPanel") then
		--更新ui（如有需要）  
		require('EquimentSellPanel')   
		EquimentSellPanel_freshList_on_received_net_response(msgObj.rc)	
	end
end

--强化装备
function Callback.Equipment_upgradeRq(msgObj)
    if msgObj.rc == 1000 and StarterGuide then StarterGuide.refresh() end
	--保存装备及武将信息
    DataManager.UpdateEquipmentAndHeroInfoAfterUpgrade(msgObj.dt)
    
    --更新预览信息
	if LayerManager.IsLayerActive("EquimentUpdatePreUIPanel") then
		--更新ui（如有需要）  
		require('EquimentUpdatePreUIPanel')   
		EquimentUpdatePreUIPanel_freshUpdate(msgObj.rc,DataTranslater.tranEquipmentPreInfoAfterUpdate(msgObj.dt))	
	end
end

--强化装备预览
function Callback.Equipment_upgradePreRq(msgObj)
	if LayerManager.IsLayerActive("EquimentUpdatePreUIPanel") then 
		require('EquimentUpdatePreUIPanel')   
		EquimentUpdatePreUIPanel_freshPre(DataTranslater.tranEquipmentPreInfo(msgObj.dt))
    else
        cclog("EquimentUpdatePreUIPanel is not active")	
	end
end


--装备进阶
function Callback.Equipment_mergeRq(msgObj)
	--保存装备及武将信息
    DataManager.UpdateEquipmentAndHeroInfoAfterUpgrade(msgObj.dt)
    
    --更新预览信息
	if LayerManager.IsLayerActive("EquimentUpgradePreUIPanel") then
		--更新ui（如有需要）  
		require('EquimentUpgradePreUIPanel')   
		if msgObj.dt then
			EquimentUpgradePreUIPanel_freshUpgrade(msgObj.rc,DataTranslater.tranEquipmentPreInfoAfterUpgrade(msgObj.dt),msgObj.dt.st,msgObj.dt.tp == 1)	
		end
	end
end


--进阶装备预览
function Callback.Equipment_mergePreRq(msgObj)
	if LayerManager.IsLayerActive("EquimentUpgradePreUIPanel") then 
		require('EquimentUpgradePreUIPanel')   
		if msgObj.dt then
			EquimentUpgradePreUIPanel_freshPre(DataTranslater.tranEquipmentUpgradePreInfo(msgObj.dt),msgObj.dt.ng,msgObj.dt.st)
		end
    else
        cclog("EquimentUpgradePreUIPanel is not active")	
	end
end

function Callback.Equipment_autoUpgradeRq(msgObj)
	if msgObj.rc == 1000 and StarterGuide then StarterGuide.refresh() end
	if msgObj.rc == 1000 then
		--保存装备及武将信息
		local equ_hero = {hero = msgObj.dt.hero , eq = msgObj.dt.eq}--组合一个装备对象本地更新
	    DataManager.UpdateEquipmentAndHeroInfoAfterUpgrade(msgObj.dt)
	end

     --回调方法
	if LayerManager.IsLayerActive("EquimentUpdatePreUIPanel") then
		require('EquimentUpdatePreUIPanel')   
		EquimentUpdatePreUIPanel_freshAutoUpdate(msgObj.rc,DataTranslater.tranEquipmentPreInfoAfterUpdate(msgObj.dt),msgObj.dt.al,msgObj.dt.rt)
	end
	
end

--穿戴装备
function Callback.Equipment_dressRq(msgObj)
	--检验并保存数据	
	if msgObj.rc == 1000 then
	--穿戴成功		
		--已穿戴的不更新
		if not (msgObj.dt.ueid == msgObj.dt.uueid) then
			DataManager.UpdateEquipmentInfoAfterDress(msgObj.dt)
		end	
	end
	
	if LayerManager.IsLayerActive("ReplaceWeaponUIPanel") then
		--更新ui（如有需要）  	
		ReplaceWeaponUIPanel_netCallBack(msgObj.rc,msgObj.dt)
	end

end

--抽奖
function Callback.Tavern_drawRq(msgObj)
	if msgObj.rc == 1000 then
		--抽奖成功	
		if msgObj.dt.hs then
			DataManager.insertHerosWithoutTranslate(msgObj.dt.hs)
		end
		if msgObj.dt.ti then
		cclog("msgObj.dt.ti"..msgObj.dt.ti.cd)
			DataManager.updateTavernDrawData(msgObj.dt.ti)
		end
	end
	
	
	--更新ui（如有需要）  
	require('Inner_TavernUIPanel')   
	Inner_TavernUIPanel_freshList(msgObj.rc,msgObj.dt)	
end

--购买银币
function Callback.User_buyCopperRq(msgObj)
	--检验并保存数据
	if msgObj.rc == 1000 then
		--购买成功	
		--更新银币数据
		DataManager.saveBgCopperInfo(msgObj.dt)
	end

	--更新ui（如有需要）  
	require('Inner_BussinessUIPanel')   
	Inner_BussinessUIPanel_freshCopper(msgObj.rc,msgObj.dt)	
end

--购买背包 1 武将 2 装备
function Callback.User_buyBagRq(msgObj)
	--检验并保存数据
	if msgObj.rc == 1000 then
		--购买成功	
		--更新背包数据
        local addNum = msgObj.dt.num or 0
		if msgObj.dt.ty == 1 then
			DataManager.saveHeroBagLimit(DataManager.getHeroBagLimit()+ addNum)	
		elseif msgObj.dt.tp == 2 then
			DataManager.saveEquipBagLimit(DataManager.getEquipBagLimit()+addNum)
		end
	end
	require('Inner_BussinessUIPanel')   
	if msgObj.dt.tp == 1 then
		Inner_BussinessUIPanel_freshHeroBag(msgObj.rc,msgObj.dt)	
	elseif msgObj.dt.tp == 2 then
		Inner_BussinessUIPanel_freshEquBag(msgObj.rc,msgObj.dt)
	end
end

--购买VIP
function Callback.User_buyVipRq(msgObj)
	--检验并保存数据
	if msgObj.rc == 1000 then
		--购买成功	
		--更新ep时间
		DataManager.saveVipExpire(msgObj.dt.ep)
		DataManager.saveVipLevel(msgObj.dt.lv)
	end
	
	--更新ui（如有需要）  
	require('Inner_VIPUIPanel')   
	Inner_VIPUIPanel_freshList(msgObj.rc)
end

--获取推送酒馆数据
function Callback.Tavern_updateList(msgObj)
	--检验并保存数据
	DataManager.updateTavernData(msgObj.dt.tif)
end

--VIP礼包领取接口回调
function Callback.Activity_receiveVipGiftBagRq(msgObj)
	--检验并保存数据
	if msgObj.rc == 1000 then
		local dropList = msgObj.dt and msgObj.dt.dr
		if dropList then
			local heroList = dropList.hls --掉落武将列表
			local equipList = dropList.eqs--掉落装备列表
			local toolList = dropList.tls--掉落材料列表
			
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
	end
	if msgObj.rc == 1000 or msgObj.rc == 2002 then DataManager.refreshVipData(1) end
	require('Inner_VIPUIPanel')   
	Inner_VIPUIPanel_freshList(msgObj)
end

--领取任务
function Callback.Task_receiveRq(msgObj)
    if msgObj.rc == 1000 and StarterGuide then StarterGuide.refresh() end
	local task = DataManager.getTaskById(msgObj.dt.tid)--拿到本地列表数据
	if msgObj.rc == 1000 and msgObj.dt then
	    --领取任务成功
	    if msgObj.dt.tt ~= 3 or task.type ~= 3 then --类型不是3的就删除掉
	    	DataManager.removeTask(msgObj.dt.tid)
	    else
	    	task.status = 2
	    	DataManager.updateTask(task)--更新本地列表
	    end	
        local heroList = msgObj.dt.hls --获得的武将列表
        local equipList = msgObj.dt.eqs--获得的装备列表
		local toolList = msgObj.dt.tls--获得的材料列表
        
        if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
        if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
        if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
        if LayerManager.IsLayerActive("TaskPanel") and TaskPanel_showRewardFlash then
            TaskPanel_showRewardFlash(msgObj.dt)
        end
    end
    --领取任务成功后刷新任务列表
	--五星评价
    --[[if msgObj.dt.tt ~= 3 then --类型不是3的就是一般任务
	    if LayerManager.IsLayerActive("TaskPanel") then 
		--更新ui（如有需要）  
		require('TaskPanel')   
		TaskPanel_NetfreshList(msgObj.rc)
		end
	else
			--类型为3的任务回调这里
		if LayerManager.IsLayerActive("EventsUIPanel") or LayerManager.IsLayerActive("InvitePartnersUIPanel") then
			require('InvitePartnersUIPanel')
			InvitePartnersUIPanel_netFreshList(msgObj.rc)
		end
	end	
end--]]

    if msgObj.dt.tt == 4 then --类型不是3的就是一般任务  --五星评价
	     		--类型为3的任务回调这里
		if LayerManager.IsLayerActive("EventsUIPanel") and AddFunsUIPanel_netFreshList then
			--require('AddFunsUIPanel')
			AddFunsUIPanel_netFreshList(msgObj.rc)
		end
	elseif msgObj.dt.tt == 3 then 
			--类型为3的任务回调这里
		if LayerManager.IsLayerActive("EventsUIPanel") or LayerManager.IsLayerActive("InvitePartnersUIPanel") then
			require('InvitePartnersUIPanel')
			InvitePartnersUIPanel_netFreshList(msgObj.rc)
		end
	else
       if LayerManager.IsLayerActive("TaskPanel") then 
		--更新ui（如有需要）  
			require('TaskPanel')   
			TaskPanel_NetfreshList(msgObj.rc)
			--SMSG  去掉点赞的入口
			if msgObj.dt.tid == 3002 or msgObj.dt.tid == 3003 or false then
                require("FZanUIPanel")
				local sp = FZanUIPanel:New()
				local panel = sp:Create()
				Main_getCurSence():addChild(panel.layer,100)
			end
		end
    end
end

--处理战斗结果
function Callback.Battle_FightRq(msgObj)
    local fightResult = DataTranslater.tranFightResult(msgObj.dt)
    if msgObj.rc == 1000 then
        --保存战斗结果
        FightPer.saveFightResult(fightResult)
    end
    ChangeBattleArrayPanel_OnFightRqCallback(msgObj.rc,fightResult)
end

--处理战斗跳过结果
function Callback.Battle_passRq(msgObj)
    if msgObj.rc == 1000 then
        DataManager.removeToolListAfterMerge(Constant.tool_id_skip_fight,1)
    end
end




function Callback.User_pushUser(msgObj)
	DataManager.saveUserInfo(msgObj and msgObj.dt and msgObj.dt.uinfo)
    --刷新用户信息
    if LayerManager.IsLayerActive("ChangeBattleArrayPanel") then--如果在换阵界面，则延迟5秒刷新界面，避免战斗结果提前显示在界面上
        local delayToUpdateUI = 5
        Main_freshUserInfo(delayToUpdateUI)
	elseif	LayerManager.IsLayerActive("CampaignEliteUIPanel") and CampaignEliteUIPanel_isEliteTroop() then 				
		--如果在剧情副本界面，则延迟10秒刷新界面，避免战斗结果提前显示在界面上     
		local delayToUpdateUI = 10
        Main_freshUserInfo(delayToUpdateUI)
    else
        Main_freshUserInfo()
        if PayAwardUIPanel_UserStatusCallbackForOrder and LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 5 then
           PayAwardUIPanel_UserStatusCallbackForOrder()
        end
    	if StoreUIPanel_UserStatusCallbackForOrder and LayerManager.IsLayerActive("StoreUIPanel") then
    		StoreUIPanel_UserStatusCallbackForOrder()
    	end
        if Inner_VIPUIPanel_UserStatusCallback and LayerManager.IsLayerActive("Inner_VIPUIPanel") then
    		Inner_VIPUIPanel_UserStatusCallback()
    	end
    	if TheCountryWarFightUIPanel_popReflesh and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
    		TheCountryWarFightUIPanel_popReflesh()
    	end
    end
end

function Callback.Error(msgObj)
    local rc = msgObj.rc
    local defaultMsg = "服务器异常"
    local msgDic = {}
    msgDic[3000] = "服务器异常"
    msgDic[3001] = "非法数据"
    msgDic[3002] = "未登录"
    msgDic[3003] = "已在其它地方登录"
    msgDic[-1000] = "登录失败"
    
   
    if rc == 3003 or rc == 3000 then 
        NetEventHandler.setRepeat(true) --是否重复登陆
    else
        NetEventHandler.onErrorMsg("服务器返回了错误消息：\n"..(msgDic[rc] or defaultMsg) .. " rc="..rc)
    end
end

function Callback.Task_pushTask(msgObj)
	if msgObj and msgObj.dt then
		local tp = msgObj.dt.tp
		local tk = msgObj.dt.tk
		if tp == 0 then --更新
			DataManager.updateTask(DataTranslater.tranTask(tk))
		elseif tp== 1 then --增加
			DataManager.insertTask(DataTranslater.tranTask(tk))
		elseif tp==2 then --删除
			if tk.tt ~= 3 then--类型为3的不进行删除，直接更新状态
				DataManager.removeTask(tk.tid)
			else
				DataManager.updateTask(DataTranslater.tranTask(tk))
			end
		end
		
		if tk.tt ~= 3 then
			if tk.tt == 4 then
				if LayerManager.IsLayerActive("EventsUIPanel") or LayerManager.IsLayerActive("AddFunsUIPanel") then
					require('AddFunsUIPanel')
					AddFunsUIPanel_freshList(msgObj.rc)
				end
			else
			--推送任务成功后刷新任务列表
			if LayerManager.IsLayerActive("TaskPanel") then 
				--更新ui（如有需要）  
				require('TaskPanel')   
				TaskPanel_InsertTaskList(msgObj.rc)	
				end
			end
		else
			if LayerManager.IsLayerActive("EventsUIPanel") or LayerManager.IsLayerActive("InvitePartnersUIPanel") then
				require('InvitePartnersUIPanel')
				InvitePartnersUIPanel_InsertTaskList(msgObj.rc)
			end
		end
	end
	
end

function Callback.Tool_openGiftBoxRq(msgObj)
    WaitingUIPanel_Hide()
    if msgObj.rc == 1000 and StarterGuide then StarterGuide.refresh() end
	if msgObj.rc == 1000 then
		local dropList = msgObj.dt and msgObj.dt.dr
		local remoList = msgObj.dt and msgObj.dt.ldr
		if msgObj.dt and msgObj.dt.tid then
			DataManager.removeToolListAfterMerge(msgObj.dt.tid,1)
		end
		if dropList then
			local heroList = dropList.hls --掉落武将列表
			local equipList = dropList.eqs--掉落装备列表
			local toolList = dropList.tls--掉落材料列表
			
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
		if remoList then
			local tel = remoList
			if tel.hls then--Hero对象列表
				for k,v in pairs(tel.hls)do
					DataManager.RemoveHeroById(v.uhid)
				end
			end
			if tel.eqs then
				for k,v in pairs(tel.eqs)do
					DataManager.RemoveEquipmentById(v.ueid)
				end
			end
			if tel.tls then
				for k,v in pairs(tel.tls)do
					DataManager.removeToolListAfterMerge(v.tid,v.cnt)
				end
			end
		end
    end
	require('EquipmentPanel') 
	EquipmentPanel_freshList_on_received_net_response(msgObj.rc,msgObj)
end


----关卡部队开放
--function Callback.Scene_pushForces(msgObj)
--    if msgObj.dt then
--        --开放的最大普通怪物部队
--        DataManager.saveForcesIdMax(msgObj.dt.fid)
--        DataManager.saveForcesIdMaxSucc(msgObj.dt.adf==1)
--
--        --开放的最大精英怪物部队 
--        DataManager.saveEliteForcesIdMax(msgObj.dt.efid)
--        DataManager.saveEliteForcesIdMaxSucc(msgObj.dt.eadf==1)
--    end
--end

--昵称检测
function Callback.Username_checkRq(msgObj)
	cclog(Json.Encode(msgObj))
	
	CreateUserNamePane_CallBack(msgObj.rc)
end

--创建角色
function Callback.User_createRq(msgObj)
	cclog(Json.Encode(msgObj))
	
	CreateUserHeroPanel_CallBack(msgObj.rc)
end

function Callback.User_resumePowerRq(msgObj)
    WaitingUIPanel_Hide()
    --保存用户信息
    if msgObj.rc == 1000 and msgObj.dt then
        DataManager.saveUserInfo(msgObj.dt.uinfo)
        DataManager.saveNextBuyPowerCostMoney(msgObj.dt.nbpc)
    end
    --更新ui
    if UserInfoDetailPanel_resumePowerCallback then
        cclog("UserInfoDetailPanel_resumePowerCallback")
        UserInfoDetailPanel_resumePowerCallback(msgObj)
    end
    
	--更新ui
    if UserInfoUIPanel_resumePowerCallback then
        cclog("UserInfoPanel_resumePowerCallback")
        UserInfoUIPanel_resumePowerCallback(msgObj)
    end
	
    --更新体力
    if LayerManager.IsLayerActive("TavernPanel") and SpecialGoodDetailUIPanel_resumePowerCallBack then
        SpecialGoodDetailUIPanel_resumePowerCallBack(msgObj.rc)
    end
	
	--更新体力
    if LayerManager.IsLayerActive("CampaignUIPanel") and CampaignTroopUIPanel_resumePowerCallback then
        cclog("CampaignTroopUIPanel_resumePowerCallback")
        CampaignTroopUIPanel_resumePowerCallback(msgObj)
    end

	--更新体力（剧情副本/器灵页）
    if LayerManager.IsLayerActive("CampaignEliteUIPanel") and CampaignGodUIPanel_resumePowerCallback then
        cclog("CampaignGodUIPanel_resumePowerCallback")
        CampaignGodUIPanel_resumePowerCallback(msgObj)
    end
	
		--更新体力
    if LayerManager.IsLayerActive("CampaignDuplicateUIPanel") and CampaignDuplicateUIPanel_resumePowerCallback then
        cclog("CampaignDuplicateUIPanel_resumePowerCallback")
        CampaignDuplicateUIPanel_resumePowerCallback(msgObj)
    end
	
		--更新体力
    if LayerManager.IsLayerActive("EventsUIPanel") and ActLevelUIPanel_resumePowerCallback then
        cclog("ActLevelUIPanel_resumePowerCallback")
        ActLevelUIPanel_resumePowerCallback(msgObj)
    end

end

--争霸可挑战列表
function Callback.Pk_loadPlayersRq(msgObj)
    PkUIPanel_getListCallback(msgObj.rc,DataTranslater.translate_Pk_loadPlayersRq(msgObj.dt and msgObj.dt.ps))
end

--争霸排行列表
function Callback.Pk_loadRankRq(msgObj)
    RankUIPanel_refreshList(msgObj.rc,DataTranslater.translate_Pk_loadPlayersRq(msgObj.dt and msgObj.dt.ps))
end

--争霸赛中可攻击用户列表飞跃(刷新)
function Callback.Pk_attackAbleJumpRq(msgObj)
	if LayerManager.IsLayerActive("PkUIPanel") and PkUIPanel_getLeapListCallback then
		PkUIPanel_getLeapListCallback(msgObj.rc,DataTranslater.translate_Pk_loadPlayersRq(msgObj.dt and msgObj.dt.ps))
    end 
end

--争霸所有信息
function Callback.Pk_enterPkRq(msgObj)
     
    DataManager.saveUserPkInfo(msgObj.dt and msgObj.dt.upi)
    DataManager.saveUserPkAwardInfo(msgObj.dt and msgObj.dt.ig)

    --刷新可挑战列表
    if LayerManager.IsLayerActive("PkTotalRankUIPanel") and PkTotalRankUIPanel_enterPkRq then
       PkTotalRankUIPanel_enterPkRq(msgObj.rc,DataTranslater.translate_Pk_loadPlayersRq(msgObj.dt.ps))
    end

end

--争霸所有信息
function Callback.Pk_groupEnterPkRq(msgObj)

    DataManager.saveUserPkInfo(msgObj.dt and msgObj.dt.upi)
    DataManager.saveUserPkAwardInfo(msgObj.dt and msgObj.dt.ig)

    if LayerManager.IsLayerActive("PkUIPanel") and PkUIPanel_groupEnterPk then
       PkUIPanel_groupEnterPk(msgObj.rc,DataTranslater.translate_Pk_loadPlayersRq(msgObj.dt.ps))
    end
end

--分组展示页，显示所有组别第一名
function Callback.Pk_showGroupRq(msgObj)
-- gro	组ID	group
   if LayerManager.IsLayerActive("RankUIPanel") and RankUIPanel_showGroupRq then
      RankUIPanel_showGroupRq(msgObj.rc,DataTranslater.translate_Pk_showGroupRq(msgObj.dt.pf))
   end
end

--显示组排名前10
function Callback.Pk_showGroupTenRq(msgObj)
	if LayerManager.IsLayerActive("GroupRankUIPanel") and GroupRankUIPanel_showGroupTenRq then
       GroupRankUIPanel_showGroupTenRq(msgObj.rc,msgObj.dt.gr,DataTranslater.translate_Pk_showGroupTenRq(msgObj.dt and msgObj.dt.ps))
    end
end

--显示总排名前10
function Callback.Pk_showTotalTenRq(msgObj)
	
	if LayerManager.IsLayerActive("TotalRankUIPanel") and TotalRankUIPanel_showTotalTenRq then
       TotalRankUIPanel_showTotalTenRq(msgObj.rc,msgObj.dt.rn,DataTranslater.translate_Pk_showGroupTenRq(msgObj.dt and msgObj.dt.ps))
    end
end

--分组奖励历史
function Callback.Pk_showGroupAwardLogRq(msgObj)
       PkHistoryUIPanel_showGroupAwardLogRq(msgObj.rc,DataTranslater.translate_Pk_showGroupAwardLogRq(msgObj.dt.pg))
end

--争霸领取组排名奖励
function Callback.Pk_receiveAwardRq(msgObj)
    if msgObj.rc == 1000 then
		if msgObj and msgObj.dt then
			local heroList = msgObj.dt.dr.hls--获得的武将列表
			local equipList = msgObj.dt.dr.eqs--获得的装备列表
			local toolList = msgObj.dt.dr.tls--获得的材料列表
			
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
	end
    if PkUIPanel_receiveAwardRq then 
       PkUIPanel_receiveAwardRq(msgObj)
    end
end


--排行数据
function Callback.Rank_getRanksRq(msgObj)
	--保存排行信息
    DataManager.saveTopRankInfo(msgObj.dt and msgObj.dt)
    --刷新列表
	TopRankUIPanel_getListCallback()
end

--跑马灯信息
function Callback.System_pushMsg(msgObj)
    if msgObj and  msgObj.dt and msgObj.dt.ml  then
    	if msgObj and  msgObj.dt and msgObj.dt.ml  then
           Marquee.pushData(msgObj.dt.ml)
           if LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then --国战界面
           		MarqueeWar.pushData(msgObj.dt.ml)
           end
    	end
    end
end


--兑换
function Callback.Pk_exchangeRq(msgObj)


    local rc = msgObj.rc
    local sc
    local ad
    if rc == 1000 then
        sc = msgObj and msgObj.dt and msgObj.dt.sc
        ad = msgObj and msgObj.dt and msgObj.dt.ad
        
        if sc then
            DataManager.saveScore(sc) --剩余积分
        end
        
        if ad then
            local hls = ad.hls   --武将列表
            local eqs = ad.eqs   --装备列表
			local tls = ad.tls   --材料列表
            local co =  ad.co    --银币
            
            if hls then DataManager.insertHerosWithoutTranslate(hls) end
            if eqs then DataManager.addEquipmentList(eqs) end
            if tls then DataManager.insertToolsWithoutTranslate(tls) end
        end
    end
    ExchangeUIPanel_Pk_exchangeRq_callback(rc,sc)
	ExchangeDialogUIPanel_exchangeRq()
end

-- 争霸赛购买挑战次数
function Callback.Pk_buyPkTimesRq(msgObj)
	PkUIPanel_Pk_buyPkTimesRq_Callback(msgObj.rc)
end	

--获取系统时间
function Callback.System_getTimeRq(msgObj)
    local systemTime = msgObj and msgObj.dt and msgObj.dt.st
    if LayerManager.IsLayerActive("CampaignActivityUIPanel") and CampaignActivityUIPanel_netResponseCallback then
        CampaignActivityUIPanel_netResponseCallback(systemTime)
    end
end

--获取开始扫荡{
 -- dt: {
 --     "st": 开始时间,
 --     "et": 结束时间
 --     }
 --}
function Callback.Scene_sweepRq(msgObj)
    WaitingUIPanel_Hide()
    if LayerManager.IsLayerActive("CampaignEliteUIPanel") and CampaignGodUIPanel_sweepCallback then
       CampaignGodUIPanel_sweepCallback(msgObj)
    elseif CampaignTroopUIPanel_sweepCallback then
       CampaignTroopUIPanel_sweepCallback(msgObj)
    end
end

--加速扫荡
function Callback.Scene_finishSweepRq(msgObj)
    WaitingUIPanel_Hide()
    if SweepInfoUIPanel_finishSweepCallback then
     SweepInfoUIPanel_finishSweepCallback(msgObj)
    end
end
--停止扫荡
function Callback.Scene_stopSweepRq(msgObj)
	WaitingUIPanel_Hide()
	if SweepInfoUIPanel_stopSweepCallback then
    	SweepInfoUIPanel_stopSweepCallback(msgObj)
	end    
end

--领取扫荡奖励回调
function Callback.Scene_receiveSweepRq(msgObj)
    WaitingUIPanel_Hide()
    if SweepInfoUIPanel_receiveCallback then
       SweepInfoUIPanel_receiveCallback(msgObj)
    end	
end

--推送扫荡信息
function Callback.Scene_pushSweepInfo(msgObj)
   ---2:没有扫荡，-1:扫荡停止, 0:扫荡中, 1:扫荡完成，未领取，2 :扫荡已领取
    if msgObj.dt and msgObj.dt.st then
        DataManager.saveSweepStatus(msgObj.dt.st)
    else
        cclog("error: Callback.Scene_pushSweepInfo msgObj.dt is nil or msgObj.dt.st is nil")
    end
end

--重置副本攻打次数
function Callback.Scene_resetForcesTimesRq(msgObj)
    if msgObj.rc == 1000 then
	
    end
    require('CampaignEliteUIPanel')
    CampaignEliteUIPanel_restoreCallback(msgObj)
end

--读取场景中的怪物列表
function Callback.Scene_loadForcesRq(msgObj)
    if msgObj.rc == 1000 then
		--普通场景怪物部队已攻打次数列表
		if msgObj.dt.fs then
			DataManager.saveForcesList(msgObj.dt.fs)
			DataManager.saveForcesLoadSucc(true)
		else
			DataManager.saveForcesLoadSucc(false)
		end
	else
		DataManager.saveForcesLoadSucc(false)
    end
    require('HomePanel')
    HomePanel_freshList_on_received_net_response(msgObj.rc)
end

--开始突击
function Callback.Scene_assaultRq(msgObj)
    require('CampaignEliteTroopUIPanel')
    CampaignEliteTroopUIPanel_on_received_net_response(msgObj)
end

--获取活动副本攻打次数
function Callback.Scene_getForcesTimesRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt.fbm then
			DataManager.saveForcesTimes(msgObj.dt.fbm)
		end 	
	end	
end

--获取扫荡状态
function Callback.getSweepStatusRq(msgObj)
    if msgObj.dt and msgObj.dt.st then
        DataManager.saveSweepStatus(msgObj.dt.st)
    end
    WaitingUIPanel_Hide()
end

function Callback.Hero_pushTools(msgObj)
	--材料列表
	if msgObj.rc == 1000 then
		if msgObj.dt.tls then
			DataManager.insertToolsWithoutTranslateAndUpdateNum(msgObj.dt.tls)
		end
	end	
end

--购买商品回调
function Callback.buyRq(msgObj)
	WaitingUIPanel_Hide()
	-- if msgObj.rc == 1000 then
	-- 	DataManager.insertHerosWithoutTranslate(msgObj.dt.dr.hls)
	-- 	DataManager.insertToolsWithoutTranslate(msgObj.dt.dr.tls)
	-- 	DataManager.insertEquipmentsWithoutTranslate(msgObj.dt.dr.eqs)
	-- 	--背包扩展等不需要操作，后台会进行推送
	-- 	if GoodDetailUIPanel_buyGoodCallBack then
	-- 		GoodDetailUIPanel_buyGoodCallBack()
	-- 	end
	-- end
 	if DataManager.getPanelName() == "SpecialGoodDetailUIPanel" and SpecialGoodDetailUIPanel_buyGoodCallBack then
      	SpecialGoodDetailUIPanel_buyGoodCallBack(msgObj)
      	return
    end

    if DataManager.getPanelName() == "GoodDetailUIPanel" and GoodDetailUIPanel_buyGoodCallBack then
		GoodDetailUIPanel_buyGoodCallBack(msgObj)
		return
	end	
end

--获取商品列表回调
function Callback.getMallListRq(msgObj)
	--获取商品列表数据后保存，然后回调进行商品列表初始化

    if msgObj.dt and msgObj.dt.ml then
		--初始化为0
		DataManager.saveUserToolDiscounts(0)
		if msgObj.dt.tp == 2 then
			DataManager.saveVipGoodList(msgObj.dt.ml) --保存vip商城数据
		else
			DataManager.saveHeroGoodList( msgObj.dt.ml )	--保存武将道具数据
    		DataManager.saveGoodList( msgObj.dt.ml )	--保存道具数据
            DataManager.mallCatalog = msgObj.dt.catalog or {}
		end

    else
    	cclog("************ get product list  error ************")
    end
    if LayerManager.IsLayerActive('TavernPanel') then
		require('TavernPanel')
		TavernPanel_CallBack(msgObj)
	end
	if LayerManager.IsLayerActive('EventsUIPanel') then
		require('ToolLotteryUIPanel')
		ToolLotteryUIPanel_maillRq(msgObj)
	end
	
end

--领取奖励
function Callback.receiveOnlineGiftBagRq(msgObj)
	--rc = 2001 表示在线时长不够
	if OnlineAwardUIPanel_NetResponseCallBack then
		OnlineAwardUIPanel_NetResponseCallBack(msgObj)
	end
end

--学习技能
function Callback.Hero_studySkillRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.hskls then
			local heroId = SkillLearnUIPanel_getSkillUserHeroId()
			DataManager.ReplaceHeroSkill(heroId,msgObj.dt.hskls)
		end
	end
	SkillLearnUIPanel_Hero_studySkill(msgObj)
end

--读取上次技能训练结果
function Callback.Hero_getTrainListRq(msgObj)
	SkillTrainUIPanel_Hero_getTrainList(msgObj)
end

--技能训练
function Callback.Hero_trainSkillRq(msgObj)
	SkillTrainUIPanel_Hero_trainSkill(msgObj)
end

--技能训练放弃
function Callback.Hero_trainSkillCancelRq(msgObj)
	SkillTrainUIPanel_Hero_trainSkillCancel(msgObj)
end

--技能训练保存
function Callback.Hero_trainSkillSaveRq(msgObj)
	if msgObj then
		if msgObj.rc == 1000 then
			if msgObj.dt and msgObj.dt.hskls then
				local heroId = SkillUIPanel_getSkillUserHeroId()
				DataManager.ReplaceHeroSkill(heroId,msgObj.dt.hskls)
			end
		end
	end
	SkillTrainUIPanel_Hero_trainSkillSave(msgObj)
end

--技能遗忘
function Callback.Hero_forgetSkillRq(msgObj)
	if msgObj then
		if msgObj.rc == 1000 then
			if msgObj.dt and msgObj.dt.hskls then
				local heroId = SkillUIPanel_getSkillUserHeroId()
				DataManager.ReplaceHeroSkill(heroId,msgObj.dt.hskls)
			end
		end
	end
	SkillReplaceUIPanel_Hero_forgetSkill(msgObj)
end

--技能升级
function Callback.Hero_upgradeSkillRq(msgObj)
	if msgObj then
		if msgObj.rc == 1000 then
			if msgObj.dt and msgObj.dt.hskls then
				local toolId = SkillReplaceUIPanel_getToodId()
				DataManager.removeToolListAfterMerge(toolId,1)
				
				local heroId = SkillUIPanel_getSkillUserHeroId()
				DataManager.ReplaceHeroSkill(heroId,msgObj.dt.hskls)
			end
		end
	end
	SkillReplaceUIPanel_Hero_upgradeSkill(msgObj)
end

--进入转生塔模块
function Callback.Tower_enterRq(msgObj)
	local towerList = {}
	if msgObj.rc == 1000 then
		if msgObj.dt then
			towerList = DataTranslater.tranTowerListResult(msgObj.dt.fls)		end
	end
	CampaignEliteBabelUIPanel_on_received_net_response(msgObj.rc,towerList)
end

--爬塔战斗
function Callback.Tower_fightRq(msgObj)
    local fightResult = DataTranslater.tranFightResult(msgObj.dt)
    if msgObj.rc == 1000 then
        --保存战斗结果
        FightPer.saveFightResult(fightResult)
    end
    TowerMapPanel_OnFightRqCallback(msgObj.rc,fightResult)
end

--重置爬塔
function Callback.Tower_resetRq(msgObj)
	local towerList = {}
	if msgObj.rc == 1000 then
		if msgObj.dt then
			towerList = DataTranslater.tranTowerListResult(msgObj.dt.fls)		end
	end
	CampaignEliteBabelUIPanel_on_received_reset_response(msgObj.rc,towerList)
end

--行动消耗体力
function Callback.Tower_usePowerRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt then
			
		end
	end
end

--打开宝箱接口
function Callback.Tower_openBoxRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt then
			local tool_id = msgObj.dt.tid
            if tool_id then DataManager.insertToolById(tool_id,1) end
		end
	end
    TowerMapPanel_on_received_openbox_response(msgObj.rc)
end

--进入转生塔关卡
function Callback.Tower_enterFloorRq(msgObj)
	local floordata = {}
	if msgObj.rc == 1000 then
		if msgObj.dt then
			floordata = DataTranslater.tranFloorData(msgObj.dt.md)
		end
	end
	TowerMapPanel_on_received_enterfloor_response(msgObj.rc,floordata)
end

function Callback.Activity_getDisplayAcitvityRq(msgObj) 
	if msgObj.dt.acl then
		DataManager.saveSystemActivityList(msgObj.dt.acl)
	end 	
end	

--查询活跃度完成列表
function Callback.Activity_getActivityTaskListRq(msgObj)
	local activityTaskList = {}
	local rewardIdList = {}
	local pt = 0
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.atls then
			activityTaskList = DataTranslater.tranTaskList(msgObj.dt.atls)
		end
		if msgObj.dt and msgObj.dt.rwls then
			rewardIdList = DataTranslater.tranRewardIdList(msgObj.dt.rwls)
		end
		if msgObj.dt then
			pt = msgObj.dt.pt and msgObj.dt.pt or 0
		end
	end
	DataManager.saveActivityLevelList(pt,activityTaskList,rewardIdList)
	EventsUIPanel_TaskList_CallBack()
end

--清理旧的boss信息，以便进入地图进，重新摘取新的boss信息
function Callback.Boss_pushAppear(msgObj)
	--DataManager.cleanBossData()
	--DataManager.cleanBossListData()
	local ex = msgObj.dt.ex
	local bossListData = DataManager.getBossListData()
	if bossListData then
		for i,v in ipairs(bossListData) do
			v.existing = ex == 2
		end
	end
	--刷新界面
    if LayerManager.IsLayerActive("CampaignEliteUIPanel") and CampaignEliteUIPanel_Boss_getUserBossRq_callback then
        CampaignEliteUIPanel_Boss_getUserBossRq_callback()
    end
end

--清理旧的boss信息，以便进入地图进，重新摘取新的boss信息
function Callback.Boss_pushDisappear(msgObj)
	--DataManager.cleanBossData()
	--DataManager.cleanBossListData()
	local ex = msgObj.dt.ex
	local bossListData = DataManager.getBossListData()
	if bossListData then
		for i,v in ipairs(bossListData) do
			v.existing = ex == 2
		end
	end
    --如果当前正在剧情副本，则隐藏boss
    if CampaignEliteUIPanel_Boss_pushDisappear_callback then
        CampaignEliteUIPanel_Boss_pushDisappear_callback()
    end
end

--获取用户Boss信息
function Callback.Boss_getUserBossRq( msgObj )
    if msgObj.rc == 1000 then
        --DataManager.saveBossData(DataTranslater.tranBossData(msgObj.dt))
        local bossList = {}
        local ex = msgObj.dt.ex
        for i,v in ipairs(msgObj.dt.ubis) do
        	v.ex = ex
        	local data = DataTranslater.tranBossData(v)
        	table.insert(bossList , data)
        end
        DataManager.saveBossListData(bossList)
    end
    --刷新界面
    if LayerManager.IsLayerActive("CampaignEliteUIPanel") and CampaignEliteUIPanel_Boss_getUserBossRq_callback then
        CampaignEliteUIPanel_Boss_getUserBossRq_callback()
    end
end

--处理推送的用户Boss信息
function Callback.Boss_pushUserBoss(msgObj)
    if msgObj.rc == 1000 then --更新用户boss信息
        -- local times = msgObj.dt.ts
        -- local cd = msgObj.dt.cd
        -- local bossData = DataManager.getBossData()
        -- if bossData then
        --     bossData.times = times  --已成功封魔次数,
        --     bossData.cd = cd        --冷却完成时间
        -- end
        local  bossListData = DataManager.getBossListData()
        for i,v in ipairs(bossListData) do
        	local mapId = v.mapId and v.mapId + 50000 or 0
        	local bossData = msgObj.dt[tostring(mapId)]
        	if bossData then
        		v.times = bossData.ts
        		v.cd = bossData.cd
        	else
        		cclog("Callback.Boss_pushUserBoss has wrong")--推送信息有错误
        	end
        end
    end
    
    if LayerManager.IsLayerActive("CampaignEliteUIPanel") and CampaignEliteUIPanel_boss_pushUserBoss_callback then
        CampaignEliteUIPanel_boss_pushUserBoss_callback()
    end
end

--推送消息，有玩家加入
function Callback.Boss_pushJoinTeam(msgObj)
    DataManager.addBossTeamMember(DataTranslater.tranTeamMember(msgObj.dt))
    
    --刷新玩家列表
    if CampaignBossRoomUIPanel_freshList then
        CampaignBossRoomUIPanel_freshList()
    end
end

--某玩家退出了
function Callback.Boss_pushExitTeam(msgObj)
    local captainId = msgObj.dt.cid --新的队长pid
    local playerId = msgObj.dt.pid   --退出的玩家id
    DataManager.removeBossTeamMember(playerId,captainId)
    
    --刷新玩家列表
    if CampaignBossRoomUIPanel_freshList then
        CampaignBossRoomUIPanel_freshList()
    end
end

--某玩家被踢出队伍
function Callback.Boss_pushKickoutTM(msgObj)
    local playerId = msgObj.dt.pid   --被踢出的玩家id
    DataManager.removeBossTeamMember(playerId)
    
    if playerId ~= DataManager.getUserPlayerId() then
        --刷新玩家列表
        if CampaignBossRoomUIPanel_freshList then
            CampaignBossRoomUIPanel_freshList()
        end
    else
        --我自己被路踢出队伍
        DataManager.cleanBossTeamData()
        if CampaignBossRoomUIPanel_be_kickout_callback then
            CampaignBossRoomUIPanel_be_kickout_callback()
        end
    end
end

--创建队伍
function Callback.Boss_createTeamRq( msgObj )
	if msgObj.rc == 1000  then
		DataManager.saveBossTeamData(DataTranslater.tranTeamData(msgObj.dt))		
	end
    
	if CampaignBossRoomEntryUIPanel_boss_createTeamRq_callback then
		CampaignBossRoomEntryUIPanel_boss_createTeamRq_callback(msgObj.rc)
	end
end

--离开队伍
function Callback.Boss_exitTeamRq( msgObj )
	--会返回退出成功还是失败
	if CampaignBossRoomUIPanel_exitTeamRq_callback then
		CampaignBossRoomUIPanel_exitTeamRq_callback(msgObj.rc)
	end
end

--快速加入
function Callback.Boss_quickStartRq( msgObj )
	if msgObj.rc == 1000  then
		DataManager.saveBossTeamData(DataTranslater.tranTeamData(msgObj.dt))		
	end
    
	if CampaignBossRoomEntryUIPanel_boss_quickstart_callback then
		CampaignBossRoomEntryUIPanel_boss_quickstart_callback(msgObj.rc)
	end
end

-- 加入指定队伍
function Callback.Boss_joinTeamRq(msgObj)
	if msgObj.rc == 1000  then
		DataManager.saveBossTeamData(DataTranslater.tranTeamData(msgObj.dt))		
	end
    
	if CampaignBossRoomEntryUIPanel_Boss_joinTeamRq_callback then
		CampaignBossRoomEntryUIPanel_Boss_joinTeamRq_callback(msgObj.rc)
	end
end	

--快速切换队伍
function Callback.Boss_quickSwappingRq( msgObj )
	if msgObj.rc == 1000  then
		DataManager.saveBossTeamData(DataTranslater.tranTeamData(msgObj.dt))		
	end
    
	if CampaignBossRoomUIPanel_boss_quickSwappingRq_callback then
		CampaignBossRoomUIPanel_boss_quickSwappingRq_callback(msgObj.rc)
	end
end

--获取挑战队伍列表
function Callback.Boss_getTeamsRq( msgObj )
	if msgObj.dt.bts then
       DataManager.saveBossTeamList(DataTranslater.tranBossTeamList(msgObj.dt.bts))
    end
	if LayerManager.IsLayerActive("CampaignBossRoomEntryUIPanel") and CampaignBossRoomEntryUIPanel_freshList then
		CampaignBossRoomEntryUIPanel_freshList()
	end
end

--更新挑战boss队伍列表
function Callback.Boss_pushUpdatedTeamInfo( msgObj )
	if msgObj.dt.st == 1 then --新增队伍
		DataManager.addBossTeam(msgObj.dt.bt)
	elseif msgObj.dt.st == 2 then --队伍改变
		DataManager.updateBossTeam(msgObj.dt.bt)
	elseif msgObj.dt.st == 3 then --删除队伍
		DataManager.removeBossTeam(msgObj.dt.tid)
    end
	if LayerManager.IsLayerActive("CampaignBossRoomEntryUIPanel") and CampaignBossRoomEntryUIPanel_freshList then
		CampaignBossRoomEntryUIPanel_freshList()
	end
end
--强制解散小队
function Callback.Boss_pushDismissTeam(msgObj)
    if CampaignBossRoomUIPanel_boss_pushDismissTeam_callback then
        CampaignBossRoomUIPanel_boss_pushDismissTeam_callback(msgObj.dt.ca)
    end
end

--踢人
function Callback.Boss_kickoutTeamMemberRq(msgObj)
    if msgObj.rc == 1000  then
        local playerId = msgObj.dt.pid   --被踢出的玩家id
        DataManager.removeBossTeamMember(playerId)
    end
    if CampaignBossRoomUIPanel_boss_kickoutTeamMemberRq_callback then
        CampaignBossRoomUIPanel_boss_kickoutTeamMemberRq_callback(msgObj.rc)
    end
end

--付费取消冷却请求
function Callback.Boss_resetCooldownRq( msgObj )
    if msgObj.rc == 1000 then
        
    end
    
	if CampaignEliteUIPanel_boss_resetCooldownRq_callback then 
		CampaignEliteUIPanel_boss_resetCooldownRq_callback(msgObj.rc)
	end
end

--Boss战斗请求
function Callback.Boss_challengeBossRq( msgObj )
	--返回战斗结果数据，以及掉落的物品信息。
	CampaignBossRoomUIPanel_ChallengeBossResult(msgObj.rc)
end

--Boss战斗推送，通知客户端战斗即将开始
function Callback.Boss_pushPrepareToFight(msgObj)
	CampaignBossRoomUIPanel_PrepareToFightResult(msgObj.rc)
end


--Boss封印结果
function Callback.Boss_pushFightResult(msgObj)
    if msgObj.rc == 1000 then
		--返回战斗结果数据，以及掉落的物品信息。
		if msgObj and msgObj.dt then
			local fightResult = DataTranslater.tranFightReportList(msgObj.dt.rps)
			FightPer.saveFightResult(fightResult.my_fight_result)
			CampaignBossRoomUIPanel_BossFightResult(msgObj.rc,fightResult) 
		end
    end
    --回调处理，跳转到DevilFightPanel
end


function Callback.Activity_receiveActivityRewardRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj and msgObj.dt then
			local heroList = msgObj.dt.dr.hls--获得的武将列表
			local equipList = msgObj.dt.dr.eqs--获得的装备列表
			local toolList = msgObj.dt.dr.tls--获得的材料列表
			
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
	end
	ActLevelUIPanel_Reward_CallBack(msgObj.rc)
end

--推送连胜排行榜信息
function Callback.Arena_pushRankRq(msgObj)
	if msgObj and msgObj.dt then
		DataManager.setPvpRank(msgObj.dt.rkl)
	end
	
	if LayerManager.IsLayerActive("PVPUIPanel") then 
		PVPUIPanel_Arena_pushRank(msgObj)
	end
end

--推送用户个人信息
function Callback.Arena_pushUserInfoRq(msgObj)	
	if msgObj and msgObj.dt then
		DataManager.setPvpUserInfo(msgObj.dt.uinfo)
	end
	if LayerManager.IsLayerActive("PVPUIPanel") then 
		PVPUIPanel_Arena_pushUserInfo(msgObj)
	end
end

--推送战斗
function Callback.Arena_pushBattleRq(msgObj)
	local fightResult = DataTranslater.tranPvpFightResult(msgObj.dt)
    if msgObj.rc == 1000 then
        --保存战斗结果
        FightPer.saveFightResult(fightResult)
    end
	
	if LayerManager.IsLayerActive("PVPUIPanel") then 
		PVPUIPanel_Arena_pushBattle(msgObj.rc,fightResult)	
	end
end

--推送战斗记录
function Callback.Arena_pushBattleRecordRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.rcd then
			local rcd = msgObj.dt.rcd
			DataManager.setPvpFightRecord(rcd)
		end
	end
		
	if LayerManager.IsLayerActive("PVPUIPanel") then 
		PVPUIPanel_Arena_pushBattleRecord(msgObj)
	end
end

--推送奖励结算结果
function Callback.Arena_pushRewardRq(msgObj)
	if msgObj and msgObj.dt then
		DataManager.setPvpReward(msgObj.dt)
		local heroList = msgObj.dt.dr.hls--获得的武将列表
		local equipList = msgObj.dt.dr.eqs--获得的装备列表
		local toolList = msgObj.dt.dr.tls--获得的材料列表
		
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	if LayerManager.IsLayerActive("PVPUIPanel") then 
		PVPUIPanel_Arena_pushReward(msgObj)
	end
end

 --进入活动
function Callback.Arena_enterRq(msgObj)
	if msgObj and msgObj.dt then
		DataManager.setPvpUserInfo(msgObj.dt.uinfo)
		DataManager.setPvpRank(msgObj.dt.rkl)
	end

	if PKEntranceUIPanel_Arena_enter then
		PKEntranceUIPanel_Arena_enter(msgObj)
	end

	if ActLevelUIPanel_enterPvpRq then
		ActLevelUIPanel_enterPvpRq(msgObj)
	end

	-- if LayerManager.IsLayerActive("HomePanel") then 
	-- 	HomePanel_Arena_enter(msgObj)
	-- end
end

--退出活动
function Callback.Arena_quitRq(msgObj)
	
end

--战斗鼓舞
function Callback.Arena_encourageRq(msgObj)
	if LayerManager.IsLayerActive("PVPUIPanel") then 
		PVPUIPanel_Arena_encourage(msgObj)
	end
end

--战斗排队
function Callback.Arena_matcherRq(msgObj)
	if LayerManager.IsLayerActive("PVPUIPanel") then 
		PVPUIPanel_Arena_matcher(msgObj)
	end
end


--合约转生
function Callback.Hero_contractTransformRq(msgObj)
	HeroGhostPreviewPanel_ContractTransformRq(msgObj)
end

--相同武将转生
function Callback.Hero_heroTransformRq(msgObj)

	HeroGhostPreviewPanel_HeroTransformRq(msgObj)
end


--转生预览
function Callback.Hero_transformPreRq(msgObj)
	
	HeroGhostPreviewPanel_HeroTransformPreRq(msgObj)
end

--物品兑换
function Callback.Activity_toolExchangeRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.tr then
			local trl = msgObj.dt.tr
			local heroList = trl.hls --掉落武将列表
			local equipList = trl.eqs--掉落装备列表
			local toolList = trl.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
		
		if msgObj.dt and msgObj.dt.te then
			
			local tel = msgObj.dt.te
			if tel.hls then--Hero对象列表
				for k,v in pairs(tel.hls)do
					DataManager.RemoveHeroById(v.uhid)
				end
			end
			
			if tel.eqs then
				for k,v in pairs(tel.eqs)do
					DataManager.RemoveEquipmentById(v.ueid)
				end
			end
			
			if tel.tls then
				for k,v in pairs(tel.tls)do
					DataManager.removeToolListAfterMerge(v.tid,v.num)
				end
			end
			
		end
	end
	ExchangeGoodsUIPanel_Activity_toolExchange(msgObj)
end


--单笔充值列表
function Callback.Activity_getUserOncePayRewardsRq(msgObj)
	if msgObj.rc == 1000 then
		local payRewardsList = {}
		if msgObj.dt and msgObj.dt.uprl then
			payRewardsList = DataTranslater.oncePayRewards(msgObj.dt.uprl)
		end
		DataManager.saveUserOncePayRewards(payRewardsList)
	end

	if SingleRechargeUIPanel_freshList and LayerManager.IsLayerActive("EventsUIPanel") then
		SingleRechargeUIPanel_freshList()
	end
end


-- 单笔充值领取奖励
function Callback.Activity_ReceiveOncePayGiftBagRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.dr then
			local trl = msgObj.dt.dr
			local heroList = trl.hls --掉落武将列表
			local equipList = trl.eqs--掉落装备列表
			local toolList = trl.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
		
	end
	--返回要更新的数据
	--cclog("----------------"..msgObj.dt.uprl[1].rid)
	if SingleRechargeUIPanel_reward_CallBack and LayerManager.IsLayerActive("EventsUIPanel") then
		SingleRechargeUIPanel_reward_CallBack(msgObj.rc,msgObj.dt.uprl)
	end
end


--累计充值列表
function Callback.Activity_getUserTotalPayRewardsRq(msgObj)
	if msgObj.rc == 1000 then
		local payRewardsList = {}
		if msgObj.dt and msgObj.dt.uprl then
			payRewardsList = DataTranslater.oncePayRewards(msgObj.dt.uprl)
		end
		DataManager.saveUserTotalPayRewards(payRewardsList)
	end
end

-- 累计单笔充值领取奖励
function Callback.Activity_ReceiveTotalPayGiftBagRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.dr then
			local trl = msgObj.dt.dr
			local heroList = trl.hls --掉落武将列表
			local equipList = trl.eqs--掉落装备列表
			local toolList = trl.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
	end
	--返回要更新的数据
	if TotalRechargeUIPanel_reward_CallBack and LayerManager.IsLayerActive("EventsUIPanel") then
		TotalRechargeUIPanel_reward_CallBack(msgObj.rc,msgObj.dt.uprl)
	end
end

-- 积天充值奖励充值领取奖励
function Callback.Activity_receiveTotalDayPayRewardRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.dr then
			local trl = msgObj.dt.dr
			local heroList = trl.hls --掉落武将列表
			local equipList = trl.eqs--掉落装备列表
			local toolList = trl.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
	end
	
	--返回要更新的数据
	if AddUpRechargeUIPanel_reward_CallBack and LayerManager.IsLayerActive("EventsUIPanel") then
		AddUpRechargeUIPanel_reward_CallBack(msgObj.rc,msgObj.dt.utdpr)
	end
end


-- 积天充值奖励充值领取奖励
function Callback.Activity_getUserTotalDayPayRewardsRq(msgObj)
	if msgObj.rc == 1000 then
		local payRewardsList = {}
		if msgObj.dt and msgObj.dt.atrbl then
			payRewardsList = DataTranslater.tranTotalDayPayRewards(msgObj.dt and msgObj.dt.atrbl)
		end
		DataManager.saveUserTotalDayPayRewards(payRewardsList)
	end
    if AddUpRechargeUIPanel_getUserTotalDayPayRewardsRq and LayerManager.IsLayerActive("EventsUIPanel") then
       AddUpRechargeUIPanel_getUserTotalDayPayRewardsRq(msgObj.rc)
    end
end


--登录后第一次推送数据包
function Callback.Activity_pushTotalDayPayReward(msgObj)
   Callback.Activity_getUserTotalDayPayRewardsRq(msgObj)
end

-- 新手引导礼包领取
function Callback.Activity_receiveRookieGuideGiftBagRq(msgObj)
	cclogtab(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.dr then
			local trl = msgObj.dt.dr
			local heroList = trl.hls --掉落武将列表
			local equipList = trl.eqs--掉落装备列表
			local toolList = trl.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
			
			if LayerManager.IsLayerActive("SelectMergeHeroPanel") and SelectMergeHeroPanel_refreshList then
				-- cclog("SelectMergeHeroPanel_refreshList---------------------------------->")
				SelectMergeHeroPanel_refreshList()
			end
		end
	end
end


--物品兑换计数
function Callback.Activity_toolExchangeCountRq(msgObj)
	ExchangeGoodsUIPanel_Activity_toolExchangeCount(msgObj)
end

--条件触发
function Callback.User_recordGuideStepRq(msgObj)
	
end

--读取邮件列表
function Callback.Email_getListRq(msgObj)
	if DataManager.getEmailMaxMid()>0 then
		DataManager.insertEmail(msgObj.dt.ems)
	else
		-- cclog("save........")
		DataManager.saveEmail(msgObj.dt.ems)
	end
	-- if LayerManager.IsLayerActive("EmailSystemUIPanel") then
	-- 	EmailSystemUIPanel_getListRq()
	-- end
	if MainMenuUIPanel_getMailListRq then
		MainMenuUIPanel_getMailListRq()
	end
end

--读取邮件
function Callback.Email_readRq(msgObj)
	if LayerManager.IsLayerActive("EmailSystemUIPanel") then
		EmailSystemUIPanel_readRq(msgObj)
	end
end

--领取附件
function Callback.Email_receiveRq(msgObj)
	if msgObj.rc==1000 then
		if msgObj.dt.dr then
			DataManager.insertHerosWithoutTranslate(msgObj.dt.dr.hls)--掉落武将列表
            DataManager.insertEquipmentsWithoutTranslate(msgObj.dt.dr.eqs)--掉落装备列表
    		DataManager.insertToolsWithoutTranslate(msgObj.dt.dr.tls)--掉落材料列表
		end
	end
	
	EmailDialogUIPanel_Email_receiveRq(msgObj)
end


--删除邮件
function Callback.Email_deleteRq(msgObj)
	if LayerManager.IsLayerActive("EmailSystemUIPanel") then
		EmailSystemUIPanel_deleteRq(msgObj)
	end
end

--删除所有邮件
function Callback.Email_deleteAllRq(msgObj)
	if LayerManager.IsLayerActive("EmailSystemUIPanel") then
		EmailSystemUIPanel_oneKeyDelete(msgObj)
	end
end

--推送邮件
function  Callback.Email_pushNewEmail(msgObj)
	 DataManager.setNewEmail(true)
	 Main_freshMenuData()
end

--武将传承返回
function Callback.Hero_inheritRq(msgObj)
	if LayerManager.IsLayerActive("HeroExtendsUIPanel") then
		local givingHero = msgObj.dt and msgObj.dt.givingHero and DataTranslater.tranHero(msgObj.dt.givingHero)
		local inheritHero = msgObj.dt and msgObj.dt.inheritHero and DataTranslater.tranHero(msgObj.dt.inheritHero)
		HeroExtendsUIPanel_inheritRq(msgObj.rc,givingHero,inheritHero)	
		if msgObj.rc==1000 then
			DataManager.UpdateHeroInfo(msgObj.dt.givingHero)
			DataManager.UpdateHeroInfo(msgObj.dt.inheritHero)
			--本地扣除魔之合约 写死
			if msgObj.dt.contract ~= 0 then
				DataManager.removeToolListAfterMerge(11050,1)
			end
		end
	end	
end



--武将传承预览返回
function Callback.Hero_inheritPreRq(msgObj)
	if LayerManager.IsLayerActive("HeroExtendsUIPanel") then
		local givingHero = msgObj.dt and msgObj.dt.givingHero and DataTranslater.tranHero(msgObj.dt.givingHero)
		local inheritHero = msgObj.dt and msgObj.dt.inheritHero and DataTranslater.tranHero(msgObj.dt.inheritHero)
		local goldNum = msgObj.dt and msgObj.dt.gold 
		local guiNum = msgObj.dt and msgObj.dt.contract
		local tp = msgObj.dt and msgObj.dt.tp
		HeroExtendsUIPanel_inheritPreRq(msgObj.rc,givingHero,inheritHero,goldNum,tp,guiNum)	
	end	
end

--武将解锁
function Callback.Hero_unlockHeroRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.UpdateHeroInfo(msgObj.dt.hero)
	end

	if LayerManager.IsLayerActive("HeroUIPanel") then
		local heroInfo = msgObj.dt and msgObj.dt.hero and DataTranslater.tranHero(msgObj.dt.hero)
		HeroUIPanel_unlockHeroRq(msgObj.rc,heroInfo)	
	end

end	

--武将锁定
function Callback.Hero_lockHeroRq(msgObj)
	if msgObj.rc==1000 then
		DataManager.UpdateHeroInfo(msgObj.dt.hero)
	end
	if LayerManager.IsLayerActive("HeroUIPanel") then
		local heroInfo = msgObj.dt and msgObj.dt.hero and DataTranslater.tranHero(msgObj.dt.hero)
		HeroUIPanel_lockHeroRq(msgObj.rc,heroInfo)	
	end
	
end	

--武将血祭返回
function Callback.Hero_bloodSacrificeRq(msgObj)

	if LayerManager.IsLayerActive("HeroBloodRitualUIPanel")then
        
        if msgObj.rc == 1000 then
			local hero = msgObj.dt.hero
			local uuhid = msgObj.dt.uuhid
	        
		    if msgObj.dt and msgObj.dt.tel then
				
				local tel = msgObj.dt.tel
				if tel.hls then--Hero对象列表
					for k,v in pairs(tel.hls)do
						DataManager.RemoveHeroById(v.uhid)
					end
				end
				
				if tel.eqs then
					for k,v in pairs(tel.eqs)do
						DataManager.RemoveEquipmentById(v.ueid)
					end
				end
				
				if tel.tls then
					for k,v in pairs(tel.tls)do
						DataManager.removeToolListAfterMerge(v.tid,v.num)
					end
				end
				
			end

            DataManager.RemoveHeroById(uuhid) --删除武将

	        local ritualHero = DataManager.UpdateHeroInfo(hero)--更新

       end
		HeroBloodRitualUIPanel_bloodSacrificeRq(msgObj.rc,ritualHero)	
	end	
end

function Callback.Hero_bloodSacrificePreRq(msgObj)
	if LayerManager.IsLayerActive("HeroBloodRitualUIPanel")then
		HeroBloodRitualUIPanel_bloodSacrificePreRq(msgObj.rc,DataTranslater.tranRitualPreInfo(msgObj.dt.bs),msgObj.dt and msgObj.dt.bs.dr)	
	end	
end

--感恩节抽奖信息
function Callback.ActivityDraw_drawData(msgObj)
	DataManager.setDrawData(msgObj)	
	if ToolLotteryUIPanel_drawDataRq and LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 10 then
		require("ToolLotteryUIPanel")
		ToolLotteryUIPanel_drawDataRq(msgObj)
	end
end

--感恩节抽奖
function Callback.ActivityData_draw(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt and msgObj.dt.dr then
			local trl = msgObj.dt.dr
			local heroList = trl.hls --掉落武将列表
			local equipList = trl.eqs--掉落装备列表
			local toolList = trl.tls--掉落材料列表
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
	end
	if ToolLotteryUIPanel_drawRq and LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 10 then
		require("ToolLotteryUIPanel")
		
		ToolLotteryUIPanel_drawRq(msgObj)
	end
end

--感恩节抽奖积分列表
function Callback.ActivityData_drawRank(msgObj)
	DataManager.setDrawRank(msgObj)--保存列表数据
	require("ToolLotteryUIPanel")
	ToolLotteryUIPanel_drawRankRq(msgObj)
end

--检测邀请码
function Callback.User_checkCodeRq(msgObj)
	CheckUserActivation_Callback(msgObj.rc)
end

--邀请码注册
function Callback.User_invitedRq(msgObj)
	CreateUserHeroPanel_CallBack(msgObj.rc)
end

--分享地址返回
function Callback.System_getApkUrlRq(msgObj)
 
    
   if msgObj.rc ~=1000 then 
      Tips('获取apk分享地址错误')
      return
   end

    local url = msgObj.dt.url

    DataManager.saveApkUrl(url)

    if ShareUIPanel_getApkUrlRq then
    	ShareUIPanel_getApkUrlRq(msgObj)
    end

    if InvitePartnersUIPanel_getApkUrlRq then
    	InvitePartnersUIPanel_getApkUrlRq(msgObj)
    end
	
end

--获取用户七天连续登陆礼包的数组
function Callback.Activity_getLoginRewardListRq(msgObj)
	if msgObj.rc == 1000 then--请求数据成功
		if LayerManager.IsLayerActive("HomePanel") and  OnseriesLoginUIPanel_NetResponseCallBack then 
			OnseriesLoginUIPanel_NetResponseCallBack(msgObj.dt)
		end
	end
end

--领取七天登陆奖励
function Callback.Activity_getLoginRewardRq(msgObj)
	if msgObj.rc == 1000 then 
		local trl = msgObj.dt.dr
		local heroList = trl.hls --掉落武将列表
		local equipList = trl.eqs--掉落装备列表
		local toolList = trl.tls--掉落材料列表
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	if LayerManager.IsLayerActive("HomePanel") and  OnseriesLoginUIPanel_NetGetRewadCallBack then 
		OnseriesLoginUIPanel_NetGetRewadCallBack(msgObj)
	end
end

--30天礼包状态列表
function Callback.Activity_get30LoginRewardInfoRq(msgObj)
	if msgObj.rc == 1000 then
		if OnThirtyDaysLoginUIPanel_ThirtyDaysRewardInfo and LayerManager.IsLayerActive("HomePanel") then 
			OnThirtyDaysLoginUIPanel_ThirtyDaysRewardInfo(msgObj)
		end
	else
		Tips('获取30天礼包领取状态有误')
	end
end

--领取30天礼包
function Callback.Activity_receive30LoginRewardRq(msgObj)
    if msgObj.rc == 1000 and StarterGuide then StarterGuide.refresh() end
	if msgObj.rc == 1000 then
		local trl = msgObj.dt.dr
		local heroList = trl.hls --掉落武将列表
		local equipList = trl.eqs--掉落装备列表
		local toolList = trl.tls--掉落材料列表
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	if OnThirtyDaysLoginUIPanel_getAward and LayerManager.IsLayerActive("HomePanel") then 
		OnThirtyDaysLoginUIPanel_getAward(msgObj)
	end
end

--30天礼包列表
function Callback.Activity_get30LoginRewardGiftRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveThirtyDaysData(DataTranslater.tranThirtyDays(msgObj.dt.slrl))
		if OnThirtyDaysLoginUIPanel_ThirtyDaysReward then
			OnThirtyDaysLoginUIPanel_ThirtyDaysReward(msgObj)
		end
	else
		Tips('获取30天礼包有误')
	end
end

--时限奖励列表
function Callback.Activity_getLimOnlineRewardListRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveLimitedRewardList(DataTranslater.tranLimitedReward(msgObj.dt.tls))
		if LimitedRewardUIPanel_netCallBack then
			LimitedRewardUIPanel_netCallBack()
		end
	end

end

--领取时限奖励
function Callback.Activity_getLimOnlineRewardRq(msgObj)
	if msgObj.rc == 1000 then--本地保存数据
		local trl = msgObj.dt.dr
		local heroList = trl.hls --掉落武将列表
		local equipList = trl.eqs--掉落装备列表
		local toolList = trl.tls--掉落材料列表
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	if LimitedRewardUIPanel_NetResponseCallBack then
		LimitedRewardUIPanel_NetResponseCallBack(msgObj)
	end
end

--读取擂台赛状态
function Callback.Contest_getStatusRq(msgObj)
	if ContestMainUIPanel_callStatu and LayerManager.IsLayerActive("ContestMainUIPanel") then
		ContestMainUIPanel_callStatu(msgObj)
	end
end

--调用读取报名状态接口
function Callback.Contest_enterRegRq(msgObj)
	if msgObj.rc == 1000 then
		if ContestRegistrationUIPanel_refleshUI and LayerManager.IsLayerActive("ContestMainUIPanel") then
			ContestRegistrationUIPanel_refleshUI(msgObj)
		end
	end
end

--报名回调
function Callback.Contest_registerRq(msgObj)
	if msgObj then
		if ContestRegistrationUIPanel_registrationCallback and LayerManager.IsLayerActive("ContestMainUIPanel") then
			ContestRegistrationUIPanel_registrationCallback(msgObj)
		end
	end
end

--进入界面
function Callback.Contest_enterVersusRq(msgObj)
	if msgObj.rc == 1000 then
		if ContestTrainUIPanel_netCall and LayerManager.IsLayerActive("ContestMainUIPanel") then
			ContestTrainUIPanel_netCall(msgObj)
		end
	end
end


--进入领奖界面
function Callback.Contest_enterRecRewardRq(msgObj)
	if msgObj.rc == 1000 then
		if ContestEndUIPanel_netCall and  LayerManager.IsLayerActive("ContestMainUIPanel") then
			ContestEndUIPanel_netCall(msgObj)
		end
	end
end


--排名奖励回调
function Callback.Contest_getLastSessioRankRq(msgObj)
	if msgObj.rc == 1000 then
		if ContestRankUIPanel_netCall and LayerManager.IsLayerActive("ContestRankUIPanel") then
			ContestRankUIPanel_netCall(msgObj)
		end
	end
end

--擂台赛领取奖励信息
function Callback.Contest_recRewardRq(msgObj)
	if ContestEndUIPanel_getAwardCallback and LayerManager.IsLayerActive("ContestMainUIPanel") then
		local trl = msgObj.dt.dr or {}
		local heroList = trl.hls --掉落武将列表
		local equipList = trl.eqs--掉落装备列表
		local toolList = trl.tls--掉落材料列表
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		ContestEndUIPanel_getAwardCallback(msgObj)
	end
end

--下注回调
function Callback.Contest_betRq(msgObj)
	WaitingUIPanel_Hide()
	if msgObj.rc == 1000 then
		Tips("下注成功")
	elseif msgObj.rc == 2001 then
		Tips("用户银币不足")
	elseif msgObj.rc == 2002 then
		Tips("用户已经下注")
	elseif msgObj.rc == 2003 then
		Tips("还未到下注时间")
	elseif msgObj.rc == 2004 then
		Tips("用户是16强玩家之一，不可以下注")
	end
end

--推送下注信息
function Callback.Contest_pushBet(msgObj)
	if ContestTrainUIPanel_refleshPourUI and LayerManager.IsLayerActive("ContestMainUIPanel") then
		ContestTrainUIPanel_refleshPourUI(msgObj)
	end
end

--推送用户报名信息
function Callback.Contest_pushUserReg(msgObj)
	if ContestRegistrationUIPanel_refleshNum and LayerManager.IsLayerActive("ContestMainUIPanel") then
		ContestRegistrationUIPanel_refleshNum(msgObj.dt.tl)
	end
end

--推送用户总状态接口
function Callback.Contest_pushStatus(msgObj)
	if ContestMainUIPanel_reFleshStatu and LayerManager.IsLayerActive("ContestMainUIPanel") then
		ContestMainUIPanel_reFleshStatu(msgObj)
	end
end

--推送战斗信息
function Callback.Contest_pushRoundFinished(msgObj)
	if ContestTrainUIPanel_callNetList and LayerManager.IsLayerActive("ContestMainUIPanel") then
		--ContestTrainUIPanel_refleshZhanUI(msgObj)
		ContestTrainUIPanel_callNetList(msgObj)
	end	
end

--请求战报回调
function Callback.Contest_getRoundResultRq(msgObj)
	if ContestTrainUIPanel_refleshZhanUI and LayerManager.IsLayerActive("ContestMainUIPanel") then
		if msgObj.rc == 1000 then
			ContestTrainUIPanel_refleshZhanUI(msgObj)
		end
	end
end

--获取擂台赛中个人用户信息
function Callback.Contest_getUserInfoRq(msgObj)
	if ContestTrainUIPanel_getUserInfoNet and LayerManager.IsLayerActive("ContestMainUIPanel") then
			ContestTrainUIPanel_getUserInfoNet(msgObj)
	end
end

----------------------War start------------------
--1进入国战
function Callback.War_enterRq(msgObj)
	if TheCountryWarFightUIPanel_enterNetCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		DataManager.setWarInfo(DataTranslater.tranEnterInfo(msgObj.dt.wb))
		TheCountryWarFightUIPanel_enterNetCall(msgObj)
	end
end

--2选择国家
function Callback.War_chooseRq(msgObj)
	if TheCountryWarSignUpUIPanel_signUpNetCall and LayerManager.IsLayerActive("TheCountryWarSignUpUIPanel") then
		TheCountryWarSignUpUIPanel_signUpNetCall(msgObj)
	end
end

--3鼓舞
function Callback.War_inspireRq(msgObj)
	if TheCountryWarFightUIPanel_netInspireCD and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		TheCountryWarFightUIPanel_netInspireCD(msgObj)
	end
end

--4侦查
function Callback.War_lookRq(msgObj)
	if TheCountryWarFightUIPanel_lookCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		if msgObj.rc == 1000 then
			local list = DataTranslater.tranCityInfo(msgObj.dt.cl)
			DataManager.setLookCityList(list)
			DataManager.setAllCityStatu(list)
		end
		TheCountryWarFightUIPanel_lookCall(msgObj)
	end
end

--5获取各种CD以及胜利次数回调
function Callback.War_getCDAndAttackNumRq(msgObj)
	if msgObj.rc == 1000 then
		local info = DataTranslater.updateCityWarInfo(msgObj.dt.wab,DataManager.getCurUserWarInfo())
		DataManager.setCurUserWarInfo(info)
		if TheCountryWarFightUIPanel_netRefleshCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
			TheCountryWarFightUIPanel_netRefleshCall()
		end
	end
end

--6领取占领城池奖励
function Callback.War_drawStayRq(msgObj)
	if TheCountryWarFightUIPanel_getAwardNetCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		if msgObj.rc == 1000 then
			local heroList = msgObj.dt.dr.hls--获得的武将列表
			local equipList = msgObj.dt.dr.eqs--获得的装备列表
			local toolList = msgObj.dt.dr.tls--获得的材料列表
			
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
		TheCountryWarFightUIPanel_getAwardNetCall(msgObj)
	end
end

--7攻击城池
function Callback.War_attackCityRq(msgObj)
	if msgObj and msgObj.dt and msgObj.rc == 1000 and tonumber(msgObj.dt.st) == 2 then
		local fightResult = DataTranslater.tranWarFight(msgObj.dt)
		FightPer.saveFightResult(fightResult)
		if LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
			TheCountryWarFightUIPanel_fightCityCall(msgObj,fightResult) 
		end
	else
		if LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
			TheCountryWarFightUIPanel_fightCityCall(msgObj,nil) 
		end
	end
end

--8清除活动CD
function Callback.War_clearActionCDRq(msgObj)
	if TheCountryWarFightUIPanel_clearCdNetCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		TheCountryWarFightUIPanel_clearCdNetCall(msgObj)
	end
end

--9清除复活CD
function Callback.War_clearLiftCDRq(msgObj)
	if TheCountryWarFightUIPanel_clearLimitCDCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		TheCountryWarFightUIPanel_clearLimitCDCall(msgObj)
	end
end

--10推送城池状态
function Callback.War_pushAllCity(msgObj)
	if msgObj.rc == 1000 then
		local list = DataTranslater.tranCityInfo(msgObj.dt.cl)
		DataManager.setAllCityStatu(list)
		if TheCountryWarFightUIPanel_refleshAllCity and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
			TheCountryWarFightUIPanel_refleshAllCity()
		end
	end
end

--11推送单个战报
function Callback.War_pushBattle(msgObj)
	DataManager.addWarFight(msgObj.dt)
	if TheCountryWarFightUIPanel_fightResultCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		TheCountryWarFightUIPanel_fightResultCall()
	end
	if TheCountryWarFightUIPanel_fightRefleshData and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		TheCountryWarFightUIPanel_fightRefleshData()
	end
	if TheCountryWarRefightUIPanel_fightResultCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		TheCountryWarRefightUIPanel_fightResultCall()
	end
end

--12推送国战结束
function Callback.War_pushWarEnd(msgObj)
	if TheCountryWarFightUIPanel_warEndCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		TheCountryWarFightUIPanel_warEndCall()
	end
end

--13推送防守次数
function Callback.War_pushDefenseNum(msgObj)
	if msgObj.rc == 1000 then
		local dt = msgObj.dt 
		DataManager.setMyDefenseNum(dt.dn)
		if TheCountryWarFightUIPanel_refleshDefNum and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
			TheCountryWarFightUIPanel_refleshDefNum()
		end
	end
end

--获取奖励列表回调
function Callback.War_getAwardListRq(msgObj)
	if WarExchangeUIPanel_netReflesh and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		WarExchangeUIPanel_netReflesh(msgObj)
	end
end

--领取奖励
function Callback.War_exchangeRq(msgObj)
	if WarExchangeUIPanel_netGetAward and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then
		WarExchangeUIPanel_netGetAward(msgObj)
		if msgObj.rc == 1000 then
			local heroList = msgObj.dt.dr.hls--获得的武将列表
			local equipList = msgObj.dt.dr.eqs--获得的装备列表
			local toolList = msgObj.dt.dr.tls--获得的材料列表
			
			if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
			if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
			if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
		end
	end
end

--获取击杀排行榜
function Callback.War_getAttackRankListRq(msgObj)
	if msgObj.rc == 1000 then
		WarRankUIPanel_netCallRankList(DataTranslater.tranWarRankList(msgObj.dt.rl))
	else
		Tips("服务端返回："..msgObj.rc)
	end
end

--领取击杀奖励
function Callback.War_receiveRq(msgObj)
	if msgObj.rc == 1000 then
		local heroList = msgObj.dt.dr.hls--获得的武将列表
		local equipList = msgObj.dt.dr.eqs--获得的装备列表
		local toolList = msgObj.dt.dr.tls--获得的材料列表
		
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	if WarRankUIPanel_getAwardCall and LayerManager.IsLayerActive("TheCountryWarFightUIPanel") then 
		WarRankUIPanel_getAwardCall(msgObj)
	end
end

----------------------War end------------------

--推送用户战斗活动信息
function Callback.User_pushBattleStart(msgObj)
	DataManager.saveBattleStartBOList(msgObj.dt.bsb)
	Main_freshMenuData()
end


--获取奖励列表
function Callback.Activity_getReduceRebateRq(msgObj)
	if msgObj.rc == 1000 then
		if LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 27 then
			DailyConsumptionRebateUIPanel_getReduceRebateCall(DataTranslater.tranRebate(msgObj.dt))
		elseif LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 28 then
			TheCumulativeConsumptionRebateUIPanel_getReduceRebateCall(DataTranslater.tranRebate(msgObj.dt))
		end
	else
		Tips("活动配置异常")
	end
end

--领取奖励回调
function Callback.Activity_receiveReduceRebatesRq(msgObj)
	if msgObj.rc == 1000 then
		local heroList = msgObj.dt.dr.hls--获得的武将列表
		local equipList = msgObj.dt.dr.eqs--获得的装备列表
		local toolList = msgObj.dt.dr.tls--获得的材料列表
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	if LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 27 then
		DailyConsumptionRebateUIPanel_reward_CallBack(msgObj.rc,msgObj.dt)
	elseif LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 28 then
		TheCumulativeConsumptionRebateUIPanel_reward_CallBack(msgObj.rc,msgObj.dt)
	end
end

--招募返利奖励列表
function Callback.Activity_getTavernRebatesRq(msgObj)
	if msgObj.rc == 1000 then
		if LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 26 then
			if TheCumulativeRecruitmentRebateUIPanel_getReduceRebateCall then
				TheCumulativeRecruitmentRebateUIPanel_getReduceRebateCall(DataTranslater.tranRecruit(msgObj.dt))
			end
		elseif LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 25 then
			if DailyRecruitmentRebateUIPanel_getReduceRebateCall then
				DailyRecruitmentRebateUIPanel_getReduceRebateCall(DataTranslater.tranRecruit(msgObj.dt))
			end
		end
	else
		Tips("招募返利信息错误")
	end
end

--领取招募返利接口
function Callback.Activity_receiveTavernRebatesRq(msgObj)
	if msgObj.rc == 1000 then
		local heroList = msgObj.dt.dr.hls--获得的武将列表
		local equipList = msgObj.dt.dr.eqs--获得的装备列表
		local toolList = msgObj.dt.dr.tls--获得的材料列表
		if heroList then DataManager.insertHerosWithoutTranslate(heroList) end
		if equipList then DataManager.insertEquipmentsWithoutTranslate(equipList) end
		if toolList then DataManager.insertToolsWithoutTranslate(toolList) end
	end
	if LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 25 then
		DailyRecruitmentRebateUIPanel_reward_CallBack(msgObj.rc,msgObj.dt)
	elseif LayerManager.IsLayerActive("EventsUIPanel") and DataManager.getEventsPanelCurSlect() == 26 then
		TheCumulativeRecruitmentRebateUIPanel_reward_CallBack(msgObj.rc,msgObj.dt)
	end
end

	--小喇叭回调
	function Callback.System_sendMsgRq(msgObj)
		if msgObj.rc == 1000 then
			DataManager.removeToolListAfterMerge(100001,1)
		end
		if EquipmentPanel_netSendCall and LayerManager.IsLayerActive("EquipmentPanel") then
			EquipmentPanel_netSendCall(msgObj)
		end
	end
	
	--fb分享回调
function Callback.Task_notifyServerRq(msgObj)
	if AddFunsUIPanel_InsertTaskList and LayerManager.IsLayerActive("EventsUIPanel") then
		AddFunsUIPanel_InsertTaskList(msgObj.rc)
	end
end


----------------------------修神接口 start-----------------------------------
--获取塔列表
function Callback.Deify_getTowerListRq(msgObj)
	if RepairUIPanel_getTowerListCall and LayerManager.IsLayerActive("RepairUIPanel") then
		if msgObj.rc == 1000 then
			DataManager.saveRepairTowerData(msgObj.dt.twls)
			local repairInfo = {}
			repairInfo.cd = msgObj.dt.cd --修炼剩余时间
			repairInfo.utid = msgObj.dt.utid --用户正在修炼的塔，如果没有则utid = 0
			DataManager.saveRepairUserInfo(repairInfo)
		end
		RepairUIPanel_getTowerListCall(msgObj)
	end
end
--获取修炼室
function Callback.Deify_getRoomListRq(msgObj)
	if RepairRoomUIPanel_callRoomInfo and LayerManager.IsLayerActive("RepairRoomUIPanel") then
		if msgObj.rc == 1000 then
			local list = msgObj.dt.rol
			table.sort( list, function(v1,v2)return v1.ilu < v2.ilu end) --排序
			DataManager.saveRepairRoomInfo(list)--保存修炼室数据  暂存
			RepairRoomUIPanel_callRoomInfo(msgObj)
		else
			cclog("server return rc error rc="..msgObj.rc)
		end
	end
end
--占领修炼室
function Callback.Deify_occupyRq(msgObj)
	if RepairRoomUIPanel_holdRoomCallback and LayerManager.IsLayerActive("RepairRoomUIPanel") then
		if msgObj.rc == 1000 then
			local repairInfo = {}
			repairInfo.cd = msgObj.dt.cd --修炼剩余时间
			repairInfo.utid = msgObj.dt.utid --用户正在修炼的塔，如果没有则utid = 0
			DataManager.saveRepairUserInfo(repairInfo)
			local list = msgObj.dt.rol
			table.sort(list, function(v1,v2)return v1.ilu < v2.ilu end) --排序
			DataManager.saveRepairRoomInfo(list)--保存修炼室数据  暂存
		end
		RepairRoomUIPanel_holdRoomCallback(msgObj)
	end
end
--开启双倍收益
function Callback.Deify_doubleProfitRq(msgObj)
	if RepairRoomUIPanel_doubleCall and LayerManager.IsLayerActive("RepairRoomUIPanel") then
		if msgObj.rc == 1000 then
			local info = msgObj.dt.ro
			if not info then cclog("Callback.Deify_doubleProfitRq has a nil value(info)") end
			DataManager.updateRepairRoomInfo(info)
		end
		RepairRoomUIPanel_doubleCall(msgObj)
	end
end
--开启保护
function Callback.Deify_protectRq(msgObj)
	if RepairRoomUIPanel_protectedCall and LayerManager.IsLayerActive("RepairRoomUIPanel") then
		if msgObj.rc == 1000 then
			local info = msgObj.dt.ro
			if not info then cclog("Callback.Deify_protectRq has a nil value(info)") end
			DataManager.updateRepairRoomInfo(info)
		end
		RepairRoomUIPanel_protectedCall(msgObj)
	end
end
--神化魔将
function Callback.Deify_activateNodeRq(msgObj)
	if GodUIPanel_activeNodeCall and LayerManager.IsLayerActive("GodUIPanel") then
		if msgObj.rc == 1000 then
			DataManager.UpdateHeroInfo(msgObj.dt.hero)
		end
		GodUIPanel_activeNodeCall(msgObj)
	end
end
--获取状态
function Callback.Deify_getDeifyStatusRq(msgObj)
	if RepairRoomUIPanel_getStatuCall and LayerManager.IsLayerActive("RepairRoomUIPanel") then
		RepairRoomUIPanel_getStatuCall(msgObj)
	end
end

local index = 1
--推送战报
function Callback.Deify_pushReport(msgObj)
	if msgObj.rc == 1000 then
		local dt = msgObj.dt
		index = index + 1
		dt.id = index
		DataManager.saveRepairReportInfo(dt)
		if LayerManager.IsLayerActive("RepairRoomUIPanel") and RepairRoomUIPanel_refleshReport then
			RepairRoomUIPanel_refleshReport()
		end
		if LayerManager.IsLayerActive("RepairUIPanel") and RepairUIPanel_refleshReport then
			RepairUIPanel_refleshReport()
		end
	else
		cclog("function Callback.Deify_pushReport server return rc error rc = "..msgObj.rc)
	end
end

--推送塔消息
function Callback.Deify_pushTowerList(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveRepairTowerData(msgObj.dt.twls)
		if RepairUIPanel_refleshTower and LayerManager.IsLayerActive("RepairUIPanel") then
			RepairUIPanel_refleshTower()
		end
	else
		cclog("function Callback.Deify_pushTowerList server return rc error rc = "..msgObj.rc)
	end
end

--推送用户修炼状态
function Callback.Deify_pushDeifyStatus(msgObj)
	if msgObj.rc == 1000 then
		local info = DataManager.getRepairUserInfo()
		info.cd = 0
		DataManager.saveRepairUserInfo(info)
		if LayerManager.IsLayerActive("RepairUIPanel") and RepairUIPanel_refleshUserInfo then
			RepairUIPanel_refleshUserInfo()
		end
		if LayerManager.IsLayerActive("RepairRoomUIPanel") and RepairRoomUIPanel_refleshUserInfo then
			RepairRoomUIPanel_refleshUserInfo()
		end
	end
end

--推送修炼室消息
function Callback.Deify_pushRoomList(msgObj)
	if msgObj.rc == 1000 then
		local list = msgObj.dt.rol
		table.sort(list, function(v1,v2)return v1.ilu < v2.ilu end) --排序
		if msgObj.dt.twid == DataManager.getCurRepairTowerID() then
			DataManager.saveRepairRoomInfo(list)
			if LayerManager.IsLayerActive("RepairRoomUIPanel") and RepairRoomUIPanel_refleshRoomList then
				RepairRoomUIPanel_refleshRoomList()
			end
		end
	end
end

--推送修炼室信息
function Callback.Deify_pushProtected(msgObj)
	if msgObj.rc == 1000 then
		local list = msgObj.dt.rol
		table.sort(list, function(v1,v2)return v1.ilu < v2.ilu end) --排序
		if msgObj.dt.twid == DataManager.getCurRepairTowerID() then
			DataManager.saveRepairRoomInfo(list)
			if LayerManager.IsLayerActive("RepairRoomUIPanel") and RepairRoomUIPanel_refleshRoomList then
				RepairRoomUIPanel_refleshRoomList()
			end
		end
	end
end

--检测等级是否不足
function Callback.Deify_checkLevelRq(msgObj)
	if LayerManager.IsLayerActive("RepairUIPanel") and RepairUIPanel_enterRoomCallback then
		RepairUIPanel_enterRoomCallback(msgObj)
	end
end

--回调擂台赛战报
function Callback.Contest_getReportRq(msgObj)
	if ContestTrainUIPanel_reqReportCall and LayerManager.IsLayerActive("ContestMainUIPanel") then
		ContestTrainUIPanel_reqReportCall(msgObj)
	end
end


function Callback.Deify_buyDeifyTimeRq(msgObj)
	if msgObj.rc == 1000 then
		local info = DataManager.getRepairUserInfo()
		info.cd = msgObj.dt.ro.dtm
		DataManager.saveRepairUserInfo(info)
		DataManager.updateRepairRoomInfo(msgObj.dt.ro)
	end
	if LayerManager.IsLayerActive("RepairUIPanel") and RepairUIPanel_buyPairTimeCall then
		RepairUIPanel_buyPairTimeCall(msgObj)
	end

	if LayerManager.IsLayerActive("RepairRoomUIPanel") and RepairRoomUIPanel_buyPairTimeCall then
		RepairRoomUIPanel_buyPairTimeCall(msgObj)
	end
end

--保存
function Callback.Equipment_savePolishRq(msgObj)
	if msgObj.rc == 1000 then
		local data = {}
		data.eq = msgObj.dt.eq
		data.hero = msgObj.dt.hero
		DataManager.UpdateEquipmentAndHeroInfoAfterUpgrade(data)
	end
	if LayerManager.IsLayerActive("EquimentConcisionUIPanel") and EquimentConcisionUIPanel_saveAttCall then
		EquimentConcisionUIPanel_saveAttCall(msgObj)
	end
end


function Callback.Equipment_polishRq(msgObj)
	if LayerManager.IsLayerActive("EquimentConcisionUIPanel") and EquimentConcisionUIPanel_polishCall then
		if msgObj.rc == 1000 then
			local polishInfo = StaticDataManager.getSystemPolishConsumeByType(msgObj.dt.tp)
			DataManager.removeToolListAfterMerge(11068,polishInfo.polishStone)--扣除洗练石
		end
		EquimentConcisionUIPanel_polishCall(msgObj)
	end
end

--神器战斗回调
function Callback.Deify_deifyBattleRq(msgObj)
	local fightResult = DataTranslater.tranFightResult(msgObj.dt)
    if msgObj.rc == 1000 then
        --保存战斗结果
        FightPer.saveFightResult(fightResult)
    end
    CampaignGodUIPanel_fightRq(msgObj,fightResult)
end


--神器锻造
function Callback.Deify_forgeRq(msgObj)
	if msgObj.rc == 1000 then
		local data = {}
		data.eq = msgObj.dt.eq
		data.hero = msgObj.dt.hbo
		DataManager.UpdateEquipmentAndHeroInfoAfterUpgrade(data)
		DataManager.removeToolListAfterMerge(msgObj.dt.ntid,msgObj.dt.nan)
	end
	if LayerManager.IsLayerActive("ArtifactForgingUIPanel") and ArtifactForgingUIPanel_forgeCall then
		ArtifactForgingUIPanel_forgeCall(msgObj)
	end
end

--进入锻造界面
function Callback.Deify_forgePreRq(msgObj)
	if ArtifactForgingUIPanel_forgePreCall and LayerManager.IsLayerActive("ArtifactForgingUIPanel") then
		ArtifactForgingUIPanel_forgePreCall(msgObj)
	end
end

--进入注灵界面
function Callback.Deify_animaPreRq(msgObj)
	if ZhuLingUIPanel_zhulingPre and LayerManager.IsLayerActive("ZhuLingUIPanel") then
		ZhuLingUIPanel_zhulingPre(msgObj)
	end
end

--注灵
function Callback.Deify_animaRq(msgObj)
	if msgObj.rc == 1000 then
		local data = {}
		data.eq = msgObj.dt.eq
		data.hero = msgObj.dt.hbo
		DataManager.UpdateEquipmentAndHeroInfoAfterUpgrade(data)
		if msgObj.dt.uid ~= 0 then
			DataManager.removeToolListAfterMerge(msgObj.dt.ugid,msgObj.dt.unm) --移除灵石
		end
		if msgObj.dt.suid ~= 0 then
			DataManager.removeToolListAfterMerge(msgObj.dt.suid,msgObj.dt.stn) --移除消耗成功率道具
		end
		if msgObj.dt.pid ~= 0 then
			DataManager.removeToolListAfterMerge(msgObj.dt.pid,msgObj.dt.ptn)  --移除消耗保护道具
		end
	end
	if ZhuLingUIPanel_zhulingCall and LayerManager.IsLayerActive("ZhuLingUIPanel") then
		ZhuLingUIPanel_zhulingCall(msgObj)
	end
end

--推送金币套餐        
function Callback.User_pushMonthlyCard(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveMonthlyCard(msgObj.dt.mc)
	end
	if LayerManager.IsLayerActive("StoreUIPanel") and StoreUIPanel_serverRefleshCall then
		StoreUIPanel_serverRefleshCall()
	end
end

----------------------------修神接口  end------------------------------------
----------------------帮派模块-----------------------------
--进入帮派
function Callback.Faction_enterFactionRq(msgObj)
	if msgObj.rc == 1000 then
		--保存数据
		DataManager.saveFactionInfo(msgObj.dt)
		if LayerManager.IsLayerActive("FactionUIPanel") and FactionUIPanel_getFactionCallback then
			FactionUIPanel_getFactionCallback()
		end
	end
end

--获取更多帮派
function Callback.Faction_getFactionListByPageRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.addFactionInfoByList(msgObj.dt.fls)
		if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionListUIPanel" then
			FactionListUIPanel_getMoreFactionListCallback(msgObj.rc)
		end
		if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionOwnListUIPanel" then
			FactionOwnListUIPanel_getMoreFactionListCallback(msgObj.rc)
		end
	end
end

--申请加入帮派
function Callback.Faction_applyForFactionRq(msgObj)
	if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionListUIPanel" then
		FactionListUIPanel_applyFactionCall(msgObj)
	end
end

--创建帮派
function Callback.Faction_createFactionRq(msgObj)
	if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionListUIPanel" then
		if FactionListUIPanel_createNetCall then
			FactionListUIPanel_createNetCall(msgObj)
		end
	end
end

--退出帮派
function Callback.Faction_quitFactionRq(msgObj)
	if LayerManager.IsLayerActive("FactionUIPanel") and FactionOwnUIPanel_exitFactionCall then
		FactionOwnUIPanel_exitFactionCall(msgObj)
	end
end

--保存帮派公告
function Callback.Faction_saveFactionNoticeRq(msgObj)
	if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionHomePageUIPanel" then
		if msgObj.rc == 1000 then
			DataManager.updateUserFactionNotice(msgObj.dt.fn)
		end
		FactionHomePageUIPanel_saveCall(msgObj)
	end
end

--开除用户
function Callback.Faction_kickFactionRq(msgObj)
	if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionMemberUIPanel" then
		if msgObj.rc == 1000 then
			DataManager.removeFactionMemberList(msgObj.dt)
		end
		FactionMemberUIPanel_kickMemberCall(msgObj)
	end
end

--申请处理回调
function Callback.Faction_approveAddFactionRq(msgObj)
	if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionApplyUIPanel" then
		if msgObj.dt.flag == 1 then
			local info = DataManager.getFactionApplyInfoByPlayerId(msgObj.dt.pid)
			DataManager.addFactionMemberByListWithTran(info)
		end
		if msgObj.rc == 1000 then
			DataManager.removeFactionApplyList(msgObj.dt)
		end
		FactionApplyUIPanel_dealWithApplyCall(msgObj)
	end
end

--发送消息回调
function Callback.Chat_sendMessageRq(msgObj)
	if LayerManager.IsLayerActive("FactionUIPanel") and DataManager.getCurInterface() == "FactionChatUIPanel" then
		FactionChatUIPanel_sendCall(msgObj)
	end
end

--推送新的消息
function Callback.Chat_pushChatInfo(msgObj)
	if msgObj.rc == 1000 then
		local msg = DataTranslater.tranMsg(msgObj.dt.cbo)
		MsgManager.pushMsg(msg)
		if LayerManager.IsLayerActive("FactionUIPanel") then
			 if DataManager.getCurInterface() == "FactionChatUIPanel" and FactionChatUIPanel_netReflesh then
			 	FactionChatUIPanel_netReflesh()
			 else
			 	DataManager.saveNewMsg(1)
			 	if FactionOwnUIPanel_showNotice then
			 		FactionOwnUIPanel_showNotice()
			 	end
			 end
		else
			DataManager.saveNewMsg(1)
		end
	end
end

function Callback.Faction_pushFactionApplyTips(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveFunctionTips(true)
		Main_freshMenuData()
	end
end

--帮派解散
function Callback.Faction_pushDissolveFaction(msgObj)
	if msgObj.rc == 1000 then
		if LayerManager.IsLayerActive("FactionUIPanel") and FactionUIPanel_disposeFaction then
			FactionUIPanel_disposeFaction()
		end
	end
end

-- 进入武魂界面
function Callback.Soul_enterRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveHeroSoulList(msgObj.dt.sls)
		DataManager.saveSoulExpNum(msgObj.dt.exp)
		DataManager.saveHeroSoulData(msgObj.dt)
	end
	if LayerManager.IsLayerActive("HeroSoulOutPutUIPanel") and HeroSoulOutPutUIPanel_enterRq then
		HeroSoulOutPutUIPanel_enterRq(msgObj)
	end	
end

-- 武魂召唤法师
function Callback.Soul_callRq(msgObj)
	if LayerManager.IsLayerActive("HeroSoulOutPutUIPanel") and HeroSoulOutPutUIPanel_callRq then
		HeroSoulOutPutUIPanel_callRq(msgObj.rc)
	end	 
end

-- 武魂一键拾取
function Callback.Soul_pickupRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveSoulExpNum(msgObj.dt.exp)--更新武魂经验
		if msgObj.dt and msgObj.dt.pls then --删除武魂
			for k,v in pairs(msgObj.dt.pls) do
				DataManager.removeHeroSoul(v)
			end
		end
		if msgObj.dt and msgObj.dt.sls then --把武魂放入背包
			for k,v in pairs(msgObj.dt.sls) do
				DataManager.putHeroSoulinBag(v)
			end
		end		
	end
	if LayerManager.IsLayerActive("HeroSoulOutPutUIPanel") and HeroSoulOutPutUIPanel_pickupRq then
		HeroSoulOutPutUIPanel_pickupRq(msgObj)
	end	
end

-- 武魂炼制武魂
function Callback.Soul_autoRefineRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt.sls then
			for k,v in pairs(msgObj.dt.sls) do
				DataManager.addHeroSoul(v)
			end
		end	
	end
	if LayerManager.IsLayerActive("HeroSoulOutPutUIPanel") and HeroSoulOutPutUIPanel_autoRefineRq then
		HeroSoulOutPutUIPanel_autoRefineRq(msgObj)
	end	
end

-- 武魂转为经验
function Callback.Soul_sellRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveSoulExpNum(msgObj.dt.exp)
	end	
	if LayerManager.IsLayerActive("HeroSoulBagUIPanel") and HeroSoulBagUIPanel_sellRq then
		HeroSoulBagUIPanel_sellRq(msgObj)
	end		
end

-- 武魂升级
function Callback.Soul_upgradRq(msgObj)
	if msgObj.rc == 1000 then
		DataManager.saveSoulExpNum(msgObj.dt.exp)
		DataManager.updateHeroSoul(msgObj.dt.sl)
		if msgObj.dt.hl then
			DataManager.UpdateHeroInfo(msgObj.dt.hl)
		end	
	end	
	if HeroSoulUpgradeUIPanel_upgradRq then
		HeroSoulUpgradeUIPanel_upgradRq(msgObj)
	end	
end

-- 武魂穿戴
function Callback.Soul_dressRq(msgObj)
	if msgObj.rc == 1000 then
		if msgObj.dt.hl then
			for k,v in pairs(msgObj.dt.hl) do
				DataManager.UpdateHeroInfo(v)
			end
		end
		if msgObj.dt.usid then
		   local info = DataManager.getHeroSoulById(msgObj.dt.usid)
		   if info then
			   info.userHeroId = msgObj.dt.uhid
			   info.pos = msgObj.dt.pos
			   DataManager.dressHeroSoul(info)
		   end
		end
		if msgObj.dt.uusid then
			DataManager.unloadHeroSoul(msgObj.dt.uusid)
		end 	
	end
	if LayerManager.IsLayerActive("SelectHeroSoulUIPanel") and SelectHeroSoulUIPanel_dressRq then
		SelectHeroSoulUIPanel_dressRq(msgObj)
	end		
end

--武魂卸载
function Callback.Soul_unloadRq(msgObj)
 	if msgObj.rc == 1000 then
 		if msgObj.dt.hl then
 			DataManager.UpdateHeroInfo(msgObj.dt.hl)
 		end	
 		if msgObj.dt.usid then
 			DataManager.unloadHeroSoul(msgObj.dt.usid)
 		end	
 	end
 	if LayerManager.IsLayerActive("HeroSoulBagUIPanel") and HeroSoulBagUIPanel_unloadRq then
		HeroSoulBagUIPanel_unloadRq(msgObj)
	end		
end 

local callback_list={
	["System.getAnnouncementRq"] = function(reply) if SGHRNoticeReply then SGHRNoticeReply(reply) end end,
	["User.pushUserData"] = Callback.User_pushUserData,
	["User.pushMidnightData"] = Callback.User_pushMidnightData,
	["User.pushMonthlyCard"] = Callback.User_pushMonthlyCard,
	["User.loginRq"] = Callback.User_loginRq,
	["Activity.recivePowerRq"] = Callback.Activity_recivePowerRq,
	["Activity.getReciveInfoRq"] = Callback.Activity_getReciveInfoRq,
	["Activity.checkInRq"] = Callback.Activity_checkInRq,
	["Activity.commentRq"] = Callback.Activity_commentRq,
	["Activity.getHeroExchangeListRq"] = Callback.Activity_getHeroExchangeListRq,
	["Activity.heroExchangeRq"] = Callback.Activity_heroExchangeRq,
	["Equipment.loadEquipmentsRq"] = Callback.Equipment_loadEquipmentsRq,
	["Equipment.sellRq"] = Callback.Equipment_sellRq,
	["Equipment.upgradeRq"] = Callback.Equipment_upgradeRq,
	["Equipment.upgradePreRq"] = Callback.Equipment_upgradePreRq,
	["Equipment.mergeRq"] = Callback.Equipment_mergeRq,
	["Equipment.mergePreRq"] = Callback.Equipment_mergePreRq,
	["Equipment.autoUpgradeRq"] = Callback.Equipment_autoUpgradeRq,
	["Tavern.drawRq"] = Callback.Tavern_drawRq,
	["Tavern.pushTavernInfo"] = Callback.Tavern_updateList,
	["Activity.receiveVipGiftBagRq"] = Callback.Activity_receiveVipGiftBagRq,
	["Activity.receiveGiftBagRq"] = Callback.Activity_receiveGiftBagRq,
	["Activity.getGiftBagStatusRq"] = Callback.Activity_getGiftBagStatusRq,
	["Activity.receiveFirstPayGiftBagRq"] = Callback.Activity_receiveFirstPayGiftBagRq,
	["Hero.upgradePreRq"] = Callback.Hero_UpgradePreRq,
	["Hero.upgradeRq"] = Callback.Hero_upgradeRq,
	["Hero.devourRq"] = Callback.Hero_devourRq,
	["Hero.sellRq"] = Callback.Hero_sellHerosRq,
	["Hero.pushTools"] = Callback.Hero_pushTools,
	["Task.receiveRq"] = Callback.Task_receiveRq,
	["Equipment.dressRq"] = Callback.Equipment_dressRq,
	["Embattle.changeRq"] = Callback.Embattle_changeRq,
    ["Battle.fightRq"] = Callback.Battle_FightRq,	
	["Battle.passRq"] = Callback.Battle_passRq,	
 	["Hero.devourPreRq"] = Callback.Hero_devourPreRq,
    ["User.pushUser"] = Callback.User_pushUser,
	["error"] = Callback.Error,
	["Task.pushTask"] = Callback.Task_pushTask,
	--["Scene.pushForces"] = Callback.Scene_pushForces,接口已作废
	["User.createRq"] = Callback.User_createRq,
	["User.getStarterGuideRq"] = function(msg)
        require("StarterGuide")
        StarterGuide.onStatus(msg)
    end,
	["User.checkNameRq"] = Callback.Username_checkRq,
    ["User.resumePowerRq"] = Callback.User_resumePowerRq,
    ["Pk.loadPlayersRq"] = Callback.Pk_loadPlayersRq,
    ["Pk.loadRankRq"] = Callback.Pk_loadRankRq,
    ["Pk.enterPkRq"] = Callback.Pk_enterPkRq,
    ["Pk.groupEnterPkRq"] = Callback.Pk_groupEnterPkRq,

    ["System.pushMsg"] = Callback.System_pushMsg,
    ["Pk.exchangeRq"] = Callback.Pk_exchangeRq,
	["Pk.batchExchangeRq"] = Callback.Pk_exchangeRq,
	["Pk.attackAbleJumpRq"] = Callback.Pk_attackAbleJumpRq,
	["Pk.buyPkTimesRq"] = Callback.Pk_buyPkTimesRq,
	["Pk.showGroupTenRq"] = Callback.Pk_showGroupTenRq,
    ["Pk.showTotalTenRq"] = Callback.Pk_showTotalTenRq,
    ["Pk.showGroupAwardLogRq"] = Callback.Pk_showGroupAwardLogRq,
    ["Pk.receiveAwardRq"] = Callback.Pk_receiveAwardRq,
    ["Pk.showGroupRq"] = Callback.Pk_showGroupRq,

	

	["User.buyCopperRq"] = Callback.User_buyCopperRq,
	["User.buyBagRq"] = Callback.User_buyBagRq,
	["User.buyVipRq"] = Callback.User_buyVipRq,
    ["User.reLoginRq"] = Callback.User_reLoginRq,
	["Rank.getRanksRq"] = Callback.Rank_getRanksRq,
	["System.getTimeRq"] = Callback.System_getTimeRq,

	--扫荡系列请求回调
    ["Scene.sweepRq"] = Callback.Scene_sweepRq,
	["Scene.finishSweepRq"] = Callback.Scene_finishSweepRq,
	["Scene.stopSweepRq"] = Callback.Scene_stopSweepRq,
	["Scene.receiveSweepRq"] = Callback.Scene_receiveSweepRq,
	["Scene.pushSweepInfo"] = Callback.Scene_pushSweepInfo,
	["Scene.resetForcesTimesRq"] = Callback.Scene_resetForcesTimesRq,
	["Scene.loadForcesRq"] = Callback.Scene_loadForcesRq,
	["Scene.assaultRq"] = function(msg) require("EliteExtras"); EliteExtras.chapterReply(msg, true) end,
	["Scene.resetEliteRq"] = function(msg) require("EliteExtras"); EliteExtras.chapterReply(msg, false) end,
	["Scene.eliteStatusRq"] = function(msg) require("EliteExtras"); EliteExtras.statusReply(msg) end,
	["Boss.challengeEliteRq"] = function(msg) require("EliteExtras"); EliteExtras.bossReply(msg) end,
	["Soul.enterRq"] = Callback.Soul_enterRq,
	["Soul.pickupRq"] = Callback.Soul_pickupRq,
	["Soul.autoRefineRq"] = Callback.Soul_autoRefineRq,
	["Soul.callRq"] = Callback.Soul_callRq,
	["Soul.dressRq"] = Callback.Soul_dressRq,
	["Soul.unloadRq"] = Callback.Soul_unloadRq,
	["Soul.upgradRq"] = Callback.Soul_upgradRq,
	["Soul.sellRq"] = Callback.Soul_sellRq,

	-- 获取活动副本攻打次数回调
	["Scene.getForcesTimesRq"] = Callback.Scene_getForcesTimesRq,

	--打开宝箱
	["Tool.openGiftBoxRq"] = Callback.Tool_openGiftBoxRq,
	--获取扫荡状态
	["Scene.getSweepStatusRq"] = Callback.getSweepStatusRq,
	["Mall.buyRq"] = Callback.buyRq,	--购买商品
	["Mall.getMallListRq"] = Callback.getMallListRq,	--获取商品列表

	--获取活动列表
	["Activity.getDisplayAcitvityRq"] = Callback.Activity_getDisplayAcitvityRq,
	["Activity.getActivityTaskListRq"] = Callback.Activity_getActivityTaskListRq,	--查询活跃度完成列表
	["Activity.receiveActivityRewardRq"] = Callback.Activity_receiveActivityRewardRq,	--领取活跃度奖励
	--领取在线奖励
	["Activity.receiveOnlineGiftBagRq"] = Callback.receiveOnlineGiftBagRq,	--获取商品列表	
	
	--元宝刷新武将
	["Activity.refreshHeroListRq"] = Callback.Activity_refreshHeroListRq,
	
	--兑换武将碎片
	["Hero.exchangeShardRq"] = Callback.Hero_exchangeShardRq,
	
	--学习技能
	["Hero.studySkillRq"] = Callback.Hero_studySkillRq,
	--读取上次技能训练结果
	["Hero.getTrainListRq"] = Callback.Hero_getTrainListRq,
	--技能训练
	["Hero.trainSkillRq"] = Callback.Hero_trainSkillRq,
	--技能训练放弃
	["Hero.trainSkillCancelRq"] = Callback.Hero_trainSkillCancelRq,
	--技能训练保存
	["Hero.trainSkillSaveRq"] = Callback.Hero_trainSkillSaveRq,
	--技能遗忘
	["Hero.forgetSkillRq"] = Callback.Hero_forgetSkillRq,
	--技能升级
	["Hero.upgradeSkillRq"] = Callback.Hero_upgradeSkillRq,
	--武将解锁
	["Hero.unlockHeroRq"] = Callback.Hero_unlockHeroRq,
	--武将锁定
	["Hero.lockHeroRq"] = Callback.Hero_lockHeroRq,

	["Tower.enterRq"] = Callback.Tower_enterRq,--进入转生塔
	["Tower.openBoxRq"] = Callback.Tower_openBoxRq,--用户在转生塔中打开宝箱
	["Tower.usePowerRq"] = Callback.Tower_usePowerRq,--用户在转生塔中行动消耗体力
	["Tower.enterFloorRq"] = Callback.Tower_enterFloorRq,--进入转生塔关卡
	["Tower.resetRq"] = Callback.Tower_resetRq,--重置爬塔
	["Tower.fightRq"] = Callback.Tower_fightRq,--爬塔战斗回调
	["Arena.pushRank"] = Callback.Arena_pushRankRq,--推送连胜排行榜信息
	["Arena.pushUserInfo"] = Callback.Arena_pushUserInfoRq, --推送用户个人信息
	["Arena.pushBattle"] = Callback.Arena_pushBattleRq, --推送战斗
	["Arena.pushBattleRecord"] = Callback.Arena_pushBattleRecordRq, --推送战斗记录
	["Arena.pushReward"] = Callback.Arena_pushRewardRq, --推送奖励结算结果
	
	["Arena.enterRq"] = Callback.Arena_enterRq, --进入活动
	["Arena.quitRq"] = Callback.Arena_quitRq, --退出活动
	["Arena.encourageRq"] = Callback.Arena_encourageRq, --战斗鼓舞
	["Arena.matcherRq"] = Callback.Arena_matcherRq, --战斗排队

	--Boss关卡
	["Boss.getUserBossRq"] = Callback.Boss_getUserBossRq,	--获取用户Boss信息	
    ["Boss.pushUserBoss"] = Callback.Boss_pushUserBoss, --推送用户Boss信息
	["Boss.createTeamRq"] = Callback.Boss_createTeamRq,	--创建队伍
	["Boss.quickStartRq"] = Callback.Boss_quickStartRq,	--快速开始
	["Boss.joinTeamRq"] = Callback.Boss_joinTeamRq,	--加入队伍
	["Boss.pushAppear"] = Callback.Boss_pushAppear,		--开启Boss接口回调(推送)
	["Boss.pushDisappear"] = Callback.Boss_pushDisappear,	--关闭Boss接口回调(推送)
    ["Boss.pushJoinTeam"] = Callback.Boss_pushJoinTeam,		--单个玩家加入(推送)
    ["Boss.pushExitTeam"] = Callback.Boss_pushExitTeam,     --单个玩家退出(推送)
    ["Boss.pushKickoutTM"] = Callback.Boss_pushKickoutTM,   --某个玩家被踢出队伍(推送)
	["Boss.exitTeamRq"] = Callback.Boss_exitTeamRq,	--离开队伍
    ["Boss.pushDismissTeam"] = Callback.Boss_pushDismissTeam,	--小队解散
	["Boss.kickoutTeamMemberRq"] = Callback.Boss_kickoutTeamMemberRq,	--踢人
	["Boss.resetCooldownRq"] = Callback.Boss_resetCooldownRq,	--付费取消冷却请求
	["Boss.challengeBossRq"] = Callback.Boss_challengeBossRq,	--Boss战斗请求
	["Boss.pushPrepareToFight"] = Callback.Boss_pushPrepareToFight,	--Boss战斗
    ["Boss.quickSwappingRq"] = Callback.Boss_quickSwappingRq, --快速更换队伍
    ["Boss.pushUpdatedTeamInfo"] = Callback.Boss_pushUpdatedTeamInfo, --更新挑战boss队伍列表
    ["Boss.getTeamsRq"] = Callback.Boss_getTeamsRq, --获取挑战boss队伍列表

	["Hero.contractTransformRq"] = Callback.Hero_contractTransformRq,--契约转生
	["Hero.heroTransformRq"] = Callback.Hero_heroTransformRq,--相同武将
	["Hero.transformPreRq"] = Callback.Hero_transformPreRq, --转生预览
	["Boss.pushFightResult"] = Callback.Boss_pushFightResult,	--Boss封印结果
	["Activity.toolExchangeRq"] = Callback.Activity_toolExchangeRq,--物品兑换

	["Activity.getUserOncePayRewardsRq"] = Callback.Activity_getUserOncePayRewardsRq,	--查询单笔充值列表
	["Activity.getUserTotalPayRewardsRq"] = Callback.Activity_getUserTotalPayRewardsRq,	--查询累计充值列表
	["Activity.toolExchangeCountRq"] = Callback.Activity_toolExchangeCountRq,--物品兑换计数
	["Activity.receiveOncePayRewardRq"] = Callback.Activity_ReceiveOncePayGiftBagRq,	--单笔充值领取奖励
	["Activity.receiveTotalPayRewardRq"] = Callback.Activity_ReceiveTotalPayGiftBagRq,	--累计充值领取奖励
	["Activity.receiveTotalDayPayRewardRq"] = Callback.Activity_receiveTotalDayPayRewardRq,	--领取积累充值领取奖励
	["Activity.getUserTotalDayPayRewardsRq"] = Callback.Activity_getUserTotalDayPayRewardsRq,	--积累充值领取奖励 列表    
	["Activity.pushTotalDayPayReward"] = Callback.Activity_pushTotalDayPayReward,	--推送积天充值      
	["Activity.receiveRookieGuideGiftBagRq"] = Callback.Activity_receiveRookieGuideGiftBagRq,	--新手引导礼包领取

	
	["User.recordGuideStepRq"]  = Callback.User_recordGuideStepRq,--条件触发的
	
	--邮件
	["Email.getListRq"]  = Callback.Email_getListRq,
	["Email.readRq"]  = Callback.Email_readRq,
	["Email.receiveRq"]  = Callback.Email_receiveRq,
	["Email.deleteRq"]  = Callback.Email_deleteRq,
	["Email.deleteAllRq"] = Callback.Email_deleteAllRq,
	["Email.pushNewEmail"] = Callback.Email_pushNewEmail,


	["Hero.inheritRq"] = Callback.Hero_inheritRq,	--武将传承升级
	["Hero.inheritPreRq"] = Callback.Hero_inheritPreRq,	--武将传承预览

	["Hero.bloodSacrificeRq"] = Callback.Hero_bloodSacrificeRq,	--武将血祭
	["Hero.bloodSacrificePreRq"] = Callback.Hero_bloodSacrificePreRq,--武将血祭预览
	
	["ActivityDraw.drawDataRq"] = Callback.ActivityDraw_drawData,--感恩节抽奖 积分 幸运珠数据
	["ActivityDraw.drawRq"] = Callback.ActivityData_draw,--感恩节抽奖获取道具
	["ActivityDraw.drawRankRq"]= Callback.ActivityData_drawRank,--感恩节抽奖积分排行榜

	--用户邀请码
	["User.checkCodeRq"] = Callback.User_checkCodeRq, --检测用户邀请码是否正确
	["User.invitedRq"] = Callback.User_invitedRq,       --带邀请码注册
	["System.getApkUrlRq"] = Callback.System_getApkUrlRq,       --apk分享地址

	--七天连续登陆礼包
	["Activity.getLoginRewardListRq"] = Callback.Activity_getLoginRewardListRq,--礼包列表
	["Activity.getLoginRewardRq"] = Callback.Activity_getLoginRewardRq, --领取礼包


	--三十天登陆礼包
	["Activity.get30LoginRewardInfoRq"] = Callback.Activity_get30LoginRewardInfoRq,--30天礼包状态列表
	["Activity.receive30LoginRewardRq"] = Callback.Activity_receive30LoginRewardRq,--30天礼包领取
	["Activity.get30LoginRewardGiftRq"] = Callback.Activity_get30LoginRewardGiftRq,--30天礼包信息列表


	--时限奖励
	["Activity.getLimOnlineRewardListRq"] = Callback.Activity_getLimOnlineRewardListRq,--获取奖励列表
	["Activity.getLimOnlineRewardRq"] = Callback.Activity_getLimOnlineRewardRq,--获取奖励列表

	--擂台赛
	["Contest.getStatusRq"] = Callback.Contest_getStatusRq,--读取擂台赛状态
	["Contest.enterRegRq"] = Callback.Contest_enterRegRq, --擂台赛报名界面调用接口
	["Contest.registerRq"] = Callback.Contest_registerRq,--报名接口
	["Contest.enterVersusRq"] = Callback.Contest_enterVersusRq,--进入对战和下注界面
	["Contest.enterRecRewardRq"] = Callback.Contest_enterRecRewardRq,--进入领奖界面
	["Contest.getLastSessionRankRq"] = Callback.Contest_getLastSessioRankRq,--排名接口
	["Contest.recRewardRq"] = Callback.Contest_recRewardRq,--领取奖励
	["Contest.betRq"] = Callback.Contest_betRq,--下注回调
	["Contest.pushBet"] = Callback.Contest_pushBet,--推送下注信息
	["Contest.pushUserReg"] = Callback.Contest_pushUserReg,--推送用户报名信息
	["Contest.pushStatus"] = Callback.Contest_pushStatus,--推送总状态接口
	["Contest.pushRoundFinished"] = Callback.Contest_pushRoundFinished,--推送战报完成
	["Contest.getRoundResultRq"] = Callback.Contest_getRoundResultRq,--获取战报信息
	["Contest.getUserInfoRq"] = Callback.Contest_getUserInfoRq,



	--国战
	["War.enterRq"] = Callback.War_enterRq,--1进入国战回调
	["War.chooseRq"] = Callback.War_chooseRq,--2选择国家回调
	["War.drawStayRq"] = Callback.War_drawStayRq,--3领取奖励回调
	["War.attackCityRq"] = Callback.War_attackCityRq,--4攻打城池回调
	["War.clearActionCDRq"] = Callback.War_clearActionCDRq,--5清除行动CD回调
	["War.clearLiftCDRq"] = Callback.War_clearLiftCDRq,--6清除复活CD回调
	["War.inspireRq"] = Callback.War_inspireRq,--7鼓舞回调
	["War.lookRq"] = Callback.War_lookRq,--8侦查回调
	["War.getCDAndAttackNumRq"] = Callback.War_getCDAndAttackNumRq,--9冷切CD和攻击胜利次数总接口
	["War.pushAllCity"] = Callback.War_pushAllCity,--10推送所有城池状态
	["War.pushWarEnd"] = Callback.War_pushWarEnd,--11推送国战结束
	["War.pushDefenseNum"] = Callback.War_pushDefenseNum,--12推送防守次数
	["War.pushBattle"] = Callback.War_pushBattle,--13推送战报（单个）
	["War.getAwardListRq"] = Callback.War_getAwardListRq,--请求
	["War.exchangeRq"] = Callback.War_exchangeRq,--兑换接口
	["User.pushBattleStart"] = Callback.User_pushBattleStart,--推送战斗活动信息
	["War.getAttackRankListRq"] = Callback.War_getAttackRankListRq,--获取排行榜列表
	["War.receiveRq"] = Callback.War_receiveRq,--领取击杀奖励

	--返利接口
	["Activity.getReduceRebateRq"] = Callback.Activity_getReduceRebateRq,--返利回调
	["Activity.receiveReduceRebatesRq"] = Callback.Activity_receiveReduceRebatesRq,--领取奖励回调
	["Activity.getTavernRebatesRq"] = Callback.Activity_getTavernRebatesRq,--招募返利接口
	["Activity.receiveTavernRebatesRq"] = Callback.Activity_receiveTavernRebatesRq,--领取招募返利接口

	--小喇叭接口
	["System.sendMsgRq"] = Callback.System_sendMsgRq,--发送小喇叭回调
	["Task.notifyServerRq"] = Callback.Task_notifyServerRq,--fb分享回调



	----------------神将接口回调 start-----------------------------------
	["Deify.getTowerListRq"] = Callback.Deify_getTowerListRq, --回调获取修炼塔
	["Deify.getRoomListRq"] = Callback.Deify_getRoomListRq, --回调获取修炼室
	["Deify.occupyRq"] = Callback.Deify_occupyRq,--回调占领修炼室
	["Deify.doubleProfitRq"] = Callback.Deify_doubleProfitRq,--回调开启双倍效益
	["Deify.protectRq"] = Callback.Deify_protectRq,--回调开启保护
	["Deify.activateNodeRq"] = Callback.Deify_activateNodeRq,--回调神化魔将
	["Deify.getDeifyStatusRq"] = Callback.Deify_getDeifyStatusRq,--状态回调
	["Deify.pushReport"] = Callback.Deify_pushReport,--推送战报
	["Deify.pushTowerList"] = Callback.Deify_pushTowerList,--推送塔信息
	["Deify.pushDeifyStatus"] = Callback.Deify_pushDeifyStatus,--推送用户信息
	["Deify.pushRoomList"] = Callback.Deify_pushRoomList,--推送修炼室信息
	["Deify.pushProtected"] = Callback.Deify_pushProtected,--推送修炼室信息
	["Deify.checkLevelRq"] = Callback.Deify_checkLevelRq,--检测等级
	["Deify.buyDeifyTimeRq"] = Callback.Deify_buyDeifyTimeRq,--购买时间
	----------------神将接口回调   end-----------------------------------


	["Contest.getReportRq"] = Callback.Contest_getReportRq,--回调擂台赛获取战报


	--装备洗练接口回调
	["Equipment.savePolishRq"] = Callback.Equipment_savePolishRq,--保存属性
	["Equipment.polishRq"] = Callback.Equipment_polishRq,--洗练属性



	--战斗回调
	["Deify.deifyBattleRq"] = Callback.Deify_deifyBattleRq,
	["Deify.forgeRq"] = Callback.Deify_forgeRq,--锻造
	["Deify.forgePreRq"] = Callback.Deify_forgePreRq,--进入锻造页面
	["Deify.animaPreRq"] = Callback.Deify_animaPreRq,--进入注灵页面
	["Deify.animaRq"] = Callback.Deify_animaRq,--锻造
		-------------------帮派模块-----------------------
	["Faction.enterFactionRq"] = Callback.Faction_enterFactionRq,
	["Faction.getFactionListByPageRq"] = Callback.Faction_getFactionListByPageRq,
	["Faction.applyForFactionRq"] = Callback.Faction_applyForFactionRq,
	["Faction.createFactionRq"] = Callback.Faction_createFactionRq,
	["Faction.quitFactionRq"] = Callback.Faction_quitFactionRq,
	["Faction.saveFactionNoticeRq"] = Callback.Faction_saveFactionNoticeRq,
	["Faction.kickFactionRq"] = Callback.Faction_kickFactionRq,
	["Faction.approveAddFactionRq"] = Callback.Faction_approveAddFactionRq,
	["Chat.sendMessageRq"] = Callback.Chat_sendMessageRq,
	["Chat.pushChatInfo"] = Callback.Chat_pushChatInfo,--推送消息


	["Faction.pushFactionApplyTips"] = Callback.Faction_pushFactionApplyTips,
	["Faction.pushDissolveFaction"] = Callback.Faction_pushDissolveFaction,
}

function NetResponseHelper_onRecvMessage(msgObj)
    if not msgObj then
        cclog("error:msgObj is nil")
        return
    end

    --超时后已自动同步状态，忽略迟到的旧回包，避免重复应用奖励/重复跳转
    if WaitingUIPanel_timeoutReqId and msgObj.reqId ~= nil
            and tostring(msgObj.reqId) == tostring(WaitingUIPanel_timeoutReqId) then
        cclog("ignore late reply after timeout: "..tostring(msgObj.act))
        WaitingUIPanel_timeoutReqId = nil
        return
    end
    
    --如果要开启ack功能，则对服务器返回的每个请求发送ack
    if DataManager.isOpenAck() and msgObj.act and msgObj.act ~="System.ackRq" and msgObj.act ~="error" then
        NetReq.System_ack(msgObj.reqId,msgObj.act)
    end

	local callback = callback_list[msgObj.act]
	if msgObj.act and string.sub(msgObj.act, -2) == "Rq" and WaitingUIPanel_Hide then
        -- 任意请求回包都先结束等待状态，避免个别回调漏掉 hideWaiting 导致卡到超时
        WaitingUIPanel_Hide()
	end
	if callback then
        local ok, err = pcall(callback, msgObj)
        if not ok then
            cclog("callback error "..tostring(msgObj.act)..": "..tostring(err))
            WaitingUIPanel_Hide()
        end
    else
        cclog(msgObj.act.." can not be handled")
	end 
end


