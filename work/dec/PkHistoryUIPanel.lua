--历史面板
--looming
--

PkHistoryUIPanel = {
panel=nil,
forcesId=1,
senceId=1,
}


function PkHistoryUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function PkHistoryUIPanel:Create(para)
    local p_name = "PkHistoryUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    local layer = self.panel.layer
    local tmpLayer = createTranslucentLayer()
    self.panel.layer:addChild(tmpLayer,-1)

    local gid = DataManager.getGroupRankId()

    local sprite = CreateCCSprite("pk/title_txt_"..gid..".png") 
    self.panel.group_title_txt:setTexture(sprite:getTexture())

    local function getAwardDateTime()

        local curTime = DataManager.getServerSystemTimeNow()

        function getHMS(time)
            local h = os.date("%H", time)
            local m = os.date("%M", time)
            local s=  os.date("%S", time)
            return 3600*h + m*60 + s
        end
       
        local curTimeHMS = getHMS(curTime/1000)
        local toTimeHMS = 21*3600 --21点
        local ftime =curTime/1000 
        --如果 现在的时段没到21点 那么就用昨天的日期
        if curTimeHMS - toTimeHMS < 0  then 
           ftime = ftime - 24*3600  --减去一天
        end
        
        return ftime
    end


    local awardTime = getAwardDateTime()
    
    self.panel.time_des:setString(os.date("%m",awardTime).."月"..os.date("%d",awardTime).."日".."争霸领取名单")

    
    function PkHistoryUIPanel_ItemCall(item,x,y)
         -- donothings
    end

                   --显示武将图标
    function showHeroIcon(systemHeroId)
        local heroBean = DataManager.getHeroBySystemHeroId(systemHeroId)
        local heroIcon = GetHeroHeadForHandbook(heroBean)
        heroIcon:setScale(0.77)
        return heroIcon
    end

    --显示装备图标
    function showEquimentIcon(systemEquimentId)
        local equimentBean = DataManager.getEquipmentBySystemEquipId(systemEquimentId)
        local equimentIcon = GetEquipmentHeadForHandbook(equimentBean)
        equimentIcon:setScale(0.77)
        return equimentIcon
    end
    
    --显示材料图标
    function showToolIcon(toolId)
        local toolBean = DataManager.getToolById(toolId)
        local toolIcon = GetToolHead(toolBean)
        toolIcon:setScale(0.77)
        return toolIcon
    end

    local idx = {
        item_list_user_nickname = "nickname",

    }
   
    local function OnItemShowCallback(scroll_view,item,data,i)
         local list = data.list 
         local icons = {}

         for i,v in ipairs(list) do
             if v.tt == 2 then 
                item.list_yb:setString('X'..v.cnt)
             elseif v.tt == 3001 then --武将
                table.insert(icons,showHeroIcon(v.tid))
             elseif v.tt == 2001 then --装备
                table.insert(icons,showEquimentIcon(v.tid))
             elseif v.tt == 1001 or v.tt== 5001 or vt == 4001  or tt == 6001 then --道具
                table.insert(icons,showToolIcon(v.tid))
             end
         end
         
        local posX = 42
        local posY = 50

        for i,v in ipairs(icons) do
            item.itemLayer:addChild(v)
            v:setPosition((i-1)*77+posX,posY)
        end
        
        if  i == 1  then   
            local group_nick = CreateCCSprite('pk/group_nick_'..gid..'.png')
            item.itemLayer:addChild(group_nick)
            group_nick:setPosition(259,120)
        end

        if data.groupRank<= 3 then
            item.list_rank_bg:setVisible(true)
            local sprite = CreateCCSprite("pk/"..i..".png") 
            item.list_rank_bg:setTexture(sprite:getTexture())
        elseif data.groupRank >=10 then
            item.list_rank_bg:setVisible(false)
        else 
            item.list_rank_bg:setVisible(true)
            local sprite = CreateCCSprite("pk/4.png") 
            item.list_rank_bg:setTexture(sprite:getTexture())
        end

         item.list_user_rank:setString(i..'')
        
    end 

    function PkHistoryUIPanel_showGroupAwardLogRq(rc,list)
        self:hideWaiting()

        if rc == 1000 then
            if list then 
                self.panel:InitListView(list,idx,OnItemShowCallback,PkHistoryUIPanel_ItemCall)
            else
            end
        else
            Tips("读取排行数据出错 rc="..(rc or -1))
        end
    end

    function PkHistoryUIPanel_Ontouch(e,x,y) cclog("PkHistoryUIPanel_Ontouch touch",e,x,y)
        return true
    end

    local function PkHistoryUIPanel_Callback_on_button_sure_clicked()
       BtnSoundEffect() 
       self:Hide() 
       self:Release() 
    end

   

    self.panel.sure_btn.item:registerScriptTapHandler(PkHistoryUIPanel_Callback_on_button_sure_clicked)
    self.panel.sure_btn:setHandlerPriority(-130)

    self.panel.button_close_btn.item:registerScriptTapHandler(PkHistoryUIPanel_Callback_on_button_sure_clicked)
    self.panel.button_close_btn:setHandlerPriority(-130)

    --显示等待界面
    self:showWaiting()
    --请求排行列表
    NetReq.Pk_showGroupAwardLog(gid)
	
    return self.panel
end

--退出
function PkHistoryUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function PkHistoryUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
   
end

--显示
function PkHistoryUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(PkHistoryUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
  
    
end


function PkHistoryUIPanel:showWaiting(msg)
    WaitingUIPanel_Show(msg)
end

function PkHistoryUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
