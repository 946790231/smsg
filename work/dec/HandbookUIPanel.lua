--选择装备强化页逻辑
--Erica
--
require("DataManager")
require("EquipmentInfoUIPanel")
require("HeroInfoPanel")

HandbookUIPanel = {
panel=nil,
g_selectType,
idx,
}

function HandbookUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function HandbookUIPanel:Create(para)
    local p_name = "HandbookUI"
    local panel = Panel:New()
	self.panel = panel
    self.panel:InitPanel(p_name)
   
	local data = {
    }
	
	g_selectType = 1
	self.idx = {
		item_head_bg ="icon",
    }
	require("CardManager")
		--返回
	function HandbookUIPanel_ItemCall(item,x,y)
		local tmpEquipmentInfo = EquipmentInfoUIPanel:New()
		local tmppanel = tmpEquipmentInfo:CreateStatic(item.data)
		
		tmpEquipmentInfo:Show()
		self.panel.layer:addChild(tmppanel.layer)			
	end
	
		--返回
	function HandbookUIPanel_HeroItemCall(item,x,y)
		local tmpHeroInfo = HeroInfoPanel:New()
        local para = {}
        para.heroBean = item.data
        para.onlyShowCloseButton = true
		local tmppanel = tmpHeroInfo:Create(para)
			
		tmpHeroInfo:Show()
		self.panel.layer:addChild(tmppanel.layer)	
	end
	
	function HandbookUIPanel_freshList(j)
		self.data = DataManager.getHandBookListData(j)
        if not self.data then return end

		if j < 4 then		
			self.panel:InitListView(self.data,self.idx,HandbookUIPanel_HeroItemCall)
			local items_h = self.panel.scroll_view.listview_items
			for i=1,#self.data do
				local hero = GetHeroHeadForHandbook(self.data[i])
				items_h[i].itemLayer:addChild(hero)
				hero:setPosition(items_h[i].head_bg:getPosition())
			end	
		else
			self.panel:InitListView(self.data,self.idx,HandbookUIPanel_ItemCall)
			local items_e = self.panel.scroll_view.listview_items
			for i=1,#self.data do
				local equipment = GetEquipmentHeadForHandbook(self.data[i])
				items_e[i].itemLayer:addChild(equipment)
				equipment:setPosition(items_e[i].head_bg:getPosition())
			end
		end
	
	end
	HandbookUIPanel_freshList(0)
	
    self.panel.layer_back_btn.item:registerScriptTapHandler(function() LayerManager.back("HandbookUIPanel","HelpUIPanel",heroUp_UpheroId) BtnSoundEffect() end)
	
	self.panel.task_weiguo_btn.item:registerScriptTapHandler(function() self:HandbookUIPanel_WeiguoBtn_click() BtnSoundEffect() end)
    self.panel.task_shuguo_btn.item:registerScriptTapHandler(function() self:HandbookUIPanel_ShuguoBtn_click() BtnSoundEffect() end)
    self.panel.task_wuguo_btn.item:registerScriptTapHandler(function() self:HandbookUIPanel_WuguoBtn_click() BtnSoundEffect() end)
    self.panel.task_qunxiong_btn.item:registerScriptTapHandler(function() self:HandbookUIPanel_QunxiongBtn_click() BtnSoundEffect() end)
    self.panel.task_zhuangbei_btn.item:registerScriptTapHandler(function() self:HandbookUIPanel_ZhuangbeiBtn_click() BtnSoundEffect() end)

	local scroll_view = self.panel.scroll_view
	function HandbookUIPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end

function HandbookUIPanel:HandbookUIPanel_WeiguoBtn_click()
	cclog("HandbookUIPanel_WeiguoBtn_click")
	self:DoBtn_click(1)
	HandbookUIPanel_freshList(0)
end

function HandbookUIPanel:HandbookUIPanel_ShuguoBtn_click()
	cclog("HandbookUIPanel_ShuguoBtn_click")
	self:DoBtn_click(2)
	HandbookUIPanel_freshList(1)
end

function HandbookUIPanel:HandbookUIPanel_WuguoBtn_click()
	cclog("HandbookUIPanel_WuguoBtn_click")
	self:DoBtn_click(3)
	HandbookUIPanel_freshList(2)
end

function HandbookUIPanel:HandbookUIPanel_QunxiongBtn_click()
	cclog("HandbookUIPanel_QunxiongBtn_click")	
	self:DoBtn_click(4)
	HandbookUIPanel_freshList(3)
end

function HandbookUIPanel:HandbookUIPanel_ZhuangbeiBtn_click()
	cclog("HandbookUIPanel_ZhuangbeiBtn_click")
	self:DoBtn_click(5)
	HandbookUIPanel_freshList(4)
end


--退出
function HandbookUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HandbookUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function HandbookUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HandbookUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end
function HandbookUIPanel:DoBtn_click(i)
	g_selectType = i
	if i == 1 then
		self.panel.task_weiguo_g:setPosition(self.panel.task_weiguo_y:getPosition())
	elseif  i == 2 then
		self.panel.task_weiguo_g:setPosition(self.panel.task_shuguo_y:getPosition())
	elseif  i == 3 then
		self.panel.task_weiguo_g:setPosition(self.panel.task_wuguo_y:getPosition())
	elseif  i == 4 then
		self.panel.task_weiguo_g:setPosition(self.panel.task_qunxiong_y:getPosition())
	elseif  i == 5 then
		self.panel.task_weiguo_g:setPosition(self.panel.task_zhuangbei_y:getPosition())
	end

end


