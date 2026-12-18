--武将传承逻辑
--LR
--
require('HeroGoldExtendsUIPanel')
require('MaskHeroCard')
HeroBloodRitualUIPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
heroIcon,
materialHero,
materialHeroId,
}


function HeroBloodRitualUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroBloodRitualUIPanel:Create(para)

	local p_name = "HeroBloodRitualUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	
	-- 载入被传承武将
	self.userHeroId = para and para.userHeroId
    -- 武将
    self.materialHeroId = para and para.materialHeroId


    
    local function showBaseValue()
        self.heroBean = DataManager.getHeroById(self.userHeroId)
        local tmpCard = nil
        if self.heroCard then
           self.panel.layer:removeChild(self.heroCard,true)
        end 

        if self.heroBean then 
            tmpCard = HeroCard:New()
            tmpCard:Init(self.heroBean)
            tmpCard.card:setPosition(self.panel.button_heroCardBox1_btn:getPosition())  
            self.panel.layer:addChild(tmpCard.card)
            self.heroCard = tmpCard.card
            self.panel.button_heroCardBox1_btn:setOpacity(0)
        end
        
        local skill = DataManager.getSkillData(self.heroBean.BloodSacrificeSkillID) or ''
        
        self.panel.ritual_effect:setString(skill.remark or '')

        self.panel.blood_value:setString(self.heroBean.life)
        self.panel.atk_value:setString(self.heroBean.physicalAttack)
        self.panel.def_value:setString(self.heroBean.physicalDefense)
        self.panel.level_value:setString(self.heroBean.stage)
    end
    
    showBaseValue()

    
	
