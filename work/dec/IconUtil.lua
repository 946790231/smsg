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
