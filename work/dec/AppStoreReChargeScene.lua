AppStoreReChargeScene={}
local _orderData = nil
--[[
	 enum {
	 SKPaymentTransactionStatePurchasing,    // Transaction is being added to the server queue.
	 SKPaymentTransactionStatePurchased,     // Transaction is in queue, user has been charged.  Client should complete the transaction.
	 SKPaymentTransactionStateFailed,        // Transaction was cancelled or failed before being added to the server queue.
	 SKPaymentTransactionStateRestored       // Transaction was restored from user's purchase history.  Client should complete the transaction.
	 };
	 strValue is equals SKPaymentTransactionStateFailed U can get recordErrorCode by  getRecordTransactionErrorCode() method
	 goodluck
	 ]]

function paymentQueueCallback(strValue)
	--Lua callback Tranlate error code to string 
	local nRet = tonumber(strValue)
	if nRet ~= 0 then 
		WaitingUIPanel_Hide()
	end
	local strMsg = nil
	if nRet == 0 then
	elseif nRet == 1 then
		--购买返回的数据
		local strReceipt = CAppstorePurchase:getInstance():getTranscationReceipt()
		require("NetHttpRequestHelper")
		WaitingUIPanel_Show()
        NetHttpReq.sendAppStoreOrder(strReceipt,_orderData)
        cclog(strReceipt)
	elseif nRet == 2 then
		strMsg = "交易失败"
	elseif nRet == 3 then
		local nRecordCode = CAppstorePurchase:getInstance():getRecordTransactionErrorCode()
		AppStoreReChargeScene.processRecodErrorCode(nRecordCode)
	end
	
	if strMsg then
		local function pay_btnCallBack()
		end
		DialogPanel.ShowMsg(strMsg,1, pay_btnCallBack)
	end
end

--获取商品信息 0表示请求成功  1获取商品列表为空 2表示该设备不支持支付 －1表示请求失败
function requestProduct(strValue)
    local nRet = tonumber(strValue)
	WaitingUIPanel_Hide()
	local strMsg = nil
	if nRet == 0 then
		WaitingUIPanel_Show("正在购买")
	elseif nRet == 1 then
		strMsg = "商品列表失败"
	elseif nRet == 2 then
		strMsg = "设备不支持支付"
	elseif nRet == -1 then
		strMsg = "请求连接失败"
	end
	
	if strMsg then
		local function pay_btnCallBack()
		end
		DialogPanel.ShowMsg(strMsg,1, pay_btnCallBack)
	end
end

--[[
	 SKErrorUnknown,
	 SKErrorClientInvalid,       // client is not allowed to issue the request, etc.
	 SKErrorPaymentCancelled,    // user cancelled the request, etc.
	 SKErrorPaymentInvalid,      // purchase identifier was invalid, etc.
	 SKErrorPaymentNotAllowed    // this device is not allowed to make the payment
	 };
]]
function AppStoreReChargeScene.processRecodErrorCode(nCode)
	local strMsg = nil
	if nCode == 0 then
		strMsg = "未知错误"
	elseif nCode == 1 then
		strMsg = "客户端无效"
	elseif nCode == 2 then
		strMsg = "操作已取消"
	elseif nCode == 3 then
		strMsg = "客户端无效"
	elseif nCode == 4 then
		strMsg = "不允许购买"
	end
	--msgbox
	if strMsg then
		local function pay_btnCallBack(btnIndex)
		end
		DialogPanel.ShowMsg(strMsg,1, pay_btnCallBack)
	end
end

function AppStoreReChargeScene.initPay()
    CAppstorePurchase:getInstance():registerPaymentQueue("paymentQueueCallback")
    CAppstorePurchase:getInstance():registerRequestProduct("requestProduct")
end
function AppStoreReChargeScene.actionReCharge(orderData)
	--获取购买的物品ID
	local productId = orderData.reqFee
	if productId then
		--show loading
		_orderData = orderData
		CAppstorePurchase:getInstance():buyProduct(productId)
		WaitingUIPanel_Show("正在获取商品信息，请稍候")
	end
end

--保存数据，下次再次提交数据
function netCallback(pNdScene,lpExternalData)
   local strReceipt = CAppstorePurchase:getInstance():getTranscationReceipt()
   local savePath = getSavePath()
   AppstoreReceiptHelper.saveReceiptInfo(savePath,strReceipt)
end