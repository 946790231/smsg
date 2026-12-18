TopRankTab = {
current_idx = 1,
on_tab_selected_callback,
content_layer,
rank_list,
}

local width = 412
local height = 50 
local item_width = 83
local offset = 83
local isScrollToRight

function TopRankTab:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function TopRankTab:create(on_tab_selected_callback)
	 isScrollToRight = false
    self.on_tab_selected_callback = on_tab_selected_callback
    
    local winSize = DirectorGetWinSize()
    local root_layer = CCLayer:create()
    local content_layer = CCLayer:create()
    self.content_layer = content_layer
    self.root_layer = root_layer

	local h_position = 25
	local rank_list = {
		{pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="toprank/title_img_1.png",unselected="toprank/title_img_gray_1.png",umeng_tag = "button_rank1"},
		{pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="toprank/title_img_2.png",unselected="toprank/title_img_gray_2.png",umeng_tag = "button_rank2"},
		{pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="toprank/title_img_3.png",unselected="toprank/title_img_gray_3.png",umeng_tag = "button_rank3"},
		{pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="toprank/title_img_4.png",unselected="toprank/title_img_gray_4.png",umeng_tag = "button_rank4"},
		{pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="toprank/title_img_5.png",unselected="toprank/title_img_gray_5.png",umeng_tag = "button_rank5"},
		{pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="toprank/title_img_6.png",unselected="toprank/title_img_gray_6.png",umeng_tag = "button_rank6"},
		{pic="common/small_card_normal.png",x=0,y=h_position,offsetX=0,name="toprank/title_img_7.png",unselected="toprank/title_img_gray_7.png",umeng_tag = "button_rank7"},
	}
    self.rank_list = rank_list

	local rank_sprite_list = {}
	for k,v in ipairs(rank_list) do
		v.x = winSize.width/12+5+offset*(k-1)
		local toprank_tab = {}
		local toprank_card = CreateCCSprite(v.unselected)
		toprank_card:setPosition(v.x,v.y)
		content_layer:addChild(toprank_card,2)
		toprank_card.selected = v.name
		toprank_card.unselected = v.unselected
		table.insert(rank_sprite_list,toprank_card)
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
    scroll_view:setDirection(0) -- 方向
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
            x = x + item_width*2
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
        local curX = -2*offset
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
    
    --添加向左向右箭头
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
            if isTouchScrollView(x,y) then--触摸事件是否发生的scroll_view区域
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


function TopRankTab:selectTab(tab_idx)
    if self.current_idx ~= tab_idx then
		self.current_idx = tab_idx
		
		if self.current_idx > 4 then
			self.moveToRight()
		elseif self.current_idx < 4 then
			self.moveToLeft()
		end
    
		--高亮当前选中的按钮
		--self.button_selected:setPosition(self.rank_sprite_list[self.current_idx]:getPosition())
		changeSpriteSelected(tab_idx) 

        --切换回调，改变外部展示内容
        self.on_tab_selected_callback(tab_idx)
    	--log统计
    	UmengLogEventLua(TAG_LOG_EVENT_ID_KV,self.rank_list[self.current_idx].umeng_tag)
    end
end