-- 卡牌构造

--完整小卡牌偏移设置
local cardsmall_item_offset
function getSmallItemOffset(name)
    if not cardsmall_item_offset then
		local small_card = CreateCCSprite("card/small/1.png")
		local small_card_c = small_card:getContentSize()
        cardsmall_item_offset = {w_mid=small_card_c.width/2,h_mid=small_card_c.height/2}
        require("HeroSmallCardUI")
        local spriteList,txtList = HeroSmallCardUIPanelData()
        for k,v in ipairs(spriteList) do
            cardsmall_item_offset[v.name] = v.offset
        end
        for k,v in ipairs(txtList) do
            cardsmall_item_offset[v.name] = v.offset
        end
    end
    local t = cardsmall_item_offset[name] or {x=0,y=0}
    local x = cardsmall_item_offset.w_mid+t.x
    local y = cardsmall_item_offset.h_mid+t.y
    return x,y
end

--加载大卡元素布局
local cardbig_item_offset
local function getItemBigOffset(name,w_mid,h_mid)
    if not cardbig_item_offset then
		local big_card = CreateCCSprite("card/big/0.png")
		local big_card_c = big_card:getContentSize()
        cardbig_item_offset = {w_mid=w_mid or big_card_c.width/2,h_mid=h_mid or big_card_c.height/2}
        require("HeroCardUI")
        local spriteList,txtList = HeroCardUIPanelData()
        for k,v in ipairs(spriteList) do
            cardbig_item_offset[v.name] = v.offset
        end
        for k,v in ipairs(txtList) do
            cardbig_item_offset[v.name] = v.offset
        end
    end
    local t = cardbig_item_offset[name] or {x=0,y=0}
    local x = cardbig_item_offset.w_mid+t.x
    local y = cardbig_item_offset.h_mid+t.y
    return x,y
end


HeroCardSmall = {}
function HeroCardSmall:New()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function HeroCardSmall:Init(hero)
    --卡牌
    local color = (hero.color or 0)
    local card = CreateCCSprite("card/small/"..color..".png") 
    local card_contentSize = card:getContentSize()
    local w_mid = card_contentSize.width/2
    local h_mid = card_contentSize.height/2
    
    local outLine = info.outLine
    if outLine and outLine > 0 then
     
       local ritualbg = CreateCCSprite("card/small/ritual_bg_"..(outLine == 1 and 3 or (outLine + 1))..".png")
       ritualbg:setPosition(getItemBigOffset("ritual",w_mid,h_mid))
       card:addChild(ritualbg,-1)
       
       if outLine >1 then
           local ritualbg = CreateCCSprite("card/small/ritual_flower_"..(outLine+1)..".png")
           ritualbg:setPosition(getItemBigOffset("ritual",w_mid,h_mid))
           card:addChild(ritualbg,20) 
       end
    end

    --职业
    local career = CreateCCSprite("card/small/career/"..hero.career..".png")
    career:setPosition(getSmallItemOffset("career"))
    card:addChild(career)
    
    --英雄图片
    local hero_sprite = CreateCCSprite(ResourcesManager.getHero(hero.cardId))
    hero_sprite:setPosition(getSmallItemOffset("hero"))
    hero_sprite:setScale(0.5)
    card:addChild(hero_sprite)
    
   
    --等级
    local lv_x = w_mid+80
    local lv_y = h_mid-94
    local lv = hero.level
    local lv_txt = CreateLabel(lv,nil,13) 
    lv_txt:setPosition(getSmallItemOffset("lv_txt"))
    lv_txt:setAnchorPoint(ccp(0.5,0.5))
    card:addChild(lv_txt)
    
    --血条 经验条
    local blank_blood = CreateCCSprite("card/small/empty.png")
    blank_blood:setPosition(getSmallItemOffset("blank_blood"))
    card:addChild(blank_blood)
    local pg_blood = CCProgressTimer:create(CreateCCSprite("card/small/red-full.png"))
	pg_blood:setType(1)
	pg_blood:setMidpoint(CCPoint(0, 1))
	pg_blood:setBarChangeRate(CCPoint(1, 0))
	pg_blood:setPosition(getSmallItemOffset("blank_blood"))
	pg_blood:setPercentage(100) 
    self.blood_sprite = pg_blood
    card:addChild(pg_blood)
    
    local blank_morale = CreateCCSprite("card/small/empty.png")
    blank_morale:setPosition(getSmallItemOffset("blank_morale"))
    card:addChild(blank_morale)
    local pg_morale = CCProgressTimer:create(CreateCCSprite("card/small/yellow-full.png"))
	pg_morale:setType(1)
	pg_morale:setMidpoint(CCPoint(0, 1))
	pg_morale:setBarChangeRate(CCPoint(1, 0))
	pg_morale:setPosition(getSmallItemOffset("blank_morale"))
	pg_morale:setPercentage(100)
    self.morale_sprite = pg_morale
    card:addChild(pg_morale)
    --在战斗系统中位置
    self.card = card    
