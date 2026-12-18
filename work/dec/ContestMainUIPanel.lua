--擂台赛
ContestMainUIPanel = {
	panel,
	centerPanel,
}
function ContestMainUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ContestMainUIPanel:Create(para)
	local p_name = "ContestMainUI"
    local panel = Panel:New()
    self.panel = panel
    self.panel:InitPanel(p_name)

    --服务器推送状态
    function ContestMainUIPanel_reFleshStatu(msgObj)
    	if self.centerPanel then
    		self.centerPanel.layer:setVisible(false)
    		self.centerPanel.layer:removeFromParentAndCleanup(true)
    		self.centerPanel = nil
    	end
    	ContestMainUIPanel_callStatu(msgObj)
    end

    --回调状态
    function ContestMainUIPanel_callStatu(msgObj)
        if msgObj.rc == 1000 then
        	if msgObj.dt.st == 1 then--报名阶段
        		require("ContestRegistrationUIPanel")
        		local center = ContestRegistrationUIPanel:New()
        		self.centerPanel = center:Create()
        		self.panel.layer:addChild(self.centerPanel.layer)
        	elseif msgObj.dt.st == 2 then --进入对战、战斗、下注界面
        		require("ContestTrainUIPanel")
        		local center = ContestTrainUIPanel:New()
        		self.centerPanel = center:Create()
        		self.panel.layer:addChild(self.centerPanel.layer)
        	elseif msgObj.dt.st == 3 then --进入领奖界面
        		require("ContestEndUIPanel")
        		local center = ContestEndUIPanel:New()
        		self.centerPanel = center:Create()
        		self.panel.layer:addChild(self.centerPanel.layer)
        	end
        elseif msgObj.rc == 2001 then
            self:hideWaiting()
            Tips("擂台赛未开放")
            LayerManager.jump("HomePanel","HomePanel")
        end
    end
    self:showWaiting()
    NetReq.Contest_getStatus()
    self.panel.last_rank_btn.item:registerScriptTapHandler(function() LayerManager.jump("ContestMainUIPanel","ContestRankUIPanel") end)
    return self.panel
end

function ContestMainUIPanel:setTips(str)
	self.panel.info_value:setString(str)
end

--退出
function ContestMainUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ContestMainUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function ContestMainUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function ContestMainUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ContestMainUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end