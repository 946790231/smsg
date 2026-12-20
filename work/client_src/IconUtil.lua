local lv_offset = 15
--v为Hero Bean
function GetHeroHead(v)
     --头像
    local hero = CreateCCSprite(v.icon)
    local _contentSize = hero:getContentSize()
   --品质
	local color = v.color and v.color or 0
    local head = CreateCCSprite("common/head_color_"..color..".png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    hero:addChild(head)

	--职业
	local career_value = v.career and v.career or 0
    local career = CreateCCSprite("card/small/career/"..career_value..".png")
    career:setPosition(_contentSize.width-lv_offset,lv_offset+2)
    hero:addChild(career)
    return hero
end

function GetEmptyHeroHead()
     --头像
    local hero = CreateCCSprite("common/head_frame_bg.png")
    local _contentSize = hero:getContentSize()
	--框
	local color = 0
    local head = CreateCCSprite("common/head_color_01.png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    hero:addChild(head)

    return hero
end

function GetHeroHeadForHomePanel(v)
     --头像
    local hero = CreateCCSprite(v.icon)
    local _contentSize = hero:getContentSize()
   --品质
	local color = v.color and v.color or 0

    local head = CreateCCSprite("common/head_color_"..color..".png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    hero:addChild(head)

    --等级文本
    local lv_txt = CCLabelBMFont:create(v.level or 1,"fnt/num_14_img.fnt")
	lv_txt:setAnchorPoint(ccp(0.5,0.5))
    lv_txt:setPosition(_contentSize.width-lv_offset,lv_offset+2)
    hero:addChild(lv_txt)
    return hero
end

function GetHeroHeadForGrayHomePanel(v)
     --头像
    local hero = CreateCCSprite(v.icon)
    local _contentSize = hero:getContentSize()

    --等级文本
    local lv_txt = CCLabelBMFont:create(v.level or 1,"fnt/num_14_img.fnt")
	lv_txt:setAnchorPoint(ccp(0.5,0.5))
	lv_txt:setScale(0.8)
    lv_txt:setPosition(_contentSize.width-13,lv_offset-2)
    hero:addChild(lv_txt)
    return hero
end

--v为Equipment Bean
function GetEquipmentHead(v)
     --头像
    local equipment = CreateCCSprite(v.icon)
    local _contentSize = equipment:getContentSize()
    
   --品质
    local color = v.equipColor and v.equipColor or 0
	
    local head = CreateCCSprite("common/head_color_"..color..".png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    equipment:addChild(head)

    --等级文本
    local lv_txt = CCLabelBMFont:create(v.equipLevel or 1,"fnt/num_14_img.fnt") 
	lv_txt:setAnchorPoint(ccp(0.5,0.5))
    lv_txt:setPosition(_contentSize.width-lv_offset,lv_offset+2)
    equipment:addChild(lv_txt)
    return equipment
end

--v为Tool Bean
function GetToolHead(v,num)
     --头像
    local equipment = CreateCCSprite(v.icon)
    local _contentSize = equipment:getContentSize()

    local color = v.equipColor and v.equipColor or v.color and v.color or 0

    local head = CreateCCSprite("10.UIHelp/handbook_icon_frame_"..color..".png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    equipment:addChild(head)
	if num then
		local num_txt = CCLabelBMFont:create("X"..num or "","fnt/num_14_img.fnt") 
		num_txt:setAnchorPoint(ccp(1,0.5))
		num_txt:setPosition(_contentSize.width-5,lv_offset)
		equipment:addChild(num_txt)
	end
	
    return equipment
end

--v为Hero Bean
function GetHeroHeadForHandbook(v,num)
    --头像
    local hero = CreateCCSprite(v.icon)
    local _contentSize = hero:getContentSize()
	local color = v.color and v.color or 0
   --品质
    local head = CreateCCSprite("10.UIHelp/handbook_icon_frame_"..color..".png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    hero:addChild(head)
	if num then
		local num_txt = CCLabelBMFont:create("X"..num or "","fnt/num16_img.fnt") 
		num_txt:setAnchorPoint(ccp(1,0.5))
		num_txt:setPosition(_contentSize.width-5,lv_offset)
		hero:addChild(num_txt)
	end
    return hero
end


--v为Equipment Bean
function GetEquipmentHeadForHandbook(v,num)
     --头像
    local equipment = CreateCCSprite(v.icon)
    local _contentSize = equipment:getContentSize()
   --品质
	local color = v.equipColor and v.equipColor or 0
    local head = CreateCCSprite("10.UIHelp/handbook_icon_frame_"..color..".png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    equipment:addChild(head)
	
	if num then
		local num_txt = CCLabelBMFont:create("X"..num or "","fnt/num16_img.fnt") 
		num_txt:setAnchorPoint(ccp(1,0.5))
		num_txt:setPosition(_contentSize.width-5,lv_offset)
		equipment:addChild(num_txt)
	end
    return equipment
end

--v为Equipment Bean
function GetHeadByIcon(icon)
     --头像
    local equipment = CreateCCSprite(icon)
    local _contentSize = equipment:getContentSize()
   --品质
    local head = CreateCCSprite("10.UIHelp/handbook_icon_frame_0.png")
    head:setPosition(_contentSize.width/2,_contentSize.height/2)
    equipment:addChild(head)
	
    return equipment
end

function GetHeadByIdType(id,_type,num)
     local head
	 local icon
	 local color
	 if _type == 3001 then
		local hero_info = DataManager.getHeroBySystemHeroId(id)
		icon = ResourcesManager.getHeroIcon(hero_info.imgId)
		head = CreateCCSprite(icon)
		color = hero_info.color
	 elseif _type == 2001 then
		local equ_info = DataManager.getEquipmentBySystemEquipId(id)
		icon = ResourcesManager.getToolIcon(equ_info.imgId)
		head = CreateCCSprite(icon)
		color = equ_info.equipColor
	 elseif _type == 1001 or _type == 4001 or _type == 5001 or _type == 6001 then
		local tool_info = DataManager.getToolById(id)
		icon = ResourcesManager.getToolIcon(tool_info.imgId)
		head = CreateCCSprite(icon)
     elseif _type == 9 then
		head = CreateCCSprite("res/tool_icon/9.png")
	 elseif _type == 8 then
		head = CreateCCSprite("res/tool_icon/8.png")
	 elseif _type == 7 then
		head = CreateCCSprite("res/tool_icon/400018.png")
	 elseif _type == 6 then
		head = CreateCCSprite("res/tool_icon/400016.png")
	 elseif _type == 5 then
		head = CreateCCSprite("res/tool_icon/40004.png")
	 elseif _type == 4 then
		head = CreateCCSprite("res/tool_icon/400008.png")
	 elseif _type == 2 then
		head = CreateCCSprite("events/corn_2000.png")
	 elseif _type == 1 then
		head = CreateCCSprite("events/gold_10.png")
	 else
		local tool_info = DataManager.getToolById(id)
		icon = ResourcesManager.getToolIcon(tool_info.imgId)
		head = CreateCCSprite(icon)
	 end
	 
	 local _contentSize = head:getContentSize()
	 local head_frame
	 if color then
		head_frame = CreateCCSprite("10.UIHelp/handbook_icon_frame_"..color..".png")
	 else
		head_frame = CreateCCSprite("10.UIHelp/handbook_icon_frame_0.png")
	 end
	 
	head_frame:setPosition(_contentSize.width/2,_contentSize.height/2)
	head:addChild(head_frame)
	
	if num then
		local num_txt = CCLabelBMFont:create("X"..num or "","fnt/num16_img.fnt") 
		num_txt:setAnchorPoint(ccp(1,0.5))
		num_txt:setPosition(_contentSize.width-5,lv_offset)
		head:addChild(num_txt)
	end
	 
    return head
end

-- 武魂圆icon
function GetHeroSoulRoundIcon(data,scale)
	local imgId = data and data.imgId or 500000
	local scale = scale or 1
	local attrType = data and data.attrType or 1
	local attrValue = data and data.attrValue or 10
	local level = data and data.level or 1
	local color = data and data.color or -1
	local sp = CreateBlankCCSprite()

	sp:setAnchorPoint(ccp(0.5,0.5))

	local icon = CreateCCSprite(ResourcesManager.getHeroSoulPath(imgId))
	icon:setScale(scale)
	sp:addChild(icon)

	local kuang = CreateCCSprite(ResourcesManager.getHeroSoulPath(color))
	kuang:setScale(scale)
	sp:addChild(kuang)

	local level_label = CreateLabel("Lv "..level,nil,18,ccc3(255,255,255),1)
	local w,h = icon:getContentSize().width*scale,icon:getContentSize().height*scale
	level_label:setPosition(ccp(0,10-h/2))
	sp:addChild(level_label)

	local c = ccc3(225,225,225)
	if color == -1 then --灰
	    c = ccc3(225,225,225)
	elseif color == 1 then --绿
		c = ccc3(119,255,87)
	elseif color == 2 then --蓝
		c = ccc3(97,242,255)
	elseif color == 3 then --紫
		c = ccc3(199,79,255)
	elseif color == 4 then --橙
		c = ccc3(254,109,3)
	end
	local property_bg = CreateCCSprite(ResourcesManager.getHeroSoulPath("name_bg"))
	property_bg:setPosition(ccp(0,-h/2-10))
	sp:addChild(property_bg)
	local propertyName = DataManager.getPropertyByType(attrType).."+"..attrValue
	if color == -1 then
		propertyName = "银币+5000"
	end	
	local name = CreateLabel(propertyName,nil,14,c,1)
	name:setPosition(ccp(0,-h/2-10))
	sp:addChild(name)
	return sp
end

-- 武魂方icon
function GetHeroSoulIcon(data,scale)
	local imgId = data and data.imgId or 500000
	local scale = scale or 1
	local attrType = data and data.attrType or 1
	local attrValue = data and data.attrValue or 10
	local level = data and data.level or 1
	local color = data and data.color or -1

	local sp = CreateBlankCCSprite()
	sp:setAnchorPoint(ccp(0.5,0.5))

	local icon_bg = CreateCCSprite(ResourcesManager.getHeroSoulPath("icon_bg"))
	icon_bg:setScale(scale)
	sp:addChild(icon_bg)

	local icon = CreateCCSprite(ResourcesManager.getHeroSoulPath(imgId))
	icon:setScale(scale)
	sp:addChild(icon)

	local kuang = CreateCCSprite(ResourcesManager.getHeroSoulPath("icon_"..color))
	kuang:setScale(scale)
	sp:addChild(kuang)

	local c = 0
	if color == -1 then
		c = 0
	else
		c = color	
	end	
	local frame = CreateCCSprite("common/head_color_"..c..".png")
	frame:setScale(scale)
	sp:addChild(frame)

	local lv_txt = CCLabelBMFont:create(level,"fnt/num_14_img.fnt")
	lv_txt:setAnchorPoint(ccp(0.5,0.5))
	local w,h = frame:getContentSize().width,frame:getContentSize().height
    lv_txt:setPosition(w/2-15,15-h/2)
    sp:addChild(lv_txt)

	return sp
end		
