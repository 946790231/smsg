--分组展示页
--looming
--
require("ShowBattleArrayUIPanel")
require("CardManager")

RankUIPanel = {
panel = nil,
waitingUIPanle,
}

function RankUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function RankUIPanel:Create(para)
    local p_name = "RankUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer
    local panel = self.panel

    local idx = {
        item_list_user_nickname = "nickname",
    }
    
    
    function RankUIPanel_ItemCall(item,x,y)
    	if item.isMyGroup then 
    		LayerManager.jump("RankUIPanel","GroupRankUIPanel",{gid=DataManager.getGroupRankId()})
    	end
    end
   
   	local function OnItemShowCallback(scroll_view,item,data,i)
	    local groupId = data.groupId
  
        local sprite = CreateCCSprite("pk/group_"..groupId..".png") 
		item.group:setTexture(sprite:getTexture())

        sprite = CreateCCSprite("pk/group_nick_"..groupId..".png") 
		item.group_nick:setTexture(sprite:getTexture())

        local myGrouId = DataManager.getGroupRankId()
        
        if myGrouId == groupId then  --是自己所在的组
            sprite = CreateCCSprite("pk/list_item_bg_light.png") 
		    item.list_item_label:setTexture(sprite:getTexture())
		    item.isMyGroup = true
        else
            item.isMyGroup = false
        end
	end	
    
    --刷新列表
    function RankUIPanel_showGroupRq(rc,playerList)
        self:hideWaiting()
        if rc == 1000 then
            if playerList then 
            	--显示
		        panel.my_group_rank:setVisible(true)
                panel.my_pk_limit:setVisible(true)
                panel.my_rank:setVisible(true)
          
                panel.my_group_rank:setString(DataManager.getGroupRank() or '')
                panel.my_pk_limit:setString(DataManager.getPkTimeLimit() or "")
              
                panel.my_rank:setString(DataManager.getRank())

                self.panel:InitListView(playerList,idx,OnItemShowCallback,RankUIPanel_ItemCall)
			else
                Tips("读取排行数据出错")
			end
        else
            Tips("读取排行数据出错 rc="..(rc or -1))
        end
    end


    self.panel.button_go_to_pk_btn.item:registerScriptTapHandler(function() LayerManager.jump("RankUIPanel","PkUIPanel") end)
    panel.button_go_to_exchange_btn.item:registerScriptTapHandler(function() LayerManager.jump("RankUIPanel","ExchangeUIPanel") end)
    panel.button_go_to_total_btn.item:registerScriptTapHandler(function() LayerManager.jump("RankUIPanel","TotalRankUIPanel") end)


    --显示等待界面
    self:showWaiting()
    --请求排行列表
    NetReq.Pk_showGroup()

    return self.panel
end



--退出
function RankUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RankUIPanel:Hide()
	if self.panel then
		cclog("RankUIPanel Hide")
		self.panel.layer:setVisible(false)		
	end	
end

--显示
function RankUIPanel:Show()
	if self.panel then
		cclog("RankUIPanel Show")
		self.panel.layer:setVisible(true)
	end
end

function RankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function RankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end