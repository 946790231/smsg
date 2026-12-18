require("SoundEffect")
require("CacheManager")

UIUtils = {}

--创建空的精灵
function CreateBlankCCSprite()
    return CCSprite:create()
end

--创建精灵
function CreateCCSprite(path)
    if not path then
        cclog("cannot load sprite ->  path is nil")
        return CCSprite:create("common/default_hero_icon.png")
    end
    
    if not file_exists(path) then
        cclog("cannot find file "..path)
        return CCSprite:create("common/default_hero_icon.png")
    end
    
    local sprit = CCSprite:create(path)
    if not sprit then
        cclog("cannot load sprite -> " .. path)
        sprit = CCSprite:create("common/default_hero_icon.png")
    else
        --CacheManager.cacheTexture(path)
    end
    
    
	return  sprit 

end

function GetDisplayFrame(path)
	local tmp = path
    local path = string.gsub(path, '/' , '_')
    local frame =  CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(path)
    if frame then
        return frame
    else 
		local temp = CreateCCSprite(tmp)
		if  temp then
			return temp:displayFrame()
		else 
			cclog("GetDisplayFrame:"..path.." nil") 
			return nil 
		end
	end
end


function CreateLabel(text,front,frontSize,color,align,dimensions) 
	if dimensions == nil then
		dimensions = CCSize(0,0)
	end
    local labelTTF 
    if type(text)=='number' then
       labelTTF = CCLabelTTF:create(text or "0", front or Config.FontName, frontSize or 20,dimensions,kCCTextAlignmentLeft)--,dimensions,kCCTextAlignmentLeft) --CCLabelBMFont:create(text, "fnt/heiti.fnt",16)
    else
        labelTTF = CCLabelTTF:create(text or "0", front or Config.FontName, frontSize or 20,dimensions,kCCTextAlignmentLeft)--,dimensions,kCCTextAlignmentLeft)
    end
    if align then
        if align==kCCTextAlignmentLeft then --左对齐
            labelTTF:setAnchorPoint(ccp(0,0.5))
        elseif align==kCCTextAlignmentRight then --右对齐
            labelTTF:setAnchorPoint(ccp(1,0.5))
        elseif align==kCCTextAlignmentCenter then --居中对齐
            labelTTF:setAnchorPoint(ccp(0.5,0.5))
        end
        labelTTF:setHorizontalAlignment(align)
    end
    if not color then color=ccc3(251,251,252) end
    labelTTF:setColor(color)
    return labelTTF
end

function getLabelRowHeight(text,fontSize,width) 

	if #text == 0 then
		return 0
	end
	local tmpList = {}
	local aString = text
	local pos = 0
	local rowcount = 1
    
    pos = string.find(aString, "\n")
    while pos do
        rowcount = rowcount+1
        pos = string.find(aString, "\n",pos+1)
    end

	table.insert(tmpList,aString)
	local temp_label = CCLabelTTF:create("中", "Arial", fontSize)
	local label = CCLabelTTF:create("中", "Arial", fontSize)
	if #tmpList > 1 then
			for i= 1,#tmpList do
				local tmpString = tmpList[i]
				label = CCLabelTTF:create(tmpString, "Arial", fontSize)
				local strWidth = label:getContentSize().width
				if strWidth > width and #tmpString >30 then
					local row = math.ceil(strWidth/width) - 1
					rowcount = rowcount + row
				end
			end
	else 
		label = CCLabelTTF:create(text, "Arial", fontSize)
		local strWidth= label:getContentSize().width
		local row = math.ceil(strWidth/width) - 1
		rowcount = rowcount + row
	end
	return rowcount*temp_label:getContentSize().height
end


local tips_sprite = nil
function Tips(txt,frontSize,color,x,y)
    --删除tips
    local function removeTips() 
        if tips_sprite then
            tips_sprite:removeFromParentAndCleanup(true) 
            tips_sprite=nil 
        end
    end

    if tips_sprite then
        removeTips()
    end

    local tmplayer = CCDirector:sharedDirector():getRunningScene()
    if not tmplayer then cclog("Cannot show tips : "..txt) return end
    local winSize= DirectorGetWinSize()
    local x = x or  winSize.width/2
    local y = y or  winSize.height/2
    local tips = CreateCCSprite("common/tips_main_bg.png")
    local len = string.len(txt)

    tips:setPosition(winSize.width/2,winSize.height/2)
    local bg_c = tips:getContentSize()
    local txt_sprite = CreateLabel(txt,nil,frontSize or 25,color)
    local tips_c = tips:getContentSize()
    txt_sprite:setPosition(tips_c.width/2,tips_c.height/2)
    tmplayer:addChild(tips, 1024)
    tips:addChild(txt_sprite)

    --出现后消失
    local fadein_t = 0.1
    local move_time = 0.3
    local fadeout_t = 0.5
    local fadein = CCFadeIn:create(fadein_t)
    local delay = CCMoveTo:create(move_time,ccp(winSize.width/2,winSize.height/2+30))--CCDelayTime:create(delay_t)
    local fadeout = CCFadeOut:create(fadeout_t)
    local arr = CCArray:create()
    arr:addObject(fadein)
    arr:addObject(delay)
    arr:addObject(fadeout)
    arr:addObject(CCCallFuncN:create(removeTips))
    local sq = CCSequence:create(arr)
    tips:runAction(sq)
    
    tips_sprite = tips
