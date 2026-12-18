require("WaitingUIPanel")
require("DialogPanel")
require("ErrorDialogPanel")


NetEventHandler = {}

local repeatID =false

function NetEventHandler.setRepeat(re)
   repeatID=true
end

--socket连接成功
function NetEventHandler.onSocketOpen()
    NetReq.User_login()--登录
end

--从socket收到新消息
function NetEventHandler.onMessage(msgObj)
    cclog(msgObj and ("act="..msgObj.act..(msgObj.reqId and " reqId="..msgObj.reqId or "")) or "msg is nil")
    NetResponseHelper_onRecvMessage(msgObj)
end

--socket重连成功
function NetEventHandler.onSocketReconnectSucc()
    --重连成功后，服务端会发送
    WaitingUIPanel_Hide()
    WaitingUIPanel_Show("正在重新登录，请稍后")
    --发送重新登录请求
    NetReq.User_reLogin();
end

--socket重连失败
function NetEventHandler.onSocketReconnectFailed()
    function NetEventHandler_onSocketReconnectFailed(buttonOrder)
        if buttonOrder ==1 then--确定
            WaitingUIPanel_Show("网络重连中，请稍后")
			      NetReconnect()
        elseif buttonOrder == 2 then--取消
		     CCDirector:sharedDirector():endToLua()
		end
    end

    WaitingUIPanel_Hide()
    DialogPanel.ShowMsg("网络重连失败，是否重试?", 2, NetEventHandler_onSocketReconnectFailed)
end

--服务器返回Error消息
function NetEventHandler.onErrorMsg(msg)
   


    ErrorDialogPanel.ShowMsg(msg)
end

--socket创建异常
function NetEventHandler.onSocketError()
    ErrorDialogPanel.ShowMsg("网络连接错误：\n"..Json.Encode(msgObj or "请检查网络设置"))
end

--socket关闭
function NetEventHandler.onSocketClose()
   function NetEventHandler_onSocketClose(buttonOrder)
       if buttonOrder ==1 then--确定
           WaitingUIPanel_Show("网络重连中，请稍后")
           cclog("NetReconnect")
           
			     NetReconnect();
       elseif buttonOrder == 2 then--取消
		     CCDirector:sharedDirector():endToLua()
		end
   end
   WaitingUIPanel_Hide()
   DialogPanel.ShowMsg("您已下线，是否重新连接?", 2, NetEventHandler_onSocketClose)

--网络断开后，自动重连
        
        -- if repeatID then 
        --    repeatID = false
        -- else
        --     WaitingUIPanel_Show("网络重连中，请稍后")
           
        --     cclog("NetReconnect")
            
        --     NetReconnect()
        -- end
end