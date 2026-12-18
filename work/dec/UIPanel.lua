--aloha
--aloha.wuhui@gmail.com
--[[--
本类负责解析结构化界面
结构化界面中主要包括两类元素pic和txt两种基本元素
pic为图片类控件，包括单张图片，图片按钮，输入框，进度条
所有的pic作为成员变量，构成spriteList
txt为文本类控件，包括纯文件，文字标签，及文字按钮（按钮图片为默认图片）
所有的txt作为成员变量，构成txtList
结构化界面中，通过item=1标识，可将pic和txt组织成列表项，
列表的长，宽，坐标，滑动条，列表滑动方向等信息由scroll_info描述
--]]--

require("ListView")

local winSize = DirectorGetWinSize()
local midWidth = winSize.width/2
local midHeigth = winSize.height/2
local Color_White={r=255,g=255,b=255}


Panel={}
function Panel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化图片类控件
--属性字段包括
--[[--
offset      坐标偏移，默认为元素中心点，相对于屏幕左下角偏移
offset.x    相对于屏幕左下角的水平方向偏移值
offset.y    相对于屏幕左下角的竖直方向偏移值
comment     注释
pic         图片
btn         图片描述，按钮生成控件后，控件名称为原始name属性值与"_btn"做字符串连接
btn.p       按钮按下状态
btn.d       按钮不可点击状态
btn.n       按钮正常状态
name        控件名称
scale       缩放属性
hide        是否显示
zorder      z轴值
rota        旋转
color       颜色值
flip        翻转
input       该字段存在且不为false,则表示本控件为输入框
progress    进度条，进度条控件生成后，控件名称为原始name属性值与"_frontground"作字符串连接
progress.percent    进度条百分比
progress.fg         进度条前景
progress.ptype      进度后类型

参数说明：
v 表示View对象
item为ListView 或者 GridView中的数据项
--]]--
function Panel:parseImg(v,x,y,layer,item)
    local btn = v.btn
    local hide = v.hide
    local pos = v.offset or {x=0,y=0}
    if btn then
        local n = btn.n
        local p = btn.p
        local d = btn.d
        local button
         if layer then 
            if d then
                button = createMenuItem(RESPATH..n, RESPATH..p,x,y, nil, nil, RESPATH..d)
            else
                button = createMenuItem(RESPATH..n, RESPATH..p,x,y)
            end            
            layer:addChild(button)
        else 
            if d then
                button = createMenuItem(RESPATH..n, RESPATH..p,midWidth+pos.x,midHeigth+pos.y, nil, nil, RESPATH..d)
            else
                button = createMenuItem(RESPATH..n, RESPATH..p,midWidth+pos.x,midHeigth+pos.y)
            end              
            self.layer:addChild(button) 
        end 
        if v.zorder then
            self.layer:reorderChild(button,v.zorder) 
        end
        if btn.scale then --缩放
           button:setScale(btn.scale)
           button:setAnchorPoint(ccp(0,0))
           -- button:setPosition(ccp((midWidth+pos.x)*btn.scale,(midHeigth+pos.y)*btn.scale))
        end
        --按钮生成控件后，名称为原始pic的name属性值与"_btn"做字段串连接
        local btn_name = v.name.."_btn" 
        if item then
            item[btn_name] = button
        else
            self[btn_name] = button
        end     
        if hide == 1 then
            button:setVisible(false)
        end
    end
    if v.pic ~='' then
        local uisprite = CreateCCSprite(v.pic)
        local scale= v.scale
        local zorder = v.zorder
        local rota = v.rota
        local color = v.color
        local flip = v.flip
        if not x then --传递坐标
            uisprite:setPosition(midWidth+pos.x,midHeigth+pos.y)
        else
            uisprite:setPosition(x,y)
        end
        if scale then --缩放
            if scale.x then
                uisprite:setScaleX(scale.x)
            end
            if scale.y then
                uisprite:setScaleY(scale.y)
            end
        end
        if hide==1 then
            uisprite:setVisible(false)
        end
        
        if rota then
            uisprite:setRotation(rota)
        end
        if color then
            uisprite:setColor(ccc3(color.r,color.g,color.b))
        end
        if flip then
            if flip.x then
                uisprite:setFlipX(true)
            end
            if flip.y then
                uisprite:setFlipY(true)
            end
        end
        return uisprite
    end
end

