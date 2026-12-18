--此页面作为测试战斗使用


--加载偏移
local card_item_offset
function getItemOffset(name)
    if not card_item_offset then
        card_item_offset = {w_mid=123/2,h_mid=146/2}
        require("FightCardUI")
        local spriteList,txtList = FightCardUIPanelData()
        for k,v in ipairs(spriteList) do
            card_item_offset[v.name] = v.offset
        end
        for k,v in ipairs(txtList) do
            card_item_offset[v.name] = v.offset
        end
    end
    local t = card_item_offset[name] or {x=0,y=0}
    local x = card_item_offset.w_mid+t.x
    local y = card_item_offset.h_mid+t.y
    return x,y
end

HeroCardSmall = {}
function HeroCardSmall:New(o)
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
    
    local zhenying = CreateCCSprite("card/small/career/"..hero.career..".png")
    zhenying:setPosition(getItemOffset("zhenying"))
    card:addChild(zhenying)
    
    --等级
    local lv_x = w_mid+80
    local lv_y = h_mid-94
    local lv = hero.level
    local lv_txt = CreateLabel(lv,nil,13) 
    lv_txt:setPosition(getItemOffset("lv_txt"))
    lv_txt:setAnchorPoint(ccp(0.5,0.5))
    card:addChild(lv_txt)
    
    --血条 经验条
    local blank_blood = CreateCCSprite("card/small/empty.png")
    blank_blood:setPosition(getItemOffset("blank_blood"))
    card:addChild(blank_blood)
    local pg_blood = CCProgressTimer:create(CreateCCSprite("card/small/red-full.png"))
	pg_blood:setType(1)
	pg_blood:setMidpoint(CCPoint(0, 1))
	pg_blood:setBarChangeRate(CCPoint(1, 0))
	pg_blood:setPosition(getItemOffset("blank_blood"))
	pg_blood:setPercentage(100) 
    self.blood_sprite = pg_blood
    card:addChild(pg_blood)
    
    local blank_morale = CreateCCSprite("card/small/empty.png")
    blank_morale:setPosition(getItemOffset("blank_morale"))
    card:addChild(blank_morale)
    local pg_morale = CCProgressTimer:create(CreateCCSprite("card/small/yellow-full.png"))
	pg_morale:setType(1)
	pg_morale:setMidpoint(CCPoint(0, 1))
	pg_morale:setBarChangeRate(CCPoint(1, 0))
	pg_morale:setPosition(getItemOffset("blank_morale"))
	pg_morale:setPercentage(100)
    self.morale_sprite = pg_morale
    card:addChild(pg_morale)
    
    --英雄图片
    local hero_sprite = CreateCCSprite(ResourcesManager.getHero(hero.cardId))
    hero_sprite:setPosition(getItemOffset("hero"))
    hero_sprite:setScale(0.5)

    --在战斗系统中位置
    self.card = card    
    self.hero_sprite = hero_sprite
    
end






local scene
local cardLayer
local heroList = {}
local cardBuilderList = {}



function BattleField_run()
    WriteFile("loadingTagFile","ok")
    require("FightResultUIPanel")
    require("BattleFieldConfig")
    scene = CCScene:create()
    cardLayer = CCLayer:create()
    scene:addChild(cardLayer)
    RunWithScene(scene)
    
    registerKeypadHandler(cardLayer)
    
    local bg = CreateCCSprite("fight/1.jpg") 
    cardLayer:addChild(bg)
    bg:setPosition(240,500)
    local bgCam = bg:getCamera()
    bgCam:setEyeXYZ(0, -80, 100)
    
    data = DataManager.getHandBookListData(0)
    for i=1,6 do 
        heroList[i] = data[(i-1)*6+1]
    end
    
    data = DataManager.getHandBookListData(1)
    for i=7,12 do 
        heroList[i] = data[(i-7)*6+1]
    end
    
    
    local b = BattleFieldConfig
    
    for i=#heroList,1,-1 do
        local c = ((i+2) % 3) + 1
        local r = math.floor((i-1)/3)+1 -- 行
    
        heroList[i].level = i
        local cardBuilder = HeroCardSmall:New()
        cardBuilder:Init(heroList[i])
        
        cardBuilderList[i] = cardBuilder
        
        local card = cardBuilder.card
        local hero_sprite = cardBuilder.hero_sprite
        
        cardLayer:addChild(card)
        card:setPosition(b[i].c.p.x,b[i].c.p.y)
        card:setAnchorPoint(ccp(0.5,0.5))
        
        cardLayer:addChild(hero_sprite)
        
        hero_sprite:setPosition(b[i].h.p.x,b[i].h.p.y)
        hero_sprite:setAnchorPoint(ccp(0.5,0))

        --local orbit = CCOrbitCamera:create(10, 1, 0, 0, 360, 0, 0)
        --card:runAction(orbit)
        

        local cam = card:getCamera()
        cam:setEyeXYZ(b[i].c.x,b[i].c.y,b[i].c.z)
        
        local cam_hero = hero_sprite:getCamera()
        cam_hero:setEyeXYZ(b[i].h.x,b[i].h.y,b[i].h.z)
        
        
    end
    
    local step = 10
    local x1,y1 = cardBuilderList[1].hero_sprite:getPosition()
    local x2,y2 = cardBuilderList[10].hero_sprite:getPosition()
    local repeatForeverAnim

    local startY = y1
    local endY = y2
    function ActionCallback()
        local hero_sprite = cardBuilderList[1].hero_sprite
        local cam_hero = hero_sprite:getCamera()
        local x,y = hero_sprite:getPosition()
        
        local z = 420 * (y-startY)/(endY-startY)
        cam_hero:setEyeXYZ(0, 0, z < 1 and 1 or z)
        
        if step > 0 then
            step = step + 1
        else
            step = step - 1
        end
        
        hero_sprite:stopAction(repeatForeverAnim)
        runMoveAnim(step)
        
        --cclog("x:"..x.." y:"..y.." step:"..step)
        if y >= endY then 
           hero_sprite:setPosition(x,endY)
           hero_sprite:stopAction(repeatForeverAnim)
           step = -1
            runMoveAnim(step)
            return
        end
        
        if y <= startY then 
            step = 1
            hero_sprite:setPosition(x,startY)
            hero_sprite:stopAction(repeatForeverAnim)
            runMoveAnim(step)
            return
        end
        
        
        
    end
    
    function runMoveAnim(step)
        local x,y = cardBuilderList[10].hero_sprite:getPosition();
        local front = CCMoveBy:create(0.015, ccp(0,step))
        
        local array = CCArray:create()
    	array:addObject(front)
    	array:addObject(CCCallFuncN:create(ActionCallback))
    	local action = CCSequence:create(array)
        
        repeatForeverAnim = CCRepeatForever:create(action)
        
        cardBuilderList[1].hero_sprite:runAction(repeatForeverAnim)
    end
    
    local x,y = cardBuilderList[1].hero_sprite:getPosition()
    runMoveAnim((endY - y)/10)

end