end

HeroCardSmallNormal = {}
function HeroCardSmallNormal:New()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function HeroCardSmallNormal:Init(hero)
    --卡牌
    local color = (hero.color or 0)
    local card = CreateCCSprite("card/small/"..color..".png") 
    local card_contentSize = card:getContentSize()
    local w_mid = card_contentSize.width/2
    local h_mid = card_contentSize.height/2
	
	--英雄图片
    local hero_sprite = CreateCCSprite(ResourcesManager.getHero(hero.cardId))
    hero_sprite:setPosition(getSmallItemOffset("hero"))
    hero_sprite:setScale(0.5)
    card:addChild(hero_sprite)
	
	--武将品质浮层
	local att_bg = CreateCCSprite("card/small/att_bg/"..color..".png") 
    att_bg:setPosition(getSmallItemOffset("att_bg"))
    card:addChild(att_bg)
    
	if color < 6 then
		--武将星级
		local heroStar = hero.heroStar or 0 
		for i=1,5 do
			if i<=heroStar then
				local star = CreateCCSprite("card/small/star.png")
				star:setPosition(getSmallItemOffset("star"..i))
				card:addChild(star)
			end
		end
	end
	
	--英雄名字
    local hero_name = CreateCCSprite(ResourcesManager.getHeroNameImg(hero.heroNameImgId))
    hero_name:setScale(0.5)
	hero_name:setPosition(getSmallItemOffset("name"))
    card:addChild(hero_name)
	
   --职业
    local career = CreateCCSprite("card/small/career/"..hero.career..".png")
    career:setPosition(getSmallItemOffset("career"))
    card:addChild(career)
    
    --等级
    local lv_txt = CCLabelBMFont:create(hero.level or 1,"fnt/num_13_white.fnt") 
    lv_txt:setPosition(getSmallItemOffset("lv_txt"))
	lv_txt:setAnchorPoint(ccp(0.5,0.5))
    card:addChild(lv_txt)
    card.lv_txt = lv_txt
    self.card = card 
end

