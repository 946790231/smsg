--武将信息页逻辑
--looming
--
require("HeroInfoHelper")

RecruitHeroUIPanel = {
panel = nil,
from,
}

local heroBean		--要显示的武将信息
local txt_opacity = 0	--渐变透明度

function RecruitHeroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function RecruitHeroUIPanel:Create(pHeroBean)
	local p_name = "RecruitHeroUI"
    local panel = Panel:New()
    self.panel = panel
    self.panel:InitPanel(p_name)
	local tmpCard
	
	local opacity = 0	--动画透明度
	local dispos = ccp(0,0)
	local tmpSkillNum=0 --天赋技能数量
	
	--卡牌移动的位置
	local x,y = self.panel.pic_bg:getPosition()--移动的位置

	--透明层
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
	--播放动画
	local function PlayCartoon()	
        local tx,ty = tmpCard.card:getPosition()--移动的位置
        local stepX = (x-240)/5
        local stepY = (y-400)/5
        if tx + stepX < x then
            stepX = x - tx
        end
        if ty + stepY > y then
            stepY = y - ty
        end
        
		local  move = CCMoveBy:create(0.1, ccp(stepX,stepY))	--移动逻辑
        
        cclog("x"..tx.."   y"..ty)
		
		--整个层透明渐变
		for i=1,#self.panel.sprite do
			self.panel.sprite[i]:setOpacity(opacity)
			if opacity > 128 then
				tmpLayer:setOpacity(128)
			else
				tmpLayer:setOpacity(opacity)
			end
		end
        
		
		--卡牌透明渐变
		tmpCard.card:setOpacity(255)
		opacity = opacity >255 and 255 or opacity + 128/5
		
		--渐变结束
		if opacity >= 255 then
			self.panel.button_txt_close_btn:setVisible(true)
			-- self.panel.button_txt_close:setVisible(true)
			
			--self.panel.scroll_view:setVisible(true)	
            
            tmpCard.card:setPosition(x,y)
            return nil		
		end
		
		--动画回调
		ActionCallback(tmpCard.card,move,{
			time = 0.1,
			onComplete=function()
				cclog("123")
				PlayCartoon()
			end
		})
	end
	
	--卡牌渐变动画及粒子动画
	local function PlayMoveCartoon()	
		local  move = CCMoveBy:create(0.1, ccp(0, 0));
		tmpCard.card:setOpacity(txt_opacity)
		self.cartoonLayer:setOpacity(255-txt_opacity)
		txt_opacity = txt_opacity >255 and 255 or txt_opacity+20
		
		if txt_opacity >= 255 then	
			tmpCard.card:setOpacity(txt_opacity)
			self.cartoonLayer:setOpacity(0)
			PlayCartoon()
			return nil
		end
		
		ActionCallback(tmpCard.card,move,{
			time = 0.1,
			onComplete=function()
				cclog("123")
				PlayMoveCartoon()
			end
		})
	end
	

	
	heroBean = pHeroBean
	
	tmpCard = HeroCard:New()
    cclogtab(heroBean)
	tmpCard:Init(heroBean)
	tmpCard.card:setPosition(self.panel.pic_bg:getPosition())
    tmpCard.card:setAnchorPoint(ccp(0.5,0.5))
	table.insert(self.panel.sprite,tmpCard.card)
	self.panel.layer:addChild(tmpCard.card)

	
	self.panel.txt_detail:setString(heroBean.heroDesc)
	cclog(Json.Encode(heroBean))

	if heroBean.life then 
       self.panel.blood_value:setString(heroBean.life)
	end
	if heroBean.level_info then 
       self.panel.level_info_value:setString(heroBean.level_info)
	end 
	
	if heroBean.physicalAttack then 
       self.panel.atk_value:setString(heroBean.physicalAttack)
	end 

	if heroBean.physicalDefense then 
       self.panel.def_value:setString(heroBean.physicalDefense)
	end 
	
	panel.txt_detail:setString(heroBean.heroDesc or "")
	
	
	--显示技能信息
	local data={}
	data.bg=panel.hero_att_bg
	data.skillList=HeroInfoHelper.buildSkillDataList(heroBean)
	local info=HeroSkillInfoPanel.Create(data)
	panel.layer:addChild(info)
    
 --    --显示技能信息
 --    local skillList = HeroInfoHelper.buildSkillDataList(heroBean) or {}
	-- panel:InitListView(skillList,{item_txt_source_title="skillInfo"})
	-- local items = panel.scroll_view.listview_items
 --    for i=1,#skillList do 
 --        if skillList[i].isTitle then
	-- 		items[i].txt_source_title:setFontSize(16)
 --        else
	-- 		items[i].txt_source_title:setColor(ccc3(92,54,33))
	-- 	end
 --     end
	

	self.panel.button_txt_close_btn:setVisible(false)
	-- self.panel.button_txt_close:setVisible(false)   
	self.panel.button_txt_close_btn.item:registerScriptTapHandler(function() self:Release() end)
    

	
	--播放动画
	for i=1,#self.panel.sprite do
		self.panel.sprite[i]:setOpacity(0)
		tmpLayer:setOpacity(0)
	end

	--self.panel.scroll_view:setVisible(false)
	tmpCard.card:setPosition(240,400)
	
	local tmpLayer1  = CCLayerColor:create(ccc4(255,255,255,255))
	tmpLayer1:setAnchorPoint(ccp(0.5,0.5))
	tmpLayer1:setContentSize(CCSizeMake(210,244))	
	local x,y = tmpCard.card:getPosition()
	tmpLayer1:setPosition(ccp(x-105,y-122))
	self.panel.layer:addChild(tmpLayer1)
	self.cartoonLayer = tmpLayer1
	opacity = 0
	txt_opacity = 0
	tmpCard.card:setOpacity(0)
	self.cartoonLayer:setOpacity(255)
	PlayMoveCartoon()	
	local plist = 'particle/jgsj.plist'
	local pt_sprite 
	if plist and plist ~= '' then
		pt_sprite = CCParticleSystemQuad:create(plist)
		pt_sprite:setPosition(x,y)
		self.panel.layer:addChild(pt_sprite)
	end
	

	function RecruitHeroUIPanel_Ontouch(e,x,y)
		return true
	end
	self.panel.layer:registerScriptTouchHandler(RecruitHeroUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end



--退出按钮（退到阵容）
function RecruitHeroUIPanel:Exit()
	self:Release()
	BattleArrayUIPanel_flush()
end

--退出
function RecruitHeroUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(false)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RecruitHeroUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RecruitHeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end
