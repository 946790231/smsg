--zhc 喇叭消息发送框

SendMsgUIPanel = {
panel = nil,
}

function SendMsgUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function SendMsgUIPanel:Create(para)
	local p_name = "SendMsgUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    
    local touch_pos = nil
    function SendMsgUIPanel_Ontouch(e,x,y)
    	cclog(x,y)
    	if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(x-touch_pos.x)> 10 or math.abs(y-touch_pos.y)>10 then
                    touch_pos = nil
                end
            end
        else cclogtab{x=x,y=y}
    		if touch_pos then
    			touch_pos = nil
    		end
        end
		return true
	end

    function SendMsgUIPanel_close(act)
    	if para and para.callback then para.callback(act,self.panel.pop_txt:getText()) end
    	self:Hide() 
    	self:Release()
	end
    self.panel.dialog_ok_btn_btn.item:registerScriptTapHandler(function() SendMsgUIPanel_close("yes")  end)
   	self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(function() SendMsgUIPanel_close("no") end)
    
    --加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)
    --屏蔽触摸事件
    -- self.panel.layer:registerScriptTouchHandler(SendMsgUIPanel_Ontouch,false,-128,true)
    -- self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function SendMsgUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SendMsgUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SendMsgUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function SendMsgUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SendMsgUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end