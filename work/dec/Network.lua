require("Json")
require("ConfigManager")
require("NetEventHandler")
require("NetResponseHelper")
require("NetHttpResponseHelper")
require("Config")
require("StaticDataLoader")
require("LogEngine")

local net_req_swift_number = 0  --请求流水号
local net_req_data = {}         --保存请求参数

function NetInit()

    local ip = "127.0.0.1" --将ip置空,则会使用以下域名解析，ip和者必居其一
    --ip = "60.199.160.161"
	--ip = "54.179.139.172"--简中IP
	--ip = "54.179.137.372"--简中正式
	-- ip = "119.29.6.198"--波神IP
	--ip = "192.168.1.95"
	--ip = "115.160.129.118"
    --ip = "192.168.155.179"
	--ip = "192.168.1.121"
	--ip = "192.168.1.152"
	--ip = "192.168.1.146"
    --ip = "125.89.20.157"
    --ip = "192.168.0.110"
    --ip = "192.168.0.103"
    --ip = "183.232.129.34"
    --ip = "192.168.1.105"
    --ip = "127.0.0.1"
    
    local port = ConfigManager.getPort() 
    local domain = ConfigManager.getSid()..".sg.xworldgame.com"--开发环境
    --domain = "t2.ldsg.lodogame.com" 
    
    NetInitRaw(ip,port,domain,NetRecv) --初始化socket
    NetHttpInitRaw(NetHttpRecv) --初始化http
end

function NetReqLua(msg)
	cclog("Lua NetReq:",msg)
    NetReqRaw(msg)
end

--socket断线重连
function NetReconnect()
    NetReconnectRaw()
end

--socket响应分发
function NetRecv(code,msg)  

    cclog("Lua NetRecv:",code,msg)
	
	if code == 1 then-- socket打开
        NetEventHandler.onSocketOpen()
	elseif code == 2 then   --有消息
        local msgObj = msg and Json.Decode(msg)
        if msgObj and msgObj.reqId then
            msgObj.reqData = net_req_data[msgObj.reqId] --从请求临时数据中，取出该响应对应的请求数据
            net_req_data[msgObj.reqId] = nil            --取出临时数据后，将相应数据清空
        end
        NetEventHandler.onMessage(msgObj)
    elseif code == 3 then  --异常
        NetEventHandler.onSocketError()
    elseif code == 4 then  --关闭
        NetEventHandler.onSocketClose()
    elseif code == 6 then --socket重连成功
        NetEventHandler.onSocketReconnectSucc()
    elseif code == 7 then --socket重连失败
        NetEventHandler.onSocketReconnectFailed()
    elseif code == 100 then --心跳
        cclog("heart beat")
    end
    
end


NETHTTP_REQ_TAG_APP_STORE = "app_store"
--http响应分发
function NetHttpRecv(code,tag,msg) --cclog("NetHttpRecv"..msg)
    if tag and tag == NETHTTP_REQ_TAG_APP_STORE then
        NetHttpResponseHelper_post_onRecvMessage(code,tag,msg)
        return
    end
    
    NetHttpResponseHelper_get_onRecvMessage(code,tag,msg)
end

function NetHttpGet(url,tag)
    NetHttpReqRaw(url,nil,"get",tag or "")
end

function NetHttpPost(url,data,tag)
    NetHttpReqRaw(url,data,"post",tag or "")
end

--分享
function share(type,content)
  cclog(content)
 
   local json_data = Json.Encode({type=type,jsonObject=content})
   startShare(json_data)
end

