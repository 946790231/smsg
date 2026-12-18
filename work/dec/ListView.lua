--列表
--looming
--[[--
listview的生成信息于scroll_info描述，listview中的item，通过在panel的布局文件中指定item=1来标记
列表控件在复合生成时，是从下向上生成，会将pic和txt相对于屏幕中心点的偏移，换算为相对于scroll_view的左下角偏移
scroll_info包括属性字段
direction		列表方向 1为纵向 2为横向
grid			该属性标识不为nil，且不为false则列表为网格
grid.line_count 网格中每行容纳的元素个数
append			列表下方扩展内容，append中可嵌套定义pic和txt
--]]--

require("ListViewItem")

ListView = {}

function ListView:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--增加OnFocusCallback,OnUnFoucusCallback 函数，用于触摸 释放回调函数 不传则不会处理相应操作
function ListView:Init(data,tmp_idx,OnItemShowCallback,OnTouchCallback,scroll_bar,panel,segmentLen,OnFocusCallback,OnUnFoucusCallback,is_scroll_load,onMoveCallbackFunc)
	local scroll_view = panel.scroll_view
    if not scroll_view then return end
   
	local item_min = 0
	local item_max = 0
	local last_index = 0
	local last_offy = 0
	local is_max_index = false
    local data_len = data and #data or 0 --数据条目数
    local data_cur_len = data_len
    local SEGMENT_LEN = segmentLen or 20  --动态加载时，每次分段加载的条目数
    local isLoading = false
    
    scroll_view.callback_func = OnTouchCallback
	scroll_view.focuscallback_func = OnFocusCallback
	scroll_view.unfocuscallback_func = OnUnFoucusCallback
    scroll_view.on_item_show_func = OnItemShowCallback
	scroll_view.onMoveCallbackFunc = onMoveCallbackFunc --移动时候调用
	scroll_view.item_focus_sprite = nil
    local item_w = scroll_view.item_w
    local item_h = scroll_view.item_h
    local view_h = scroll_view.view_h
    local view_w = scroll_view.view_w
	local item_show_num = math.floor((view_h / item_h)+0.5) + 3 --采用四舍五入方式，动态加载时，每次分段加载的条目数
	
	--加载全部
	if is_scroll_load then
		item_show_num = SEGMENT_LEN
	end
    --总分段数
    local function getSegmentCount()
        return math.ceil(data_len/SEGMENT_LEN)
    end
    
    --当前已加载的分段数
    local function getCurrentSegmentCount()
        return math.ceil(data_cur_len/SEGMENT_LEN)
    end

    local container_layer = scroll_view.container_layer
    if container_layer then --数据更新(全部)
        --container_layer:removeAllChildrenWithCleanup(true) cclog("container_layer update")
        container_layer = CCLayer:create()
        scroll_view.container_layer = container_layer
    else
        container_layer = CCLayer:create()
        scroll_view.container_layer = container_layer
    end
    local touch_pos
    local mv_limit = 10
    local bar_touch
    local function bar_touch_event(e,x,y)
        if not scroll_view.bar_sprite then return end
        if e == "began" then
            if isClickSprite(scroll_view.bar_sprite,x,y) then
                bar_touch = {x=x,y=y}
            end
        elseif e=="moved" then
            --拖动滑动条
            if bar_touch then
                local delta_y =  (bar_touch.y - y)
                if scroll_view.total_h ~= scroll_view.view_h then
                    delta_y = delta_y/((scroll_view.view_h-44.5)/(scroll_view.total_h-scroll_view.view_h))
                end
                local s_p = scroll_view:getContentOffset()
                local dst = s_p.y+delta_y
                dst = dst >=0 and 0 or dst
                dst = (dst < (-scroll_view.total_h + scroll_view.view_h)) and (-scroll_view.total_h + scroll_view.view_h) or dst
                scroll_view:setContentOffset(ccp(s_p.x,dst))
                bar_touch = {x=x,y=y}
            end
        else
            bar_touch = nil
        end
    end
                
	local offset = scroll_view.offset or {x=0,y=0}
    scroll_view.offset = offset
    scroll_view.total_h = view_h
    
    --创建列表条目
    local function buildItem(i)
		local tmp_idx = DeepCopy(tmp_idx)
		local leftbottom ={x=0,y=scroll_view.total_h-item_h*i}
		tmp_idx.leftbottom = leftbottom
		local item = ListViewItem:New(tmp_idx)
		item:Init(i,data[i],container_layer,panel)
		scroll_view.listview_items[i] = item
		if scroll_view.on_item_show_func then
			scroll_view.on_item_show_func(scroll_view,item,data[i],i)
		end
    end
    
    --显示加载数据的提示
    local function showLoadingMoreTips()
        local txt_more = CreateLabel("加载中...",nil,14,ccc3(92,54,33),kCCTextAlignmentCenter)
        local container_layer = scroll_view.container_layer
        container_layer:addChild(txt_more)
        local contentSize = container_layer:getContentSize()
        local txt_more_x = contentSize.width/2 
        local txt_more_y = -15
        txt_more:setPosition(txt_more_x,txt_more_y)
        scroll_view.txt_more = txt_more
    end
    
    --隐藏加载数据的提示
    local function removeLoadingMoreTips()
        if scroll_view.txt_more then
            scroll_view.txt_more:removeFromParentAndCleanup(true)
            scroll_view.txt_more = nil
        end
    end
    
    --扩展纵向列表，动态加载条目
    local function appendVList(itemFrom,itemTo)
        showLoadingMoreTips()
        PerformWithDelay(scroll_view,0,
            function()
                local appendCount = itemTo - itemFrom + 1
                local moveUpCount = appendCount * item_h
                
                --扩大container_layer的内容区域高度
                scroll_view.total_h = item_h*itemTo
                scroll_view.total_h = scroll_view.total_h > view_h and scroll_view.total_h or view_h
                container_layer:setContentSize(CCSizeMake(scroll_view.view_w,scroll_view.total_h))
                local cx,cy = container_layer:getPosition()
                
                --将container_layer向下移动
                container_layer:setPosition(cx,cy-moveUpCount)

                --将原有元素全部向上移动（itemTo-itemFrom+1）个条目的高度
                local allChild = container_layer:getChildren()
                local len = allChild:count()
                --cclog("..................."..len..".....moveUpCount...."..moveUpCount)
                local nodeCount = 0
                for i=1,len do
                    local node = allChild:objectAtIndex(i-1)
                    if node and node.getPosition then
                        local x,y = node:getPosition()
                        nodeCount = nodeCount + 1
                        --print("i="..i.."  - "..nodeCount.." y="..y)
                        y = y + moveUpCount
                        node:setPosition(x,y)
                    end
                end
                
                len = #scroll_view.listview_items
                for i=1,len do
                    local newLeftbottom ={x=0,y=scroll_view.total_h-item_h*i}
                    scroll_view.listview_items[i].leftbottom.x = newLeftbottom.x
                    scroll_view.listview_items[i].leftbottom.y = newLeftbottom.y
                end
                
                --添加新的元素

                for i=itemTo,itemFrom,-1 do
                    --cclog("append "..i.." total="..#data.." from"..itemFrom.." to"..itemTo)
                    buildItem(i)
                end
                removeLoadingMoreTips()
                isLoading = false
                data_cur_len = itemTo
            end
        )
    end
    
    --解析纵向列表
    local function parseVList(itemFrom,itemTo)
            isLoading = true
            data_cur_len = itemTo
			item_min = itemFrom
			item_max = itemTo
			
            --总高
			if is_scroll_load then
				scroll_view.total_h = item_h*itemTo
			else
				scroll_view.total_h = data_len*item_h
			end
            scroll_view.total_h = scroll_view.total_h> view_h and scroll_view.total_h or view_h
            local view_offset = -scroll_view.total_h+view_h
            container_layer:setPosition(0,view_offset)
            scroll_view.listview_items = {} 
            for i=itemTo,itemFrom,-1 do
               buildItem(i)
            end
			
            container_layer:setContentSize(CCSizeMake(scroll_view.view_w,scroll_view.total_h))
            scroll_view:setContainer(container_layer)
            isLoading = false
    end
    
    --解析纵向网格
    local function parseGrid()
            data_cur_len = #data
            local lc = scroll_view.grid.line_count
            local lines = math.floor(data_cur_len/lc)
            if data_cur_len%lc>0 then
                lines = lines +1
            end
            scroll_view.total_h = item_h*lines + offset.y 
            scroll_view.total_h = scroll_view.total_h> view_h and scroll_view.total_h or view_h
            local view_offset = -scroll_view.total_h+view_h
            container_layer:setPosition(0,view_offset)
            scroll_view.listview_items = {} 
            local line = 0
            for i=1,data_cur_len do
                local tmp_idx = DeepCopy(tmp_idx)
                local leftbottom ={x=(i-1)%lc*item_w,y=scroll_view.total_h-item_h*(math.ceil(i/lc))} --cclogtab(leftbottom)                 
                tmp_idx.leftbottom = leftbottom
                local item = ListViewItem:New(tmp_idx)
                item:Init(i,data[i],container_layer,panel)
                scroll_view.listview_items[i] = item
            end
			
            container_layer:setContentSize(CCSizeMake(scroll_view.view_w,scroll_view.total_h))
            scroll_view:setContainer(container_layer)
    end
    
    --解析横向列表
    local function parseHList()
        data_cur_len = #data
        local total_w = item_w*data_cur_len
        total_w = total_w >view_w and total_w or view_w
        scroll_view.listview_items = {} 
        for i=1,data_cur_len do
            local tmp_idx = DeepCopy(tmp_idx)
            local leftbottom ={x=item_w*(i-1),y=0}
            tmp_idx.leftbottom = leftbottom
            local item = ListViewItem:New(tmp_idx)
            item:Init(i,data[i],container_layer,panel)
            scroll_view.listview_items[i] = item
        end
        container_layer:setContentSize(CCSizeMake(total_w,scroll_view.view_h))
        scroll_view:setContainer(container_layer)
    end
    
    
    if scroll_view.direction == 1 then
        local grid = scroll_view.grid
        if not grid then
            parseVList(1,data_len>item_show_num and item_show_num or data_len)--解析纵向列表
        else
            parseGrid()--解析网格
        end
    elseif scroll_view.direction == 0 then
        parseHList()--解析横向列表
    end
    
    scroll_view:setBounceable(true)
    
	--创建滚动条
	local function Scroll_Bar_Sprite()
		local delta = scroll_view.total_h - view_h
		local x_offset = scroll_view.bar and scroll_view.bar.x_offset or 17
		local y_offset = scroll_view.bar and scroll_view.bar.y_offset or 55.5
		--bg
		local sroll_bg = CreateCCSprite("common/sroll_bg.png")
		sroll_bg:setPosition(scroll_view.x+view_w +x_offset,scroll_view.y+view_h/2)
		local sroll_bg_c = sroll_bg:getContentSize()
		sroll_bg:setScaleY(view_h/sroll_bg_c.height)
		scroll_view.bg_sprite = sroll_bg
		panel.layer:addChild(sroll_bg)
		
		local bar = CreateCCSprite(scroll_view.bar and scroll_view.bar.pic or "common/sroll_button.png")
		local y = scroll_view:getContentOffset().y
		y = y < 0 and y or 0
		local offset_y = math.abs(y)
		offset_y = offset_y <= delta and offset_y or delta
		bar:setPosition(scroll_view.x+view_w +x_offset,scroll_view.y+y_offset+(view_h-y_offset*2)*(offset_y/delta))
		scroll_view.bar_sprite = bar
		panel.layer:addChild(bar)
		
		if (scroll_bar and scroll_bar == 0) or (data_cur_len <=(scroll_view.view_h/scroll_view.item_h)) then
			bar:setVisible(false)
			sroll_bg:setVisible(false)
		end
	end
	
	local function Scroll_Bar()
		local scale_y = 1 / (data_len/SEGMENT_LEN)
		scale_y = scale_y > (view_h/110) and (view_h/110) or scale_y
		
		local x_offset = scroll_view.bar and scroll_view.bar.x_offset or 17
		local y_offset = (scroll_view.bar and scroll_view.bar.y_offset or 55.5) * scale_y 
		
		local delta = scroll_view.total_h - view_h
		local y = scroll_view:getContentOffset().y
		y = y < 0 and y or 0
		local offset_y = math.abs(y)
		offset_y = offset_y <= delta and offset_y or delta
		
		scroll_view.bar_sprite:setPosition(scroll_view.x+view_w +x_offset,scroll_view.y+y_offset+(view_h-y_offset*2)*(offset_y/delta))
		scroll_view.bar_sprite:setScaleY(scale_y)
		
		local grid = scroll_view.grid
		if (not grid) and  (not is_scroll_load) then
			--自动更新的部分
			local item_index = math.floor((delta - offset_y)/item_h)--移动的量
			item_index = item_index == 0 and 1 or item_index
			
			if last_index ~= item_index and item_show_num < data_len  then
				local itemList = scroll_view.listview_items
				if math.abs(last_index - item_index) <= 1 then --移动量小于item_h
					if offset_y < last_offy then --向上移动
						for k,v in pairs(itemList) do
							if v.itemIndex == item_min then
								v:ReleaseItem()
								itemList[k] = nil
								item_min = item_min + 1
								break
							end
						end
						
						if item_max < data_len then
							buildItem(item_max+1)
							item_max = item_max + 1
							is_max_index = false
						else
							is_max_index = true
						end
						
					else --向下移动
						--is_max_index 作用是保证拖动的时候删除
						for k,v in pairs(itemList) do
							if v.itemIndex == item_max and is_max_index == false then
								v:ReleaseItem()
								itemList[k] = nil 
								item_max = item_max - 1
								break;
							end
						end
						
						if item_max == data_len then 
							is_max_index = false
						end
						
						if item_min > 1 then
							buildItem(item_min-1)
							item_min = item_min - 1
						end
					end
				else
					for k,v in pairs(itemList) do
						v:ReleaseItem()
					end
					
					item_min = item_index
					scroll_view.listview_items = {}
					item_max = (item_min + item_show_num) < data_len and (item_min + item_show_num) or data_len					
					for k=item_max,item_min,-1 do
						buildItem(k)
					end
					
					if item_max == data_len then
						is_max_index = true
					else
						is_max_index = false
					end
				end
				
				--记录位置
				last_offy = offset_y
				last_index = item_index
			end
		end
	end
	
	scroll_view:setLuaFuncId(Scroll_Bar)
	Scroll_Bar_Sprite()
	Scroll_Bar()
		
    --内容区域底部是否超出来可视区域的底部
    local function containerBottomOutOfScrollView()
        local container_layer = scroll_view.container_layer
        self.container_layer = scroll_view.container_layer
        local x,y = container_layer:getPosition()
        local contentSize = container_layer:getContentSize()
        local content_h = contentSize.height
        local scroll_view_h = scroll_view.view_h
        
        if content_h > scroll_view_h then
            return y > scroll_view_h*0.5*-1
        end
        return false
    end
    
    -- 是否需要动态加载更多数据
    local function isNeedLoadingMore()
        return getCurrentSegmentCount() < getSegmentCount()
    end
    
    
    --加载更多数据
    local function loadingMore()
        cclog("loading more data...")
        local itemFrom = data_cur_len + 1
        local itemTo = data_cur_len + SEGMENT_LEN
        if itemTo > data_len then itemTo = data_len end
        if itemFrom <= itemTo and not isLoading then
            isLoading = true
            appendVList(itemFrom,itemTo)
        else
            cclog("not data to load")
        end
    end
    
	local function setItemFocus(sx,sy)
		for k,v in pairs(scroll_view.listview_items)do
			if (v.leftbottom.y < sy) and (sy < v.leftbottom.y + item_h) then
				v:Focus(sx,sy,scroll_view)
			end
		end
	end
	
	local function setItemUnfocus(sx,sy)
		for k,v in pairs(scroll_view.listview_items)do
			if v.isFocus then
				v:Unfocus(sx,sy,scroll_view)
			end
		end
	end
    --绑定触摸回调方法
    local dragStart
    local dragEnd
    local function PanelOnTouch(e,x,y)
        if isLoading then return true end
        
        bar_touch_event(e,x,y)
        if x<scroll_view.x or x>scroll_view.x+view_w or  y<scroll_view.y or y> scroll_view.y+view_h then
            return true
        end
		local sx = x-scroll_view.x - scroll_view:getContentOffset().x
		local sy = y-scroll_view.y - scroll_view:getContentOffset().y
		if e == "began" then
            touch_pos={x=x,y=y}
            
			--将列表项变为高亮
			--for i=1,data_cur_len do
	        --    scroll_view.listview_items[i]:Focus(sx,sy,scroll_view)
	        --end
			setItemFocus(sx,sy)
            
        elseif e=="moved" then
            if touch_pos then
				--将列表项恢复正常
                if math.abs(x-touch_pos.x)> mv_limit or math.abs(y-touch_pos.y)>mv_limit then
                    touch_pos = nil
                    if not dragStart then dragStart={x=x,y=y,time=os.time()} end
					--for i=1,data_cur_len do
						--scroll_view.listview_items[i]:Unfocus(sx,sy,scroll_view)
					--end
					setItemUnfocus(sx,sy)
                end
            end
            --当列表处于初始信息时container_layer:getPosition()的坐标为0，0
            --增加动态加载数据的逻辑，可以此为切入点
            if scroll_view.direction == 1 and not scroll_view.grid and not isLoading then--仅为纵向列表开放动态加载功能
                if containerBottomOutOfScrollView() and is_scroll_load  then
                    if isNeedLoadingMore() then
                        loadingMore()
                    end
                end
            end
			if scroll_view.onMoveCallbackFunc then
                scroll_view.onMoveCallbackFunc()
            end
        else --cclogtab{x=x,y=y}
            --for i=1,data_cur_len do
				--scroll_view.listview_items[i]:Unfocus(sx,sy,scroll_view)
			--end
			setItemUnfocus(sx,sy)
			
            
            dragStart={x=x,y=y,time=os.time()}
            --TODO 在此实现列表惯性及加速度,但因lua中无直接的方法获取系统毫秒数，故暂不实现
            dragStart = nil

    		if touch_pos then
				--[[
                for i=1,data_cur_len do
	                local click = scroll_view.listview_items[i]:Touch(sx,sy,scroll_view)
                    if click then
                        return true
                    end
	            end]]
				
				for k,v in pairs(scroll_view.listview_items) do
	                local click = v:Touch(sx,sy,scroll_view)
                    if click then
                        return true
                    end
	            end
    		end
            
        end
        return true
    end
  
	
    local function createScollViewAnim(data,offy)
		local arr = CCArray:create()
		arr:addObject(CCDelayTime:create(1.0))
		arr:addObject(CCCallFuncN:create(function()
			data = data
			last_index = 0
			data_len = #data
			scroll_view.total_h = data_len * item_h
			local delta = scroll_view.total_h - view_h
			if math.abs(offy) > delta then
				offy = -delta
			end
			
			container_layer:setContentSize(CCSizeMake(scroll_view.view_w,scroll_view.total_h))
			scroll_view:setContentOffset(ccp(0,offy))
		end))
		local action = CCSequence:create(arr)
		scroll_view:runAction(action)
	end
	
	--点击的行
	local click_item 
	local function onClickItemCallback(item)
		click_item = item 
	end
	
	local function onRemoveItemAnimation(data,anim)
		local item = click_item
		if item then
			 local items = scroll_view.listview_items
			 local delta = scroll_view.total_h - view_h
			 
			 local off_y = math.abs(scroll_view:getContentOffset().y)

			 if anim then --设置动画
				item:exectAnimation(anim)
			 else
				item:exectAnimation(CCMoveTo:create(0.3, ccp(-item_w,item.leftbottom.y)))
			 end
			 
			 if (off_y / item_h > 1) or (delta < item_h) then --向上移动
				if item_max < data_len then
					buildItem(item_max+1)
				end
				
				local newItems = scroll_view.listview_items
				for k,v in pairs(newItems)do
					if v.leftbottom.y < item.leftbottom.y then
						local action = CCMoveTo:create(1,ccp(0,v.leftbottom.y+item_h))
						v:exectAnimation(action)
					end
				end
				createScollViewAnim(data,-off_y+item_h)
			 elseif delta > item_h then --向下移动
			 
				if item_min > 1 then
					buildItem(item_min-1)
				end
					
				local newItems = scroll_view.listview_items
				for k,v in pairs(newItems)do
					if v.leftbottom.y > item.leftbottom.y then
						local action = CCMoveTo:create(1,0,v.leftbottom.y-item_h)
						v:exectAnimation(action)
					end
				end
				
				createScollViewAnim(data,-off_y)
			 end
		end
	end
	
	scroll_view.setRemoveItemAnimation = onRemoveItemAnimation
	scroll_view.clickItem_func = onClickItemCallback
	
    container_layer:registerScriptTouchHandler(PanelOnTouch)
    container_layer:setTouchPriority(-130)
    container_layer:setTouchEnabled(true)
end
