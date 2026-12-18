--MsgManager
--实现储存过滤消息
--zhc(Gavin)
require("MsgHelper")
MsgManager = {}

CHANNEL_PERSON = 2
CHANNEL_WORLD = 1
CHANNEL_SYSTEM = 3 
CHANNEL_FACTION = 4
MSGMAXNUMBER = 50
local allMsg = {} --所有的消息
local key = "msg_"
local index = 0 --消息下标
local removeIndex = 0--移除消息下标

--保存消息
function MsgManager.pushMsg(msg)
	local msgKey = key..index
	allMsg[msgKey] = msg
	index = index + 1
	MsgManager.checkAndRemoveMsg()
end

--检测消息是否达到饱和
function MsgManager.checkAndRemoveMsg()
	if MsgManager.msgSize() > MSGMAXNUMBER then
		local num = MsgManager.msgSize() - MSGMAXNUMBER --移除数量
		local maxIndex = num + removeIndex
		local function removeMsgByNum() --使用递归移除
			if removeIndex < maxIndex then
				local removeKey = key..removeIndex
				MsgManager.removeMsg(removeKey)
				removeIndex = removeIndex + 1
				removeMsgByNum()
			end
		end
		removeMsgByNum()
	else
		--do not
	end
end


--消息条数
function MsgManager.msgSize()
	local index = 0
	for k,v in pairs(allMsg) do
		index = index + 1
	end
	return index
end

--删除消息
function MsgManager.removeMsg(key)
	allMsg[key] = nil
end

--获取个人消息
function MsgManager.getPersonMsg()
	local personList = {}
	for k,v in pairs(allMsg) do
		if v.channel == CHANNEL_PERSON then
			local info = {}
			info.key = k
			info.value = v
			table.insert(personList,info)
		end
	end
	table.sort(personList,function(v1,v2)
		local key1 = v1.key
		local key2 = v2.key
		local keynum1 = tonumber(string.sub(key1,5))
		local keynum2 = tonumber(string.sub(key2,5))
		return keynum1<keynum2
	end)
	return personList
end

--获取世界消息
function MsgManager.getAllMsg()
	local worldList = {}
	for k,v in pairs(allMsg) do
		local info = {}
		info.key = k
		info.value = v
		table.insert(worldList,info)
	end
	table.sort(worldList,function(v1,v2)
		local key1 = v1.key
		local key2 = v2.key
		local keynum1 = tonumber(string.sub(key1,5))
		local keynum2 = tonumber(string.sub(key2,5))
		return keynum1<keynum2
	end)
	return worldList
end

--获取帮派信息
function MsgManager.getFactionMsg()
	local factionList = {}
	for k,v in pairs(allMsg) do
		if v.channel == CHANNEL_FACTION then
			local info = {}
			info.key = k
			info.value = v
			table.insert(factionList,info)
		end
	end
	table.sort(factionList,function(v1,v2)
		local key1 = v1.key
		local key2 = v2.key
		local keynum1 = tonumber(string.sub(key1,5))
		local keynum2 = tonumber(string.sub(key2,5))
		return keynum1<keynum2
	end)
	return factionList
end