HeroCard={}
function HeroCard:New()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function HeroCard:Init(info,tavern)
    self.info = info   
    --卡牌
	local hero_info = DataManager.getHeroBySystemHeroId(tavern and info.shid or info.systemHeroId)

	local color = hero_info.color and hero_info.color or 0
	local nation = hero_info.nation
	local cardId = hero_info.cardId
	local heroNameImgId = hero_info.heroNameImgId
    --背景
    local card = CreateCCSprite("card/big/"..color..".png") 
    local card_contentSize = card:getContentSize()
    local w_mid = card_contentSize.width/2
    local h_mid = card_contentSize.height/2
   
    local outLine = info.outLine

    
    if outLine and outLine > 0 then
     
       local ritualbg = CreateCCSprite("card/big/ritual_bg_"..(outLine == 1 and 3 or (outLine + 1))..".png")
       local x,y = getItemBigOffset("ritual",w_mid,h_mid)
       ritualbg:setPosition(getItemBigOffset("ritual",w_mid,h_mid))
       card:addChild(ritualbg,-1)
       
       card.ritualbg = ritualbg

       if outLine >1 then
           local ritualflower = CreateCCSprite("card/big/ritual_flower_"..(outLine+1)..".png")
           ritualflower:setPosition(getItemBigOffset("ritual",w_mid,h_mid))
           card:addChild(ritualflower,20) 
           card.ritualflower = ritualflower
       end

    end

    --武将图片
    local systemHeroId = info.systemHeroId 
    local hero = CreateCCSprite(ResourcesManager.getHero(cardId))
    hero:setPosition(getItemBigOffset("hero",w_mid,h_mid))
    card:addChild(hero)
    card.hero = hero
    


    --卡片属性背景
    local att_bg = CreateCCSprite("card/big/hero_att_bg/"..color..".png") 
    att_bg:setPosition(getItemBigOffset("att_bg",w_mid,h_mid))
    card:addChild(att_bg)
    


	if color < 6 then
		--星级
		local heroStar = hero_info.heroStar or 0 
		for i=1,5 do
			if i<=heroStar then
				local star = CreateCCSprite("card/big/star.png")
				star:setPosition(getItemBigOffset("star"..i,w_mid,h_mid))
				card:addChild(star)
			end
		end
    end
    --职业
    local career = CreateCCSprite("card/big/career/"..hero_info.career..".png")
    career:setPosition(getItemBigOffset("career",w_mid,h_mid))
    card:addChild(career)
    
    --英雄名字
    local hero_name = CreateCCSprite(ResourcesManager.getHeroNameImg(heroNameImgId))
    hero_name:setPosition(getItemBigOffset("name",w_mid,h_mid))
    card:addChild(hero_name)
    
   --等级
    local lv_txt = CCLabelBMFont:create(info.level or 1,"fnt/num_16_infor.fnt") 
    local t_x,t_y = getItemBigOffset("lv_txt",w_mid,h_mid)
    lv_txt:setPosition(t_x+2,t_y)
    lv_txt:setAnchorPoint(ccp(0.5,0.5))
    card:addChild(lv_txt)
    card.lv_txt = lv_txt

   
    self.card = card
end


--装备
EquipmentCard={}
function EquipmentCard:New()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function EquipmentCard:Init(info,tavern) 
    --卡牌
    local color = (info.equipColor or 0)
    local card = CreateCCSprite("card/big/"..color..".png") 
    local card_contentSize = card:getContentSize()
    local w_mid = card_contentSize.width/2
    local h_mid = card_contentSize.height/2
    
    --道具图片
	local systemHeroId = 1
	local imgId = info.imgId 
	local card_img = ResourcesManager.getTool(imgId)
    local eq = CreateCCSprite(card_img)
    eq:setPosition(getItemBigOffset("hero",w_mid,h_mid))
    card:addChild(eq)
    card.eq = eq
    
    --卡片属性背景
    local att_bg = CreateCCSprite("card/big/tool_att_bg/"..color..".png") 
    att_bg:setPosition(getItemBigOffset("att_bg",w_mid,h_mid))
    card:addChild(att_bg)
    card.att_bg=att_bg
    
    local equipStar = info.equipStar or 0
    equipStar = 0 --需求修改隐藏星级
    for i=1,5 do
        if i <= equipStar then
			local star = CreateCCSprite("card/big/star.png")
            local x,y = getItemBigOffset("star"..i,w_mid,h_mid)
            star:setPosition(x+10,y)
            card:addChild(star)
			card["star"..i] = star
        end
    end
    
    
    --道具名字
    local hero_name = CreateCCSprite(ResourcesManager.getToolNameImg(imgId))
    hero_name:setPosition(getItemBigOffset("name",w_mid,h_mid))
    card:addChild(hero_name)
    card.hero_name = hero_name

    --等级
    local lv_txt = CCLabelBMFont:create(info.equipLevel or 1,"fnt/num_16_infor.fnt") 
    local x,y = getItemBigOffset("lv_txt",w_mid,h_mid)
	lv_txt:setPosition(x+2,y)
	lv_txt:setAnchorPoint(ccp(0.5,0.5))
	card:addChild(lv_txt)
    card.lv_txt = lv_txt

    self.card = card 
