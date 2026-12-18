--wolfer
--
require("LayerHelper")

VipDetailUIPanel = {
panel=nil,
}

function VipDetailUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function VipDetailUIPanel:Create(para)
	local p_name = "VipDetailUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

    --获取信息
    local level = para.i
	local levelText = DataManager.getVipByLevel(level).vipDesc
    --更改信息
    local img = string.format("8.tavern/v%d.png",level)
    local texture = CCTextureCache:sharedTextureCache():addImage(img)
    self.panel.vip_pic:setTexture(texture)
    self.panel.vip_text:setString(level)
    self.panel.vip_des:setString(levelText)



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
function VipDetailUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function VipDetailUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function VipDetailUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function VipDetailUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end
