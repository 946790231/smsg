--武将信息页逻辑
--looming
--
require("HeroInfoHelper")
require("HeroSkillInfoPanel")

RankHeroInfoUIPanel = {
panel = nil,
}

local heroBean		--要显示的武将信息
local txt_opacity = 0	--渐变透明度

function RankHeroInfoUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--创建
function RankHeroInfoUIPanel:Create(para)
	local p_name = "RankHeroInfoUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

    heroBean = para.heroBean
    cclog("shid   "..heroBean.systemHeroId)
    --武将卡牌	
	local tmpCard = HeroCard:New()	--取卡牌
	tmpCard:Init(heroBean)
	tmpCard.card:setPosition(panel.pic_bg:getPosition())
	panel.layer:addChild(tmpCard.card)
    panel.pic_bg:setOpacity(0)

	--设置文字信息
	panel.blood_value:setString(heroBean.life or 0)
	panel.atk_value:setString(heroBean.physicalAttack or 0)
	panel.def_value:setString(heroBean.physicalDefense or 0)
    panel.level_info_value:setString(heroBean.level or 0)
	panel.tx_detail:setString(heroBean.heroDesc or "")
	panel.txt_skill:setString(heroBean.skill or "")
	panel.txt_plan:setString(heroBean.plan or "")
	
	-- --显示技能信息
	-- local data={}
	-- data.bg=panel.hero_att_bg
	-- data.skillList=HeroInfoHelper.buildSkillDataList(heroBean)
	-- local info=HeroSkillInfoPanel.Create(data)
	-- panel.layer:addChild(info)
	
 --    local skillList = HeroInfoHelper.buildSkillDataList(heroBean)
	-- panel:InitListView(skillList,{item_txt_source_title="skillInfo"},nil,nil,0)
	-- local items = panel.scroll_view.listview_items
 --    for i=1,#skillList do 
 --        if skillList[i].isTitle then
	-- 		items[i].txt_source_title:setFontSize(16)
 --        else
	-- 		items[i].txt_source_title:setColor(ccc3(92,54,33))
	-- 	end
 --    end
	
	--绑定关闭按钮事件
    panel.button_close_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
	
    --加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
	panel.layer:setTouchEnabled(true)
    return panel
end

function RankHeroInfoUIPanel:GetNeedToolNum(systemHeroId)
   local heroExchangeList = DataManager.getHeroExchangeList()

   for i=1,#heroExchangeList do
      if heroExchangeList[i].systemHeroId == systemHeroId then

      return heroExchangeList[i].toolNum
      end
   end
   return 0
end


--退出按钮（退到阵容）

--退出
function RankHeroInfoUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(false)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RankHeroInfoUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RankHeroInfoUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function RankHeroInfoUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function RankHeroInfoUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