end


--装备带动画
--这个动画只包含增加星数以及减少星数
EquipmentCardAction={
   info,
}
function EquipmentCardAction:New()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function EquipmentCardAction:Init(info,tavern) 
    self.info = info
    --卡牌
    local color = (self.info.equipColor or 0)
    local card = CreateCCSprite("card/big/"..color..".png") 
    local card_contentSize = card:getContentSize()
    local w_mid = card_contentSize.width/2
    local h_mid = card_contentSize.height/2
    
    --道具图片
    local systemHeroId = 1
    local imgId = self.info.imgId 

    local card_img = ResourcesManager.getTool(imgId)
    local eq = CreateCCSprite(card_img)
    eq:setPosition(getItemBigOffset("hero",w_mid,h_mid))
    card:addChild(eq)
    card.eq = eq
    
    --卡片属性背景
    local att_bg = CreateCCSprite("card/big/tool_att_bg/"..color..".png") 
    att_bg:setPosition(getItemBigOffset("att_bg",w_mid,h_mid))
    card:addChild(att_bg)
    
    local equipStar = self.info.equipStar or 0
    equipStar = 0 --需求修改隐藏星级
    for i=1,5 do
        if i <= equipStar then
            local star = CreateCCSprite("card/big/star.png")
            local x,y = getItemBigOffset("star"..i,w_mid,h_mid)
            star:setPosition(x+10,y)
            card:addChild(star)
            card["star"..i] = star
        end
    end
    
    
    --道具名字
    local hero_name = CreateCCSprite(ResourcesManager.getToolNameImg(imgId))
    hero_name:setPosition(getItemBigOffset("name",w_mid,h_mid))
    card:addChild(hero_name)
    card.hero_name = hero_name

    --等级
    local lv_txt = CCLabelBMFont:create(self.info.equipLevel or 1,"fnt/num_16_infor.fnt") 
    local x,y = getItemBigOffset("lv_txt",w_mid,h_mid)
    lv_txt:setPosition(x+2,y)
    lv_txt:setAnchorPoint(ccp(0.5,0.5))
    card:addChild(lv_txt)
    card.lv_txt = lv_txt


    --卡片属性背景
    local star_bg = CreateCCSprite("card/big/star_bg.png") 
    star_bg:setPosition(ccp(w_mid/2 + 51,24))
    card:addChild(star_bg)
    
    for i=1,7 do
        local star = CreateCCSprite("card/big/star.png")
        star:setPosition(getItemBigOffset("star"..i,w_mid,h_mid))
        card:addChild(star) 
        if i <= self.info.star then
            star:setVisible(true)
        else
            star:setVisible(false)
        end
        card['star'..i] = star
    end

    --持续动画
    local artifactSprite,artifactAction = ActionHelper.createFrameAnim("artifact")
    card:addChild(artifactSprite)
    artifactSprite:setPosition(getItemBigOffset("hero",w_mid,h_mid))
    artifactSprite:runAction(artifactAction)

    function EquipmentCardAction_initBg()
        if self.info.star == 0 then star_bg:setVisible(false) else star_bg:setVisible(true)  end
    end
    EquipmentCardAction_initBg()
   
    self.card = card 
end

function EquipmentCardAction:addStar(index)
    self.card.lv_txt:setString(index)
    --升星动画
    EquipmentCardAction_initBg()
    for i=1,index-1 do
        if self.card['star'..i] then
            self.card['star'..i]:setVisible(true)
        end
    end
    local addSprite,addAction = ActionHelper.createFrameAnim("grain")
    self.card:addChild(addSprite)
    local posx,posy = self.card['star'..index]:getPosition()
    addSprite:setPosition(ccp(posx,posy))
    addSprite:stopAllActions()
    addSprite:runAction(addAction)
    PerformWithDelay(self.card['star'..index],19/30*3,function () 
        self.card['star'..index]:setVisible(true)
    end )
end


