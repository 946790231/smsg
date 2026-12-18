LightBox = {
    lightContainer =  nil
}

function LightBox:new()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function LightBox:create(card,showType)
    self.lightContainer = CCLayer:create()
    local light,lightAction = ActionHelper.createFrameAnim("gift_bag_open")
    self.lightContainer:addChild(light)
    light:runAction(lightAction)
    self.lightContainer:addChild(card)
	
    card:setScale(0.8)
    local x = card:getPositionX()
    local y = card:getPositionY()
    card:setPosition(0,0)
	card:setScale(0)
    local moveTo =CCMoveTo:create(0.2,ccp(x,y))
    local scaleTo = CCScaleTo:create(0.2,1.2)
    local scaleTo2 = CCScaleTo:create(0.1,0.8)
    local arr = CCArray:create()
    arr:addObject(moveTo)
    arr:addObject(scaleTo)
    arr:addObject(scaleTo2)
    card:runAction(CCSequence:create(arr))
end

function LightBox:addToLayer(layer,x,y)
   layer:addChild(self.lightContainer)
   self.lightContainer:setPosition(x,y)
end 

