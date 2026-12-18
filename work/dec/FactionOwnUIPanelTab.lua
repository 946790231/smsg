FactionOwnUIPanelTab = {
current_idx = 1,
on_tab_selected_callback,
content_layer,
rank_list,
}

local width = 412
local height = 50 
local item_width = 119
local offset = 119
local offmove = 160
local isScrollToRight

function FactionOwnUIPanelTab:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function FactionOwnUIPanelTab:create(on_tab_selected_callback)
	isScrollToRight = false
    self.on_tab_selected_callback = on_tab_selected_callback
    
    local winSize = DirectorGetWinSize()
    local root_layer = CCLayer:create()
    local content_layer = CCLayer:create()
    self.content_layer = content_layer
    self.root_layer = root_layer

    local h_position = 26
    local rank_list = {
        {pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="faction/gang/faction_chat_pressed.png",unselected="faction/gang/faction_chat_normal.png",umeng_tag = "button_rank1"},
        {pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="faction/gang/faction_zhuye_pressed.png",unselected="faction/gang/faction_zhuye_normal.png",umeng_tag = "button_rank2"},
         {pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="faction/gang/faction_menber_pressed.png",unselected="faction/gang/faction_menber_normal.png",umeng_tag = "button_rank3"},
        {pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="faction/gang/faction_nameList_pressed.png",unselected="faction/gang/faction_nameList_normal.png",umeng_tag = "button_rank4"},
        {pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="faction/gang/faction_list_pressed.png",unselected="faction/gang/faction_list_normal.png",umeng_tag = "button_rank5"},
    }
    self.rank_list = rank_list

    local rank_sprite_list = {}
    for k,v in ipairs(rank_list) do
        v.x = winSize.width/12+5+offset*(k-1)
        local quiment_tab = CreateCCSprite(v.unselected)
        quiment_tab:setPosition(v.x,v.y)
        content_layer:addChild(quiment_tab,2)
        quiment_tab.selected = v.name
        quiment_tab.unselected = v.unselected
        if v.umeng_tag == "button_rank1" then --特殊处理
            local task,action = NotificationManager.createNotification(0.8)
            local size = quiment_tab:getContentSize()
            task:runAction(action)
            quiment_tab:addChild(task)
            task:setPosition(ccp(size.width/2,size.height/2+10))
            task:setVisible(false)
            quiment_tab.task = task
        end
        table.insert(rank_sprite_list,quiment_tab)
    end
    self.rank_sprite_list = rank_sprite_list
    
    function changeSpriteSelected(index) 
        for i=1,#self.rank_sprite_list do
            local temp_teb = self.rank_sprite_list[i]
            if i == index then
                local selected = CreateCCSprite(temp_teb.selected)
                temp_teb:setTexture(selected:getTexture())
            else
                local unselected = CreateCCSprite(temp_teb.unselected)
                temp_teb:setTexture(unselected:getTexture())
            end
        end
    end
    
    changeSpriteSelected(1) 
    
    content_layer:setContentSize(CCSize(width,height))
    
    local scroll_view = CCScrollView:create()
    scroll_view:setAnchorPoint(ccp(0,0))
    scroll_view:setDirection(0) -- ·½Ïò
    scroll_view:setTouchEnabled(false)  
    scroll_view:setViewSize(CCSizeMake(width,50))
    scroll_view:setPosition(winSize.width/14,winSize.height/5*3+62)
    scroll_view:setContentOffset(ccp(0,0))
    
    root_layer:addChild(scroll_view)

    function isSpriteClicked(sprite,x,y)
        local contentSize = sprite:getContentSize()
        local pos_x,pos_y = sprite:getPosition()
        local mid_w = contentSize.width/2
        local mid_h = contentSize.height/2
        local mid_x = pos_x
        local mid_y = pos_y
        if math.abs(x-mid_x) <mid_w and math.abs(y-mid_y)<mid_h then
            return true
        end
        return false
    end
    
    local function isTouchScrollView(x,y)
        local sx,sy = scroll_view:getPosition()
        local contentSize = scroll_view:getContentSize()
        local w = contentSize.width
        local h = contentSize.height
        
        if x>sx and x<sx+w and y>sy and y<sy+h then
            return true
        end
        return false
    end
    
    local function clickTab(x,y)
        if not isTouchScrollView(x,y) then
            return
        end
        local sx,sy = scroll_view:getPosition()
        x = x - sx
        
        if isScrollToRight then
            x = x + item_width
        end
        
        for i=1,#rank_sprite_list do
            local bx,by = rank_sprite_list[i]:getPosition()
            local contentSize = rank_sprite_list[i]:getContentSize()
            if x>bx-contentSize.width/2 and x<bx+contentSize.width/2 then
                self:selectTab(i)
                return
            end
        end
    end
    
    local function moveToRight()
        local curX,curY = self.content_layer:getPosition()
        local curX = -offmove
        self.content_layer:runAction(CCMoveTo:create(0.3,ccp(curX,curY)))
        isScrollToRight = true
     
    end
    
    local function moveToLeft()
        local curX,curY = self.content_layer:getPosition()
        local curX = 0
        self.content_layer:runAction(CCMoveTo:create(0.3,ccp(curX,curY)))
        isScrollToRight = false
    end
    
    self.moveToRight = moveToRight
    self.moveToLeft = moveToLeft
    
    --Ìí¼ÓÏò×óÏòÓÒ¼ýÍ·
    local rightArrow = createMenuItem("toprank/arrow_right_img.png","toprank/arrow_right_img.png",454,568,moveToRight)
    local leftArrow = createMenuItem("toprank/arrow_left_img.png","toprank/arrow_left_img.png",19,568,moveToLeft)
    root_layer:addChild(rightArrow)
    root_layer:addChild(leftArrow)
    local moveLeftAction = ActionHelper.createMoveActionForever(-3,0)
    leftArrow:runAction(moveLeftAction)
    local moveRightAction = ActionHelper.createMoveActionForever(3,0)
    rightArrow:runAction(moveRightAction)
    
    local start_pos
    local touch_pos
    local isMove = false
    local curX,curY
    local resX,resY
    local function ontouch(e,x,y)
        if e == "began" then
            if isTouchScrollView(x,y) then--´¥ÃþÊÂ¼þÊÇ·ñ·¢ÉúµÄscroll_viewÇøÓò
               start_pos={x=x,y=y}
               touch_pos={x=x,y=y}
               resX,resY = content_layer:getPosition()
            end
        elseif e=="moved" then
            if touch_pos then
               if math.abs(touch_pos.x-x) > 10 or math.abs(touch_pos.y-y) > 10 then
                    touch_pos = nil
               end
            end
        
            if start_pos then
               content_layer:setPosition(resX+(x-start_pos.x),resY)
            end
        else 
            if start_pos then
               if x - start_pos.x > 10 then
                    moveToLeft()
               elseif x - start_pos.x < -10 then
                    moveToRight()
               else
                    self.content_layer:runAction(CCMoveTo:create(0.3,ccp(resX,resY)))
               end
               start_pos = nil 
            end
            
            if touch_pos then
               clickTab(x,y)
               touch_pos = nil
            end
        end
        return true
    end
    root_layer:registerScriptTouchHandler(ontouch)
    root_layer:setTouchEnabled(true)
   
    scroll_view:setContainer(content_layer)
    return root_layer
end

function FactionOwnUIPanelTab:showMsgNotice()
    for i,v in ipairs(self.rank_sprite_list) do
        if v.task then
            v.task:setVisible(true)
            break
        end
    end
end

function FactionOwnUIPanelTab:hideMsgNotice()
    for i,v in ipairs(self.rank_sprite_list) do
        if v.task then
            v.task:setVisible(false)
            break
        end
    end
end


function FactionOwnUIPanelTab:selectTab(tab_idx)
    if self.current_idx ~= tab_idx then
		self.current_idx = tab_idx
		
		if self.current_idx > 4 then
			self.moveToRight()
		elseif self.current_idx < 4 then
			self.moveToLeft()
		end
    
		--¸ßÁÁµ±Ç°Ñ¡ÖÐµÄ°´Å¥
		--self.button_selected:setPosition(self.rank_sprite_list[self.current_idx]:getPosition())
		changeSpriteSelected(tab_idx) 

        --ÇÐ»»»Øµ÷£¬¸Ä±äÍâ²¿Õ¹Ê¾ÄÚÈÝ
        self.on_tab_selected_callback(tab_idx)
    	--logÍ³¼Æ
    end
end