-- 闪烁文字
	changetext1=WidgetHelper.createRotateFadeForever(self.panel.layer,124,397,'common/change_hero.png')

    
    local function CoverToShieldTouchEvent()
        local layer=CCLayer:create()
        layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
        layer:setTouchEnabled(true)
        self.panel.layer:addChild(layer)
    end

    --升级成功动画回调：返回武将升级页
    local function upgradeSuccAnimCallback()
        LayerManager.jump("HeroBloodRitualUIPanel","HomePanel",{userHeroId=self.userHeroId})
    end

    --播放动画
    local function showSuccAnim()
        --播放吞噬成功动画
        local animSprite,action = ActionHelper.createFrameAnim("hero_update")
        animSprite:runAction(action)
        animSprite:setPosition(self.panel.button_heroCardBox1_btn:getPosition())
        self.panel.layer:addChild(animSprite)
        
        --卡牌震动
        local shake_arr = CCArray:create()
        shake_arr:addObject(CCDelayTime:create(0.5))
        shake_arr:addObject(CCScaleTo:create(0.05,1.02))
        shake_arr:addObject(CCScaleTo:create(0.05,1))
        shake_arr:addObject(CCScaleTo:create(0.05,1.02))
        shake_arr:addObject(CCScaleTo:create(0.05,1))
        shake_arr:addObject(CCScaleTo:create(0.05,1.02))
        shake_arr:addObject(CCScaleTo:create(0.05,1))
        self.heroCard:runAction(CCSequence:create(shake_arr))
        
        --插入吞噬成功的文字动画
        if not self.panel.UpdateSucTxt then
           self.panel.UpdateSucTxt = CreateCCSprite("particle/xjcg.png")    
           self.panel.layer:addChild(self.panel.UpdateSucTxt)
        end
        local sprite = self.panel.UpdateSucTxt
        sprite:setPosition(ccp(240,480))
        sprite:setOpacity(0)
        
        sprite:runAction(ActionHelper.createFadeInMoveUpOneTime(upgradeSuccAnimCallback))
        
        -- panel.layer:removeChildByTag(1001,true)
    end


	function HeroBloodRitualUIPanel_bloodSacrificeRq(rc)
    	self:hideWaiting()
    	if rc == 2001 then 
           Tips('血祭材料不足')
           return 
    	elseif rc == 2002 then
    	   Tips('武将已经达到顶级最高血祭等级，无法继续血祭')
           return 
    	elseif rc == 2003 then
    	   Tips('英雄不能血祭自己')
           return 
        elseif rc == 2007 then
           Tips('英雄被锁定，不能作为血祭材料')
           return    
        elseif rc == 2004 then
           Tips('神将不能够作为材料')
           return
        end
        
        showBaseValue()

        self.panel.txt_blood_to:setString('')
        self.panel.txt_atk_to:setString('')
        self.panel.txt_def_to:setString('') 

        self.panel.txt_level_to:setString('') 

        CoverToShieldTouchEvent()
        showSuccAnim()
    end

    
    
                       --显示武将图标
    function showHeroIcon(systemHeroId)
        local heroBean = DataManager.getHeroBySystemHeroId(systemHeroId)
        local heroIcon = GetHeroHeadForHandbook(heroBean)
        heroIcon:setScale(0.77)
        return heroIcon
    end

    --显示装备图标
    function showEquimentIcon(systemEquimentId)
        local equimentBean = DataManager.getEquipmentBySystemEquipId(systemEquimentId)
        local equimentIcon = GetEquipmentHeadForHandbook(equimentBean)
        equimentIcon:setScale(0.77)
        return equimentIcon
    end
    
    --显示材料图标
    function showToolIcon(toolId,cnt)
        local toolBean = DataManager.getToolById(toolId)
        local toolIcon = GetToolHead(toolBean,cnt)
        toolIcon:setScale(0.77)
        toolIcon['data'] = toolBean
        return toolIcon
    end



   function HeroBloodRitualUIPanel_Ontouch(e,x,y) cclog("CreateUserNamePanel_Ontouch touch",e,x,y)
		if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(x-touch_pos.x)> 10 or math.abs(y-touch_pos.y)>10 then
                    touch_pos = nil
                end
            end
        else 
        	cclogtab{x=x,y=y}
    		if touch_pos then
             
	            if isClickSprite(self.heroIcon,touch_pos.x,touch_pos.y) then
	                jumpSelectMaterialRitualHeroUIPanel()
	            end
    		end
        end
		return true
	
	end
    
    if self.materialHeroId then
       self.materialHero = DataManager.getHeroById(self.materialHeroId)
    else
       self.materialHero = DataManager.getLowestSameHero(self.heroBean) --使用默认
    end
    

    local maskCard = MaskHeroCard:new()
    local maskIcon = maskCard:create(showHeroIcon(self.materialHero and self.materialHero.systemHeroId or self.heroBean.systemHeroId))
    self.heroIcon = maskIcon
    maskIcon:setPosition(77,260)
    self.panel.layer:addChild(maskIcon)

    if self.materialHero then
        
        

	    self.panel.layer:registerScriptTouchHandler(HeroBloodRitualUIPanel_Ontouch)
        self.panel.layer:setTouchEnabled(true)
        maskCard:removeMask()
    else
        maskCard:addMask()
    end


    function fadeInOutChangeUI(base,firstUI,nextUI)

      local callFunc1 = CCCallFuncN:create(function() 
           base:setTexture(firstUI:getTexture())
           base:setOpacity(0)    
      end)

      local fadeIn = CCFadeIn:create(0.5) 

      local fadeOut = CCFadeOut:create(0.5)
      
      local callFunc2 = CCCallFuncN:create(function() 
           base:setTexture(nextUI:getTexture())
           base:setOpacity(0)    
      end)
      
      local fadeIn = CCFadeIn:create(0.5)
      
      local fadeout = CCFadeOut:create(0.5)

      local arr = CCArray:create()
      arr:addObject(callFunc1)
      arr:addObject(fadeIn)
      arr:addObject(fadeOut)

      --arr:addObject(callFunc2)
      arr:addObject(fadeIn)
      arr:addObject(fadeOut)
      
      local foreverAction = CCRepeatForever:create(CCSequence:create(arr))

      base:runAction(foreverAction)

    end


    function HeroBloodRitualUIPanel_bloodSacrificePreRq(rc,preInfo,list)
    	self:hideWaiting()
        if rc ~= 1000 then
            Tips('数据异常')
           return 
        end

        self.panel.txt_blood_to:setString('+'..preInfo.addLife)
        self.panel.txt_atk_to:setString('+'..preInfo.addPhysicalAttack)
        self.panel.txt_def_to:setString('+'..preInfo.addPhysicalDefense) 

        self.panel.txt_level_to:setString('+'..preInfo.addStage) 
        
        act_txt_blood_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_atk_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_def_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_level_to= ActionHelper.createFadeInFadeOutForever()

        self.panel.txt_blood_to:runAction(act_txt_blood_to)
        self.panel.txt_atk_to:runAction(act_txt_atk_to)
        self.panel.txt_def_to:runAction(act_txt_def_to)
        self.panel.txt_level_to:runAction(act_txt_level_to)

        --setTexture(sprite:getTexture())
        --local heroCard = self.heroCard
        --ritualPreInfo.outline
        local ritualbg1 = CreateCCSprite("card/big/ritual_bg_2.png")
        local ritualbg2 = CreateCCSprite("card/big/ritual_bg_3.png")
        local ritualbg = self.heroCard.ritualbg
        --ritualbg:setVisible(false)

        -- if ritualbg then
        
        --    fadeInOutChangeUI(tolua.cast(ritualbg,"CCSprite"),ritualbg1,ritualbg2)
        
        -- end


        local skill = DataManager.getSkillData(preInfo.BSSkillID) or ''
        
        self.panel.ritual_effect:setString(skill.remark or '')

        local icons = {}
        
         for i,v in ipairs(list) do
             if v.tt == 2 then 
                self.panel.txt_money:setString('-'..v.cnt)
             elseif v.tt == 3001 then --武将
                table.insert(icons,showHeroIcon(v.tid))
             elseif v.tt == 2001 then --装备
                table.insert(icons,showEquimentIcon(v.tid))
             elseif v.tt == 1001 or v.tt== 5001 or vt == 4001  or tt == 6001 then --道具
                table.insert(icons,showToolIcon(v.tid,v.cnt))
             end
         end
         
        local posX = 155
        local posY = 260

        for i,v in ipairs(icons) do
            self.panel.layer:addChild(v)
            v:setPosition((i-1)*77+posX,posY)
           
            if v.data then 
                local bg = CreateCCSprite("events/exchange_bg.png")
                local txt_sprite = CCLabelTTF:create("1111","Aril",14)
                self.panel.layer:addChild(bg)
                self.panel.layer:addChild(txt_sprite)
           
                bg:setPositionX(v:getPositionX())
                bg:setPositionY(v:getPositionY()-1 * v:getContentSize().height/2 - 6)
                txt_sprite:setPositionX(v:getPositionX())
                txt_sprite:setPositionY(v:getPositionY()-1 * v:getContentSize().height/2 - 6)
                txt_sprite:setString(v.data.name)
            end

        end

    end

   -- 按钮绑定
	self.panel.button_back_btn.item:registerScriptTapHandler(function() back() end)

    self.panel.startRitual_btn.item:registerScriptTapHandler(function() startRitual() BtnSoundEffect() end)

    self.panel.button_heroCardBox1_btn.item:registerScriptTapHandler(function() jumpSelectRitualHeroUIPanel() BtnSoundEffect() end)
    

	-- 开始传承
	function startRitual()
        if self.materialHero then
           self:showWaiting()
           NetReq.Hero_bloodSacrifice(self.userHeroId,self.materialHero.userHeroId)
           return
        end
        Tips("没有用来血祭消耗的武将")
	end 

	-- 跳转选择被血祭武将界面
	function jumpSelectRitualHeroUIPanel()
	-- body
		LayerManager.jump("HeroBloodRitualUIPanel","SelectRitualHeroUIPanel",{userHeroId=self.userHeroId})
	
	end

	-- 跳转选择被传承者界面
	function jumpSelectMaterialRitualHeroUIPanel()
	-- body
		LayerManager.jump("HeroBloodRitualUIPanel","SelectMaterialRitualHeroUIPanel",{userHeroId=self.userHeroId})
	
	end

	-- 跳转选择传承者界面
	function back()
	-- body
		 BtnSoundEffect() 
		-- LayerManager.back("HeroExtendsUIPanel","HomePanel",ueid)
		if para.from == "HeroUIPanel" then
			LayerManager.back("HeroBloodRitualUIPanel","HeroUIPanel")
		else
			LayerManager.back("HeroExtendsUIPanel","HomePanel")
		end	
	end

    self:showWaiting()
	NetReq.Hero_bloodSacrificePre(self.userHeroId)

    return self.panel
end

--退出
function HeroBloodRitualUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroBloodRitualUIPanel:Hide()
	if self.panel then
		cclog("HeroBloodRitualUIPanel Hide")
		self.panel.layer:setVisible(false)
	end	
end

--显示
function HeroBloodRitualUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end


function HeroBloodRitualUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function HeroBloodRitualUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end