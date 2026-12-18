--国战
--zhc
--
require("TheCountryWarUnit")
WarReslutUIPanel = {
panel=nil,
data = nil,
}

function WarReslutUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function WarReslutUIPanel:Create(para)
	local p_name = "WarReslutUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

   	local fightResult = para.fightResult
    self.data = StaticDataManager.getSystemWarCity()


    --设置界面显示内容
    function WarReslutUIPanel_setString(value)
    	self.panel.dialog_msg_txt:setString(value)
    end

    --设置减少cd
    function WarReslutUIPanel_setTime(value)
      if value == 0 then
         self.panel.win_num:setVisible(false)
         self.panel.bg_4:setVisible(false)
      else
         self.panel.win_num:setVisible(true)
         self.panel.bg_4:setVisible(true)
      end
    	self.panel.win_num:setString(value)
    end


    --设置title
    function setTitle(str)
      local c
      if str == "win" then
        c= CreateCCSprite("9.3.FightResult/title_fight_succ.png")  
      else
        c= CreateCCSprite("9.3.FightResult/title_fight_failed.png")
      end
      self.panel.fight_title:setTexture(c:getTexture())
    end

    local aCountryName = self:getCountryName(fightResult.acid) --进攻方国家名
    local dCountryName = self:getCountryName(fightResult.dcid) --防守方国家名
    local aUserName = fightResult.aun
    local dUserName = fightResult.dun
    local cityName = self:getCityName(fightResult.dpo)
    if fightResult.isc == 1 then --进攻方是当前玩家
   		if fightResult.result == 1 then --进攻方赢
        if fightResult.occ == 1 then
     			 WarReslutUIPanel_setString("恭喜你打败了"..dCountryName.."玩家"..dUserName.."，并且成功占领"..cityName.."!")
           WarReslutUIPanel_setTime(0)
        else
           WarReslutUIPanel_setString("恭喜你打败了"..dCountryName.."玩家"..dUserName.."!")
           WarReslutUIPanel_setTime(60)
        end
        setTitle("win")
      else
         WarReslutUIPanel_setString("你挑战"..dCountryName.."玩家"..dUserName.."失败了，请继续加油!")
         WarReslutUIPanel_setTime(30)
         setTitle("fail")
      end
   	else
       if fightResult.result == 1 then
          if fightResult.occ == 1 then
               WarReslutUIPanel_setString(aCountryName.."玩家"..aUserName.."攻打"..cityName.."，你丢失城池！")
          else
              WarReslutUIPanel_setString(aCountryName.."玩家"..aUserName.."攻打"..cityName.."，你失败了！")
          end
          setTitle("fail")
       else
          WarReslutUIPanel_setString(aCountryName.."玩家"..aUserName.."攻打"..cityName.."，你成功守住城池！")
          setTitle("win")
       end
       WarReslutUIPanel_setTime(0)
   	end 

	--退出
	local function exit_btnCallBakc()
     --战斗到国战界面需要特殊处理国战是否结束
     local act = DataManager.getBattleStartBOLisInfoByID(1)
     if act and act.isEnd == 1 then
        MarqueeWar.Close()
        Tips("国战已结束！")
        LayerManager.jump("HomePanel","HomePanel")
        return
     end
		 LayerManager.back("FightPanel","TheCountryWarFightUIPanel",{needCallEnter=false})
	end
	self.panel.exit_btn.item:registerScriptTapHandler(exit_btnCallBakc)
	self.panel.sure_btn.item:registerScriptTapHandler(exit_btnCallBakc)
	
	local function WarReslutUIPanel_Ontouch()
		return true
	end
	    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(WarReslutUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--获取国家名字
function WarReslutUIPanel:getCountryName(country)
  if country == TheCountryWarUnit_Qunxiong_ID then return "群雄"
  elseif country == TheCountryWarUnit_Weiguo_ID then return "魏国"
  elseif country == TheCountryWarUnit_Shuguo_ID then return "蜀国"
  elseif country == TheCountryWarUnit_Wuguo_ID then return "吴国"
  else
    return ""
  end
end

--获取城池名字
function WarReslutUIPanel:getCityName(cityID)
   for i,v in ipairs(self.data) do
      if tostring(self.data[i].cityId) == tostring(cityID) then
        return self.data[i].cityName
      end
   end
   return ""
end

--退出
function WarReslutUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function WarReslutUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function WarReslutUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end