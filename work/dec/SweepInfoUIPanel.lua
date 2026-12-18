-- 装备信息逻辑文件
--
--
require("SweepEndUIPanel")
require("SweepQuickUIPanel")
require("SweepResultUIPanel")
SweepInfoUIPanel = {
panel = nil,
forcesId=nil,
ts = nil, --扫荡次数
progressAnimSprite = nil, --计时器Spite
sceneId=1,		--战斗场景ID
}	

function SweepInfoUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--初始化入口
function SweepInfoUIPanel:Create(para)
   	local p_name = "SweepInfoUI"
  	self.panel = Panel:New()
  	self.panel:InitPanel(p_name)
  	local sweepInfo = DataManager.getSweepInfo()
  	self.forcesId=sweepInfo.forcesId
  	self.sceneId=DataManager.getSceneId(self.forcesId)
  	sweepTimes = sweepInfo.times
    
    --保存扫荡的状态(这样保存的原因是，在CampaignUIPanel显示时会先检查扫荡状态如果处于扫荡中，则会跳转到扫荡界面)
    LayerManager.lastCampaignPanelName = "CampaignUIPanel"

	local function ChangeCenter(targetPanelName)        
        if targetPanelName == "CampaignActivityUIPanel" and DataManager.getUserInfo().level < Config.activity_min_level then
            Tips(Config.activity_min_level.."级后才能参与活动副本")
            return
        end
		if targetPanelName == "CampaignEliteUIPanel" and DataManager.getUserInfo().level < Config.elite_min_level then
            Tips(Config.elite_min_level.."级后才能参与剧情副本")
            return
        end
        LayerManager.jump("SweepInfoUIPanel",targetPanelName)
    end
	
  	--扫荡结束回调函数
    function SweepInfoUIPanel_finishSweepCallback(msgObj)
    	-- self:stopTimer()
        self:hideWaiting()
        if msgObj.rc==1000 then
        	DataManager.saveSweepStatus(1)
          	-- self:stopSweepAction()
          	--停止计时器
	  		self:stopTimer()
	  	elseif msgObj.rc == 2001 then
	  		Tips("当前没有进行中的扫荡，无法加速")
	  		return
	  	elseif msgObj.rc == 2002 then
	  		Tips("加速所需的金币不足，请充值")
	  		return
        end
        --检查服务器推送标识，1为成功，不为1则刷新界面继续检查
        if DataManager.getSweepInfo().status ~= 1 then
    		--状态不为1则刷新时间继续等待
    		local now = DataManager.getServerSystemTimeNow()
        	self:refreshProgressBar(now,now+5000)
    	end
        self:check() 
    end

    --停止扫荡回调函数
    function SweepInfoUIPanel_stopSweepCallback(msgObj)
        self:hideWaiting()
        --停止计时器
	  	self:stopTimer()
        local rc = msgObj.rc
        if msgObj.rc == 1000 then
    		DataManager.saveSweepStatus(-1)
    		--回滚之前的打怪次数
	    	cclog("msgObj.dt.fid   "..msgObj.dt.fid.."   msgObj.dt.ts  "..msgObj.dt.ts)
	   		DataManager.increaseFightTimes(msgObj.dt.fid,-msgObj.dt.ts)
        elseif rc == 2001 then
          Tips("当前没有进行扫荡!")
       	end
       	--活动场景则跳转到怪物部队页，精英副本，则跳转至精英地图；普通副本则跳转到普通地图
	   Config.isShowNewPerform = true
       LayerManager.jump("SweepInfoUIPanel","CampaignUIPanel",{sceneId=self.sceneId})
    end

    --领取奖励回调函数
    function SweepInfoUIPanel_receiveCallback(msgObj)
		self:hideWaiting()
		self:stopTimer()
		if msgObj.rc == 1000 and msgObj.dt then
			local dt = msgObj.dt
			DataManager.saveSweepStatus(2)
			local dropList = dt.dr
			if dropList then
				--保存掉落武将及装备
				DataManager.insertHerosWithoutTranslate(dropList.hls)
				DataManager.insertEquipmentsWithoutTranslate(dropList.eqs)
				if dropList.tls then DataManager.insertToolsWithoutTranslate(dropList.tls) end
			end
			--增加怪物部队已攻打次数
			-- DataManager.increaseFightTimes(dt.fid,dt.ts)
			

			rf = SweepResultUIPanel:New()
			local tempPanel=rf:Create({dropList=msgObj.dt.dr,forcesId = self.forcesId})
			rf:Show()
			self.panel.layer:addChild(tempPanel.layer)   
		else
			Tips("领取奖励失败!")
		end
    end
	
	--领取奖励点击事件
    function sweep_award_btn_click()
    	if DataManager.getSweepInfo().status == 1 then
    		--获得推送以后才可以进行领奖
        	self:showWaiting()
        	NetReq.Scene_receiveSweep()
        end
    end

    --加速扫荡点击事件
	function quick_sweep_btn_click()
        rf = SweepQuickUIPanel:New()
        local para={quickCall=function () self:showWaiting() NetReq.Scene_finishSweep() end}
        local altimes = DataManager.getSweepInfo().endTime - DataManager.getServerSystemTimeNow();
        --少于1分钟按一分钟算
        if altimes%60000 > 0 then 
        	altimes = altimes/60/1000 + 1
        else
        	altimes = altimes/60/1000
        end 
        
        --处理本地时间转换造成的误差
        if altimes > sweepTimes*2 then
        	altimes = sweepTimes*2
        end

        local tempPanel=rf:Create(para,math.floor(altimes))
        rf:Show()
        self.panel.layer:addChild(tempPanel.layer)     
    end

    --结束扫荡点击事件
	function end_sweep_btn_click()
	  --获取 forcesId
	  rf = SweepEndUIPanel:New()
	  local para={endCall=function ()  NetReq.Scene_stopSweep(self.forcesId) end}
	  local tempPanel=rf:Create(para)
	  rf:Show()
	  self.panel.layer:addChild(tempPanel.layer)     
	end
	--刷新界面
    self:check()
	
	self.panel.button_elite_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"button_elite_btn_elite") ChangeCenter("CampaignEliteUIPanel") end)
    self.panel.button_activity_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"button_activity_btn") ChangeCenter("CampaignActivityUIPanel") end)
	
    return self.panel
