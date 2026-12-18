--创建角色引导页逻辑
--ERICA
--
CreateUserGuideUIPanel = {
panel = nil,
}


function CreateUserGuideUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function CreateUserGuideUIPanel:Create(para)
	local p_name = "CreateUserGuideUI"
    local panel = Panel:New()
	self.panel = panel
    self.panel:InitPanel(p_name)
	local next_id = para.id
		if next_id == 1 then 
			self.panel.toast_msg:setString("穿越时空的旅行者，欢迎你来到神魔三国的世界，请问你的名字是......？")
            MainBGMusic()
		elseif next_id == 2 then
			self.panel.toast_msg:setString("请选择一名主公")
	end
	
	function CreateUserGuideUIPanel_Ontouch(e,x,y) cclog("CreateUserGuideUIPanel_Ontouch touch",e,x,y)
		CreateUserGuideUIPanel_Next()
		return true
	end
	
	function CreateUserGuideUIPanel_Next()				
		--先检测，再跳转
		local next_id = para.id
		if next_id == 1 then 
			Main_CreateUserName()
			self:Release()
		elseif next_id == 2 then
			local name = para.name 
			local code = para.code or 0
			require("CreateUserHeroPanel")
			CreateUserHero({["name"] = name, ["code"] = code})
			self:Release()	
		end
	end
    return self.panel
end

--退出
function CreateUserGuideUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CreateUserGuideUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CreateUserGuideUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(CreateUserGuideUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end