local net_req_list={
    --用户登录
--        puid	string(50)	合作商用户ID
--        pid	string(10)	合作商ID
--        sid	string(10)	服务器ID
--        ut	int	认证用户类型, 0:未实名认证 1:已实名认证 2:未满18岁
--        tk	string	登陆token，该token为登陆服务器返回的一个唯一字串，代表用户已经登陆成功，可进入游戏
		--["User.login"]={uid="0c0359a20184472e8a828783ee7be92f",pid="5001",sid="h3",ut=0,tk="3DAC0C6A7C402B57A416746299070E9B"},
		["User.login"]={uid="c2f4c1c1289f4ab985a2636a7226ea62",pid="1002",sid="h1",ut=0,tk="tktktktktk"},
		--["User.login"]={uid="4104b766c9e742b5ad759410408b91a2",pid="5001",sid="h1",ut=0,tk="F75895BBF1AC8CBE312DDE4CF668CB6C"},
		--["User.login"]={uid="6e1d54b8e9014617b7d3186ed7d9aa09",pid="5001",sid="t1",ut=0,tk="0A88E5877A4C73BCB07AEF26B1F8DCA8"},
		--["User.login"]={uid="d7833346479f410d961a132c02527d13",pid="5001",sid="h1",ut=0,tk="D0C51390B05B3731C13B7158135AAF83"},
        --["User.login"]={uid="4c8d182d80134b11b6adc5636875c38e",pid="119",sid="s1",ut=0,tk="tktktktktk"},
		--["User.login"]={uid="1085d7bf3cd74d0db3c70d2e7a5052e0",pid="119",sid="h1",ut=0,tk="tk00000011"}--sky
		--["User.login"]={uid="5b682917bba04a96a2231bd5d19846b3",pid="119",sid="s1",ut=0,tk="tk00000045"},--MAX
        -- ["User.login"]={uid="bc268cfae4ca46509b79ff849478c2fa",pid="119",sid="s1",ut=0,tk="tk00000001"},--小邱
        --["User.login"]={uid="bc268cfae4ca46509b79ff849478c2fa",pid="80011",sid="t1",ut=0,tk="tk00000001"}--赫连恭拟
		--["User.login"]={uid="bc268cfae4ca46509b79ff849478c230",pid="80011",sid="t1",ut=0,tk="tk00000001"}--looming
        --["User.login"]={uid="048b243c654241c8be154289a0291862",pid="119",sid="s1",ut=0,tk="tk00000003"},
        --["User.login"]={uid="2412841fe4854062b08c56a1b3b1e30b",pid="119",sid="s1",ut=0,tk="tk00000004"},
        --["User.login"]={uid="49ff94dbe9ac4b3f953a1870718cb32b",pid="119",sid="s1",ut=0,tk="tk00000005"},  --ted
        --["User.login"]={uid="b5d3b0daae9d43b3bce7dffe7a758233",pid="119",sid="s1",ut=0,tk="tk00000006"},--Erica
        --["User.login"]={uid="711615315fbd495a84bebb3f6f0d01da",pid="119",sid="s1",ut=0,tk="tk00000007"},--van
        --["User.login"]={uid="f9d72437a9d4475aa282c614a7c4644e",pid="119",sid="s1",ut=0,tk="tk00000008"},--lyx

        --["User.login"]={uid="0ac59a9aee284705a37133409f2616fe",pid="119",sid="s1",ut=0,tk="tk00000009"},
        --["User.login"]={uid="2c50ee50fe04461eaed9f12e28806aa5",pid="119",sid="s1",ut=0,tk="tk00000010"},

        --["User.login"]={uid="35412ecd2e3a4c8a86f21b4314d52de2",pid="119",sid="s1",ut=0,tk="tk00000009"},
        --["User.login"]={uid="2c50ee50fe04461eaed9f12e28806aa5",pid="119",sid="s1",ut=0,tk="tk00000010"},

        --["User.login"]={uid="1085d7bf3cd74d0db3c70d2e7a5052e0",pid="119",sid="s1",ut=0,tk="tk00000011"},--wolfer
        --["User.login"]={uid="10da636e2fe646c79b0635e93dfdc656",pid="119",sid="s1",ut=0,tk="tk00000012"},--terry
        
        
		-- ["User.login"]={uid="78449f8a35dc4f779dc2cd895ae158f3",pid="119",sid="s1",ut=0,tk="tk00000013"},--魔化联调账号
         -- ["User.login"]={uid="ed3973846f24479f96a68a73d3e80cb2",pid="119",sid="s1",ut=0,tk="tk00000014"},
        -- ["User.login"]={uid="87bfeee8803547a1b2be534845896678",pid="119",sid="s1",ut=0,tk="tk00000015"},
        -- ["User.login"]={uid="91c86ecd3e994b91b9dd2de196923cf7",pid="119",sid="s1",ut=0,tk="tk00000016"},
         --["User.login"]={uid="1c748c057b45496c886c1a8ac561b086",pid="119",sid="s1",ut=0,tk="tk00000017"},
        -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846e1",pid="119",sid="s1",ut=0,tk="tk00000019"},
        -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846e2",pid="119",sid="s1",ut=0,tk="tk00000020"},
        -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846e3",pid="119",sid="s1",ut=0,tk="tk00000021"},
        -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846e4",pid="119",sid="s1",ut=0,tk="tk00000022"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846e5",pid="119",sid="s1",ut=0,tk="tk00000023"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846e6",pid="119",sid="s1",ut=0,tk="tk00000024"}, --seven打ios包
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846e7",pid="119",sid="s1",ut=0,tk="tk00000025"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846e8",pid="119",sid="s1",ut=0,tk="tk00000026"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846e9",pid="119",sid="s1",ut=0,tk="tk00000027"},
        --["User.login"]={uid="478368ca87ed47238a9919ca0a0be7e6",pid="119",sid="t1",ut=0,tk="4B69F644B2C22565D1D3D50BA5CEE13D"},
        -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846eb",pid="119",sid="s1",ut=0,tk="tk00000029"},
		--["User.login"]={uid="c8e6dd1946f442eca9038bada6fc743b",pid="119",sid="t1",ut=0,tk="4171FC1641C2096C51CBFBEE9FF5F8B9"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846ec",pid="119",sid="s1",ut=0,tk="tk00000030"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846ed",pid="119",sid="s1",ut=0,tk="tk00000031"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846a0",pid="119",sid="s1",ut=0,tk="tk00000032"},
        -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846a1",pid="119",sid="s1",ut=0,tk="tk00000033"},
        -- -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846a2",pid="119",sid="s1",ut=0,tk="tk00000034"},
        -- ["User.login"]={uid="5b682917bba04a96a2231bd5d19846a3",pid="119",sid="s1",ut=0,tk="tk00000035"},
        --  ["User.login"]={uid="5b682917bba04a96a2231bd5d19846a4",pid="119",sid="s1",ut=0,tk="tk00000036"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846a5",pid="119",sid="s1",ut=0,tk="tk00000037"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846a6",pid="119",sid="s1",ut=0,tk="tk00000038"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846a7",pid="119",sid="s1",ut=0,tk="tk00000039"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846a8",pid="119",sid="s1",ut=0,tk="tk00000040"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846a9",pid="119",sid="s1",ut=0,tk="tk00000041"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846aa",pid="119",sid="s1",ut=0,tk="tk00000042"},    --kiston
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846b1",pid="119",sid="s1",ut=0,tk="tk00000043"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846b2",pid="119",sid="s1",ut=0,tk="tk00000044"},
		--["User.login"]={uid="5b682917bba04a96a2231bd5d19846b3",pid="119",sid="s1",ut=0,tk="tk00000045"},--MAX
         -- ["User.login"]={uid="5349499dea96497db4a2e203ef064b15",pid="119",sid="s1",ut=0,tk="tktktktktk"},
        -- ["User.login"]={uid="09574ff22ad146c4a7a758425b1ff87a",pid="119",sid="s1",ut=0,tk="tk00000046"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846b5",pid="119",sid="s1",ut=0,tk="tk00000047"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846b6",pid="119",sid="s1",ut=0,tk="tk00000048"},
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846b7",pid="119",sid="s1",ut=0,tk="tk00000049"},--jadefox
        --["User.login"]={uid="5b682917bba04a96a2231bd5d19846b8",pid="119",sid="s1",ut=0,tk="tk00000050"},
       
        --以下账号专用，开发不使用
        --["User.login"]={uid="559750ae595e4e27a60052ec64cdfc39",pid="119",sid="s1",ut=0,tk="tk00000009"},--glenn
        --["User.login"]={uid="2c50ee50fe04461eaed9f12e28806aa5",pid="119",sid="s1",ut=0,tk="tk00000010"},--johnny
        
        --断线重连默认使用的账号
  		--["User.reLogin"]={uid="5b682917bba04a96a2231bd5d19846b8",pid="119",sid="s1",ut=0,tk="tk00000050"}, 
        -- f548be0d0ea446f6b37b471912725e00, tk100002055

        -- ["User.login"]={uid="f548be0d0ea446f6b37b471912725e00",pid="119",sid="s1",ut=0,tk="tk100002055"},
              
} 
--专用账号
--local user_login_info = ReadJsonFileContentTable("__king.dll")
--if user_login_info then net_req_list["User.login"]=user_login_info end

