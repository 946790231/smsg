--武将传承逻辑
--LR
--
require('HeroGoldExtendsUIPanel')

HeroExtendsUIPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
extendsType,--类型
heroBean,--被传承的武将信息
afferenheroCard,--预览时被传承的武将信息
efferenheroCard,--预览时传承的武将信息
givingHero,--传承后传承武将
inheritHero,--传承后被传承武将
goldNum,--元宝传承花费金币
guiNum,--魔之合约数量
tp,--传承类型
}


function HeroExtendsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroExtendsUIPanel:Create(para)

	local p_name = "HeroExtends2UI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	self.panel.startExtend_btn:setVisible(false)
	self.panel.startExtend:setVisible(false)
	-- 先灰掉传承按钮
    self.panel.goldExtend_btn:setEnabled(false)
	self.panel.goldExtend_btn.item:setEnabled(false)
	self.panel.normalExtend_btn:setEnabled(false)
	self.panel.normalExtend_btn.item:setEnabled(false)
	
-- 卡片层
	local cardLayer = CCLayer:create()
	self.panel.layer:addChild(cardLayer)

	-- 载入被传承武将
	self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel

    self.heroBean = DataManager.getHeroById(self.userHeroId)

    if para then
    	local tmpCard
		if self.heroBean then 
			tmpCard = HeroCard:New()
			tmpCard:Init(self.heroBean)
			tmpCard.card:setPosition(self.panel.button_heroCardBox1_btn:getPosition())	
			cardLayer:addChild(tmpCard.card)
            self.panel.button_heroCardBox1_btn:setOpacity(0)
		end
	end	

	if para and para.userHeroIdToDel then
		self.panel.goldExtend_btn:setEnabled(true)
		self.panel.goldExtend_btn.item:setEnabled(true)
		self.panel.normalExtend_btn:setEnabled(true)
		self.panel.normalExtend_btn.item:setEnabled(true)

		local tmpCard
		local delheroBean = DataManager.getHeroById(self.userHeroIdToDel)
		
		if delheroBean then 
			tmpCard = HeroCard:New()
			tmpCard:Init(delheroBean)
			tmpCard.card:setPosition(self.panel.button_heroCardBox2_btn:getPosition())
			cardLayer:addChild(tmpCard.card)
            self.panel.button_heroCardBox2_btn:setOpacity(0)
         	changetext2=WidgetHelper.createRotateFadeForever(self.panel.layer,350,397,'common/change_hero.png')
		end
	else
		WidgetHelper.createRotateFadeForever(self.panel.layer,356,468,'heroExtends/txt_ccwj.png')
		WidgetHelper.createRotateFadeForever(self.panel.layer,358,407,'heroExtends/txt_cc.png')
	end	
-- 闪烁文字
	changetext1=WidgetHelper.createRotateFadeForever(self.panel.layer,124,397,'common/change_hero.png')

-- 闪动箭头
	local ui_arrow_sprite = CreateCCSprite("heroExtends/arrow.png")
 	ui_arrow_sprite:setPosition(ccp(226,474))
 	self.panel.layer:addChild(ui_arrow_sprite)
	local moveArrowAction = ActionHelper.createMoveActionForever(-10,0)
	ui_arrow_sprite:runAction(moveArrowAction) 
    

