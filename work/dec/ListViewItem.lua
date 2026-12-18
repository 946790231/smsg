--列表项
--looming

ListViewItem = {}
function ListViewItem:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化列表项，此方法为列表ui元素 与 数据之间的适配器
function ListViewItem:Init(index,data,layer,pannel)
    self.data = data
	self.pannel = pannel
	self.isTouch = true
	self.itemIndex = index
	self.isFocus = false
    local itmes = pannel.itemList or {}
    local leftbottom = self.leftbottom 
    --图片
	local item_w = pannel.scroll_view.item_w
    local item_h = pannel.scroll_view.item_h
	local itemLayer = CCLayerColor:create(ccc4(0,0,0,0))
	itemLayer:setContentSize(CCSize(item_w,item_h))
	itemLayer:setPosition(leftbottom.x,leftbottom.y)
	layer:addChild(itemLayer)
	self.itemLayer = itemLayer
	
    local itemSpriteList = itmes.itemSpriteList or {}
    for k,v in ipairs(itemSpriteList) do 
        --local x = leftbottom.x+v.x
        --local y = leftbottom.y+v.y 
        local sprite-- = pannel:parseImg(v,x,y,layer,self) 
        local sprite_name = self["item_"..v.name]
        if sprite_name then 
            local res = data[sprite_name] 
            if res and res ~="" and res ~="0" then
                sprite = CreateCCSprite(RESPATH..data[sprite_name]) 
                sprite:setPosition(v.x,v.y)
                --layer:addChild(add_sprite)
				--sprite:setTexture(add_sprite:getTexture())
            end
        else
			sprite = pannel:parseImg(v,v.x,v.y,itemLayer,self) 
		end
		local zorder = v.zorder
		itemLayer:addChild(sprite)
		if zorder then
			itemLayer:reorderChild(sprite,zorder)
		end
        self[v.name] = sprite
    end
    --文本
    local itemTxtList = itmes.itemTxtList or {}
    for k,v in ipairs(itemTxtList) do
        local sprite = pannel:parseTxt(v,v.x,v.y)
        local sprite_name = self["item_"..v.name]
        if sprite_name then
            sprite:setString(data[sprite_name] or "")
        end
        itemLayer:addChild(sprite) 
        if v.btn then
            local btn1icon = "UI/btn_2.png"
            local btn2icon = "UI/btn_1.png"
            if v.btn_style and v.btn_style==2 then --对按钮有定义
                btn1icon = "UI/ui_group/77X43anniu.png"
                btn2icon = "UI/ui_group/77X43anniudianji.png"
            end
            if v.btn_style and v.btn_style==3 then --对按钮有定义
                btn1icon = "UI/ui_settings/218X43anniu.png"
                btn2icon = "UI/ui_settings/218X43anniudianji.png"
            end
            local button = createMenuItem(RESPATH..btn1icon, RESPATH..btn2icon,v.x,v.y)
            itemLayer:addChild(button)
            itemLayer:reorderChild(sprite,2)
            self[v.name.."_btn"] = button
        end
        local zorder = v.zorder 
		if zorder then
			itemLayer:reorderChild(sprite,zorder)
		end
		
        self[v.name] = sprite
    end 
end

--列表项触摸事件开始
function ListViewItem:TouchBegan(x,y,scroll_view)
    local item_w = scroll_view.item_w
    local item_h = scroll_view.item_h
    local leftbottom = self.leftbottom	
    if x-leftbottom.x>0 and x-leftbottom.x<item_w and y-leftbottom.y>0 and y-leftbottom.y<item_h then
        return true
    end
    return false
end

--列表项触摸事件
function ListViewItem:Touch(x,y,scroll_view)
    local item_w = scroll_view.item_w
    local item_h = scroll_view.item_h
    local leftbottom = self.leftbottom	
    if x-leftbottom.x>0 and x-leftbottom.x<item_w and y-leftbottom.y>0 and y-leftbottom.y<item_h then
        self:Selected(scroll_view,x-leftbottom.x,y-leftbottom.y)
        self.selected = true
        return true
    else
        self.selected = false
        return false
    end
end