end


 --时间转换
 function SweepInfoUIPanel:time_tostring(remainTime)
      local h = math.floor(remainTime/1000/60/60)
      local m = math.floor(remainTime/1000/60) % 60
      local s = math.floor(remainTime/1000) % 60
      return string.format("%02d:%02d:%02d",h,m,s)
 end

 --刷新界面
 function SweepInfoUIPanel:check()
 	 -- sta int 扫荡状态    status, -1:扫荡中, 0:没有扫荡, 1:扫荡完成，未领取
	local swp = DataManager.getSweepInfo()
	--初始化隐藏所有按钮
	self.panel.sweep_award_btn:setVisible(false)
	self.panel.sweep_award:setVisible(false)
	self.panel.end_sweep_btn:setVisible(false)
	self.panel.end_sweep:setVisible(false)
	self.panel.quick_sweep_btn:setVisible(false)
	self.panel.quick_sweep:setVisible(false)

	if swp.status == 0  then  	--扫荡正在进行中
		self:runSweepAction()
		self.panel.end_sweep_btn:setVisible(true)
		self.panel.end_sweep:setVisible(true)
		self.panel.quick_sweep_btn:setVisible(true)
		self.panel.quick_sweep:setVisible(true)

		self.panel.quick_sweep_btn.item:registerScriptTapHandler(quick_sweep_btn_click)
		self.panel.end_sweep_btn.item:registerScriptTapHandler(end_sweep_btn_click)

		--更新进度条
		self.panel.sweep_progress_frontground:setPercentage(0) 
		self:refreshProgressBar(swp.startTime,swp.endTime)
		self.panel.left_sweep_time_txt:setVisible(true)
		self.panel.time_txt:setVisible(true)
		
	elseif swp.status == 1 then 	--扫荡完成，未领取
		self:runSweepAction()
		Tips("扫荡已结束，请领取奖励！")
		self.panel.sweep_progress_frontground:setPercentage(100) 
		self.panel.finish_txt:setVisible(true)
		self.panel.end_sweep_btn:setVisible(false)
		self.panel.end_sweep:setVisible(false)
		self.panel.quick_sweep_btn:setVisible(false)
		self.panel.quick_sweep:setVisible(false)
		self.panel.left_sweep_time_txt:setVisible(false)
		self.panel.time_txt:setVisible(false)
		self.panel.sweep_award_btn:setVisible(true)
		self.panel.sweep_award:setVisible(true)
		 -- 注册扫荡事件
		self.panel.sweep_award_btn.item:registerScriptTapHandler(sweep_award_btn_click)
	end