--将武将预览信息置空
	function resetPerview()
        -- 武将升级信息
        self.panel.level_info_value:setString(self.heroBean and self.heroBean.level or "0")
        self.panel.txt_level_to:setString("+0")
        self.panel.blood_value:setString(self.heroBean and self.heroBean.life or "0")
        self.panel.txt_blood_to:setString("+0")
        self.panel.atk_value:setString(self.heroBean and self.heroBean.physicalAttack or "0")
        self.panel.txt_atk_to:setString("+0")
        self.panel.def_value:setString(self.heroBean and self.heroBean.physicalDefense or "0")
        self.panel.txt_def_to:setString("+0")
    end
    resetPerview()

 -- 属性变化动画
 	function  showPerViewAction(afferenHeroBean,efferenHeroBean)
 		-- 被传承武将卡片动画
		local tmpCard_1 = HeroCard:New()
		tmpCard_1:Init(afferenHeroBean)
        cardLayer:addChild(tmpCard_1.card)
		tmpCard_1.card:setPosition(self.panel.button_heroCardBox1_btn:getPosition())
		self.afferenheroCard = tmpCard_1.card
		act_hero_afferen_card = ActionHelper.createFadeInFadeOutDealyForever(1.5,1.5,1)
		self.afferenheroCard:runAction(act_hero_afferen_card)

		local cardChilds_1=self.afferenheroCard:getChildren()
		for i=0,cardChilds_1:count()-1 do
			local node=tolua.cast(cardChilds_1:objectAtIndex(i),"CCNode")
			if node then
				local act=ActionHelper.createFadeInFadeOutDealyForever(1.5,1.5,1)
				node:runAction(act)
			end
		end

		-- 传承武将卡片动画
		local tmpCard_2 = HeroCard:New()
		tmpCard_2:Init(efferenHeroBean)
        cardLayer:addChild(tmpCard_2.card)
		tmpCard_2.card:setPosition(self.panel.button_heroCardBox2_btn:getPosition())
		self.efferenheroCard = tmpCard_2.card
		act_hero_efferen_card = ActionHelper.createFadeInFadeOutDealyForever(1.5,1.5,1)
		self.efferenheroCard:runAction(act_hero_efferen_card)
		
		local cardChilds_2 = self.efferenheroCard:getChildren()
		for i=0,cardChilds_2:count()-1 do
			local node = tolua.cast(cardChilds_2:objectAtIndex(i),"CCNode")
			if node then
				local act = ActionHelper.createFadeInFadeOutDealyForever(1.5,1.5,1)
				node:runAction(act)
			end
		end


		-- 属性变化动画
 		act_txt_level_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_blood_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_atk_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_def_to = ActionHelper.createFadeInFadeOutForever()

        self.panel.txt_level_to:runAction(act_txt_level_to)
        self.panel.txt_blood_to:runAction(act_txt_blood_to)
        self.panel.txt_atk_to:runAction(act_txt_atk_to)
        self.panel.txt_def_to:runAction(act_txt_def_to)
        
 	end


 -- 属性变化
	function showPerview(afferenHeroBean,efferenHeroBean)
		if not afferenHeroBean then return end
		--武将传承信息
		self.panel.level_info_value:setString(self.heroBean.level)
       	self.panel.txt_level_to:setString("+"..(afferenHeroBean.level - self.heroBean.level))
        self.panel.blood_value:setString(self.heroBean.life)
        self.panel.txt_blood_to:setString("+"..(afferenHeroBean.life - self.heroBean.life))
        self.panel.atk_value:setString(self.heroBean.physicalAttack)
        self.panel.txt_atk_to:setString("+"..(afferenHeroBean.physicalAttack - self.heroBean.physicalAttack))
        self.panel.def_value:setString(self.heroBean.physicalDefense)
        self.panel.txt_def_to:setString("+"..(afferenHeroBean.physicalDefense - self.heroBean.physicalDefense))
        --显示预览动画
        showPerViewAction(afferenHeroBean,efferenHeroBean)
	end