--列表项获得触摸焦点
--focuscallback_func 获得焦点回调函数
function ListViewItem:Focus(x,y,scroll_view)
	self.isFocus = true
	local item_w = scroll_view.item_w
    local item_h = scroll_view.item_h
    local leftbottom = self.leftbottom
    local item_focus_sprite = scroll_view.item_focus_sprite
	if x-leftbottom.x>0 and x-leftbottom.x<item_w and y-leftbottom.y>0 and y-leftbottom.y<item_h then
		if not item_focus_sprite then
			local item_focus_pic = scroll_view.item_focus_pic
			if item_focus_pic then
				item_focus_sprite = CreateCCSprite(RESPATH..item_focus_pic)
				scroll_view.item_focus_sprite = item_focus_sprite
				scroll_view.container_layer:addChild(item_focus_sprite,-1)
                local item_bg = self[scroll_view.item_bg]
                local bg_x,bg_y = leftbottom.x,leftbottom.y
                if item_bg then
                    local new_x,new_y = item_bg:getPosition()
					bg_x = bg_x + new_x
					bg_y = bg_y + new_y
                end
                item_focus_sprite:setPosition(bg_x,bg_y)
			end
		else
            local item_bg = self[scroll_view.item_bg]
            local bg_x,bg_y = leftbottom.x,leftbottom.y
            if item_bg then
                local new_x,new_y = item_bg:getPosition()
				bg_x = bg_x + new_x
				bg_y = bg_y + new_y
                item_bg:setVisible(false)
            end
            item_focus_sprite:setPosition(bg_x,bg_y)
		end
	end
	
	if scroll_view.focuscallback_func then
        scroll_view.focuscallback_func(self,x,y-leftbottom.y)
    end
end

--列表项失去触摸焦点
--unfocuscallback_func 失去焦点回调函数
function ListViewItem:Unfocus(x,y,scroll_view)
	local item_w = scroll_view.item_w
    local item_h = scroll_view.item_h
	local leftbottom = self.leftbottom
    local item_focus_sprite = scroll_view.item_focus_sprite
	if item_focus_sprite then
        local item_bg = self[scroll_view.item_bg]
        if item_bg then
            item_bg:setVisible(true)
        end
		scroll_view.item_focus_sprite:setPosition(10000,leftbottom.y)
	end
	
	if scroll_view.unfocuscallback_func and self.isFocus then 
        scroll_view.unfocuscallback_func(self,x,y-leftbottom.y)
    end
	
	self.isFocus = true
end

--列表项被选中
function ListViewItem:Selected(scroll_view,x,y) 
    local leftbottom = self.leftbottom
    local selected_sprite = scroll_view.selected_sprite
    if not selected_sprite then
		local pic = scroll_view.pic
		if pic then
			selected_sprite = CreateCCSprite(RESPATH..scroll_view.pic)
			scroll_view.selected_sprite = selected_sprite
			scroll_view.container_layer:addChild(selected_sprite)
            local item_bg = self[scroll_view.item_bg]
            local bg_x,bg_y = leftbottom.x,leftbottom.y
            if item_bg then
                bg_x,bg_y = item_bg:getPosition()
            end
            selected_sprite:setPosition(bg_x,bg_y)
		end
    else
        local item_bg = self[scroll_view.item_bg]
        local bg_x,bg_y = leftbottom.x,leftbottom.y
        if item_bg then
            bg_x,bg_y = item_bg:getPosition()
        end
        selected_sprite:setPosition(bg_x,bg_y)
	end
	
    if self.isTouch and scroll_view.callback_func then 
		scroll_view.callback_func(self,x,y)
    end
	
	if self.isTouch and scroll_view.clickItem_func then
		scroll_view.clickItem_func(self)
	end
end

function ListViewItem:exectAnimation(action)
	if self.isTouch then
		self.isTouch = false
		local arr = CCArray:create()
		arr:addObject(action)
		arr:addObject(CCDelayTime:create(1)) --延迟1s
		arr:addObject(CCCallFuncN:create(function()
			self.isTouch = true
		end))
		local action = CCSequence:create(arr)
		self.itemLayer:runAction(action)
	end
end

function ListViewItem:ReleaseItem()
	if self.itemLayer then
		self.itemLayer:removeFromParentAndCleanup(true)
		self.itemLayer = nil
	end
	--[[
    local itmes = self.pannel.itemList or {}
	
    --图片
    local itemSpriteList = itmes.itemSpriteList or {}
    for k,v in ipairs(itemSpriteList) do 
		local sprite = self[v.name]
		sprite:removeFromParentAndCleanup(true)
    end
	
    --文本
    local itemTxtList = itmes.itemTxtList or {}
    for k,v in ipairs(itemTxtList) do
		local text = self[v.name]
		text:removeFromParentAndCleanup(true)
    end 
	]]
end
 