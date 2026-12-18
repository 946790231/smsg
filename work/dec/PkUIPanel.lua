-- 组挑战页（分组区间挑战）
--looming
--
require("ShowBattleArrayUIPanel")

PkUIPanel = {
panel = nil,
tmpItemId = nil,
}

function PkUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function PkUIPanel:Create(para)
    local p_name = "PkUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    DataManager.setPkPage(1)
    local layer = self.panel.layer
    local panel = self.panel
    local rank = DataManager.getRank()

    local groupId = DataManager.getGroupRankId()
    --group_title_1
    -- 替换掉 上面的 
    local sprite = CreateCCSprite("pk/group_title_"..groupId..".png") 
    panel.group_title:setTexture(sprite:getTexture())
    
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
    local awardTimeStr = os.date("%m",awardTime).."月"..os.date("%d",awardTime).."日"
    local awardTimeStr2 = os.date("%Y",awardTime).."-"..os.date("%m",awardTime).."-"..os.date("%d",awardTime)
    
    --1、隐藏
    --2、请求
    local function jumpToRank()
      LayerManager.jump("PkUIPanel","RankUIPanel")
    end

    local function jumpToExchange()
      LayerManager.jump("RankUIPanel","ExchangeUIPanel") 
    end

    local function jumpPkTotal()
      LayerManager.jump("PkUIPanel","PkTotalRankUIPanel")
    end

    
    function ShowHerosInfo(item)
        local para = {}
        para.nickname = item.data.nickname
        para.playerId = item.data.playerId
        para.userLevel = item.data.level
        para.heroList = item.data.heroList

        local tmpShowBattleArrayUIPanel = ShowBattleArrayUIPanel:New()
        local tmppanel = tmpShowBattleArrayUIPanel:Create(para)
        tmpShowBattleArrayUIPanel:Show()
        layer:addChild(tmppanel.layer)  
    end


    function isSpriteClicked(sprit,x,y)
        local hx,hy = sprit:getPosition()
        hx = hx - 40 --x,y为相对于scroll_view的坐标，但sprit相对于屏幕
        local contentSize = sprit:getContentSize()
        return x > hx and x < hx + contentSize.width
    end

    
    function PkUIPanel_receiveAwardRq(msgObj)
       self:hideWaiting()
       if msgObj.rc == 2002 then 
          Tips('背包不足')
          return
       end

       if msgObj.rc == 1000 then 
          require("PkAwardUIPanel")
          local award = DataManager.getPKAward()
          local awardInfo = '成功领取【'..awardTimeStr2..'21:00】\n'..DataManager.getGroupName(groupId)..'组第'..award.grk..'名奖励:'
          local rf = PkAwardUIPanel:New()
          local panel = rf:Create({drop=msgObj.dt.dr,awardInfo=awardInfo})
          rf:Show()
          self.panel.layer:addChild(panel.layer)
       else 
          Tips("数据错误")
       end
    end

    --请求领取奖励
    function awardRequest()
        self:showWaiting()
        NetReq.Pk_receiveAward()
    end

       -- 次数回复请求
    function TimesRecover()
       self:showWaiting()
       NetReq.Pk_buyPkTimes()
    end
    
       -- 次数回复请求返回
    function PkUIPanel_Pk_buyPkTimesRq_Callback(rc)
      self:hideWaiting()
       if rc == 1000 then
        if self.tmpItemId then
          LayerManager.jump("PkUIPanel","ChangeBattleArrayPanel",{forcesId=self.tmpItemId,isPk=true})
        end
       elseif rc == 2001 then --元宝不足
        Tips("元宝不足")
       elseif rc == 2002 then
        Tips("还有挑战次数")
       end
    end

    
    function PkUIPanel_ItemCall(item,x,y)
          local hx,hy = item.icon_hero1:getPosition()
          local px,py = item.go_pk_btn:getPosition()
          --领取奖励处理
          local award = DataManager.getPKAward()

          if item.data.totalRank == rank and award.ie == 1 then
                --Tips('领取奖励')
                awardRequest()
             return 
          end

          if isSpriteClicked(item.icon_hero1,x,y) and item.icon_click then
            ShowHerosInfo(item)   
          elseif isSpriteClicked(item.go_pk_btn,x,y) and item.can_click_go_pk then
                  if DataManager.getPkTimeLimit() <=0 then
                      -- Tips("已达挑战上限，请明天再来！")
                      -- 购买挑战次数
                      local cost = DataManager.getBuyPkTimes()*5+10
                      self.tmpItemId = item.data.playerId
                      DialogPanel.ShowMsg("花费"..cost.."元宝，增加一次挑战次数，是否付费", 1, TimesRecover,"common/button_txt_sure.png",nil,"dialog/normal_title.png")
                      return
                  end
                  LayerManager.jump("PkUIPanel","ChangeBattleArrayPanel",{forcesId=item.data.playerId,isPk=true})
              elseif isSpriteClicked(item.icon_hero1,x,y) and not item.icon_click then
                  Tips("没有上阵武将！")
            return
          end

    end
   
    local function OnItemShowCallback(scroll_view,item,data,i)
        local heroList = data.heroList

        local j= 1
        local heroIcon
        if heroList[j] then
          heroIcon = GetHeroHead(heroList[j])
          item.icon_click = true
        else
          heroIcon = GetEmptyHeroHead()
          item.icon_click = false
        end
        item.itemLayer:addChild(heroIcon)
        heroIcon:setPosition(item.icon_hero1:getPosition())
        
        item.icon_hero1:setScale(57/heroIcon:getContentSize().width)
        
        scroll_view:reorderChild(heroIcon,125)
        item["hero_sprit"] = heroIcon
        
        --打败玩家后，获得的积分
        --item.list_score_add:setString("+"..(data.rankScore or 0))
        
        if data.vipLevel and data.vipLevel > 0 then 
          local vip_shine = WidgetHelper.createVipLevelForever(data.vipLevel)
          vip_shine:setPosition(item.vip_level:getPosition())
          item.itemLayer:addChild(vip_shine)      
          item.vip_shine = vip_shine      
        end
        item.list_user_level:setString("Lv."..data.level)
        item.can_click_go_pk = true
        if data.totalRank > rank then
          local sprite = CreateCCSprite("pk/pk_lowlevel_btn_normal.png") 
                --item.list_score_add:setString("+0")
          item.go_pk_btn:setTexture(sprite:getTexture())
        elseif data.totalRank == rank then
          
          local sprite = CreateCCSprite("pk/my_item_light.png") 
          --item.list_score_add:setString("+0") 
          item.listItem_bg:setTexture(sprite:getTexture())
          item.can_click_go_pk = false
          local award = DataManager.getPKAward()

          if award and award.ie == 1 then
              local sprite = CreateCCSprite("pk/btn_award_normal.png") 
                --item.list_score_add:setString("+0")
              item.go_pk_btn:setTexture(sprite:getTexture())
          else
              item.go_pk_btn:setVisible(false)
          end

        end

	 end
   


    local idx = {
        item_list_user_nickname = "nickname",
        item_list_total_rank = "totalRank",
        item_list_group_rank = "groupRank",
    }

	    --刷新列表
    function PkUIPanel_groupEnterPk(rc,playerList)
        self:hideWaiting()
        if rc == 2001 then
            Tips("主公，10级以后才能争霸天下！")
            return 
        end     
        

        if rc == 1000 then
            if playerList then 
            	--显示
               rank = DataManager.getRank()

               local groupRank = DataManager.getGroupRank()

             	 panel.my_group_rank:setVisible(true)
             	 panel.my_pk_limit:setVisible(true)
             	 panel.my_rank:setVisible(true)
    
		           panel.my_group_rank:setString(DataManager.getGroupRank() or '')
		           panel.my_pk_limit:setString(DataManager.getPkTimeLimit() or "")
               panel.my_rank:setString(DataManager.getRank()>DataManager.getRankMax() and DataManager.getRankMax().."+" or DataManager.getRank())
               
               local content = ''
               local award = DataManager.getPKAward()
               
               if award.ie == 2 then
                  content='【'..awardTimeStr..'】您已领取'..DataManager.getGroupName(award.gid)..'组第'..award.grk..'名奖励'
               elseif groupRank <= 10 and award.ie == 1 then
                  content='您现在可领取'..DataManager.getGroupName(award.gid)..'组第'..groupRank..'名奖励'
               else
                  content='进入小组前十可获得相应排名奖励'
               end

		           panel.score_get_detail:setString(content)

               self.panel:InitListView(playerList,idx,OnItemShowCallback,PkUIPanel_ItemCall)
    			 else
              Tips("读取排行数据出错")
    			 end
      
       else
          Tips("读取排行数据出错 rc="..(rc or -1))
       end
    end

    --3、显示列表     
    panel.button_switch_btn.item:registerScriptTapHandler(jumpPkTotal)
    panel.button_rank_btn.item:registerScriptTapHandler(jumpToRank)
    panel.button_go_to_exchange_btn.item:registerScriptTapHandler(jumpToExchange)

	
  --显示等待界面
    self:showWaiting()
    NetReq.Pk_groupEnterPk()
    
    return panel
end

--退出
function PkUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function PkUIPanel:Hide()
	if self.panel then
		cclog("PkUIPanel Hide")
		self.panel.layer:setVisible(false)		
	end	
end

--显示
function PkUIPanel:Show()
	if self.panel then
		cclog("PkUIPanel Show")
		self.panel.layer:setVisible(true)
	end
end

function PkUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function PkUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end