require("Config")

NetHttpReq = {}

--签名算法
function getSign(str)
    return str
end

NetHttpReq.TAG_getTradeOrder = "TAG_getTradeOrder"
NetHttpReq.TAG_sendErrorLog = "sendErrorLog"

--向服务器发送下单请求
function NetHttpReq.getTradeOrder(amount,tradeName,id)
	cclog("1515151111111111111111111112222222222222222222")
    local userConfig = DataManager.getUserConfig()

    local partnerId = ConfigManager.getPid() or ""       --合作平台ID
    local serverId = ConfigManager.getSid() or ""	    --服务器ID
    local partnerUserId = ConfigManager.getPuid() or ""	--用户ID
    local tk = ConfigManager.getTk() or ""
    local esqn = ConfigManager.getEsqn() or ""          --宜搜二级渠道号


    local timestamp	= DataManager.getServerSystemTimeAtStart() + (os.time()*1000 - DataManager.getClientSystemTimeAtStart())     --时间戳
    local sign =  getSign(partnerId..serverId..partnerUserId..amount..tradeName..timestamp..tk)          --签名
    sign ="null"
	
	local api_domain
	local osTarget = CCApplication:sharedApplication():getTargetPlatform() 
    if osTarget == kTargetAndroid then
		api_domain = Config.api_domain2
	elseif osTarget == kTargetIphone or osTarget == kTargetIpad then
		api_domain = Config.api_domain1
	else
		api_domain = Config.api_domain1
	end
	cclogRaw("1111111111111111111112222222222222222222")
    local url = api_domain.."/webApi/createOrder.do?partnerId="..partnerId.."&pkgId="..id.."&serverId="..serverId.."&partnerUserId="..partnerUserId.."&amount="..amount.."&timestamp="..timestamp.."&sign="..sign.."&tradeName="..tradeName.."&esqn="..esqn
	cclogRaw("1111111111111111111112222222222222222222")
	
    NetHttpGet(url,NetHttpReq.TAG_getTradeOrder)
end

--简中
function NetHttpReq.sendAppStoreOrder(strReceipt,orderData)
	local api_domain
	local osTarget = CCApplication:sharedApplication():getTargetPlatform() 
    if osTarget == kTargetAndroid then
		api_domain = Config.api_domain2
	elseif osTarget == kTargetIphone or osTarget == kTargetIpad then
		api_domain = Config.api_domain1
	else
		api_domain = Config.api_domain1
	end
    local url = api_domain.."/webApi/applePayment.do"
    local data = "receiptData="..strReceipt.."&appOrderId="..orderData.reqFee.."&gameOrderId="..orderData.tradeId
    require("Network")
    NetHttpPost(url,data,NETHTTP_REQ_TAG_APP_STORE)
end

--向服务端发送脚本错误信息
function NetHttpReq.sendErrorLog(errorLog)
    local playerId = DataManager.getUserPlayerId()
    local timeStamp = os.time()*1000
    local phoneModel = ConfigManager.getPhoneModel()
    local url = Config.api_error_log.."?log="..Json.Encode({playerId=playerId,timeStamp=timeStamp,phoneModel=phoneModel,errorLog=errorLog})
    --NetHttpGet(url,NetHttpReq.TAG_sendErrorLog)
end


--向服务端发送埋点信息
--http://stat.ldsg.lodogame.com/dot.e?act=1&pid=1004&qn=xxxx&gver=xxxx&imei=xxxx&mac=xxxx&idfa=xxxx&gt=xxxx&ua=xxxx&sid=sessionID
function NetHttpReq.sendDot(act)
     local pid = ConfigManager.getPid() or ""       --合作平台ID
     local qn = ConfigManager.getEsqn() --宜搜二级渠道号
     local gver = ConfigManager.getGver()       --游戏版本号   a.0.b.c四位的版本号，前2位为apk版本，后面为游戏版本
     local imei = ConfigManager.getImei()       --设备号
     local mac = ConfigManager.getMac()         --mac地址
     local idfa = ConfigManager.getIdfa()        --ios标志
     local gt = ConfigManager.getGt()         --系统类型及版本
     local ua = ConfigManager.getUa()         --ua 机型
     local sessionId = ConfigManager.getSessionId()         --sessionID
     local fid = ConfigManager.getSid()

    
    local url = Config.api_dot.."?act="..act.."&pid="..pid.."&qn="..qn.."&gver="..gver.."&imei="..imei.."&mac="..mac.."&idfa="..idfa.."&gt="..gt.."&ua="..ua.."&sid="..sessionId .. "&fid=" .. fid
    
    --NetHttpGet(url,NetHttpReq.TAG_sendErrorLog)
end

