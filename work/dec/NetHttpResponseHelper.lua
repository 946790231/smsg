require("StoreUIPanel")

HttpCallback = {}

--http响应处理
HttpCallback[NetHttpReq.TAG_getTradeOrder] = function(code,tag,data)
    StoreUIPanel_buyCallbackForOrder(code,tag,data)
end

HttpCallback[NetHttpReq.TAG_sendErrorLog] = function(code,tag,data)
    cclog("error report succ")
end


--http响应分发
function NetHttpResponseHelper_get_onRecvMessage(code,tag,data)
    if not tag then ccloge("NetHttpResponseHelper_get_onRecvMessage -> tag is nil") return end
    
    local callback = HttpCallback[tag]
    if callback then
        callback(code,tag,data)
    else
        ccloge("NetHttpResponseHelper_get_onRecvMessage -> not handle response, tag="..tag)
    end
end

function NetHttpResponseHelper_post_onRecvMessage(code,tag,data)
    StoreUIPanel_buyCallbackForAppStore(code,tag,data)
end
