SelectButton ={
	unSelectSprite = nil,
	selectSprite = nil,
	btnContainer = nil
}


function SelectButton:new()
    local o = {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function SelectButton:create(selectImg,unSelectImg)
   self.btnContainer = CCLayer:create()

   selectImg = selectImg or 'events/select.png'
   unSelectImg = unSelectImg or 'events/unselect.png'


   self.selectSprite = CreateCCSprite(selectImg)
   self.unSelectSprite = CreateCCSprite(unSelectImg)
   
   self.btnContainer:addChild(self.selectSprite)
   self.btnContainer:addChild(self.unSelectSprite)
end

function SelectButton:setSelect(select)
   
   if select then 
     self.selectSprite:setVisible(true)
     self.unSelectSprite:setVisible(false)
   else 
     self.selectSprite:setVisible(false)
     self.unSelectSprite:setVisible(true)
   end
end

function SelectButton:removeForParent()
	-- self.selectSprite:removeAllChildrenWithCleanup(true)
	-- self.unSelectSprite:removeAllChildrenWithCleanup(true)
	self.btnContainer:removeAllChildrenWithCleanup(true)
	cclog("remove button")
end


function SelectButton:addToLayer(layer,x,y)
  x = x or 0
  y = y or 0
  self.btnContainer:setPosition(x,y)
  layer:addChild(self.btnContainer)
end