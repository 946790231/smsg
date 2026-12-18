local winSize = DirectorGetWinSize()

--ui结构化界面
FightEffectLayer = {

}

function FightEffectLayer:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function FightEffectLayer:Create(para)
    local panel = Panel:New()
    local fightLogic = para.fightLogic
    
    --武将及特效所在层
    local effect_layer = CCLayer:create()
	self.panel = panel
    panel.layer = effect_layer
    
    --卡片框所在层
    local card_frame_layer = CCLayer:create()
    panel.card_frame_layer = card_frame_layer
    local camera = card_frame_layer:getCamera()
    local t = 1.5
    camera:setEyeXYZ(0,-50*t,100*t)

--阵位
--     D4      D5      D6
--     D1      D2      D3 
--
--     A1      A2      A3
--     A4      A5      A6  
--不行位置上的武将形象显示的层叠层次
    local POS_ORDER_DIC = {
        d4=2,d5=2,d6=2,
        d1=3,d2=3,d3=3,
        a1=4,a2=4,a3=4,
        a4=5,a5=5,a6=5,
    }
    
    
    --显示对阵双方
    for k,v in pairs(fightLogic.atk_cards_list) do
        v.hero.order = POS_ORDER_DIC[v.pos]
        card_frame_layer:addChild(v.card_shadow)
        card_frame_layer:addChild(v.card)
        local s = FightConfig.get_scale_of_card_in_perspective_scene(k)
        v.card:setScaleY(s)
        v.card_shadow:setScaleY(s)
        effect_layer:addChild(v.hero,v.hero.order)--显示武将
        effect_layer:addChild(v.buff_frame,128)--显示buff框
        
        --将武将人物，恢复原始层叠次序
        function v.hero.reorderToOriginal()
            effect_layer:reorderChild(v.hero,v.hero.order)
        end
        --将武将人物，修改为最顶层
        function v.hero.reorderToTop()
            effect_layer:reorderChild(v.hero,129)
        end
    end
    
    for k,v in pairs(fightLogic.def_cards_list) do
        v.hero.order = POS_ORDER_DIC[v.pos]
        card_frame_layer:addChild(v.card_shadow)
        card_frame_layer:addChild(v.card)
        effect_layer:addChild(v.hero,v.hero.order)
        effect_layer:addChild(v.buff_frame,128)--显示buff框
        
        function v.hero.reorderToOriginal()
            effect_layer:reorderChild(v.hero,v.hero.order)
        end
        function v.hero.reorderToTop()
            effect_layer:reorderChild(v.hero,129)
        end
    end
    
    return panel
end


--退出
function FightEffectLayer:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function FightEffectLayer:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function FightEffectLayer:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
