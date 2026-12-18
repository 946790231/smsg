-- 体力逻辑文件
--
--
require("AnalyticsUmeng")

AddStrengthUIPanel = {
panel = nil,
waitingUIPanle = nil,
corndata=nil,
ts = 0,				--剩余包子数目
sq = nil,			--吃包子的顺序
st = 0,				--吃包子开始时间
et = nil,			--吃包子结束时间
currt = nil,		--服务器当前时间
delayTime=0.2,		--蒸汽延迟时间
baoziNo = 5,		--包子代号
}

function AddStrengthUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function AddStrengthUIPanel:Create(para)
   	local p_name = "AddStrengthUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	self.panel.desk_img_btn.item:registerScriptTapHandler(function() self:dealClickBaozi() end)

    --进行网络请求获取数据
	self:showWaiting()
	NetReq.Activity_getReciveInfo()
	NetReq.System_getTime()

	--动态修改文字
	local descData = DataManager.getSystemActivityListItemById(1)
	if descData then
		self.panel.events_time_desc:setString(descData.title)
		self.panel.events_rule_desc:setString("主公，中午12点和晚上18点都有包子吃哦！每个包子可以恢复10点体力，包子如果坏了就不能吃了哦！")
	end

	--Response响应回调函数
	function AddStrengthUIPanel_freshReciveInfo(msgObj)
		if self == nil or self.panel == nil then return end
		self:hideWaiting()	
		self.currt = msgObj.dt.st
		for i=1,#msgObj.dt.rpl do
			if self.currt <= msgObj.dt.rpl[i].et then
				self.sq = msgObj.dt.rpl[i].sq --顺序
				self.st = msgObj.dt.rpl[i].st --开始时间
				self.et = msgObj.dt.rpl[i].et --结束时间
				self.ts = 5-msgObj.dt.rpl[i].ts --剩余的包子数
				--cclog("..............."..self:transTime(self.currt).."....."..self:transTime(self.et))
				break
			end
		end
		
		self.baoziNo = self.ts 	--同步实际的包子数和客户端存储的包子数
		--实际的包子数大于0就显示蒸汽
		if self.ts > 0 then
			self:runStreamAnimation()
		end

		--如果是第一段时间则显示上午，如果不是第一段时间则显示下午
		if self.st == msgObj.dt.rpl[1].st then
			
			self:showAfternoonEventTime(self.st,self.et)	--显示为中午时间
		elseif self.st == msgObj.dt.rpl[2].st then
			
			self:showEveningEventTime(self.st,self.et)	--显示为晚上时间
		else
			self.ts = 0
			self.st = msgObj.dt.rpl[1].st
			self.et = msgObj.dt.rpl[1].et
			self:showAfternoonEventTime(self.st,self.et) 
		end
		--刷新界面
		self:checkTime(self.currt,self.st,self.et)
	end
	
	function AddStrengthUIPanel_freshPower(msgObj)
		self:hideWaiting()	
		if msgObj.rc == 1000 then
			self.panel["baozi_"..self.baoziNo]:setVisible(false)
			self.baoziNo = self.baoziNo - 1
			self:showAddValueAnimation("+10")
			self.ts = self.ts-1
		elseif msgObj.rc == 2001 then
			Tips("还没到吃饭时间")
		elseif msgObj.rc == 2002 then
			Tips("包子没了")
		end
		--刷新界面
		self:checkTime(self.currt,self.st,self.et)
	end
    return self.panel
end

--处理包子的点击事件
function AddStrengthUIPanel:dealClickBaozi( )
	if self.baoziNo >0 and self.ts > 0 then
		local user_info = DataManager.getUserInfo()
		if math.floor(user_info.power) >= DataManager.getPowerLimitByLevel(user_info.vipLevel) then
			Tips("主公，体力已经是满的咯！")
			return
		end
		self:showWaiting()
		self:doEatNetRequest();
	end
end

--消耗包子的网络请求
function AddStrengthUIPanel:doEatNetRequest()
    cclog("do eat bet doEatNetRequest")
	NetReq.Activity_recivePower(self.sq)
end

