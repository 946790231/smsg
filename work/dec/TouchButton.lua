TouchButton ={
	pressedSprite = nil,
	commonSprite = nil,
	disSprite=nil,
	btnContainer = nil,
	isEnable=true,
	isPressed=false,
}


function TouchButton.Create(selectImg,unSelectImg,disImg,callback)
	local btn=TouchButton:new()
	local view=btn:create(selectImg,unSelectImg,disImg,callback)
	-- cclog(".....")
	return btn,view
end


function TouchButton:new()
    local o = {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function TouchButton:create(selectImg,unSelectImg,disImg,callback)
   self.btnContainer = CCLayer:create()

   self.commonSprite = CreateCCSprite(selectImg)
   self.pressedSprite = CreateCCSprite(unSelectImg)
   
    if disImg then
		self.disSprite=CreateCCSprite(disImg)
		self.btnContainer:addChild(self.disSprite)
		self.disSprite:setVisible(false)
	end
   
   
   self.btnContainer:addChild(self.commonSprite)
   self.btnContainer:addChild(self.pressedSprite)
   self.pressedSprite:setVisible(false)
   
   local function TouchButton_Update()
		if self.isPressed==true and self.isEnable==true then
			callback()
		end
   end
   
   local function TouchButton_OnTouch(e,x,y)
		if self.isEnable==false then
			self.commonSprite:setVisible(false)
			self.pressedSprite:setVisible(false)
			return false
		end
	
		x=self.btnContainer:convertToNodeSpace(ccp(x,y)).x
		y=self.btnContainer:convertToNodeSpace(ccp(x,y)).y
		-- cclog("TouchButton_OnTouch:"..x.." "..y)
		if e=="began" then
			-- cclog("self.commonSprite:"..self.commonSprite:getPositionX())
			if self.commonSprite:boundingBox():containsPoint(ccp(x,y)) then
				self.commonSprite:setVisible(false)
				self.pressedSprite:setVisible(true)
				self.isPressed=true
			end
		elseif e=="moved" then
			if self.pressedSprite:boundingBox():containsPoint(ccp(x,y)) then
				-- self.isPressed=true
				self.commonSprite:setVisible(false)
				self.pressedSprite:setVisible(true)
				-- cclog(11111111111111)
			else
				self.isPressed=false
				self.commonSprite:setVisible(true)
				self.pressedSprite:setVisible(false)
				-- cclog(2222222222222)
			end
		else
			self.isPressed=false
			self.commonSprite:setVisible(true)
			self.pressedSprite:setVisible(false)
		end
		return true
   end
   
   local updateAction=CCSequence:createWithTwoActions(CCDelayTime:create(0.1),
   CCCallFunc:create(
   function()
		TouchButton_Update()
   end))
   self.btnContainer:runAction(CCRepeatForever:create(updateAction))
   self.btnContainer:registerScriptTouchHandler(TouchButton_OnTouch,false,-128,false)
   self.btnContainer:setTouchEnabled(true)
   
   return self.btnContainer
end


function TouchButton:removeForParent()
	-- self.commonSprite:removeAllChildrenWithCleanup(true)
	-- self.pressedSprite:removeAllChildrenWithCleanup(true)
	self.btnContainer:removeAllChildrenWithCleanup(true)
	cclog("remove button")
end

function TouchButton:setEnabled(b)
	if self.isEnable~= b then
	self.isEnable=b
	self.isPressed=false
	if b==true then
		self.commonSprite:setVisible(true)
		self.pressedSprite:setVisible(false)
		if self.disSprite then
			self.disSprite:setVisible(false)
		end
		 self.btnContainer:setTouchEnabled(true)
	else
		self.commonSprite:setVisible(false)
		self.pressedSprite:setVisible(false)
		if self.disSprite then
			self.disSprite:setVisible(true)
		end
		 self.btnContainer:setTouchEnabled(false)
	end
	end
end


function TouchButton:setPosition(x,y)
  x = x or 0
  y = y or 0
  self.btnContainer:setPosition(x,y)
end