end

-- 图片tip
function ImgTips(img,x,y)
      --删除tips
    local function removeTips() 
        if tips_sprite then
            tips_sprite:removeFromParentAndCleanup(true) 
            tips_sprite=nil 
        end
    end

    if tips_sprite then
        removeTips()
    end

    local tmplayer = CCDirector:sharedDirector():getRunningScene()
    if not tmplayer then cclog("Cannot show tips : "..txt) return end
    local winSize= DirectorGetWinSize()
    local x = x or  winSize.width/2
    local y = y or  winSize.height/2
    local tips = CreateCCSprite("pvp/wait_bg.png")
    
    tips:setPosition(winSize.width/2,winSize.height/2)
    local bg_c = tips:getContentSize()
    local txt_sprite = CreateCCSprite(img)
    local tips_c = tips:getContentSize()
    txt_sprite:setPosition(tips_c.width/2,tips_c.height/2)
    tmplayer:addChild(tips, 1024)
    tips:addChild(txt_sprite)
    
    
    --出现后消失
    local fadein_t = 0.1
    local move_time = 0.3
    local fadeout_t = 0.5
    local fadein = CCFadeIn:create(fadein_t)
    local delay = CCMoveTo:create(move_time,ccp(winSize.width/2,winSize.height/2+30))
    local fadeout = CCFadeOut:create(fadeout_t)
    local arr = CCArray:create()
    arr:addObject(fadein)
    arr:addObject(delay)
    arr:addObject(fadeout)
    arr:addObject(CCCallFuncN:create(removeTips))
    local sq = CCSequence:create(arr)
    tips:runAction(sq)
    
    tips_sprite = tips
    
end 

function CreateMenuItemImage(img,x,y,f, img3)
	local p
	if img3 and img3 ~='' then
		p = CCMenuItemImage:create(img, img, img3)
	else
		p = CCMenuItemImage:create(img, img)
	end
    
    p:setPosition(x, y)
    p:registerScriptHandler(f)
    return p  
end

function createMenuItem(img1,img2,x,y,calfunc,delayRegister,img3) --延迟注册回调
	local _close
	if img3 and img3 ~='' then
		_close = CCMenuItemImage:create()
        --img1, img2, img3
        _close:setNormalImage(CreateCCSprite(img1))
        _close:setSelectedImage(CreateCCSprite(img2))
        _close:setDisabledImage(CreateCCSprite(img3))
	else
		--img1, img2
		_close = CCMenuItemImage:create()
        _close:setNormalImage(CreateCCSprite(img1))
        _close:setSelectedImage(CreateCCSprite(img2))
	end
  
  _close:setPosition(CCPoint(0, 0))
  if calfunc then
        local function _func()
            BtnSoundEffect()
            calfunc()
        end
       _close:registerScriptTapHandler(_func)
  end
  local _closeBtn = CCMenu:createWithItem(_close)
  _closeBtn:setPosition(x,y)
  _closeBtn:alignItemsHorizontally()
  _closeBtn.item = _close
  if delayRegister then
    return _closeBtn,_close
  end
  return _closeBtn
end

function isClickSprite(sprite,x,y)
    --local scale = sprite:getScale()
	local contentSize = sprite:getContentSize()
	local pos_x,pos_y = sprite:getPosition()
	local mid_w = contentSize.width/2*sprite:getScaleX()
	local mid_h = contentSize.height/2*sprite:getScaleY()

	if math.abs(x-pos_x) <mid_w and math.abs(y-pos_y)<mid_h then
		return true
	end
	return false
end


--创建


--为某层添加屏蔽事件的层
function UIUtils.addCoverToShieldTouchEvent(layer)
    --加透明层
	local tmpLayer = createTransparentLayer()
	layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
	layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
	layer:setTouchEnabled(true)
end

-- 参数:待分割的字符串,分割字符
-- 返回:子串表.(含有空串)
function lua_string_split(str, split_char)
    local sub_str_tab = {};
    while (true) do
        local pos = string.find(str, split_char);
        if (not pos) then
            sub_str_tab[#sub_str_tab + 1] = str;
            break;
        end
        local sub_str = string.sub(str, 1, pos - 1);
        sub_str_tab[#sub_str_tab + 1] = sub_str;
        str = string.sub(str, pos + 1, #str);
    end

    return sub_str_tab;
end

--返回时间hh:mm:ss---
function formatTime(timeNum, format)
	if format == nil then
		format = "%02d:%02d:%02d"
	end
	return string.format(format, NdCalculateTime(timeNum))
end

function NdCalculateTime(timeNum)
	local nSec=timeNum
	local h=0
	local m=0
	local s=0
	h=math.floor(nSec/ 3600)
	m=math.floor((nSec%3600) /60)
	s=nSec%60

	return h,m,s
end