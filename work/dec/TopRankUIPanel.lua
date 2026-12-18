--排行逻辑
--Erica
--
require("TopRankFightUIPanel")
require("TopRankWealthUIPanel")
require("TopRankPointsUIPanel")
require("TopRankAttackUIPanel")
require("TopRankDefenseUIPanel")
require("TopRankLifeUIPanel")
require("TopRankFabricUIPanel")
require("TopRankTab")


TopRankUIPanel = {
panel = nil,
waitingUIPanle,
current_idx=7,
topRankTab,
centerUIPanle,
}

function TopRankUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function TopRankUIPanel:Create(para)
    local p_name = "TopRankUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local panel = self.panel

    
    
	function TopRankPanel_Ontouch(e,x,y)
		return true
	end
	
    
	
	function TopRankUIPanel_getListCallback()
		self:hideWaiting()
        TopRankUIPanel_showRankItemPanel(1) 
    end
    
    function TopRankUIPanel_showRankItemPanel(select_idx)
    	local rankItemUIPanle = nil
    	self:hideCenterPanel()
        
    	local id = select_idx
    	if id == 1 then
    		rankItemUIPanle = TopRankFightUIPanel:New()
    	elseif  id == 2 then
    		rankItemUIPanle = TopRankWealthUIPanel:New()
    	elseif  id == 3 then
    		rankItemUIPanle = TopRankPointsUIPanel:New()
    	elseif  id == 4 then
    		rankItemUIPanle = TopRankAttackUIPanel:New()
    	elseif  id == 5 then
    		rankItemUIPanle = TopRankDefenseUIPanel:New()
    	elseif  id == 6 then
    		rankItemUIPanle = TopRankLifeUIPanel:New()
    	elseif  id == 7 then
    		rankItemUIPanle = TopRankFabricUIPanel:New()
    	end
    	local p = rankItemUIPanle:Create()
    	self.centerUIPanle = rankItemUIPanle
    	self.centerUIPanle:Show()
    	self.panel.layer:addChild(p.layer)	
    end

    function TopRankUIPanel_showNoneRankCallBack(isVisible)
        panel.show_none_txt:setVisible(isVisible) 
    end
	
    --添加tab
	self.topRankTab = TopRankTab:New()
	local topranktab_layer = self.topRankTab:create(TopRankUIPanel_showRankItemPanel)	
    self.panel.layer:addChild(topranktab_layer)
    --默认选中第7个
    self.topRankTab:selectTab(1)
	
	--显示等待界面
    self:showWaiting()
    --请求排行列表
    NetReq.Rank_getRanks()

	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step10)

    return self.panel
end

--退出
function TopRankUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TopRankUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function TopRankUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(TopRankPanel_Ontouch)--,false,-129,true)
		self.panel.layer:setTouchEnabled(true)
	end
end



function TopRankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TopRankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

function TopRankUIPanel:hideCenterPanel()
	if  self.centerUIPanle then
		self.centerUIPanle:Hide()
		self.centerUIPanle:Release()
	end
end