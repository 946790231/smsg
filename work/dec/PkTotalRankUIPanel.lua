--全部挑战页
--looming
--
PkTotalRankUIPanel = {
panel = nil,
tmpItemId = nil,
}

function PkTotalRankUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function PkTotalRankUIPanel:Create(para)
    local p_name = "PkTotalRankUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    DataManager.setPkPage(2)
    local layer = self.panel.layer
    local panel = self.panel
    local rank = DataManager.getRank()

    local function jumpToRank()
       LayerManager.jump("PkUIPanel","RankUIPanel")
    end

    local function jumpToExchange()
       LayerManager.jump("RankUIPanel","ExchangeUIPanel") 
    end

    local function jumpPkTotal()
      LayerManager.jump("PkTotalRankUIPanel","PkUIPanel")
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

    
    function PkTotalRankUIPanel_ItemCall(item,x,y)
        local hx,hy = item.icon_hero1:getPosition()
              local px,py = item.go_pk_btn:getPosition()

          if isSpriteClicked(item.icon_hero1,x,y) and item.icon_click then
            ShowHerosInfo(item)   
          elseif isSpriteClicked(item.go_pk_btn,x,y) and item.can_click_go_pk then
                  -- if DataManager.getPkTimeLimit() <=0 then
                  --     Tips("已达挑战上限，请明天再来！")
                  --     return
                  -- end

                  if DataManager.getPkTimeLimit() <=0 then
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
        item.list_user_score:setString('+'..DataManager.getRankSocre(data.totalRank))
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
          item.go_pk_btn:setVisible(false)
          --item.list_score_add:setString("+0")
          local sprite = CreateCCSprite("pk/my_item_light.png") 
          --item.list_score_add:setString("+0") 
          item.listItem_bg:setTexture(sprite:getTexture())
          item.can_click_go_pk = false
        end
	  end


    local idx = {
        item_list_user_nickname = "nickname",
        item_list_total_rank = "totalRank",
    }

	    --刷新列表
    function PkTotalRankUIPanel_enterPkRq(rc,playerList)
        self:hideWaiting()

        if rc == 2001 then
            Tips("主公，10级以后才能争霸天下！")
            return 
        end     

        if rc == 1000 then
            if playerList then 
              panel.my_group_rank:setVisible(true)
              panel.my_pk_limit:setVisible(true)
              panel.my_rank:setVisible(true)
      
              panel.my_group_rank:setString(DataManager.getScore() or "")
              panel.my_pk_limit:setString(DataManager.getPkTimeLimit() or "")
              panel.score_get_detail:setString("保留在当前排名10分钟获得积分"..DataManager.getRankSocre(DataManager.getRank()))
            
              panel.my_rank:setString(DataManager.getRank())

              self.panel:InitListView(playerList,idx,OnItemShowCallback,PkTotalRankUIPanel_ItemCall)
    			 else
              Tips("读取排行数据出错")
    			 end

        else
            Tips("读取排行数据出错 rc="..(rc or -1))
        end
    end
    
    panel.button_switch_btn.item:registerScriptTapHandler(jumpPkTotal)
    panel.button_rank_btn.item:registerScriptTapHandler(jumpToRank)
    panel.button_go_to_exchange_btn.item:registerScriptTapHandler(jumpToExchange)


  --显示等待界面
    self:showWaiting()
    NetReq.Pk_enterPk()
    
    return panel
end

--退出
function PkTotalRankUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function PkTotalRankUIPanel:Hide()
	if self.panel then
		cclog("PkTotalRankUIPanel Hide")
		self.panel.layer:setVisible(false)		
	end	
end

--显示
function PkTotalRankUIPanel:Show()
	if self.panel then
		cclog("PkTotalRankUIPanel Show")
		self.panel.layer:setVisible(true)
	end
end

function PkTotalRankUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function PkTotalRankUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end