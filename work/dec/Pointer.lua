--主页 looming

Pointer = {
panel,
}

function Pointer:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function Pointer:Create(para)
    local panel = Panel:New()
	self.panel = panel
    local layer = CCLayer:create()
	panel.layer = layer
	
	--绑定触摸事件
	local touch_pos
	function PointerOntouch(e,x,y) --cclog("home touch",e,x,y)
        if e == "ended" then
			local pointer_dot,pointer_dot_action = ActionHelper.createFrameAnim("pointer")
			panel.layer:addChild(pointer_dot)
			pointer_dot:setPosition(x,y)
			pointer_dot:runAction(pointer_dot_action)
        end
        return true
    end
	
    return panel
end

--退出
function Pointer:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
		cclog("Pointer Relese end")
	end
end

--隐藏
function Pointer:Hide()
	if self.panel then
		cclog("Pointer Hide")
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function Pointer:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(PointerOntouch,false,-1024,false)
		self.panel.layer:setTouchEnabled(true)
	end
end