function EquipmentCardAction:removeStar(index)
    self.card.lv_txt:setString(index)
    EquipmentCardAction_initBg()
    for i=1,index do
        if self.card['star'..i] then
            self.card['star'..i]:setVisible(true)
        end
    end
     --降星
    local removeSprite,removeAction =  ActionHelper.createFrameAnim("brokenStars")
    self.card:addChild(removeSprite)
    local posx,posy = self.card['star'..(index+1)]:getPosition()
    self.card['star'..(index+1)]:setVisible(false)
    removeSprite:stopAllActions()
    removeSprite:runAction(removeAction)
    removeSprite:setPosition(ccp(posx,posy))
    PerformWithDelay(self.card['star'..(index+1)],19/30*3,function () 

    end )
end




--材料
MaterialCard={}
function MaterialCard:New()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function MaterialCard:Init(info,tavern)
	local tool_info = DataManager.getToolById(tavern and info.tid or info.toolId)
    local toolId = tool_info.toolId
	local toolNum = tool_info.toolNum
    --卡牌
     local color = (tool_info.equipColor or 0)
    local card = CreateCCSprite("card/big/"..color..".png") 
    local card_contentSize = card:getContentSize()
    local w_mid = card_contentSize.width/2
    local h_mid = card_contentSize.height/2
    --材料图片
	local imgId = tool_info.imgId 
	local card_img = ResourcesManager.getTool(imgId) or "common/head_img_normal.png"
	cclog("card_img"..(card_img or " img is nil"))
    local meterial = CreateCCSprite(card_img)
    if not meterial then 
        meterial = CreateCCSprite("common/head_img_normal.png")
    end
	meterial:setPosition(w_mid,h_mid)
    card:addChild(meterial)
	--道具名字
	local nameImgId = tool_info.nameImgId
	local hero_name = CreateCCSprite(ResourcesManager.getToolNameImg(nameImgId))
    hero_name:setPosition(getItemBigOffset("name",w_mid,h_mid))
    card:addChild(hero_name)
    card.hero_name = hero_name
	

    self.card = card 
end

IdTypeCard={}
function IdTypeCard:New()
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function IdTypeCard:Init(id,_type)
	local card_img
	local img_path
	local color = 0
	local hero_name
	if _type == 3001 then
		local hero_info = DataManager.getHeroBySystemHeroId(id)
		img_path = ResourcesManager.getHero(hero_info.cardId)
		card_img = CreateCCSprite(img_path)
		color = hero_info.color
		hero_name = CreateCCSprite(ResourcesManager.getHeroNameImg(hero_info.heroNameImgId))
	elseif _type == 2001 then
		local equ_info = DataManager.getEquipmentBySystemEquipId(id)
		img_path = ResourcesManager.getTool(equ_info.imgId)
		card_img = CreateCCSprite(img_path)
		color = equ_info.equipColor
		hero_name = CreateCCSprite(ResourcesManager.getToolNameImg(equ_info.imgId))
	elseif _type == 1001 or _type == 4001 or _type == 5001 or _type == 6001 or _type == 9001 then
		local tool_info = DataManager.getToolById(id)
		img_path = ResourcesManager.getTool(tool_info.imgId)
		card_img = CreateCCSprite(img_path)
		hero_name = CreateCCSprite(ResourcesManager.getToolNameImg(tool_info.nameImgId))
	elseif _type == 2  then
		card_img = CreateCCSprite("events/silver_big_img.png")
	elseif _type == 1 then
		card_img = CreateCCSprite("events/gold_big_img.png")
	end

    --卡牌
    local card = CreateCCSprite("card/big/"..color..".png") 
    local card_contentSize = card:getContentSize()
    local w_mid = card_contentSize.width/2
    local h_mid = card_contentSize.height/2
    
    --道具图片
    card_img:setPosition(getItemBigOffset("hero",w_mid,h_mid))
    card:addChild(card_img)
    card.card_img = card_img

    --道具名字
	if hero_name then
		hero_name:setPosition(getItemBigOffset("name",w_mid,h_mid))
		card:addChild(hero_name)
		card.hero_name = hero_name
	end

    self.card = card 
end