--武将进阶预览逻辑
--looming
--
require("HeroUpgradePerviewUI")

HeroUpgradePerviewPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
heroBean,
heroCard,
heroPerCard,
isHeroUpdateUI=nil,
}

function HeroUpgradePerviewPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroUpgradePerviewPanel:Create(para)
	local p_name = "HeroUpgradePerviewUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
    
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel
	self.isHeroUpdateUI= para and para.isHeroUpdateUI
    
	--根据ID取武将数据
	self.heroBean = DataManager.getHeroById(self.userHeroId)
    
    --将自己从被吞噬列表中排除
    if self.userHeroIdToDel then
        for i=#self.userHeroIdToDel,1,-1 do 
            local userHeroId = self.userHeroIdToDel[i]
            local delHeroBean = DataManager.getHeroById(userHeroId)
            local color = delHeroBean and delHeroBean.color
            if userHeroId == self.userHeroId or color ~= self.heroBean.color then
                table.remove(self.userHeroIdToDel, i)
            end
        end
    end

    function jumpToSelectMergeHeroPanel()
        LayerManager.jump("HeroUpgradePerviewPanel","SelectMergeHeroPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
    end

    function jumpToSelectUpdateHeroUIPanel()
        LayerManager.jump("HeroUpgradePerviewPanel","SelectUpgradeHeroUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
    end

    -- 返回素材颜色
    function getColor(colorId)
        local color = ""
        if self.heroBean.color == 0 then 
            color = "白色"
        elseif self.heroBean.color == 1 then
            color = "绿色"
        elseif self.heroBean.color == 2 then
            color = "蓝色"
        elseif self.heroBean.color == 3 then
            color = "紫色"
         elseif self.heroBean.color == 4 then
            color = "橙色"    
        end
        return color    
    end
    -- 下面标签颜色
    self.panel.show_info_txt:setString("需要4张  "..getColor(self.heroBean.color).."武将卡片  作为进阶材料")
	
	--取卡牌图片
    local data = para.heroList
    for i=1,4 do 
        if self.userHeroIdToDel[i] then
            local delHeroBean = DataManager.getHeroById(self.userHeroIdToDel[i])
            if delHeroBean then
        		local hero = GetHeroHead(delHeroBean)
        		hero:setScale(0.85)
        		panel.layer:addChild(hero)
        		hero:setPosition(panel["head_bg"..i]:getPosition())
            end
        else
			-- panel["head_bg"..i..""..i]:setVisible(false)
            -- panel["head_bg"..i]:setVisible(false)
			-- panel["head_bg"..i.."_btn"]:setVisible(false)
		end
        panel["head_bg"..i.."_btn"].item:registerScriptTapHandler(jumpToSelectMergeHeroPanel)
    end
    
	local tmpCard = HeroCard:New()
	tmpCard:Init(self.heroBean)
	tmpCard.card:setPosition(panel.hero_pic_bg:getPosition())
    panel.hero_pic_bg:setOpacity(0)
    panel.hero_pic_bg_btn:setOpacity(0)
    
    self.heroCard = tmpCard.card
    
    panel.hero_pic_bg_btn.item:registerScriptTapHandler(jumpToSelectUpdateHeroUIPanel)
	panel.layer:addChild(tmpCard.card)		 
    --panel.txt_succ_rate:setString("0%")--成功率
	
    self:showWaiting()
    NetReq.Hero_UpgradePre(self.userHeroId)

    
    function resetPerview()
        --panel.txt_succ_rate:setString("0%")--成功率
        
        --武将升级信息
        panel.txt_blood_from:setString(self.heroBean and self.heroBean.life or "0")
        panel.txt_blood_to:setString("+0")
        panel.txt_atk_from:setString(self.heroBean and self.heroBean.physicalAttack or "0")
        panel.txt_atk_to:setString("+0")
        panel.txt_def_from:setString(self.heroBean and self.heroBean.physicalDefense or "0")
        panel.txt_def_to:setString("+0")
        -- panel.skill_txt_1:setString(self.heroBean and self.heroBean.skillName1 or "")
        -- panel.skill_txt_2:setString(self.heroBean and self.heroBean.skillName2 or "")
        -- panel.skill_txt_3:setString(self.heroBean and self.heroBean.skillName3 or "")
        -- panel.skill_txt_4:setString(self.heroBean and self.heroBean.skillName4 or "")
        
    end
    
    --将武将预览信息置空
    resetPerview()
	
	panel.skill_txt_1:setVisible(false)
	panel.skill_txt_2:setVisible(false)
	panel.skill_txt_3:setVisible(false)
	panel.skill_txt_4:setVisible(false)
    
    
    function showPerViewAction(perHeroBean)
    
        --预览卡牌
		local tmpCard = HeroCard:New()
		tmpCard:Init(perHeroBean)
        self.panel.layer:addChild(tmpCard.card)
		tmpCard.card:setPosition(self.heroCard:getPosition())
        self.heroPerCard = tmpCard.card
    
        act_txt_blood_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_atk_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_def_to = ActionHelper.createFadeInFadeOutForever()
        act_hero_per_card = ActionHelper.createFadeInFadeOutDealyForever(nil,nil,3)
        
        self.act_hero_per_card = act_hero_per_card
        
        
        panel.txt_blood_to:runAction(act_txt_blood_to)
        panel.txt_atk_to:runAction(act_txt_atk_to)
        panel.txt_def_to:runAction(act_txt_def_to)
        self.heroPerCard:runAction(act_hero_per_card)
        self.heroCard.hero:setOpacity(0)
        
        -- if perHeroBean.skillName1 and string.len(perHeroBean.skillName1)>0  and perHeroBean.skillName1 ~= self.heroBean.skillName1 then
            -- act_skill_txt_1 = ActionHelper.createFadeInFadeOutForever()
            -- panel.skill_txt_1:setColor(ccc3(0,255,0))
            -- panel.skill_txt_1:runAction(act_skill_txt_1)
        -- end
        
        -- if perHeroBean.skillName2 and string.len(perHeroBean.skillName1)>0 and perHeroBean.skillName2 ~= self.heroBean.skillName2  then
            -- act_skill_txt_2 = ActionHelper.createFadeInFadeOutForever()
            -- panel.skill_txt_2:setColor(ccc3(0,255,0))
            -- panel.skill_txt_2:runAction(act_skill_txt_2)
        -- end
        
        -- if perHeroBean.skillName3 and string.len(perHeroBean.skillName1)>0 and perHeroBean.skillName3 ~= self.heroBean.skillName3  then
            -- act_skill_txt_3 = ActionHelper.createFadeInFadeOutForever()
            -- panel.skill_txt_3:setColor(ccc3(0,255,0))
            -- panel.skill_txt_3:runAction(act_skill_txt_3)
        -- end
        
        -- if perHeroBean.skillName4 and string.len(perHeroBean.skillName1)>0 and perHeroBean.skillName4 ~= self.heroBean.skillName4 then
            -- act_skill_txt_4 = ActionHelper.createFadeInFadeOutForever()
            -- panel.skill_txt_4:setColor(ccc3(0,255,0))
            -- panel.skill_txt_4:runAction(act_skill_txt_4)
        -- end
        
    end

    --升级成功动画回调：返回武将升级页
    local function upgradeSuccAnimCallback()
		 -- if self.isHeroUpdateUI and self.isHeroUpdateUI==true then
			LayerManager.jump("HeroUpgradePerviewPanel","HeroUpdatePanel",{userHeroId=self.userHeroId})
		 -- else
			-- LayerManager.jump("HeroUpgradePerviewPanel","HeroUpgradePanel",{userHeroId=self.userHeroId})
		 -- end
    end
    
    --播放动画
    local function showSuccAnim()
        --播放进阶成功动画
        local animSprite,action = ActionHelper.createFrameAnim("hero_upgrade")
        animSprite:runAction(action)
		animSprite:setPosition(panel.hero_pic_bg:getPosition())
		panel.layer:addChild(animSprite)
        
    
        --插入吞噬成功的文字动画
        if not panel.UpgradeSucTxt then
            panel.UpgradeSucTxt = CreateCCSprite("particle/jscg.png")	
        	panel.layer:addChild(panel.UpgradeSucTxt)
        end
        local sprite = panel.UpgradeSucTxt
        sprite:setPosition(ccp(240,480))
        sprite:setOpacity(0)
        sprite:runAction(ActionHelper.createFadeInMoveUpOneTime(upgradeSuccAnimCallback))
        
        --卡牌震动动画
        self.heroPerCard:stopAction(self.act_hero_per_card)
        self.heroPerCard:setOpacity(255)
        local arr = CCArray:create()
        arr:addObject(CCScaleTo:create(0.1,1.06))
        arr:addObject(CCScaleTo:create(0.1,1.00))
        arr:addObject(CCScaleTo:create(0.1,1.04))
        arr:addObject(CCScaleTo:create(0.1,1.00))
        arr:addObject(CCScaleTo:create(0.1,1.02))
        arr:addObject(CCScaleTo:create(0.1,1.00))
        self.heroPerCard:runAction(CCSequence:create(arr))
    end
    
    function showPerview(perHeroBean)
        if not perHeroBean then return end
        --panel.txt_succ_rate:setString(self.heroBean.upgradeRate)--成功率
        
        --武将升级信息
        panel.txt_blood_from:setString(self.heroBean.life)
        panel.txt_blood_to:setString("+"..(perHeroBean.life - self.heroBean.life))
        panel.txt_atk_from:setString(self.heroBean.physicalAttack)
        panel.txt_atk_to:setString("+"..(perHeroBean.physicalAttack - self.heroBean.physicalAttack))
        panel.txt_def_from:setString(self.heroBean.physicalDefense)
        panel.txt_def_to:setString("+"..(perHeroBean.physicalDefense - self.heroBean.physicalDefense))
        
        -- panel.skill_txt_1:setString(perHeroBean.skillName1 or "")
        -- panel.skill_txt_2:setString(perHeroBean.skillName2 or "")
        -- panel.skill_txt_3:setString(perHeroBean.skillName3 or "")
        -- panel.skill_txt_4:setString(perHeroBean.skillName4 or "")
        
        showPerViewAction(perHeroBean)
		WidgetHelper.createRotateFadeForever(self.panel.layer,137,390,'common/change_hero.png')
    end
	
	--进阶预览接口网络回调
	function HeroUpgradePerviewPanel_UpgradePreCallBack(perHero)	
        self:hideWaiting()
		if perHero then
            showPerview(perHero)
        else
            Tips("进阶预览读取失败! rc="..(rc or -1))	
		end
	end 
	
	--进阶接口网络回调
	function HeroUpgradePerviewPanel_UpgradeCallBack(rc)	
		self:hideWaiting()
        UIUtils.addCoverToShieldTouchEvent(self.panel.layer)
		if rc == 1000 or rc == 1001 then
            showSuccAnim()
		else	
			--进阶失败
			if rc == 2001 then
				Tips("武将等级不够噢，无法进阶！")	
			elseif rc == 2002 then
				Tips("进阶材料不够噢，无法进阶！")	
			elseif rc == 2003 then
				Tips("武将已达到顶级，无法进阶！")	
			elseif rc == 2004 then
				Tips("材料不足，无法进阶！")	
            elseif rc == 2005 then --TODO非100%进阶失败后，需特别提示，等产品响应中。。。
                Tips("武将进阶失败！")
			else
				Tips("武将进阶失败！")	
			end	
            LayerManager.jump("HeroUpgradePerviewPanel","HeroUpgradePanel",{userHeroId=self.userHeroId})					
		end
	end 
    
    
    --100%成功概率进阶
    local function HreoUpgPerview_upgrade_super()
        if self.userHeroIdToDel and #self.userHeroIdToDel ==4 then
    		self:showWaiting()
    		NetReq.Hero_upgrade(self.userHeroId,true,self.userHeroIdToDel)
        else
            Tips("主公，进阶材料不够噢！")
        end
    end

    --普通进阶
    local function HreoUpgPerview_upgrade()
        if self.userHeroIdToDel and #self.userHeroIdToDel ==4 then
    		self:showWaiting()
    		NetReq.Hero_upgrade(self.userHeroId,false,self.userHeroIdToDel)
        else
            Tips("主公，进阶材料不够噢！")
        end
    end
	
	--按钮绑定
	panel.button_txt_normal_upgrade_btn.item:registerScriptTapHandler(function() HreoUpgPerview_upgrade() BtnSoundEffect()  end)
	--panel.button_txt_super_upgrade_btn.item:registerScriptTapHandler(function() HreoUpgPerview_upgrade_super() BtnSoundEffect() end)
	
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step16)

    --帮助
    local help_btn =  WidgetHelper.createRaiders(3)
    self.panel.layer:addChild(help_btn)

    return panel
end

--退出
function HeroUpgradePerviewPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroUpgradePerviewPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function HeroUpgradePerviewPanel:Show()
	self.panel.layer:setVisible(true)
end

function HeroUpgradePerviewPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function HeroUpgradePerviewPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
