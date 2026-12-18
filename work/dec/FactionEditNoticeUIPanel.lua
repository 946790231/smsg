FactionEditNoticeUIPanel = {}
function FactionEditNoticeUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--初始化入口
function FactionEditNoticeUIPanel:Create(para)
    local p_name = "FactionEditNoticeUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)
	function FactionEditNoticeUIPanel_Ontouch(e,x,y) 
    	return true
    end

    -- 确定回调
	local function awardBtnClick()
	    local code = self.panel.input_txt:getText()
	    if para.callback then para.callback(code) end
	    self:Hide()
	    self:Release()
	end

	  -- 关闭窗口
    function button_cancel_click()
       BtnSoundEffect()
       self:Hide() 
       self:Release() 
    end
    self.panel.button_go_get_btn.item:registerScriptTapHandler(awardBtnClick)
    self.panel.button_cancel_btn.item:registerScriptTapHandler(button_cancel_click)

    -- 设置输入框的优先级
    self.panel.input_txt:setTouchPriority(-130)
    -- 加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)

    -- 屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(FactionEditNoticeUIPanel_Ontouch,false,-128,true)
    self.panel.layer:setTouchEnabled(true) 
	return self.panel
end


--退出
function FactionEditNoticeUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FactionEditNoticeUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function FactionEditNoticeUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function FactionEditNoticeUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function FactionEditNoticeUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
