--MsgHelper
--消息帮助lua
--zhc（Gavin）

MsgHelper = {}

local text_size = 15
local text_width = 370 
local text_height = 17
local text_color_blue = ccc3(22,52,106)
local text_color_purple = ccc3(165,0,242)
local text_color_white = ccc3(255,255,255)
local text_system_color = ccc3(0,94,21)
local blank_text = "            " --空字符

--根据消息获取一个labelsprite
function MsgHelper.getLableSprite(msg)
	if msg.channel == CHANNEL_PERSON then
		return MsgHelper.createPersonMsg(msg)
	elseif msg.channel == CHANNEL_WORLD then
		return MsgHelper.createWorldMsg(msg)
	elseif msg.channel == CHANNEL_SYSTEM then
		return MsgHelper.createSystemMsg(msg)
	elseif msg.channel == CHANNEL_FACTION then
		return MsgHelper.createFactionMsg(msg)
	end
	return nil
end

function MsgHelper.createSystemMsg(msg)
	local blankSprite = CreateBlankCCSprite()
	local msgChannel = "【系统】"
	local content = msg.content
	local txt = msgChannel..content
	local num = getLabelRowHeight(txt,text_size,text_width)
	local say = MsgHelper.createText(txt,num,text_system_color)
	say:setAnchorPoint(ccp(0,1))
	blankSprite:addChild(say)
	blankSprite['height'] = num
	blankSprite['data'] = msg
	blankSprite['text'] = say
	blankSprite['txt'] = txt
	return blankSprite
end

--创建私人消息
function MsgHelper.createPersonMsg(msg)
	local blankSprite = CreateBlankCCSprite()
	local msgChannel = "【私聊】"
	local sendUserName = msg.userName
	if sendUserName == DataManager.getNickName() then
		sendUserName = "你"
	end
	local receiveUserName = msg.rUserName
	if receiveUserName == DataManager.getNickName() then
		receiveUserName = "你"
	end
	local vip = msg.vipLevel
	local content = msg.content
	local txt 
	if vip ~= 0 then 
		local vip = CreateCCSprite("UIChat/v"..vip..".png")
		blankSprite:addChild(vip)
		vip:setAnchorPoint(ccp(0,1))
		vip:setPosition(ccp(62,0))
		txt = msgChannel..blank_text..sendUserName.."对"..receiveUserName.."说:"..content
	else
		txt = msgChannel..sendUserName.."对"..receiveUserName.."说:"..content
	end
	local num = getLabelRowHeight(txt,text_size,text_width)
	local say = MsgHelper.createText(txt,num,text_color_purple)
	say:setAnchorPoint(ccp(0,1))
	blankSprite:addChild(say)
	blankSprite['height'] = num
	blankSprite['data'] = msg
	blankSprite['text'] = say
	blankSprite['txt'] = txt
	return blankSprite
end


--创建世界消息
function MsgHelper.createWorldMsg(msg)
	local blankSprite = CreateBlankCCSprite()
	local msgChannel = "【世界】"
	local userName = msg.userName
	local vipLevel = msg.vipLevel
	local content = msg.content
	local txt
	if vipLevel ~= 0 then
		local vip = CreateCCSprite("UIChat/v"..vipLevel..".png")
		blankSprite:addChild(vip)
		vip:setAnchorPoint(ccp(0,1))
		vip:setPosition(ccp(62,0))
		txt = msgChannel..blank_text..userName..":"..content
	else
		txt = msgChannel..userName..":"..content
	end
	local color = text_color_white
	if userName == DataManager.getNickName() then
		color = text_color_white
	end
	local num = getLabelRowHeight(txt,text_size,text_width)
	local say = MsgHelper.createText(txt,num,color)
	-- cclog(say:getContentSize().width)
	-- say:setVerticalAlignment(2)
	say:setAnchorPoint(ccp(0,1))
	blankSprite:addChild(say)
	
	blankSprite['height'] = num
	blankSprite['data'] = msg
	blankSprite['text'] = say
	blankSprite['txt'] = txt
	return blankSprite
end

--创建帮派消息
function MsgHelper.createFactionMsg(msg)
	local blankSprite = CreateBlankCCSprite()
	local msgChannel = ""
	local userName = msg.userName
	local vipLevel = msg.vipLevel
	local content = msg.content
	local txt = msgChannel..userName..":"..content
	local color = text_color_white
	if userName == DataManager.getNickName() then
		color = text_color_white
	end
	local num = getLabelRowHeight(txt,text_size,text_width)
	local say = MsgHelper.createText(txt,num,color)
	say:setAnchorPoint(ccp(0,1))
	blankSprite:addChild(say)
	blankSprite['height'] = num
	blankSprite['data'] = msg
	blankSprite['text'] = say
	blankSprite['txt'] = txt
	return blankSprite
end

--创建出一个区域框
function MsgHelper.createText(text,textHeight,color)
	local h = textHeight or text_height
	local w = text_width
	return CreateLabel(text,nil,text_size,color or ccc3(0,0,0),kCCTextAlignmentLeft,CCSize(w,h)) 
end