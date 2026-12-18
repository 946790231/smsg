--wolfer
--
require("LayerHelper")

RaidersDetailUIPanel = {
panel=nil,
}

function RaidersDetailUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function RaidersDetailUIPanel:Create(para)
	local p_name = "RaidersDetailUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

    --获取信息
    local id = para.id
    local raiders = DataManager.getRaidersItemById(id)
    local detail = raiders.detail

    self.panel.raiders_des:setString(detail)

	--加黑色半透明层
    local tmpLayer = createTranslucentLayer()
    tmpLayer:setPosition(ccp(0,0))
    self.panel.layer:addChild(tmpLayer,-1)
	
	--屏蔽触摸事件
    self.panel.layer:registerScriptTouchHandler(function(e,x,y) 
    	--点击空白区域  动画退出
    	
    		local arrayAction = CCArray:create()

    		local move = CCMoveBy:create(0.5,ccp(0,-196))
		    local inOut = CCEaseInOut:create(move, 3)
            arrayAction:addObject(CCCallFunc:create(function() 
                tmpLayer:setVisible(false)
            end))
		    arrayAction:addObject(inOut)
		    arrayAction:addObject(CCCallFunc:create(function() 
		    	self:Release()
		    end))

		    self.panel.layer:runAction(CCSequence:create(arrayAction))
    	
    	return true
    end,false,-128,true)
    self.panel.layer:setTouchEnabled(true)

    local upAction = CCArray:create()
    self.panel.layer:setPosition(ccp(0,-392))  
    local move = CCMoveTo:create(0.5,ccp(0,0))
    local inOut = CCEaseInOut:create(move, 3)
    
    upAction:addObject(CCCallFunc:create(function() 
        tmpLayer:setVisible(false)
    end))
    upAction:addObject(inOut)
    upAction:addObject(CCCallFunc:create(function() 
        tmpLayer:setVisible(true)
    end))

    self.panel.layer:runAction(CCSequence:create(upAction))

    return self.panel.layer
end

--退出
function RaidersDetailUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RaidersDetailUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RaidersDetailUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function RaidersDetailUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end