--初始化文字类控件
--属性字段包括
--[[--
offset      坐标偏移，默认为元素中心点，相对于屏幕左下角偏移
offset.x    相对于屏幕左下角的水平方向偏移值
offset.y    相对于屏幕左下角的竖直方向偏移值
comment     注释
color       文字颜色值
align       水平对齐方式, 0左对齐，1居中对齐，2右对齐。垂直方向固定为居中对齐
atlas       文字标签
atlas.fnt   文字标签资源文件
dimension   文字区域宽度
font        字体
hide        是否显示
zorder      z轴值
name        控件名称
btn         图片描述，按钮生成控件后，控件名称为原始name属性值与"_btn"做字符串连接
btn.p       按钮按下状态
btn.n       按钮正常状态
--]]--
function Panel:parseTxt(v,x,y)
    local color = v.color or Color_White
    local align = v.align
    local size = v.size
    local dimension = v.dimension
    local font = nil    
    if dimension then --设置限定长宽后用黑体有bug
        font = "Arial"
    end
    local atlas = v.atlas
    local uisprite
    if atlas then
        uisprite = CCLabelBMFont:create(v.txt,atlas.fnt)-- or "fight/font/skill_word.fnt") --CCLabelAtlas:create(v.txt,atlas.pic,atlas.w,atlas.h,atlas.startat)
        if align then
            if align==kCCTextAlignmentLeft then --左对齐
                uisprite:setAnchorPoint(ccp(0,0.5))
            elseif align==kCCTextAlignmentRight then --右对齐
                uisprite:setAnchorPoint(ccp(1,0.5))
            elseif align==kCCTextAlignmentCenter then --居中对齐
                uisprite:setAnchorPoint(ccp(0.5,0.5))
            end
        end
    else
        uisprite= CreateLabel(v.txt,nil,size,ccc3(color.r,color.g,color.b),align) 
    end
    local pos = v.offset or {x=0,y=0}
    local hide = v.hide --是否隐藏
    local zorder = v.zorder
    local btn = v.btn
    
    if not x then --传递坐标
        uisprite:setPosition(midWidth+pos.x,midHeigth+pos.y)
    else
        uisprite:setPosition(x,y)
    end
    if hide==1 then
        uisprite:setVisible(false)
    end
    if dimension and (not atlas)  then
        uisprite:setDimensions(CCSize(dimension.w,dimension.h))
    end
    return uisprite
end
    
function Panel:InitPanel(name,cx,cy,isnotbtn) --isnotbtn 去掉关闭
    require(name)
    local panelName = name.."PanelData" 
    local spriteList,txtList,scroll_info= loadstring("return "..panelName.."()")()
	self.scroll_info = scroll_info
	
    --所有图片控件
    local sprite = {}

    local layer = CCLayer:create()
    self.layer = layer
    self.sprite = sprite
    local itemList = {}
    --图片控件列表
    local itemSpriteList ={}
    itemList.itemSpriteList = itemSpriteList
    --文本控件列表
    local itemTxtList = {}
    itemList.itemTxtList = itemTxtList
    self.itemList = itemList
    self.is_scroll_view = false
    
    --解析图片控件
    local function InitImg(spriteList) 
        for k,v in ipairs(spriteList) do
            local item = v.item     --是否为列表项
            local input = v.input   --是否为输入框
            if not item  and not input then 
                local uisprite = self:parseImg(v)
                if uisprite then
                    layer:addChild(uisprite)
                    table.insert(sprite, uisprite)
                    local progress = v.progress
                    if progress then
                        local pg = CCProgressTimer:create(CreateCCSprite(progress.fg))
                        pg:setType(progress.ptype)
                        pg:setMidpoint(CCPoint(0, 1))
                        pg:setBarChangeRate(CCPoint(1, 0))
                        pg:setPosition(uisprite:getPosition())
                        pg:setPercentage(progress.percent)
                        layer:addChild(pg)
                        table.insert(sprite, pg)
                        uisprite.pg = pg
                        self[v.name.."_frontground"] = pg
                    end
                    if v.zorder then
                        layer:reorderChild(uisprite,v.zorder)
                    end
                    self[v.name] = uisprite
                end
            elseif item then
                self.is_scroll_view = true
                table.insert(itemSpriteList,v)
            elseif input then 
                local placeHolder = input.place_holder or ""
                local returnType = input.return_type or kKeyboardReturnTypeDone
                local inputFlag = input.input_flag or kEditBoxInputFlagInitialCapsAllCharacters
                local color = input.color or {r=255,g=255,b=255}
                local max_length = input.max_length or 120
                local pic = input.pic or RESPATH.."common/editbox_bg.png"
                local lines = input.lines
                local tmp_sprite = CreateCCSprite(RESPATH..v.pic)
                local x = midWidth + v.offset.x
                local y = midHeigth + v.offset.y 
                local tmp_c = tmp_sprite:getContentSize()
                local width = tmp_c.width
                local height = tmp_c.height
                local uisprite = CCEditBox:create(CCSize(width,height),pic)
                uisprite:setPosition(ccp(x,y))
                uisprite:setPlaceHolder(placeHolder)
                uisprite:setFontColor(ccc3(color.r,color.g,color.b))
                uisprite:setInputFlag(inputFlag) 
                uisprite:setReturnType(returnType)
                uisprite:setMaxLength(max_length)
                if lines then
                    uisprite:setLines(lines)
                end
                layer:addChild(uisprite)
                table.insert(sprite, uisprite)
                self[v.name] = uisprite
            end
        end
    end
    InitImg(spriteList)
   
    local function InitTxt(txtList) 
        for k,v in ipairs(txtList) do
            local item = v.item
            if not item then
                local uisprite = self:parseTxt(v)
                self[v.name] = uisprite
                layer:addChild(uisprite)
                table.insert(sprite, uisprite)
                if v.zorder then
                    layer:reorderChild(uisprite,v.zorder)
                end
                if v.btn then
                    local n = v.btn.n
                    local p = v.btn.p
                    local button = createMenuItem(RESPATH..n, RESPATH..p,midWidth+pos.x,midHeigth+pos.y)
                    layer:addChild(button)
                    layer:reorderChild(uisprite,2)
                    self[v.name.."_btn"] = button
                end
           else
                self.is_scroll_view = true
                table.insert(itemTxtList,v)
           end
        end
    end
    InitTxt(txtList) --文本标签
    