function LoadTestData(act,data,test)
--    if act== "Pk.loadPlayers" then
--        PerformWithDelay(nil,1,VirtualServer.Pk_loadPlayers_rq)
--        return true
--    end
--
--    if act== "Pk.loadRank" then
--        PerformWithDelay(nil,1,VirtualServer.Pk_loadRank_rq)
--        return true
--    end
--    
--    if act=="Pk.enterPk" then
--        PerformWithDelay(nil,1,VirtualServer.Pk_enterPk_rq)
--        return true
--    end


    -- if act == "Scene.sweep" then
    --     PerformWithDelay(nil,1,VirtualServer.Scene_sweep)
    --     return true
    -- end

    -- if act == "Scene.stopSweep" then
    --     PerformWithDelay(nil,1,VirtualServer.Scene_stopSweep)
    --     return true
    -- end

    -- if act == "Scene.finishSweep" then
    --     PerformWithDelay(nil,1,VirtualServer.Scene_finishSweep)
    --     return true
    -- end

    -- if act == "Scene.receiveSweep" then
    --     PerformWithDelay(nil,1,VirtualServer.Scene_receiveSweep)
    --     return true
    -- end

    --if act == "Activity.heroExchange" then
     -- PerformWithDelay(nil,1,VirtualServer.Activity_heroExchange)
   -- end 

    
    --if act == "Activity.getHeroExchangeList" then
    --  PerformWithDelay(nil,1,VirtualServer.Activity_getHeroExchangeList)
   -- end 
   
