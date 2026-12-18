MaskHeroCard={
	heroCard=nil
}

function MaskHeroCard:new(o )
	local o =  {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function MaskHeroCard:create(heroCard)
   self.card = CCLayer:create()
   self.card:addChild(heroCard,0)
   self.heroCard=heroCard
   self.card:setAnchorPoint(ccp(0,0))
   self.cardMask = CCLayerColor:create(ccc4(0,0,0,100))
   local size = heroCard:getContentSize()
   self.cardMask:setContentSize(size)
   self.cardMask:setPosition(-size.width/2,-size.height/2)
   self.cardMask:setVisible(false)
   self.cardMask:setScale(heroCard:getScale())
   self.card:addChild(self.cardMask)
   return self.card
end


function MaskHeroCard:removeMask()
   self.cardMask:setVisible(false)
end

function MaskHeroCard:addMask()
   self.cardMask:setVisible(true)
end