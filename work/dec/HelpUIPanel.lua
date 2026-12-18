-- 帮助UI逻辑
--Erica
--
require("LatestNewsUIPanel")
require("ActivatingCodeUIPanel")
require("Utils")

HelpUIPanel = {
panel=nil,
}


function HelpUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function HelpUIPanel:Create(para)
    local p_name = "HelpUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	local function ChangeCenter(targetPanelName)
        LayerManager.jump("HelpUIPanel",targetPanelName)
	end
	
	local osTarget = CCApplication:sharedApplication():getTargetPlatform()
	if osTarget == kTargetIphone or osTarget == kTargetIpad then
		self.panel.exit_btn:setVisible(false)
		self.panel.exit_btn_btn:setVisible(false)
	end
	
	local winSize = DirectorGetWinSize()

	local function changeTabPosition(id)
		if id == 1 then
			self.panel.sound_btn_tab:setPosition(self.panel.sound_btn_open:getPosition())
			setNotPlaySound(1)
			Tips("音效已开启",nil,nil,winSize.width/2,winSize.height/2+205)
		elseif id == 2 then
			self.panel.sound_btn_tab:setPosition(self.panel.sound_btn_close:getPosition())
			setNotPlaySound(0)
			Tips("音效已关闭",nil,nil,winSize.width/2,winSize.height/2+205)
		end
	end
	
	function refreshSoundData()
		local sound_info_ = isNotPlaySound()
		if sound_info_ then
			changeTabPosition(2)
		else
			changeTabPosition(1)
		end
	end

	if isNotPlaySound() then
		self.panel.sound_btn_tab:setPosition(self.panel.sound_btn_close:getPosition())
	else
		self.panel.sound_btn_tab:setPosition(self.panel.sound_btn_open:getPosition())
	end
    --图鉴
    local function PicShow()
    	cclog("click PicShow")
    end

    --通知
    local function Notice()
    	local tmpNotice = LatestNewsUIPanel:New()
    	local tmppanel = tmpNotice:Create()
    	tmpNotice:Show()
    	self.panel.layer:addChild(tmppanel.layer,2) 
    end

    --攻略
    local function CustomService()
    	ChangeCenter("RaidersUIPanel")
    end

    --激活码
    local function Activation()
        local tmpActivation = ActivatingCodeUIPanel:New()
        local tmppanel = tmpActivation:Create()
        tmpActivation:Show()
        self.panel.layer:addChild(tmppanel.layer,3) 
    end  

	--排行榜
    local function RankList()
    	ChangeCenter("TopRankUIPanel")
    end

    local function Exit()
		if catchBackPressed() then
		else
			UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"Keypad_confirm_callBack")
			isShowingExitConfirmDialog = true
			EndGameDialogUIPanel.ShowMsg(Keypad_confirm_callBack)
		end
       
    end
    
    --退出确认
    local function Keypad_confirm_callBack(buttonOrder)    
        if buttonOrder==1 then --确定
        UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"Keypad_confirm_callBack_NO")
        isShowingExitConfirmDialog = false
        --取消
    else	
		UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"Keypad_confirm_callBack_YES")
        CCDirector:sharedDirector():endToLua()
        isShowingExitConfirmDialog = false
    end
    end
	
	local function isClickSoundbg(x,y)
		if isClickSprite(self.panel.sound_btn_open,x,y) then
            changeTabPosition(1)
		elseif isClickSprite(self.panel.sound_btn_close,x,y) then
			changeTabPosition(2)
		end
    end
	
	local touch_pos
	function HelpUIPanelOntouch(e,x,y)
        if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(touch_pos.x -x ) >10 or math.abs(touch_pos.y - y ) >10 then
                    touch_pos = nil
                end
            end
        else 
    		if touch_pos then
                isClickSoundbg(x,y)          
                touch_pos = nil
    		end
        end
        return true
    end
	
    local layer = self.panel.layer
    self.panel.notice_btn_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"notice_btn_btn") Notice() BtnSoundEffect() end)
    self.panel.csfaq_btn_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"csfaq_btn_btn") CustomService() BtnSoundEffect() end)
	-- self.panel.rank_btn_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"csfaq_btn_btn") RankList() BtnSoundEffect() end)
    self.panel.exit_btn_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"exit_btn_btn") Exit() BtnSoundEffect() end)
    self.panel.activation_btn_btn.item:registerScriptTapHandler(function() UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"activation_btn_btn") Activation() BtnSoundEffect() end)

    -- self.panel.notice_btn_btn:setHandlerPriority(130)
    -- self.panel.csfaq_btn_btn:setHandlerPriority(130)
    -- self.panel.exit_btn_btn:setHandlerPriority(130)
    -- self.panel.activation_btn_btn:setHandlerPriority(130)
	
    return self.panel
end

--退出
function HelpUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function HelpUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function HelpUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HelpUIPanelOntouch)
		self.panel.layer:setTouchEnabled(true)
	end
end