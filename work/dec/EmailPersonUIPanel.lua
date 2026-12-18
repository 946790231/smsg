-- 个人邮件逻辑文件
require("EmailDialogUIPanel")

EmailPersonUIPanel = {
panel = nil,
index=nil,
}

function EmailPersonUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end

--初始化入口
function EmailPersonUIPanel:Create()
    local p_name = "EmailPersonUI"
    self.panel = Panel:New()
	if not self.panel then
		return nil
	end
    self.panel:InitPanel(p_name)

    local idx = {
        item_item_info="info",	
    }
	
	--删除弹框回调
	local function ShowDeleteDialogCallBack(i)
		if buttonOrder==1 then --确定
        end
	end
	
	--删除二次确认
	local function ShowDeleteDialog()
		DialogPanel.ShowMsg("您确定要删除该邮件吗?", 1, ShowDeleteDialogCallBack,nil,nil,nil)
	end
	
	--列表item点击回调
	local function EmailPersonUIPanel_ItemCall(item,x,y)
		if x>323 and x<413 and y<46 and y>5 then
			ShowDeleteDialog()
		else
			local emailPanel=EmailDialogUIPanel:New()
			local emailDialog=emailPanel:Create()
			self.panel.layer:addChild(emailDialog.layer)
		end
		
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local icon=CreateCCSprite("email/email_icon.png")
		icon:setPosition(item.head_box:getPosition())
		icon:setScale(0.75)
		item.itemLayer:addChild(icon)
		
	end	
	
	--列表刷新
	function EmailPersonUIPanel_freshList() 
		-- data = DataManager.getHerosByStar() or {} --DataManager.getHeroList() or {}	
		--data={
		-- {info="传说中的武器，传闻是创造这个世界的一个SB的GM锁使用的武器"},
		--}
		local data = DataManager.getEmailByType(Constant.email_type_person) or {}
		
		if #data ==0 then
			self.panel.show_none_txt:setVisible(true)
		else
			self.panel.show_none_txt:setVisible(false)
		end
		
		self.panel:InitListView(data,idx,OnItemShowCallback,EmailPersonUIPanel_ItemCall)
		
	end
	
	EmailPersonUIPanel_freshList()
	
	
	--个人邮件按钮
	self.panel.email_person_btn.item:registerScriptTapHandler(function()  BtnSoundEffect() end)
	self.panel.email_delateAll_btn.item:registerScriptTapHandler(function() Tips("没有可删除的邮件") BtnSoundEffect()  end)
	--系统邮件按钮
	self.panel.email_system_btn.item:registerScriptTapHandler(function() 
	LayerManager.jump("EmailPersonUIPanel","EmailSystemUIPanel") 
	BtnSoundEffect()
	end)
	
	--返回按钮绑定
	-- self.panel.back_txt_btn.item:registerScriptTapHandler(function() BtnSoundEffect() end)
	
	local touch_pos = nil	
	function EmailPersonUIPanel_Ontouch(e,x,y)
		return true
	end
	
	
    return self.panel
end

--退出
function EmailPersonUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EmailPersonUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EmailPersonUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(EmailPersonUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