end

--计时器，对ProgressBar进行更新
function SweepInfoUIPanel:refreshProgressBar(startTime,endTime)
	self.progressAnimSprite = CreateBlankCCSprite()
	local animation = CCAnimation:createWithSpriteFrames(frameArrs,1)
	local arr = CCArray:create()
	arr:addObject(CCAnimate:create(animation))
	arr:addObject(CCDelayTime:create(0.1))
	arr:addObject(CCCallFunc:create(function() self:update(startTime,endTime) end))
 	progressAction = CCRepeatForever:create(CCSequence:create(arr))
	self.panel.layer:addChild(self.progressAnimSprite)
	self.progressAnimSprite:runAction(progressAction)
end	



--实际的更新操作
function SweepInfoUIPanel:update(startTime,endTime)
	--函数内部
	local now = DataManager.getServerSystemTimeNow()
	local timeTxt = endTime-now
	if(timeTxt < 0) then
		timeTxt = 0
	end
	self.panel.time_txt:setString(self:time_tostring(timeTxt))
	local percent = (now-startTime)/(endTime-startTime)
	self.panel.sweep_progress_frontground:setPercentage(percent*100)      --进度条

	if math.floor(endTime-now) <= 0 then
			cclog("time is end **************")
		--停止计时器
		-- if DataManager.isSweepFinishedButNotGetAward() 
		if 	DataManager.getSweepInfo().status == 1 then
			self:hideWaiting()
			Tips("扫荡已结束，请领取奖励!")
			self.panel.sweep_progress_frontground:setPercentage(100) 
			self.panel.finish_txt:setVisible(true)
			self.panel.end_sweep_btn:setVisible(false)
			self.panel.end_sweep:setVisible(false)
			self.panel.quick_sweep_btn:setVisible(false)
			self.panel.quick_sweep:setVisible(false)
			self.panel.left_sweep_time_txt:setVisible(false)
			self.panel.time_txt:setVisible(false)
			self.panel.sweep_award_btn:setVisible(true)
			self.panel.sweep_award:setVisible(true)
			-- 注册扫荡事件
			self.panel.sweep_award_btn.item:registerScriptTapHandler(sweep_award_btn_click)
			--停止计时器
			self:stopTimer()
		--检查服务器推送标识，1为成功，不为1则刷新界面继续检查
        else
    		--状态不为1则刷新时间继续等待
    		self:stopTimer()	--停止计时器
    		--重新获取状态
    		self:showWaiting()
    		NetReq.getSweepStatus()
    		--更新倒计时
    		self.panel.end_sweep_btn:setTouchEnabled(false)
        	self.panel.quick_sweep_btn:setTouchEnabled(false)
    		local now = DataManager.getServerSystemTimeNow()
        	self:refreshProgressBar(now,now+5000)	
        	
		end
	end
end

--停止计时器
function SweepInfoUIPanel:stopTimer( )
	if self.progressAnimSprite then
		self.progressAnimSprite:stopAction(progressAction)
		self.progressAnimSprite:setVisible(false)
	end
end

--开始扫荡
function SweepInfoUIPanel:startSweep()
	self.panel.finish_txt:setVisible(false)
	self.panel.sweep_award_btn:setVisible(false)
	self.panel.sweep_award:setVisible(false)
end

function SweepInfoUIPanel:increaseProgressBar(percent)
	
end
function SweepInfoUIPanel:showWaiting(msg)
  	WaitingUIPanel_Show(msg)
end

function SweepInfoUIPanel:hideWaiting()
   	WaitingUIPanel_Hide()
end


--启动扫荡动画
function SweepInfoUIPanel:runSweepAction()
	sweepAnimSprite,sweepAction = ActionHelper.createFrameAnim("sweep")
	sweepAnimSprite:setPosition(self.panel.pop2_bg:getPosition())
	self.panel.layer:addChild(sweepAnimSprite,-1)
	sweepAnimSprite:runAction(sweepAction)
end

--停止扫荡动画
-- function SweepInfoUIPanel:stopSweepAction()
	-- if sweepAnimSprite ~= nil then
	-- 	sweepAnimSprite:stopAction(sweepAction)
	-- 	sweepAnimSprite:setVisible(false)
	-- end
-- end



--退出
function SweepInfoUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SweepInfoUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SweepInfoUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)

		--屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end)
	end
end





