--百人斩
--Terry
--
require('Scheduler')
require('ActionHelper')
require("PVPReslutUIPanel")

local PVP_TAG = 198
local WAIT_TAG = 654
PVPUIPanel = {
panel=nil,
howTime = nil,
selectPos = nil,
timeHandler = nil,
persnalRecord = nil,
fightRecord = nil,
encourageNum = nil,
dialog = nil,
isAll = nil,
}

function PVPUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function PVPUIPanel:Create(para)
	local p_name = "PVPUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	--动画
	local action1 = ActionHelper.createFadeOutAnim()
	local action2 = ActionHelper.createFadeOutAnim()
	self.panel.win_bg:runAction(action2)
	self.panel.record_bg:runAction(action1)
	
	local animSprite,animAction = ActionHelper.createFrameAnim("pvp_anim")
	animSprite:runAction(animAction)
	animSprite:setPosition(240,400)
	self.panel.layer:addChild(animSprite)
	
	isAll = true
	encourageNum = 0
	
	howTime = DataManager.getPvpEndTime() - os.time()
	if howTime <= 0 then
		howTime = 0
	end
	self.panel.time_text:setString(formatTime(howTime))
	
	self.fightRecord = {}
	self.persnalRecord = {}
	
	--按等级,星级，品质降序
	local heros = DataManager.getFightHeros()
	HeroListSorter.LevelStarColorDesc(heros)
	local myHeroSprite = GetHeroHead(heros[1])
	myHeroSprite:setPosition(ccp(57,70))
	myHeroSprite:setScale(0.8)
	self.panel.layer:addChild(myHeroSprite)
	self.panel.name_text:setString(DataManager.getNickName())
	
	--设置奖励
	local function setReward(reward)
		local pvpPanel = PVPReslutUIPanel:New()
		local reslutPanel = pvpPanel:Create(reward)
		self.panel.layer:addChild(reslutPanel.layer,10)
	end
	
	--设置个人信息
	local function setUserInfo(info)
		encourageNum = info.et
		self.panel.win_num1:setString(info.mwc)--最高连胜
		self.panel.win_num2:setString(info.wc)--目前连胜
		self.panel.win_num3:setString(info.wt)--连胜场次
		self.panel.head_num:setString(info.wt)--连胜场次
		self.panel.update_vale:setString((encourageNum*10).."%")
		self.panel.wugu_text:setString("鼓舞x"..encourageNum)
		if encourageNum >= 10 then
			self.panel.cheer_btn.item:setEnabled(false)
		end
	end
	
	--切换Tab
	local function tabPageRecord(flag)
		self.panel.all_pressed:setVisible(flag)
		self.panel.all_normal:setVisible(not flag)
		self.panel.all_btn.item:setEnabled(not flag)
		
		self.panel.personal_pressed:setVisible(not flag)
		self.panel.personal_normal:setVisible(flag)
		self.panel.persnal_btn.item:setEnabled(flag)
	end
	
	--武将列表连胜榜
	local function createGeneralsList(generalData)
		local x = 40
		for k,v in pairs(generalData) do
			self.panel.layer:removeChildByTag(PVP_TAG+k,true)
			local layer = CCLayer:create()
			layer:setPosition(ccp(90 + 130*(k-1),605))
			layer:setTag(PVP_TAG+k)
			self.panel.layer:addChild(layer)
			
			local heroSprite = GetHeroHead(DataManager.getHeroBySystemHeroId(v.shid))
			heroSprite:setPosition(ccp(x,96))
			layer:addChild(heroSprite)
			
			local ht_sprite = CreateCCSprite(string.format("pvp/th_%d.png",k))
			ht_sprite:setPosition(ccp(10,125))
			layer:addChild(ht_sprite)
			
			local name_bg_sprite = CreateCCSprite("pvp/txt_bg.png")
			name_bg_sprite:setPosition(ccp(x,38))
			layer:addChild(name_bg_sprite)
			
			local name_label = CreateLabel(v.un,nil,18,ccc3(255,255,255),kCCTextAlignmentCenter) 
			name_label:setPosition(ccp(x,38))
			layer:addChild(name_label)
			
			local win_bg_sprite = CreateCCSprite("pvp/txt_bg.png")
			win_bg_sprite:setPosition(ccp(x,12))
			layer:addChild(win_bg_sprite)
			
			local win_label = CreateLabel("连胜数："..v.mwc,nil,18,ccc3(255,255,255),kCCTextAlignmentCenter) 
			win_label:setPosition(ccp(x,12))
			layer:addChild(win_label)			
		end
	end
	
	--列表
	local function PVPUIPanel_freshList(dataList) 
		local idx = {item_list_name1 = "aun",}
		 --创建项回调
		 local function OnItemShowCallback(scroll_view,item,data,i)
			local state = data.tp
			if state == 1 then
				item.list_name2:setString(data.dun)
				item.list_desc1:setString("击败了")
			elseif state == 2 then
				item.list_name2:setString(data.dun)
				item.list_desc1:setString("击败了")				
				item.list_desc2:setString("，已")
				item.list_num1:setString(data.wc)
				item.list_desc3:setString("连杀")
			elseif state == 3 then
				item.list_name2:setString(data.dun)
				item.list_desc1:setString("终结了")				
				item.list_desc2:setString("的")
				item.list_num1:setString(data.wc)
				item.list_desc3:setString("连杀")
			elseif state == 4 then
				item.list_name2:setString("")
				item.list_desc1:setString("此轮轮空")
			end
			local x,y = item.list_name1:getPosition()
			local w1 = item.list_name1:getContentSize().width
			local w2 = item.list_desc1:getContentSize().width
			local w3 = item.list_name2:getContentSize().width
			local w4 = item.list_desc2:getContentSize().width
			local w5 = item.list_num1:getContentSize().width
			item.list_desc1:setPosition(x+w1,y)
			item.list_name2:setPosition(x+w1+w2,y)
			item.list_desc2:setPosition(x+w1+w2+w3,y)
			item.list_num1:setPosition(x+w1+w2+w3+w4,y)
			item.list_desc3:setPosition(x+w1+w2+w3+w4+w5,y)
		 end	
		
		--触摸回调
		function SkillLearnUIPanel_ItemCall(item,x,y)
		
		end
		self.panel:InitListView(dataList,idx,OnItemShowCallback,SkillLearnUIPanel_ItemCall)
	end
	
	--获取战斗的记录
	local function showRecordInfo()
		local record = DataManager.getPvpFightRecord()
		if record ~= nil then
			if isAll then
				PVPUIPanel_freshList(record)
			else
				local tmpData = {}
				for k,v in pairs(record)do
					if v.flg == 1 then
						table.insert(tmpData,v)
					end
				end
				PVPUIPanel_freshList(tmpData)
			end
		end
	end
	
	--元宝进阶对话框回调
	local function GoldUpdateCallBack(buttonOrder)
    	if buttonOrder==1 then --确定
			self:showWaiting()
			NetReq.Arena_encourage()
        end
		self.dialog = nil
    end
	
	--鼓舞
	local function cheer_btnCallBack()
		self.dialog = DialogPanel.ShowMsg("鼓舞需要花费20元宝", 1, GoldUpdateCallBack,nil,nil,"dialog/dialog_GoldUpdate_Label.png")
		BtnSoundEffect()
	end
	self.panel.cheer_btn.item:registerScriptTapHandler(cheer_btnCallBack)
	
	--退出
	local function exit_btnCallBack()
		--结束倒计时
		NetReq.Arena_quit()
		LayerManager.back("PVPUIPanel","HomePanel")
		BtnSoundEffect()
	end
	self.panel.exit_btn.item:registerScriptTapHandler(exit_btnCallBack)
	
	local function hideBtnFunc(flag)
		self.panel.fight_btn.item:setVisible(flag)
		self.panel.cancel_btn.item:setVisible(not flag)
		self.panel.fight:setVisible(flag)
		self.panel.cancel:setVisible(not flag)
	end
	
	--取消
	local function cancel_btnCallBack()
		NetReq.Arena_quit()
		hideBtnFunc(true)
		self.panel.layer:removeChildByTag(WAIT_TAG,true)
		BtnSoundEffect()
	end
	self.panel.cancel_btn.item:registerScriptTapHandler(cancel_btnCallBack)
	
	--参战
	local function fight_btnCallBack()
		self:showWaiting()
		NetReq.Arena_matcher()
		hideBtnFunc(false)
		BtnSoundEffect()
	end
	self.panel.fight_btn.item:registerScriptTapHandler(fight_btnCallBack)
	
	--全部信息
	local function all_btnCallBack()
		isAll = true
		tabPageRecord(isAll)
		showRecordInfo()
		BtnSoundEffect()
	end
	self.panel.all_btn.item:registerScriptTapHandler(all_btnCallBack)
	
	--个人信息
	local function persnal_btnCallBack()
		isAll = false
		tabPageRecord(isAll)
		showRecordInfo()
		BtnSoundEffect()
	end
	self.panel.persnal_btn.item:registerScriptTapHandler(persnal_btnCallBack)
	
	--倒计时
	local function longDurationFrameTick()
		if howTime > 0 then
			howTime = howTime - 1
		end
		if howTime <= 0 then
			howTime = 0
		end
		self.panel.time_text:setString(formatTime(howTime))
	end
	self.timeHandler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(longDurationFrameTick,1,false)
	
	--推送连胜排行榜信息
	function PVPUIPanel_Arena_pushRank(msgObj)
		if msgObj.rc == 1000 then
			if msgObj.dt and msgObj.dt.rkl then
				createGeneralsList(msgObj.dt.rkl)
			end
		end
	end

	--推送用户个人信息
	function PVPUIPanel_Arena_pushUserInfo(msgObj)
		if msgObj.rc == 1000 then
			if msgObj.dt and msgObj.dt.uinfo then
				setUserInfo(msgObj.dt.uinfo)
			end
		end
	end

	--推送战斗
	function PVPUIPanel_Arena_pushBattle(rc,fightResult)
		if rc == 1000 then
			if self.dialog then
				self.dialog:Release()
			end
			self:hideWaiting()
			LayerManager.jump("PVPUIPanel","FightPanel",{fightResult=fightResult})
		end
	end

	--推送战斗记录
	function PVPUIPanel_Arena_pushBattleRecord(msgObj)
		if msgObj.rc == 1000 then
			showRecordInfo()
		end
	end

	--推送奖励结算结果
	function PVPUIPanel_Arena_pushReward(msgObj)
		if msgObj.rc == 1000 then
			if msgObj.dt and msgObj.dt then
				setReward(msgObj.dt)
			end
		end
	end
	
	--战斗鼓舞
	function PVPUIPanel_Arena_encourage(msgObj)
		if msgObj.rc == 1000 then
			encourageNum = encourageNum + 1
			self.panel.update_vale:setString((encourageNum*10).."%")
			self.panel.wugu_text:setString("鼓舞x"..encourageNum)
			if encourageNum >= 10 then
				self.panel.cheer_btn.item:setEnabled(false)
			end
			Tips("鼓舞成功")
		elseif msgObj.rc == 2001 then
			Tips("金币不足")
		elseif msgObj.rc == 2002 then
			Tips("已经过最大可鼓舞次数")
		end
		self:hideWaiting()
	end
	
	local function PVPUIPanel_Ontouch()
		return true
	end
	--战斗排队
	function PVPUIPanel_Arena_matcher(msgObj)
		if msgObj.rc == 1000 then
			local gray_layer = CCLayer:create()
			
			local wait_bg_sprite = CreateCCSprite("pvp/wait_bg.png")
			wait_bg_sprite:setPosition(ccp(240,400))
			gray_layer:addChild(wait_bg_sprite)
			
			local wait_sprite = CreateCCSprite("pvp/waiting.png")
			wait_sprite:setPosition(ccp(240,400))
			gray_layer:addChild(wait_sprite)
			gray_layer:setTag(WAIT_TAG)
			self.panel.layer:addChild(gray_layer,100)
		end
		self:hideWaiting()
	end
	
	local function PVPUIPanel_Ontouch()
		return true
	end
    
	--初始化
	local isReward = true
	if DataManager.getPvpUserInfo() then
		setUserInfo(DataManager.getPvpUserInfo())
	end
	if DataManager.getPvpRank() then
		createGeneralsList(DataManager.getPvpRank())
	end
	if DataManager.getPvpReward() then
		isReward = false
		setReward(DataManager.getPvpReward())
	end
	
	if not (para and para.isHome) then
		if isReward then
			fight_btnCallBack() --参战
		end
	end
	
	--显示结果信息
	tabPageRecord(isAll)
	showRecordInfo()
	
	--屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(PVPUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end

--退出
function PVPUIPanel:Release()
	if self.panel then
		CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.timeHandler)
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function PVPUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function PVPUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function PVPUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function PVPUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end