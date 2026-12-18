--武将信息页逻辑
--looming
--
require("HeroInfoHelper")
require("HeroSkillInfoPanel")

HeroInfoPanel3 = {
panel = nil,
}

local heroBean		--要显示的武将信息
local txt_opacity = 0	--渐变透明度

function HeroInfoPanel3:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--创建
function HeroInfoPanel3:Create(para)

	local p_name = "HeroInfoUI3"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	panel.button_zhaomu:setVisible(false)
	panel.button_zhaomu_btn:setVisible(false)
	
	--丰富herobean中的属性，添加技能名称及描述
	heroBean = HeroInfoHelper.buildHeroBeanForHandbook(para.heroBean)
    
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
	-- panel.exp_value:setString(heroBean.exp_info or 0)
    panel.level_info_value:setString(heroBean.level_info or 0)
	
	panel.txt_detail:setString(heroBean.heroDesc or "")
	
	
	--显示技能信息
	local data={}
	data.bg=panel.hero_att_bg
	data.skillList=HeroInfoHelper.buildSkillDataList(heroBean)
	local info=HeroSkillInfoPanel.Create(data)
	panel.layer:addChild(info)
	
    -- local skillList = HeroInfoHelper.buildSkillDataList(heroBean)
	-- panel:InitListView(skillList,{item_txt_source_title="skillInfo"},nil,nil,0)
	-- local items = panel.scroll_view.listview_items
    -- for i=1,#skillList do 
        -- if skillList[i].isTitle then
			-- items[i].txt_source_title:setFontSize(16)
        -- else
			-- items[i].txt_source_title:setColor(ccc3(92,54,33))
		-- end
    -- end
	
	if para.onlyShowCloseButton and para.onlyShowCloseButton==true then
		panel.button_zhaomu:setVisible(false)
		panel.button_zhaomu_btn:setVisible(false)
		panel.button_up:setVisible(false)
		panel.button_up_btn:setVisible(false)
		panel.button_upgrade:setVisible(false)
		panel.button_upgrade_btn:setVisible(false)
		panel.button_extends_btn:setVisible(false)
		panel.button_extends:setVisible(false)
	end
	
	if para.showZhaomu and para.showZhaomu==true then
		panel.button_zhaomu:setVisible(true)
		panel.button_zhaomu_btn:setVisible(true)
		panel.button_up:setVisible(false)
		panel.button_up_btn:setVisible(false)
		panel.button_upgrade:setVisible(false)
		panel.button_upgrade_btn:setVisible(false)
		panel.button_extends_btn:setVisible(false)
		panel.button_extends:setVisible(false)
		--是否有有足够的碎片
		local need_num =self:GetNeedToolNum(heroBean.systemHeroId)
		local num = DataManager.getCusToolNum()
		if need_num> num then 
			self.panel.button_zhaomu_btn:setTouchEnabled(false)
			self.panel.button_zhaomu_btn.item:setEnabled(false)
       
		else
			self.panel.button_zhaomu_btn:setTouchEnabled(true)
			self.panel.button_zhaomu_btn.item:setEnabled(true)
		end 
	end
	
	if heroBean.level>=heroBean.maxLevel then
		panel.button_up_btn.item:setEnabled(false)
	else
		panel.button_upgrade_btn.item:setEnabled(false)
	end
	
	if ( heroBean.heroStar <= 4 and heroBean.level >= 100) or heroBean.color >= 5 or heroBean.heroStar==1 then
		-- panel.button_upgrade_btn:setEnabled(false)
		panel.button_upgrade_btn.item:setEnabled(false)
		-- hero_upgrade = false
	end
	-- 判断是否可以转承
	local user_info = DataManager.getUserInfo()
	if heroBean.heroStar <=2 or heroBean.level >= user_info.level or heroBean.color >= 7 or heroBean.maxLevel == heroBean.level then
		panel.button_extends_btn.item:setEnabled(false)
	end	

	local function ChangeCenter(targetPanelName)        
        if targetPanelName == "SelectMergeHeroPanel" and DataManager.getUserInfo().level < Config.upgrade_min_level then
            Tips(Config.upgrade_min_level.."级后才能参与进阶")
            return
        end

        if "HeroExtendsUIPanel" == targetPanelName then
        	para = {from="HeroUIPanel"}
			para.userHeroId=heroBean.userHeroId
			LayerManager.jump("HeroUIPanel",targetPanelName,para)
		else
		    LayerManager.jump("HeroUIPanel",targetPanelName,{userHeroId=heroBean.userHeroId})	
    	end

        
    end
	
	
	--绑定关闭按钮事件
    panel.button_close_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
	
	--绑定升级按钮事件
    panel.button_up_btn.item:registerScriptTapHandler(function()  ChangeCenter("SelectEngulfHeroPanel") BtnSoundEffect() end)
	
	--绑定进阶按钮事件
    panel.button_upgrade_btn.item:registerScriptTapHandler(function() ChangeCenter("SelectMergeHeroPanel") BtnSoundEffect() end)

    --绑定转承按钮事件
	panel.button_extends_btn.item:registerScriptTapHandler(function() ChangeCenter("HeroExtendsUIPanel") BtnSoundEffect() end)
	
	
	--对话框回调
	local function ShowHeroCallBack(buttonOrder)
        -- cclog("对话框回调:"..buttonOrder)
    	if buttonOrder==1 then --确定
			
			self:showWaiting()
			IndentureUIPanel_ExchangeHero()
			-- self:HideHeroExchangeList()
			-- NetReq.Activity_refreshHeroList()
			self:Release()
        end
    end
    
    --二次确认框
    local function ShowHeroDialog()
		local needNum = self:GetNeedToolNum(heroBean.systemHeroId)
    	DialogPanel.ShowMsg("您确定要用"..needNum.."碎片来兑换"..heroBean.heroName.."武将吗？", 1, ShowHeroCallBack,nil,nil,"dialog/dialog_GoldUpdate_Label.png")
    end
	
	--绑定招募按钮事件
	panel.button_zhaomu_btn.item:registerScriptTapHandler(function()  ShowHeroDialog() BtnSoundEffect() end)
	
    --加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
	panel.layer:setTouchEnabled(true)
    return panel
end


function HeroInfoPanel3:GetNeedToolNum(systemHeroId)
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
function HeroInfoPanel3:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(false)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroInfoPanel3:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function HeroInfoPanel3:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function HeroInfoPanel3:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function HeroInfoPanel3:hideWaiting()
    WaitingUIPanel_Hide()
end