--时间逻辑（刷新）
function AddStrengthUIPanel:checkTime(currentTime,startTime,endTime)
	local dota = 60*60*1000 --延迟时间（用来判断包子是否过期）
	-- cclog("currentTime"..currentTime.." -----> startTime"..startTime)
	--如果本地时间处在第一次结束和第二次开始之间，则显示包子（包括过期的）
	--self.panel.desk_img_btn:setTouchEnabled(false)

	if currentTime>= startTime and currentTime <= (endTime+dota)then
		self.panel.plant_img:setVisible(true)
		--做网络请求得到包子数目
		if self.ts > 0 then
			if currentTime <= endTime then
				--显示正常的包子
				self:showNormalBaozi(self.ts)
				self.panel.desk_img_btn:setTouchEnabled(true)
			elseif currentTime > endTime then
				--显示过期的包子
				self.stopStreamAnimation()			--停止蒸汽动画
				self:showOutDateBaozi(self.ts)
				self.panel.desk_img_btn:setTouchEnabled(false)
			end
		elseif self.ts <= 0 then
			self.panel.desk_img_btn:setTouchEnabled(false)
			self.panel.chihuo_img:setVisible(true)
			self.panel.zheng_long_img:setVisible(false)
			self.panel.tag_baozi_ok_img:setVisible(false)
			self:stopStreamAnimation()
		end
	else 

		
		--显示蒸笼
		self.panel.desk_img_btn:setTouchEnabled(false)
		self.panel.zheng_long_img:setVisible(true)
		self.panel.tag_baozi_ok_img:setVisible(false)
		self.panel.tag_baozi_not_ok_img:setVisible(true)
		self.panel.chihuo_img:setVisible(false)
		self.panel.tag_baozi_out_date_img:setVisible(false)
		self.panel.plant_img:setVisible(false)
		--添加flash序列帧动画
		self:runStreamAnimation()
	end
end

--显示午间活动时间
function AddStrengthUIPanel:showAfternoonEventTime(startTime,endTime)
	-- if self.panel == nil then return end
	self.panel.lunch_time_img:setVisible(true)
	self.panel.dinner_time_img:setVisible(false)
	self.panel.time_start_txt:setString(self:transTime(startTime))
	self.panel.time_end_txt:setString(self:transTime(endTime))
end

--显示晚间活动时间
function AddStrengthUIPanel:showEveningEventTime(startTime,endTime)
	self.panel.lunch_time_img:setVisible(false)
	self.panel.dinner_time_img:setVisible(true)
	
	self.panel.time_start_txt:setString(self:transTime(startTime))
	self.panel.time_end_txt:setString(self:transTime(endTime))
end


--毫秒数转时分数
function AddStrengthUIPanel:transTime(time)
    local h = math.floor((time % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60)) + 8; -- +8是因为时区问题 
    local m = math.floor((time % (1000 * 60 * 60 )) / (1000 * 60));  
    return string.format("%02d:%02d",h,m)
end

--显示正常的包子
function AddStrengthUIPanel:showNormalBaozi(num)
	for i=1,num do
		self.panel["baozi_"..i]:setVisible(true)
	end
	--包子熟了快趁热吃
	self.panel.zheng_long_img:setVisible(false)
	self.panel.tag_baozi_ok_img:setVisible(true);
	self.panel.tag_baozi_not_ok_img:setVisible(false)
	self.panel.chihuo_img:setVisible(false)
	self.panel.tag_baozi_out_date_img:setVisible(false)
end


--显示过期的包子
function AddStrengthUIPanel:showOutDateBaozi( num )
	-- 进行换图
	for i=1,num do
		cclog("过期包子 "..i)
		local sprite = CreateCCSprite("events/baozi_no_img.png") 
		self.panel["baozi_"..i]:setTexture(sprite:getTexture())
		self.panel["baozi_"..i]:setVisible(true)
	end
	--包子过期了
	self.panel.zheng_long_img:setVisible(false)
	self.panel.tag_baozi_ok_img:setVisible(false);
	self.panel.tag_baozi_not_ok_img:setVisible(false)
	self.panel.chihuo_img:setVisible(false)
	self.panel.tag_baozi_out_date_img:setVisible(true)
	--停止蒸汽动画
	self:stopStreamAnimation()

end


