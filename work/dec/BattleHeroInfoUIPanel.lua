--武将信息页逻辑
--looming
--
require("HeroInfoHelper")

BattleHeroInfoUIPanel = {
panel = nil,
}

local heroBean		--要显示的武将信息
local txt_opacity = 0	--渐变透明度

function BattleHeroInfoUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--创建
function BattleHeroInfoUIPanel:Create(para)
	local p_name = "BattleHeroInfoUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	
	--丰富herobean中的属性，添加技能名称及描述
	heroBean = HeroInfoHelper.buildHeroBeanForHandbook(para)
    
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
	panel.exp_value:setString(heroBean.exp_info or 0)
    panel.level_info_value:setString(heroBean.level_info or 0)
	
	if heroBean.level==150 then
		panel.exp_value:setString("MAX")
	end
	
	
	local nextLevelExp --= DataManager.getExpByHeroLevel(heroBean.level+1)
	
	if heroBean.level+1>heroBean.maxLevel then
	   nextLevelExp=DataManager.getExpByHeroLevel(heroBean.level)
	else
	   nextLevelExp=DataManager.getExpByHeroLevel(heroBean.level+1)
	end
	
    local curLevelExp = DataManager.getExpByHeroLevel(heroBean.level)
    local percentage_from = (heroBean.exp-curLevelExp)*100 / (nextLevelExp - curLevelExp)
	panel.exp_bar_frontground:setPercentage(percentage_from)
	
	
	--装备显示
	local eqsDic = DataManager.getEquipmentDicById(heroBean.userHeroId) or {}
	local function showEquipment(etype)
		local isDress = false
		if eqsDic[etype] then
			isDress = true
			local eqIcon =  GetEquipmentHead(eqsDic[etype])
			panel.layer:addChild(eqIcon)
			eqIcon:setPosition(panel["eq_icon_"..etype]:getPosition())
			eqIcon:setScale(0.85)
		end
		
		local para = {}
		para.type = etype
		para.heroId = heroBean.userHeroId
		para.isDress = isDress		
		panel["eq_icon_"..etype.."_btn"].item:registerScriptTapHandler(function()
			if isDress then
				require("EquipmentInfoUIPanel")
				local tmpEquipmentInfo = EquipmentInfoUIPanel:New()
				local tmppanel = tmpEquipmentInfo:Create(eqsDic[etype].userEquipID,true,true,nil,true,nil,heroBean.userHeroId)
				
				tmpEquipmentInfo:Show()
				self.panel.layer:addChild(tmppanel.layer)			
			else
				UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"small_card_"..etype.."_btn") -- umeng 阵容武器 阵容防具 阵容马匹
				LayerManager.jump("HomePanel","ReplaceWeaponUIPanel", para)
			end
		end)
		if heroBean.ExclusivePackageID and heroBean.ExclusivePackageID ~= 0 then
			--添加动画展示
			local sprite,action =  ActionHelper.createFrameAnim("equEffect")
			sprite:runAction(action)
			sprite:setPosition(ccp(240,400))
			panel.layer:addChild(sprite)
			sprite:setPosition(panel["eq_icon_"..etype]:getPosition())
		end
	end
	
	showEquipment(1)
    showEquipment(2)
    showEquipment(3)
	
	
    
   
	
	--武将下阵接口网络回调
	function BattleHeroInfoUIPanel_upgradeCallBack(rc)	
		self:hideWaiting()
		if rc == 1000 then
			Tips("武将下阵成功")
		elseif rc == 2001 then 
			Tips("上阵人数满啦！")
		elseif rc == 2002 then
			Tips("最后一个武将不能下阵")
		elseif rc == 2003 then 
			Tips("主公，无法上阵相同武将噢！")
		else
			Tips("更换武将失败")
		
		end
		self:Hide() self:Release()
		LayerManager.jump("HomePanel","HomePanel")
	end 
	
	function BattleHeroInfoUIPanel_outArray()
		self:showWaiting()
		NetReq.ChangeFightHeros(heroBean.userHeroId, 0)	
	end
	
	
	--绑定关闭按钮事件
    panel.button_close_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() HomePanel_isShowSelectedPos=false BtnSoundEffect() end)
	
	--绑定下阵按钮事件
    panel.button_out_btn.item:registerScriptTapHandler(function() BattleHeroInfoUIPanel_outArray() BtnSoundEffect() HomePanel_isShowSelectedPos=false end)
	
	--绑定更换按钮事件
    panel.button_replace_btn.item:registerScriptTapHandler(function() 
	local para = {}
	para.heroBean=heroBean
	LayerManager.jump("HomePanel","ReplaceHeroUIPanel",para)
	BtnSoundEffect() 
	end)
	
	
	panel.pic_bg_btn.item:registerScriptTapHandler(function() 
		-- self:Release()
		local tmpHeroInfo = HeroInfoPanel3:New()
        local para = {}
        para.heroBean = heroBean
		para.onlyShowCloseButton=true
		local tmppanel = tmpHeroInfo:Create(para)
		
		tmpHeroInfo:Show()
		
		
		LayerManager.getMainScene():addChild(tmppanel.layer)
	end)

    --加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
	panel.layer:setTouchEnabled(true)
    return panel
end



--退出按钮（退到阵容）

--退出
function BattleHeroInfoUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(false)
		self.panel = nil
		self = nil
	end
end

--隐藏
function BattleHeroInfoUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function BattleHeroInfoUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function BattleHeroInfoUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function BattleHeroInfoUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
