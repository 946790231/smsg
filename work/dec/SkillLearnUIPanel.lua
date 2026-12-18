--学习
--Terry
local skillUserHeroId = nil
SkillLearnUIPanel = {
panel=nil,
toolId = nil,
detail_txt = nil,
}

function SkillLearnUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function SkillLearnUIPanel:Create(para)
	local p_name = "SkillLearnUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	skillUserHeroId = para.skillUserHeroId
	--关闭按钮
	local function close_btnCallBack()
		LayerManager.back("SkillLearnUIPanel","SkillUIPanel",{selectIndex = para.selectPos})
		BtnSoundEffect()
	end
	self.panel.button_close_btn.item:registerScriptTapHandler(close_btnCallBack)
	
	function SkillLearnUIPanel_freshList(dataList) 
		local idx = {
			item_head_img = "imgId",
			item_list_name = "name",
			item_list_num = "toolNum",
			item_list_desc = "description",
		 }
		
		 --创建项回调
		 local function OnItemShowCallback(scroll_view,item,data,i)
			item.list_num:setString("X"..item.data.toolNum)
			local head_str = string.format("res/tool_icon/%d.png",item.data.imgId)
			local texture=CCTextureCache:sharedTextureCache():addImage(head_str)
			item.head_img:setTexture(texture)
		 end	
		
		--触摸回调
		function SkillLearnUIPanel_ItemCall(item,x,y)
			if x > 345 and x < 420 then
				self:showWaiting()
				self.toolId = item.data.toolId
				NetReq.Hero_studySkill(para.heroBean.userHeroId,item.data.toolId)
			end
		end
		self.panel:InitListView(dataList,idx,OnItemShowCallback,SkillLearnUIPanel_ItemCall)
	end
	
	local skillData = DataManager.getToolBySkillColor()
	if #skillData > 0 then
		self.panel.list_null:setVisible(false)
		SkillLearnUIPanel_freshList(skillData)
	end
	--加黑色半透明层
	
	function SkillLearnUIPanel_Hero_studySkill(msgObj)
		self:hideWaiting()
		if msgObj then
			if msgObj.rc == 1000 then
				if msgObj.dt.hskls then
					Tips("学习成功")
					DataManager.removeToolListAfterMerge(self.toolId,1)
					close_btnCallBack()
				end
			elseif msgObj.rc == 2001 then
				Tips("技能书不存在")
			elseif msgObj.rc == 2002 then
				Tips("该技能书目前不能学习")
			elseif msgObj.rc == 2003 then
				Tips("已经学习了相同类型的技能")
			elseif msgObj.rc == 2004 then
				Tips("可学技能超过限制")
			end
		end
	end
	
    return self.panel
end

--提供外部调用
function SkillLearnUIPanel_getSkillUserHeroId()
	return skillUserHeroId
end

--退出
function SkillLearnUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SkillLearnUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SkillLearnUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function SkillLearnUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SkillLearnUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end