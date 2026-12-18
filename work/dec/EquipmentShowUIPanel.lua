--显示装备链接
--Terry
--

EquipmentShowUIPanel = {
panel=nil,
detail_txt = nil,
}

function EquipmentShowUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function EquipmentShowUIPanel:Create(heroBean)
	local p_name = "EquipmentShowUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	cclog(heroBean.userHeroId)
	local imgPath = string.format("res/hero/%d.png",101)
	local texture=CCTextureCache:sharedTextureCache():addImage(imgPath)
	self.panel.img_bg:setTexture(texture)
	
	local tmpCard = HeroCard:New()	--取卡牌
	tmpCard:Init(heroBean)
	tmpCard.card:setPosition(panel.img_bg:getPosition())
	self.panel.layer:addChild(tmpCard.card)
		
	--关闭按钮
	local function close_btnCallBack()
		self:Release()
	end
	self.panel.button_close_btn.item:registerScriptTapHandler(close_btnCallBack)
	
	local eqsDic = DataManager.getEquipmentDicById(heroBean.userHeroId) or {}
	function showEquipment(etype)
		local para = {}
		para.type = etype
		para.heroId = heroBean.userHeroId

		if eqsDic[etype] then
			local eqIcon =  GetEquipmentHead(eqsDic[etype])
			panel.layer:addChild(eqIcon)
			eqIcon:setPosition(panel["eq_icon_"..etype]:getPosition())
			eqIcon:setScale(0.77)
		end

		panel["eq_icon_"..etype.."_btn"].item:registerScriptTapHandler(function()
			UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"small_card_"..etype.."_btn") -- umeng 阵容武器 阵容防具 阵容马匹
			LayerManager.jump("HomePanel","ReplaceWeaponUIPanel", para)
		end)
	end
	
	showEquipment(1)
    showEquipment(2)
    showEquipment(3)
	--加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
	local function EquipmentShowUIPanel_Ontouch()
		return true
	end
    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(EquipmentShowUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end

--退出
function EquipmentShowUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EquipmentShowUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EquipmentShowUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end