-- 传承成功停止动画
	function stopViewAction(inheritHero,givingHero)
		-- body
		self.panel.txt_level_to:stopAction(act_txt_level_to)
        self.panel.txt_blood_to:stopAction(act_txt_blood_to)
        self.panel.txt_atk_to:stopAction(act_txt_atk_to)
        self.panel.txt_def_to:stopAction(act_txt_def_to)

		self.panel.txt_level_to:setVisible(false)
        self.panel.txt_blood_to:setVisible(false)
        self.panel.txt_atk_to:setVisible(false)
        self.panel.txt_def_to:setVisible(false)

        self.panel.level_info_value:setString(inheritHero.level)
        self.panel.blood_value:setString(inheritHero.life)
        self.panel.atk_value:setString(inheritHero.physicalAttack)
        self.panel.def_value:setString(inheritHero.physicalDefense)

		cardLayer:removeChild(self.afferenheroCard,true)
		cardLayer:removeChild(self.efferenheroCard,true)
		local tmpCard_1 = HeroCard:New()
		tmpCard_1:Init(inheritHero)
        cardLayer:addChild(tmpCard_1.card)
		tmpCard_1.card:setPosition(self.panel.button_heroCardBox1_btn:getPosition())
		local tmpCard_2 = HeroCard:New()
		tmpCard_2:Init(givingHero)
        cardLayer:addChild(tmpCard_2.card)
		tmpCard_2.card:setPosition(self.panel.button_heroCardBox2_btn:getPosition())		
	end

	local function backMine()
		BtnSoundEffect() 
		-- LayerManager.back("HeroExtendsUIPanel","HomePanel",ueid)
		if para.from == "HeroUIPanel" then
			LayerManager.jump("HeroUIPanel","HeroExtendsUIPanel",{userHeroId = self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
		else
			LayerManager.jump("HomePanel","HeroExtendsUIPanel",{userHeroId = self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
		end	
	end

-- 返回主页面
	local function Back()
        BtnSoundEffect() 
		-- LayerManager.back("HeroExtendsUIPanel","HomePanel",ueid)
		if para.from == "HeroUIPanel" then
			LayerManager.back("HeroExtendsUIPanel","HeroUIPanel")
		else
			LayerManager.back("HeroExtendsUIPanel","HomePanel")
		end	
	end

--传承请求
    local function extendsRequest()
       self:showWaiting()
       NetReq.Hero_inherit(self.userHeroIdToDel,self.userHeroId,self.extendsType)
       

    end
   
  --传承预览
    local function extendsPreRequest()
		if self.userHeroId == nil then
           Tips('请选择被传承武将')
		   return
		end

		if self.userHeroIdToDel == nil then
           Tips('请选择传承武将')
           return
		end
		changeToExtends(false)
       	self:showWaiting()
      	NetReq.Hero_inheritPre(self.userHeroIdToDel,self.userHeroId,self.extendsType)

       
    end

  --传承请求返回
    function HeroExtendsUIPanel_inheritRq(rc,givingHero,inheritHero)
       self:hideWaiting()
        if rc == 1000 then
        	-- 传承成功，停止动画
        	self.panel.startExtend_btn:setVisible(false)
			self.panel.startExtend:setVisible(false)
        	self.panel.layer:removeChild(ui_arrow_sprite,true)
        	local ui_moveArrow_sprite = CreateCCSprite("heroExtends/arrow.png")
 			ui_moveArrow_sprite:setPosition(ccp(356,474))
 			self.panel.layer:addChild(ui_moveArrow_sprite)
			local moveArrowAction = ActionHelper.createFadeInMoveFadeOutOneTime(0.5,0.5,-200,0)
			ui_moveArrow_sprite:runAction(moveArrowAction) 

			-- 传承音效
			-- SoundEffect.playSoundEffect("hero_upgrade")

			-- 插入传承成功的文字动画
        	if not self.panel.UpdateSucTxt then
            	self.panel.UpdateSucTxt = CreateCCSprite("heroExtends/cccg.png")	
        		self.panel.layer:addChild(self.panel.UpdateSucTxt)
        	end
        local sprite = self.panel.UpdateSucTxt
        sprite:setPosition(ccp(240,480))
        sprite:setOpacity(0)
        
        sprite:runAction(ActionHelper.createFadeInMoveUpOneTime(function() stopViewAction(inheritHero,givingHero) end))

		elseif rc == 2001 then
			Tips("您的元宝不足")
		elseif rc == 2002 then
			Tips("传承武将不满足条件")
		elseif rc == 2003 then
			Tips("被传承武将不满足条件")
		elseif rc == 2005 then
			Tips("魔之合约不足")
		elseif rc == 2006 then
			Tips("传承武将不能被魔化")
		elseif rc == 2004 then
			Tips("武将不存在")
		elseif rc == 2007 then
			Tips("武将被锁定，无法传承")	
        end
    end

  --传承预览返回
    function HeroExtendsUIPanel_inheritPreRq(rc,givingHero,inheritHero,goldNum,tp,guiNum)	
        self:hideWaiting()
        if rc == 1000 then
	        self.goldNum = goldNum
	        self.guiNum = guiNum
	        self.tp = tp
	        showPerview(inheritHero,givingHero)
	        changeToExtends(false) 
	    else 
	    	backMine()
		    if rc == 2001 then
		    	Tips("传承武将不存在")
		    elseif rc == 2002 then
		    	Tips("被传承武将不存在")
		    elseif rc == 2003 then
		    	Tips("该武将不可转生魔将")
		    else
		    	Tips("服务器返回"..rc)
		    end
		end
        
    end


-- 确认付费框
	local function ShowTip()

		rf = HeroGoldExtendsUIPanel:New()
		local para={gold_num=self.goldNum,btnCallback=extendsRequest,guiNum=self.guiNum,tp=self.tp}
		local tempPanel=rf:Create(para)
		if tempPanel ~= nil then
	        rf:Show()
	        self.panel.layer:addChild(tempPanel.layer)
	    end
	end 


-- 传承预览与开始传承界面转换
	function changeToExtends(b)

		-- 隐藏一些东西
		self.panel.goldExtend_btn:setVisible(b)
		self.panel.goldExtend:setVisible(b)
		self.panel.normalExtend_btn:setVisible(b)
		self.panel.normalExtend:setVisible(b)
		self.panel.extend_desc:setVisible(b)
		self.panel.desc_content:setVisible(b)
		-- 显示一些东西
		self.panel.value_desc:setVisible(not b)
		self.panel.level_info_value:setVisible(not b)
		self.panel.blood_value:setVisible(not b)
		self.panel.atk_value:setVisible(not b)
		self.panel.def_value:setVisible(not b)
		self.panel.level:setVisible(not b)
		self.panel.hp:setVisible(not b)
		self.panel.atk:setVisible(not b)
		self.panel.def:setVisible(not b)
		self.panel.startExtend_btn:setVisible(not b)
		self.panel.startExtend:setVisible(not b)

        self.panel.txt_level_to:setVisible(not b)
        self.panel.txt_blood_to:setVisible(not b)
        self.panel.txt_atk_to:setVisible(not b)
        self.panel.txt_def_to:setVisible(not b)

        
        self.panel.button_heroCardBox1_btn.item:unregisterScriptTapHandler()
    	self.panel.button_heroCardBox2_btn.item:unregisterScriptTapHandler()  
    	if changetext1 then
    		self.panel.layer:removeChild(changetext1,true)
    	end

    	if changetext2 then
    		self.panel.layer:removeChild(changetext2,true)
    	end
	end


	-- 开始传承
	local function startExtneds()
		ShowTip()
		-- if self.extendsType == 1 then
		-- 	ShowTip()
		-- else
		-- 	extendsRequest()
		-- end
	end 

	-- 跳转选择被传承者界面
	function jumpSelectAfferentHeroPanel()
	-- body
		LayerManager.jump("HeroExtendsUIPanel","SelectAfferentHeroUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
	
	end

	-- 跳转选择传承者界面
	function jumpSelectEfferentHeroUIPanel()
	-- body
		LayerManager.jump("HeroExtendsUIPanel","SelectExtendsHeroUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
	end

	-- 按钮绑定
	self.panel.button_txt_strengthen_btn.item:registerScriptTapHandler(function() Back() end)
	self.panel.goldExtend_btn.item:registerScriptTapHandler(function() 
		-- 记录是金币还是普通传承
		self.extendsType = 1
		BtnSoundEffect()
		extendsPreRequest()
	end)
	
	self.panel.normalExtend_btn.item:registerScriptTapHandler(function()
		self.extendsType = 0
		BtnSoundEffect()
		extendsPreRequest()
	end)




	self.panel.startExtend_btn.item:registerScriptTapHandler(function() startExtneds() BtnSoundEffect() end)

	self.panel.button_heroCardBox1_btn.item:registerScriptTapHandler(function() jumpSelectAfferentHeroPanel() BtnSoundEffect() end)
    self.panel.button_heroCardBox2_btn.item:registerScriptTapHandler(function() jumpSelectEfferentHeroUIPanel() BtnSoundEffect() end)  
	
    return self.panel
end

--退出
function HeroExtendsUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroExtendsUIPanel:Hide()
	if self.panel then
		cclog("HeroExtendsUIPanel Hide")
		self.panel.layer:setVisible(false)
	end	
end

--显示
function HeroExtendsUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end


function HeroExtendsUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function HeroExtendsUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end