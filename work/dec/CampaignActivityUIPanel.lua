--出征 looming

require("RechargePopUI")
require("CampaignDuplicateUIPanel")
CampaignActivityUIPanel = {
panel,
}

function CampaignActivityUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
 
function CampaignActivityUIPanel:Create(para)
    local p_name = "CampaignActivityUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local data
    LayerManager.lastCampaignPanelName = "CampaignActivityUIPanel"

    -- 向服务端读取各个活动副本次数
    NetReq.Scene_getForcesTimes()

	--返回
	function Campaign_ItemCall(item,x,y)
        if DataManager.getUserLevel() >= item.data.sceneLevel then
            local sceneId = item.data.sceneId
            local endTime = item.data.endTime
    		if not item.data.isOpen then
    			Tips("活动暂未开放！")
    		else
                LayerManager.jump("CampaignActivityUIPanel","CampaignDuplicateUIPanel",{sceneId=sceneId})
    		end
         else
            Tips(item.data.sceneLevel.."级开放")
         end
	end
    local idx = {
        item_list_state_txt="open_state_desc",		
    }
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local sprite = CreateCCSprite(ResourcesManager.getActivitySceneImg(data.sceneId,data.isOpen and DataManager.getUserLevel() >= data.sceneLevel)) 
	    item["list_pic"]:setTexture(sprite:getTexture())
	end
    
    local function freshList(systemTimeNow)
        data = DataManager.getActivitySceneList(systemTimeNow) or {}
        for i=1,#data do
            if DataManager.getUserLevel() >= data[i].sceneLevel then
                if data[i].isOpen then
                    cclog("remainTime        "..data[i].remainTime)
                    if data[i].remainTime > 24 then 

                        if data[i].remainTime > 24*30 then 
                            --大于一个月即为永久开放
                            data[i]["open_state_desc"] = "活动永久开放" 
                        else
                            local hours= Utils.toint(data[i].remainTime%24)
                            local days = Utils.toint(data[i].remainTime/24)
                            data[i]["open_state_desc"] = "活动 "..days.." 天 "..hours.." 小时后关闭" 
                        end   
                    else
                      data[i]["open_state_desc"] = "活动 "..Utils.formatFloat(data[i].remainTime,1).." 小时后关闭"    
                    end
                else
                    if data[i].remainTime > 24 then 
                        local hours= Utils.toint(data[i].remainTime%24)
                        local days = Utils.toint(data[i].remainTime/24)
                        data[i]["open_state_desc"] = "活动 "..days.." 天 "..hours.." 小时后开放" 
                    else
                        data[i]["open_state_desc"] = "活动 "..Utils.formatFloat(data[i].remainTime,1).." 小时后开放"    
                    end
                end
            else
                data[i]["open_state_desc"] = "活动 "..data[i].sceneLevel.."级开放"
            end
        end
    
        table.sort(data,function(v1,v2)
            if v1.isOpen and not v2.isOpen then 
                return true
            elseif not v1.isOpen and v2.isOpen then
                return false
            else 
                return v1.sceneId > v2.sceneId
            end
        end)
        self.panel:InitListView(data,idx,OnItemShowCallback,Campaign_ItemCall)
    end
    
    --接受网络请求回调，刷新列表
    function CampaignActivityUIPanel_netResponseCallback(systemTimeNow)
        self:hideWaiting()
        if systemTimeNow then
            freshList(systemTimeNow)
        else
            Tips("获取服务器时间失败！")
        end
    end
	
    
    self.panel.campaign_btn_btn.item:registerScriptTapHandler(function() LayerManager.jump("CampaignActivityUIPanel","CampaignUIPanel") end)
    
    --发送网络请求，获取服务器系统时间
	self:showWaiting()
    NetReq.System_getTime()

	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step22)

    --帮助
    local help_btn =  WidgetHelper.createRaiders(6,55,140)
    self.panel.layer:addChild(help_btn,5)

    return self.panel
end

--退出
function CampaignActivityUIPanel:Release()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
end

--隐藏
function CampaignActivityUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function CampaignActivityUIPanel:Show()
	self.panel.layer:setVisible(true)
end


function CampaignActivityUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignActivityUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
