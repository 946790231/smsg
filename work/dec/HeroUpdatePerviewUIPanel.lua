--武将升级预览逻辑
--wurui
--

HeroUpdatePerviewUIPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
heroBean,
heroCard,
touchHeadImgs={},--触摸头像
contentLayer=nil,
}

function HeroUpdatePerviewUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroUpdatePerviewUIPanel:Create(para)
	local p_name = "HeroUpdatePerviewUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
    
    self.userHeroId = para and para.userHeroId
    self.userHeroIdToDel = para and para.userHeroIdToDel
    
    --将自己从被吞噬列表中排除
    if self.userHeroIdToDel then
        for i=#self.userHeroIdToDel,1,-1 do 
            if self.userHeroIdToDel[i] == self.userHeroId then
             table.remove(self.userHeroIdToDel, i)
            end
        end
    end

	if para then
        function jumpToSelectUpdateHeroUIPanel()
            LayerManager.jump("HeroUpdatePerviewUIPanel","SelectUpdateHeroUIPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        end
        
        function jumpToSelectEngulfHeroPanel()
            LayerManager.jump("HeroUpdatePerviewUIPanel","SelectEngulfHeroPanel",{userHeroId=self.userHeroId,userHeroIdToDel=self.userHeroIdToDel})
        end

		--根据ID取武将数据
		self.heroBean = DataManager.getHeroById(self.userHeroId)
		
		--取卡牌图片
        local data = para.heroList
		local size=panel.info_yulan_bar:getContentSize()
		self.contentLayer=CCLayer:create()
		
		local scrollView=CCScrollView:create()
		scrollView:setDirection(0)
		scrollView:setContainer(self.contentLayer)
		panel.layer:addChild(scrollView)
		scrollView:setPosition(ccp(panel.info_yulan_bar:getPositionX()-size.width/2+20,panel.info_yulan_bar:getPositionY()-size.height/2)) 
        scrollView:setViewSize(CCSizeMake(size.width-40,size.height)) 

		
		--筛选数据保存
		local heroImgs={}
		
		--循环筛选
        for i=1,#self.userHeroIdToDel do 
            if self.userHeroIdToDel[i] then
                local delHeroBean = DataManager.getHeroById(self.userHeroIdToDel[i])
                if delHeroBean then
					local heroData={}
					heroData.hero=delHeroBean
					if #heroImgs==0 then
						heroData.num=1
						table.insert(heroImgs,heroData)
					else
						local isAdd=true
						for j=1,#heroImgs do
							if heroImgs[j].hero.imgId==delHeroBean.imgId then
								heroImgs[j].num=heroImgs[j].num+1
								isAdd=false
							end
						end
						if isAdd then
							heroData.num=1
							table.insert(heroImgs,heroData)
						end
					end
					-- addSameHeroBeanAndNum(delHeroBean)
            		-- local hero = GetHeroHead(delHeroBean)
					-- heroData.hero=hero
            		-- hero:setScale(0.85)
					-- contentLayer:addChild(hero)
            		-- hero:setPosition(hero:getContentSize().width/2+hero:getContentSize().width*(i-1),hero:getContentSize().height/2)
                    -- contentLayer:setContentSize(CCSizeMake(hero:getContentSize().width*i,hero:getContentSize().height))
                    -- panel["head_bg"..i.."_btn"].item:registerScriptTapHandler(jumpToSelectEngulfHeroPanel)
                else
                    cclog("cannot found hero id="..self.userHeroIdToDel[i])
                end
            else
				-- panel["head_bg"..i..""..i]:setVisible(false)
                -- panel["head_bg"..i]:setVisible(false)
				-- panel["head_bg"..i.."_btn"]:setVisible(false)
            end
        end
		--根据筛选的数据创建武将头像和数量显示
		for i=1,#heroImgs do
			--头像
			local hero = GetHeroHead(heroImgs[i].hero)
            hero:setScale(0.85)
			self.contentLayer:addChild(hero)
			local x,y=hero:getContentSize().width/2+(hero:getContentSize().width+50)*(i-1),hero:getContentSize().height/2
            hero:setPosition(ccp(x,y))
			table.insert(self.touchHeadImgs,hero)
			--创建头像点击事件按钮
			-- local buttonImg=createMenuItem("common/head_color_01.png", "common/head_color_01.png",x,y)
			-- buttonImg:setAnchorPoint(ccp(0,0))
			-- contentLayer:addChild(buttonImg)
			-- buttonImg:setScale(0.85)
			-- buttonImg.item:registerScriptTapHandler(jumpToSelectEngulfHeroPanel)
			
			--数量
			local labelNum=CCLabelBMFont:create("X"..heroImgs[i].num,"fnt/num_16_infor.fnt")
			labelNum:setPosition(ccp(x+hero:getContentSize().width/2+labelNum:getContentSize().width/2,y-hero:getContentSize().height/2+labelNum:getContentSize().height))
			self.contentLayer:addChild(labelNum)
				
            self.contentLayer:setContentSize(CCSizeMake((hero:getContentSize().width+50)*i,hero:getContentSize().height))
			
		end
		
	
        
		local tmpCard = HeroCard:New()
		tmpCard:Init(self.heroBean)
		tmpCard.card:setPosition(panel.hero_pic_bg:getPosition())
        panel.hero_pic_bg:setOpacity(0)
        panel.hero_pic_bg_btn:setOpacity(0)
        
        
        local hero_level_to = CCLabelBMFont:create("0","fnt/add_num_16.fnt")
        tmpCard.card:addChild(hero_level_to)
        hero_level_to:setAnchorPoint(ccp(0.5,0.5))
        hero_level_to:setPosition(tmpCard.card.lv_txt:getPosition())
        hero_level_to:setVisible(false)
        
        self.heroCard = tmpCard.card
        self.heroCard.hero_level_to = hero_level_to

        
        panel.hero_pic_bg_btn.item:registerScriptTapHandler(jumpToSelectUpdateHeroUIPanel)
        
		panel.layer:addChild(tmpCard.card)		 
		
		panel.txt_silver:setString("")	--升级消耗的银币
		
		self:showWaiting()
		NetReq.Hero_devourPre(self.userHeroId,self.userHeroIdToDel)
	end	
    
    function resetPerview()
        --银币
        panel.txt_silver:setString("-0")
        
        --武将升级信息
        panel.txt_blood_from:setString(self.heroBean and self.heroBean.life or "0")
        panel.txt_blood_to:setString("+0")
        panel.txt_atk_from:setString(self.heroBean and self.heroBean.physicalAttack or "0")
        panel.txt_atk_to:setString("+0")
        panel.txt_def_from:setString(self.heroBean and self.heroBean.physicalDefense or "0")
        panel.txt_def_to:setString("+0")
        panel.hero_exp_info:setString(self.heroBean and self.heroBean.exp_info or 0)
        panel.hero_exp_progress_frontground:setPercentage(self.heroBean and self.heroBean.exp_percentage or 0)
        
    end
    
    --将武将预览信息置空
    resetPerview()
    
    function showPerViewAction(perHeroBean)
        local nextLevelExp = DataManager.getExpByHeroLevel(self.heroBean.level+1)
        local curLevelExp = DataManager.getExpByHeroLevel(self.heroBean.level)
        local percentage_from = (self.heroBean.exp-curLevelExp)*100 / (nextLevelExp - curLevelExp)
        local percentage_to = (perHeroBean.exp-curLevelExp)*100 / (nextLevelExp - curLevelExp)
        if percentage_to > 100 then percentage_to = 100 end
        local function toNumber(n)
			if n>=10000 then
				n=math.ceil(n/10000).."W"
			end
			return n
		end
        local exp_info_from = toNumber(self.heroBean.exp-curLevelExp).."/"..toNumber(nextLevelExp - curLevelExp)
        local exp_info_to = toNumber(perHeroBean.exp-curLevelExp).."/"..toNumber(nextLevelExp - curLevelExp)
        
        local level_from = self.heroBean.level
        local level_to = perHeroBean.level
        
        self.heroCard.hero_level_to:setString(perHeroBean.level)
    
        act_txt_silver = ActionHelper.createFadeInFadeOutForever()
        act_txt_blood_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_atk_to = ActionHelper.createFadeInFadeOutForever()
        act_txt_def_to = ActionHelper.createFadeInFadeOutForever()
        act_hero_exp_info = ActionHelper.createFadeInFadeOutForever()
        

        local arr = CCArray:create()
        arr:addObject(CCFadeIn:create(0.5))
        arr:addObject(CCCallFuncN:create(function()
            panel.hero_exp_progress_frontground:setPercentage(percentage_from)
            panel.hero_exp_info:setString(exp_info_from)
            self.heroCard.lv_txt:setVisible(true)
            self.heroCard.hero_level_to:setVisible(false)
            end))
        arr:addObject(CCFadeOut:create(0.5))
        arr:addObject(CCCallFuncN:create(function()
            panel.hero_exp_progress_frontground:setPercentage(percentage_to) 
            panel.hero_exp_info:setString(exp_info_to)
            self.heroCard.lv_txt:setVisible(false)
            self.heroCard.hero_level_to:setVisible(true)
            end))

        act_hero_exp_progress = CCRepeatForever:create(CCSequence:create(arr))
        
        panel.txt_silver:runAction(act_txt_silver)
        panel.txt_blood_to:runAction(act_txt_blood_to)
        panel.txt_atk_to:runAction(act_txt_atk_to)
        panel.txt_def_to:runAction(act_txt_def_to)
        panel.hero_exp_info:runAction(act_hero_exp_info)
        panel.hero_exp_progress:runAction(act_hero_exp_progress)
        
        
    end
    
    function showPerview(perHeroBean,silver)
        if not perHeroBean then return end
        
        local nextLevelExp = DataManager.getExpByHeroLevel(self.heroBean.level+1)
        local curLevelExp = DataManager.getExpByHeroLevel(self.heroBean.level)
        local percentage_from = (self.heroBean.exp-curLevelExp)*100 / (nextLevelExp - curLevelExp)
        local percentage_to = (perHeroBean.exp-curLevelExp)*100 / (nextLevelExp - curLevelExp)
        if percentage_to > 100 then percentage_to = 100 end
        
        local exp_info_from = (self.heroBean.exp-curLevelExp).."/"..(nextLevelExp - curLevelExp)
        local exp_info_to = (perHeroBean.exp-curLevelExp).."/"..(nextLevelExp - curLevelExp)
        
        --银币
        panel.txt_silver:setString("-"..silver)
        
        --武将升级信息
        panel.txt_blood_from:setString(self.heroBean.life)
        panel.txt_blood_to:setString("+"..(perHeroBean.life - self.heroBean.life))
        panel.txt_atk_from:setString(self.heroBean.physicalAttack)
        panel.txt_atk_to:setString("+"..(perHeroBean.physicalAttack - self.heroBean.physicalAttack))
        panel.txt_def_from:setString(self.heroBean.physicalDefense)
        panel.txt_def_to:setString("+"..(perHeroBean.physicalDefense - self.heroBean.physicalDefense))
        panel.hero_exp_info:setString(exp_info_from or 0)
        panel.hero_exp_progress_frontground:setPercentage(percentage_from)
        
        --显示预览动画
        showPerViewAction(perHeroBean)
		WidgetHelper.createRotateFadeForever(self.panel.layer,137,390,'common/change_hero.png')
    end
    
    --升级成功动画回调：返回武将升级页
    local function upgradeSuccAnimCallback()
        LayerManager.jump("HeroUpdatePerviewUIPanel","HeroUpdatePanel",{userHeroId=self.userHeroId})
    end
    
    --播放动画
    local function showSuccAnim()
        --播放吞噬成功动画
        local animSprite,action = ActionHelper.createFrameAnim("hero_update")
        animSprite:runAction(action)
		animSprite:setPosition(panel.hero_pic_bg:getPosition())
		panel.layer:addChild(animSprite)
        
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
        if not panel.UpdateSucTxt then
            panel.UpdateSucTxt = CreateCCSprite("particle/tscg.png")	
        	panel.layer:addChild(panel.UpdateSucTxt)
        end
        local sprite = panel.UpdateSucTxt
        sprite:setPosition(ccp(240,480))
        sprite:setOpacity(0)
        
        sprite:runAction(ActionHelper.createFadeInMoveUpOneTime(upgradeSuccAnimCallback))
        
		-- panel.layer:removeChildByTag(1001,true)
    end
	
	--升级预览接口网络回调
	function HeroUpdatePerviewUIPanel_updatePreCallBack(rc,hero,silver)	
        self:hideWaiting()
		if rc == 1000 then
            showPerview(hero,silver)
        else
            Tips("升级预览读取失败!")	
		end
	end 
	
	local function CoverToShieldTouchEvent()
		local layer=CCLayer:create()
		layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
		layer:setTouchEnabled(true)
		panel.layer:addChild(layer)
	end
	

	
	--升级接口网络回调
	function HeroUpdatePerviewUIPanel_updateCallBack(rc)	
		self:hideWaiting()
        -- UIUtils.addCoverToShieldTouchEvent(self.panel.layer)
		
		if rc == 1000 or rc == 1001 then
            --屏蔽事件
			CoverToShieldTouchEvent()
            showSuccAnim()
		else	
			--升级失败			
			if rc == 2001 then
				Tips("武将不存在!")		
			elseif rc == 2002 then
				Tips("无法吞噬已上阵武将！")		
			elseif rc == 2003 then
				Tips("无法吞噬穿戴装备的武将！")		
			elseif rc == 2004 then
				Tips("银币不够了，无法升级！")		
			elseif rc == 2005 then
				Tips("武将已是当前品质最高等级！")		
			elseif rc == 2006 then
				Tips("武将等级不能超过用户等级！")	
			elseif rc == 2007 then
				Tips("武将被锁定，不能吞噬！")				
			else
				Tips("升级失败!")	
			end	
            LayerManager.jump("HeroUpdatePerviewUIPanel","HeroUpdatePanel",{userHeroId=self.userHeroId})					
		end
	end 
    
    function doNetReq()
        self:showWaiting() 
        NetReq.Hero_devour(self.userHeroId, self.userHeroIdToDel) 
    end
    
    function HeroUpdatePerviewUIPanel_DoUpdate()
        panel.start_update_btn.item:setEnabled(false) 
        doNetReq() 
    end
	
	--按钮绑定
	panel.start_update_btn.item:registerScriptTapHandler(function() HeroUpdatePerviewUIPanel_DoUpdate() BtnSoundEffect()end)
	
	local isMove=false
	local curPos={x=0,y=0}
	function HeroUpdatePerviewUIPanel_Ontouch(e,x,y)
		-- cclog("x:"..x)
		if e=="began" then
			isMove=false
			curPos.x=x
			curPos.y=y
		elseif e=="moved" then
			if math.abs(x-curPos.x)>=3 then
				isMove=true
			end
		else
			-- cclog("end")
			if isMove==false then
				local cX,cY=self.contentLayer:convertToNodeSpace(ccp(x,y)).x,self.contentLayer:convertToNodeSpace(ccp(x,y)).y
				-- cclog("cX:"..cX)
				for i=1,#self.touchHeadImgs do
					if self.touchHeadImgs[i] then
						local head=tolua.cast(self.touchHeadImgs[i],"CCSprite")
						if head and head:boundingBox():containsPoint(ccp(cX,cY)) then
							jumpToSelectEngulfHeroPanel()
						end
					end
				end
			end
		end
		return true
	end
	
	local moveLeftAction = ActionHelper.createMoveActionForever(-3,0)
	panel.arrow_next1:runAction(moveLeftAction)
	
	local moveRightAction = ActionHelper.createMoveActionForever(3,0)
	panel.arrow_next2:runAction(moveRightAction)
	

    return panel
end

--退出
function HeroUpdatePerviewUIPanel:Release()
	if self.panel then
		
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self.touchHeadImgs={}
		self = nil
	end
end

--隐藏
function HeroUpdatePerviewUIPanel:Hide()
	self.panel.layer:setVisible(false)
	self.panel.layer:setTouchEnabled(false)
end

--显示
function HeroUpdatePerviewUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HeroUpdatePerviewUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function HeroUpdatePerviewUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function HeroUpdatePerviewUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