end


-- scroll_bar 为nil 为默认情况，当数量超过可显示区域则显示滚动条
-- scroll_bar 为   0 则强制不显示滚动条 为1则强制显示
-- 增加OnFocusCallback,OnUnFoucusCallback 函数，用于触摸 释放回调函数 不传则不会处理相应操作
-- 增加is_scroll_load true为不滚动加载
function Panel:InitListView(data,tmp_idx,OnItemShowCallback,OnTouchCallback,listView_offy,scroll_bar,segmentLen,OnFocusCallback,OnUnFocusCallback,is_scroll_load,onMoveCallbackFunc)
	
	local scroll_info = self.scroll_info
	if self.is_scroll_view then
		if self.scroll_view then
			if self.scroll_view.bar_sprite then
				self.scroll_view.bar_sprite:removeFromParentAndCleanup(true)
			end
			
			if self.scroll_view.bg_sprite then
				self.scroll_view.bg_sprite:removeFromParentAndCleanup(true)
			end
			
			self.scroll_view:removeFromParentAndCleanup(true)
		end
		
        local view_w  = scroll_info.view_w
        local view_h  =  scroll_info.view_h
        local item_focus_sprite = scroll_info.item_focus_sprite
        local item_normal_sprite = scroll_info.item_normal_sprite
        local scroll_view = CCScrollView:create()
        scroll_view:setAnchorPoint(ccp(0,0))
        for k,v in pairs(scroll_info) do
            scroll_view[k]=v
        end
        scroll_view:setPosition(scroll_view.x,scroll_view.y) 
        scroll_view:setViewSize(CCSizeMake(view_w,view_h))        
        scroll_view:setDirection(scroll_view.direction) -- 方向
        self.scroll_view = scroll_view 
        self.layer:addChild(scroll_view)
        --初始化转换成container_layer 坐标体系
		local itemSpriteList = self.itemList.itemSpriteList
		local itemTxtList = self.itemList.itemTxtList
        for k,v in ipairs(itemSpriteList) do
            --换算成相对于scroll_view左下角的坐标
            v.x = v.offset.x+ midWidth - scroll_view.x
            v.y = v.offset.y+ midHeigth - scroll_view.y
        end
        for k,v in ipairs(itemTxtList) do
            v.x = v.offset.x+ midWidth - scroll_view.x
            v.y = v.offset.y+ midHeigth - scroll_view.y
        end                
    end
	
	
    local list_view = ListView:New()
    self.list_view = list_view
    list_view:Init(data,tmp_idx,OnItemShowCallback,OnTouchCallback,scroll_bar,self,segmentLen,OnFocusCallback,OnUnFocusCallback,is_scroll_load,onMoveCallbackFunc)
	
	local offy = listView_offy
	if offy then --偏移量
		local size = self.scroll_view.container_layer:getContentSize()
		if self.scroll_view.view_h - size.height > offy then
			offy = self.scroll_view.view_h - size.height
		end
		self.scroll_view:setContentOffset(ccp(0,offy))
	end
end

function Panel:setListViewOffy(y)
    if self.scroll_view then
        local pos = self.scroll_view:getContentOffset()
        return self.scroll_view:setContentOffset(ccp(pos.x,y))
    end
end

--偏移量
function Panel:getListViewOffY()
	if self.scroll_view then
		return self.scroll_view:getContentOffset().y
	else
		return nil
	end
end

function Panel:Hide()
    self.layer:setVisible(false)        
end

function Panel:Release(x,y)
    self.panel.layer:removeFromParentAndCleanup(true)
    self.panel = nil
    self = nil
end