--    if act == "Activity.exchangeHeroFragments" then
--      PerformWithDelay(nil,1,VirtualServer.Activity_exchangeHeroFragments)
--    end 
    
--    if act == "Boss.getUserBoss" then
--        PerformWithDelay(nil,1,VirtualServer.Boss_getUserBoss)
--        return true
--    end
--    
--    if act == "Boss.quickStart" then
--        PerformWithDelay(nil,1,VirtualServer.Boss_quickStart)
--        return true
--    end
--	
--	if act == "Boss.fightResult" then
--        PerformWithDelay(nil,1,VirtualServer.Boss_fightResult)
--        return true
--    end


	-- if act == "Email.getList" then
        -- PerformWithDelay(nil,1,VirtualServer.Email_getList)
        -- return true
    -- end
end

function NetReqAct(act,data,test)
    --是否使用模拟数据
    if LoadTestData(act,data,test) then
        return
    end
    if test then data=net_req_list[act] end --默认测试数据
    

    net_req_swift_number = net_req_swift_number + 1 --添加请求流水号,第次请求加1
    net_req_data[net_req_swift_number] = data--将请求数据保存到临时数据表，用于响应回来的恢复现场
    local t = {act=act,dt=data,reqId=net_req_swift_number}
    
    --如果要开启ack功能，则在消息中添加推算的系统时间
    if DataManager.isOpenAck() then
        t.rt = DataManager.getServerSystemTimeNow()
    end
    
    local json_data = Json.Encode(t)
    
    NetReqLua(json_data)
end
