ChatFilter ={
  same_checkMsg = nil,
  same_times={},
  high_fp_checkMsg = nil,
  high_fp_times = {},
}

SAME_LMIT_COUNT = 5 -- 相同内容5次
SAME_LIMIT_INTERVAL = 10 -- 相同内容发送5次的间隔时间
SAME_MAX_FORBID_TIME= 30*60 -- 相同内容最大禁止时间 
HIGH_HP_LIMIT_COUNT = 6 -- 高频5次
HIGH_FP_LIMIT_INTERVAL = 30 -- 相同内容发送5次的间隔时间
HIGH_FP_FORBID_TIME = 30 -- 30秒高频发言禁止30秒

SAME_FORBID_STATUS = 2 -- 相同被禁止状态
HIGH_FP_FORBID_STATUS = 3 -- 30秒高频率发言

CHAT_SUCC = 1  --正常状态

function ChatFilter:New(o)
	o = o or {}
	setmetatable(o,self)
    self.__index = self
    return o
end

function ChatFilter:filter(msg)
   local status = self:sameForbidFilter(msg)
   if status ~= CHAT_SUCC then
      return status
   end

   local status = self:highFpFobidFitler(msg)
   if status ~= CHAT_SUCC then
      return status
   end
   
   local status = self:sameLimtFilter(msg)
   if status ~= CHAT_SUCC then
      return status
   end

   local status = self:highFpLimitFitler(msg)
   if status ~= CHAT_SUCC then
      return status
   end

   return CHAT_SUCC
end

function ChatFilter:highFpFobidFitler()
   local highFpForbidTime = DataManager.getLastHighFpForbitTime()
   if os.time() - highFpForbidTime < HIGH_FP_FORBID_TIME then
        self:highFpHandler()
       return HIGH_FP_FORBID_STATUS
   end

   return CHAT_SUCC
end

function ChatFilter:sameForbidFilter()
   local lastForbidTime = DataManager.getLastForbitTime()
   if os.time() - lastForbidTime < SAME_MAX_FORBID_TIME then
       return SAME_FORBID_STATUS
   end
   
   return CHAT_SUCC
end


function ChatFilter:highFpLimitFitler(msg)
  -- if not self.high_fp_checkMsg  then
  --    self.high_fp_checkMsg = msg
  --    --self.high_fp_times={}
  -- end
  local times = self.high_fp_times
  table.insert(times,os.time())
  
  if #times == HIGH_HP_LIMIT_COUNT then
     if times[#times] - times[1] < HIGH_FP_LIMIT_INTERVAL then
        -- 禁掉
        DataManager.saveLastHighFpForbidTime(os.time()) 
        self.high_fp_times={}
        return HIGH_FP_FORBID_STATUS
     else
        table.remove(times,1)
     end
  end
  
  return CHAT_SUCC
end


function ChatFilter:sameLimtFilter(msg)
  if not self.same_checkMsg or self.same_checkMsg ~=msg then
     self.same_checkMsg = msg
     self.same_times={}
  end
  local times = self.same_times
  table.insert(times,os.time())
  if #times == SAME_LMIT_COUNT + 1 then
       if times[#times] - times[1] < SAME_LIMIT_INTERVAL  then
           self:sameForbitHandler()
           self.same_times = {}
           return SAME_FORBID_STATUS
       else
          table.remove(times,1)
       end
  end
  return CHAT_SUCC
end 

function ChatFilter:checkSaveTimes()
   local times = self.same_times
   if #times == 4 then
      self:fourSameHandler()
   end
end


function ChatFilter:sameForbitHandler()
        -- 10秒内连续发送相同内容5次,调用禁止接口
             --NetRequest.()
    NetReq.Chat_bannedToPost()
    DataManager.saveLastForbidTime(os.time()) --禁言用戶
end

function ChatFilter:fourSameHandler()
    local msg = {}
    msg.channel = 3
    msg.rUserName = ""
    msg.userName =""
    msg.level = ""
    msg.vipLevel = ""
    msg.content = "请不要刷屏，再次发送相同内容将禁言30分钟"
    msg.uid = ""
    MsgManager.pushMsg(msg)
    --第4次时可以在聊天框看到系统消息：请不要刷屏，再次发送相同内容将禁言30分钟
end

function ChatFilter:highFpHandler()
	local leaveTime = 30 - os.time() - DataManager.getLastHighFpForbitTime()
    Tips('您打字太快了，请休息下~~')
end


