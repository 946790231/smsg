
MutliScrollView={
   list= nil,
   containerLayer=nil,
   viewSize=nil,
   scroll_view=nil,
   vis = false,
}


--新建，类似构造函数
function MutliScrollView:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

-- --初始化
function MutliScrollView:Create(para)
    local panel = Panel:New()
    self.panel = panel 

    local p_name = "EmptyUI"
    self.panel:InitPanel(p_name)


    if self.containerLayer == nil then 
       self.containerLayer = CCLayer:create()
       self.containerLayer:setAnchorPoint(ccp(0,0))
    end
    

    local width = para.width or 480
    local height = para.height or 800
    self.viewSize = {width = width,height = height}
    self.list = {}

    local scroll_view = CCScrollView:create()

    scroll_view:setViewSize(CCSizeMake(self.viewSize.width,self.viewSize.height))  
    scroll_view:setDirection(1) -- 方向
    scroll_view:setTouchEnabled(true)  
    scroll_view:setPosition(0,0)
    scroll_view:setAnchorPoint(ccp(0,0))

    self.panel.layer:addChild(scroll_view)

    scroll_view:setContainer(self.containerLayer)
    
    self.scroll_view = scroll_view

    --注册一个触屏事件
    local touch = nil
    function onClick(e,x,y)
        if e == "began" then
            touch = {x=x,y=y}
           -- local cc,ccs = self:clickName(x,y)
           -- if cc and ccs then ccs:clickNameBG(cc) return false end
        elseif e=="moved" then
            if touch then
                if math.abs(touch.x -x ) >10 or math.abs(touch.y - y ) >10 then
                    touch = nil
                end
            end
        else
            if touch then
                if self.vis == true then 
                    if (x > 10 and x < 470 and y > 175 and y < 575) then
                        local play = self:clickPlay(touch.x,touch.y)
                        if play then 
                            ContestTrainUIPanel_reqReport(play.data)  
                            touch = nil
                            return true 
                        end
                        local cc,ccs = self:clickName(touch.x,touch.y)
                        if cc  then 
                            if ccs then
                                ccs:clickNameBG(cc) 
                            end
                            touch = nil
                            return true
                        end
                        local bet , bBet= self:clickBet(touch.x,touch.y)
                        if bet then
                            if bBet then
                                bBet:pourBtnClick(bet.data.id)
                            end
                            touch = nil
                            return true
                        end
                        local tab = self:cliclTab(touch.x,touch.y)
                        if tab then 
                            tab.buttondata.func() 
                            if self.viewSize.height >=  self.containerLayer:getContentSize().height then
                                self:initUI()
                            end
                            touch = nil
                            return true
                        end 
                    end
                end
                touch = nil
            end
        end
        return true
    end
    self.panel.layer:registerScriptTouchHandler(onClick)
    self.panel.layer:setTouchEnabled(true)

    return self.panel
end

--点击战报
function MutliScrollView:clickPlay(x,y)
    for i,v in ipairs(self.list) do
        for j,k in ipairs(v.trainReport) do
            if v:isClickThis(k,x,y) and v.open == true then
                return k
            end
        end
    end
    return nil
end

--点击下注
function MutliScrollView:clickBet(x,y)
    for i,v in ipairs(self.list) do
        for j,k in ipairs(v.betButtonList) do
            if v:isClickThis(k,x,y) and v.open == true then
                return k,v
            end
        end
    end
    return nil,nil
end

--点击tab
function MutliScrollView:cliclTab(x,y)
    local offY = self.panel.layer:getPositionY() + self.containerLayer:getPositionY()
    for i,v in ipairs(self.list) do
        if v:isClickThis(v.button,x,y) and v.button.buttondata.canClick == true then
            return v.button
        end
    end
    return nil
end

--点击了那一个名字
function MutliScrollView:clickName(x,y)
    --cclog("xy",y)
    -- if self.containerLayer:getPositionY() == -84 then return end
    local offY = self.panel.layer:getPositionY() + self.containerLayer:getPositionY()
    for i,v in ipairs(self.list) do
        for j,k in ipairs(v.nameList) do
            if v:isClickThis(k,x,y) and v.open == true then
                return k,v
            end
        end
    end
    return nil,nil
end

--清除界面
function MutliScrollView:cleanUI()
    self.list = {}
    if  self.containerLayer  then 
        cclog("function MutliScrollView:cleanUI()")
        self.containerLayer:removeAllChildrenWithCleanup(true)
    end
    self:refreshUI()
end

--添加孩子
function MutliScrollView:addBtnScrollView(buttonScrollView)
    table.insert(self.list,buttonScrollView)
    buttonScrollView:setMultiScrollView(self)
    local panel = buttonScrollView:getContent()
    self.containerLayer:addChild(panel)
end

function MutliScrollView:initUI()
    self:refreshUI()
    local size = self.containerLayer:getContentSize()
    local y = -size.height+self.viewSize.height
    self.containerLayer:setPosition(0,y)

    local point = self.scroll_view:getContentOffset()
end

function MutliScrollView:refreshUI()
    local point = self.scroll_view:getContentOffset()
    
    local tempSize = self.containerLayer:getContentSize()

    local posx = 0
    local posy = -400
    local height = 0

    for i,v in ipairs(self.list) do
        local content = v:getContent()
        content:setPosition(posx,posy-height-v:getBtnHeight()*0.5)
        height = height + v:getContentHeight()+10
    end

    for i,v in ipairs(self.list) do
         local content = v:getContent()
        content:setPosition(content:getPositionX(),content:getPositionY()+height)
    end
   

    self.containerLayer:setContentSize(CCSizeMake(self.viewSize.width,height))
    
    point = self.scroll_view:getContentOffset()
    
    self.scroll_view:setContentOffset(ccp(0,point.y-(height - tempSize.height)))
   
end

function MutliScrollView:setVis(value)
    self.vis = value
    self.panel.layer:setVisible(value)
end