--添加flash序列帧动画
function AddStrengthUIPanel:runStreamAnimation()
	-- if self.panel == nil then return end

	local animation = self:getStreamAnimation(1)
	--第一柱气体
	animSprite1 = CreateBlankCCSprite()
	animSprite1:setPosition(168,355)
	self.panel.layer:addChild(animSprite1)
	obj1 = CCRepeatForever:create(self:getStreamAnimation(2) )
	animSprite1:runAction(obj1)	
	--第二柱气体
	animSprite2 = CreateBlankCCSprite()
	animSprite2:setPosition(204,385)
	self.panel.layer:addChild(animSprite2)
	obj2 = CCRepeatForever:create(self:getStreamAnimation(2))
	animSprite2:runAction(obj2)
	--第三柱气体
	animSprite3 = CreateBlankCCSprite()
	animSprite3:setPosition(280,388)
	self.panel.layer:addChild(animSprite3)
	obj3 = CCRepeatForever:create(self:getStreamAnimation(2) )
	animSprite3:runAction(obj3)
	--第四柱气体
	animSprite4 = CreateBlankCCSprite()
	animSprite4:setPosition(298,345)
	self.panel.layer:addChild(animSprite4)
	obj4 = CCRepeatForever:create(self:getStreamAnimation(2))
	animSprite4:runAction(obj4)
end

--停止动画
function AddStrengthUIPanel:stopStreamAnimation()
	if animSprite1 ~= nil then
		animSprite1:stopAction(obj1)
		animSprite2:stopAction(obj2)
		animSprite3:stopAction(obj3)
		animSprite4:stopAction(obj4)

		animSprite1:setVisible(false)
		animSprite2:setVisible(false)
		animSprite3:setVisible(false)
		animSprite4:setVisible(false)
		
		animSprite1 = nil
		animSprite2 = nil
		animSprite3 = nil
		animSprite4 = nil
	end
end

--得到蒸汽动画
function AddStrengthUIPanel:getStreamAnimation(type)
	-- body
	local animation
	local animFrames = CCArray:createWithCapacity(16)
	for j = 1,4 do 
		local framePath = "events/hot_stream"..j..".png"
		animFrames:addObject(GetDisplayFrame(framePath))
	end
	animation = CCAnimation:createWithSpriteFrames(animFrames, 0.4)
	if type == 1 then --返回正常的蒸汽动画
		return animation
	else --返回带有延迟的蒸汽动画 
		local arr = CCArray:create()
		arr:addObject(CCAnimate:create(animation))
		arr:addObject(CCDelayTime:create(self.delayTime))
		self.delayTime = self.delayTime+0.3
		return CCSequence:create(arr)
	end
end

--红心上漂，增加体力
function AddStrengthUIPanel:showAddValueAnimation(txt)
    local adds_sprite = nil
	--删除adds
    local function removeAdds() 
        if adds_sprite then
            adds_sprite:removeFromParentAndCleanup(true) 
            adds_sprite=nil 
        end
    end

    if adds_sprite then
        removeAdds()
    end

    local tmplayer = CCDirector:sharedDirector():getRunningScene()
    if not tmplayer then cclog("Cannot show add : "..txt) return end
    local winSize= DirectorGetWinSize()
    local x = winSize.width/2 -15
    local y = winSize.height/2 - 150
    local adds = CreateCCSprite("common/icon_hp.png")
    local len = string.len(txt)

    adds:setPosition(x,y)
    local bg_c = adds:getContentSize()
    local txt_sprite = CCLabelBMFont:create(txt,"fnt/num_brown_img.fnt") 
    local adds_c = adds:getContentSize()
    txt_sprite:setPosition(adds_c.width/2+15,adds_c.height/2)
	txt_sprite:setAnchorPoint(ccp(0,0.5))
    tmplayer:addChild(adds, 1024)
    adds:addChild(txt_sprite)

    --出现后消失
    local fadein_t = 0.5
    local move_time = 0.5
    local fadeout_t = 0.5
    local fadein = CCFadeIn:create(fadein_t)
    local delay = CCMoveTo:create(move_time,ccp(x,y+80))
    local fadeout = CCFadeOut:create(fadeout_t)
    local arr = CCArray:create()
    --arr:addObject(fadein)
    arr:addObject(delay)
    arr:addObject(fadeout)
    arr:addObject(CCCallFuncN:create(removeAdds))
    local sq = CCSequence:create(arr)
    adds:runAction(sq)
    
    adds_sprite = adds
end

--退出
function AddStrengthUIPanel:Release()
	if self.panel then
		-- self:Hide()
		self:stopStreamAnimation()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function AddStrengthUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function AddStrengthUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function AddStrengthUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function AddStrengthUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
