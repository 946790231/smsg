--武将魔化
--wurui
--

HeroGhostPreviewPanel = {
panel = nil,
userHeroId,--选择升级的武将ID
userHeroIdToDel,--要吞噬的武将
perHeroBean,
}


function HeroGhostPreviewPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function HeroGhostPreviewPanel:Create(para)
	local p_name = "HeroGhostPreviewUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	self.panel.button_sure:setVisible(false)
	self.panel.button_sure_btn:setVisible(false)
	local tmpCard
	
	
	
	if para and para.userHeroId then
		self.userHeroId = para.userHeroId
		self.userHeroIdToDel = DataManager.getHeroById(self.userHeroId)
		require("CardManager")
		--取武将卡牌
		if self.userHeroIdToDel then
			tmpCard = HeroCard:New()
			tmpCard:Init(self.userHeroIdToDel)
			tmpCard.card:setPosition(self.panel.button_heroCardBox_btn:getPosition())
			self.panel.layer:addChild(tmpCard.card)
            self.panel.button_heroCardBox_btn:setOpacity(0)
			self.heroCard=tmpCard.card
		end
	end		
	local function HeroGhostPreviewPanel_ShowDialogCallBack(i)
		if i ==1 then
			self:showWaiting()
			if para.from == "SelectGhostMaterialPanel" then
				-- 相同武将转生请求
				NetReq.Hero_heroTransform(self.userHeroId,para.list)
			else
				-- 契约转生请求
				NetReq.Hero_contractTransform(self.userHeroId)
			end
		end
	end
	
	--确认弹框
	local function HeroGhostPreviewPanel_ShowDialog()
	
		--读取转生数据
		local reData=DataManager.getRegenerateFilterByUserHeroId(self.userHeroIdToDel.systemHeroId)
		local num=DataManager.getToolById(Constant.tool_id_ghost).toolNum or 0
		if num<reData.pillNum then
			Tips("主公，您的转生丹还没凑到100呢")
			return 
		else
			if para.from == "SelectGhostMaterialPanel" then
				local data = DataManager.getGhostSameHeros(self.userHeroIdToDel) or {}
				if para.list and #para.list <reData.heroNum then
					if #data>0 then
					Tips("主公，您没有选择相同武将")
					else
					Tips("主公，您没有该相同的武将")
					end
					return
				end
			else
				local contractNum=DataManager.getToolById(Constant.tool_id_ghost_fragment).toolNum or 0
				if  contractNum<reData.contractNum then
					Tips("主公，您的魔之合约不足哦")
					return
				end
			end
		end
		DialogPanel.ShowMsg("武将将会从100级变成1级，基础属性将会得到更高的提升。您确定魔化吗？",1, HeroGhostPreviewPanel_ShowDialogCallBack)
	end
	
	--转生成功动画
	local  function HeroGhostPreviewPanel_SuccAnimation()
		
		-- self.heroPerCard:stopAction(self.act_hero_per_card)
		self.heroPerCard:removeFromParentAndCleanup(true)
		
		-- self.heroPerCard:setVisible(false)
		
		 --加黑色半透明层
		local tmpLayer = createTranslucentLayerByValue(200)
		self.panel.layer:addChild(tmpLayer)
		
		tmpLayer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
		tmpLayer:setTouchEnabled(true)
		
		local hero = DataManager.getHeroBySystemHeroId(self.userHeroIdToDel.systemHeroId)
		local heroPre = DataManager.getHeroBySystemHeroId(self.perHeroBean.systemHeroId)
		
		local sprite=CreateCCSprite(ResourcesManager.getHero(hero.cardId))
		sprite:setPosition(ccp(240,400))
		
		-- local spriteAction=CCOrbitCamera:create(1,1,0,0,1200,0,0)
		
		local arr=CCArray:create()
		arr:addObject(CCEaseSineIn:create(CCOrbitCamera:create(1,1,0,0,1200,0,0)))
		
		arr:addObject(CCCallFunc:create(function()
			sprite:removeFromParentAndCleanup(true)
			local spritePre=CreateCCSprite(ResourcesManager.getHero(heroPre.cardId))
			spritePre:setPosition(ccp(240,400))
			self.panel.layer:addChild(spritePre)
			spritePre:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(2),
			CCCallFunc:create(
			function()
				--魔化完成
				spritePre:removeFromParentAndCleanup(true)
				tmpLayer:removeFromParentAndCleanup(true)
				
				
				self.panel.txt_blood_from:setString(self.panel.txt_blood_to:getString() or "0")
				self.panel.txt_atk_from:setString(self.panel.txt_atk_to:getString()  or "0")
				self.panel.txt_def_from:setString(self.panel.txt_def_to:getString()  or "0")
				
				self.panel.txt_blood_from:setColor(ccc3(247,224,108))
				self.panel.txt_atk_from:setColor(ccc3(247,224,108))
				self.panel.txt_def_from:setColor(ccc3(247,224,108))
				
				self.panel.txt_atk_to:setVisible(false)
				self.panel.txt_def_to:setVisible(false)
				self.panel.txt_blood_to:setVisible(false)
				
				self.panel.arr1:setVisible(false)
				self.panel.arr2:setVisible(false)
				self.panel.arr3:setVisible(false)
				
				self.panel.txt_msg:setVisible(false)
				self.panel.txt_succ:setVisible(true)
				
				
				local tmpCard = HeroCard:New()
				tmpCard:Init(self.perHeroBean)
				self.panel.layer:addChild(tmpCard.card)
				tmpCard.card:setPosition(self.heroCard:getPosition())
				
				-- self.heroPerCard:setVisible(true)
				-- self.heroPerCard:setOpacity(255)
				
				self.panel.btn_back_btn:setVisible(false)
				self.panel.btn_back:setVisible(false)
				self.panel.button_ghost_btn:setEnabled(false)
				self.panel.button_ghost_btn.item:setEnabled(false)
				
				self.panel.button_ghost:setVisible(false)
				self.panel.button_ghost_btn:setVisible(false)
				
				self.panel.button_sure:setVisible(true)
				self.panel.button_sure_btn:setVisible(true)
			end
			)))
			
			-- spritePre:runAction(CCOrbitCamera:create(1,1,0,0,360,0,0))
			
			local outSprite,outAction=ActionHelper.createFrameAnim("hero_ghost_out")
			outSprite:setPosition(ccp(240,400))
			self.panel.layer:addChild(outSprite)
			outSprite:runAction(CCSequence:createWithTwoActions(outAction,
			CCCallFunc:create(
			function()
				outSprite:removeFromParentAndCleanup(true)
			end
			)))
			
		end))
		
		self.panel.layer:addChild(sprite)
		sprite:runAction(CCSequence:create(arr))
		-- local spritePre=CreateCCSprite(ResourcesManager.getHero(hero.cardId))
		
		
		
		local inSprite,inAction=ActionHelper.createFrameAnim("hero_ghost_in")
		inSprite:setPosition(ccp(240,400))
		self.panel.layer:addChild(inSprite)
		inSprite:runAction(inAction)


       PerformWithDelay(scene,4,function () 
               local heroBean=DataManager.getHeroById(self.userHeroId)
			   require("ShowOffUIPanel")
               local sp = ShowOffUIPanel:New()
               local panel = sp:Create({head="今天终于把武将"..heroBean.heroName.."转生为魔将啦，争霸天下，舍我其谁！！，超强成长，超炫技能！！"})
               
               self.panel.layer:addChild(panel.layer)
            end ) --延迟显示分享

	end
	
	--预览动画
	local  function HeroGhostPreviewPanel_HeroTransformPreAnimation(perHeroBean)
		self.perHeroBean=perHeroBean
		local tmpCard = HeroCard:New()
		tmpCard:Init(perHeroBean)
        self.panel.layer:addChild(tmpCard.card)
		tmpCard.card:setPosition(self.heroCard:getPosition())
		
		-- tmpCard.card:setPosition(ccp(300,340))
        self.heroPerCard = tmpCard.card
		-- self.heroPerCard:setVisible(false)
    
        act_txt_blood_to = ActionHelper.createFadeInFadeOutDealyForever(nil,nil,1)
        act_txt_atk_to = ActionHelper.createFadeInFadeOutDealyForever(nil,nil,1)
        act_txt_def_to = ActionHelper.createFadeInFadeOutDealyForever(nil,nil,1)
        act_hero_per_card = ActionHelper.createFadeInFadeOutDealyForever(nil,nil,1)
        -- act_hero_per_card=ActionHelper.createFadeInFadeOutForever()
        self.act_hero_per_card = act_hero_per_card
        
        
        self.panel.txt_blood_to:runAction(act_txt_blood_to)
        self.panel.txt_atk_to:runAction(act_txt_atk_to)
        self.panel.txt_def_to:runAction(act_txt_def_to)
		
        self.heroPerCard:runAction(act_hero_per_card)
        -- self.heroPerCard:setOpacity(0)
		local cardChilds=self.heroPerCard:getChildren()
		-- CCLuaLog("cardChilds:"..cardChilds:count())
		for i=0,cardChilds:count()-1 do
			local node=tolua.cast(cardChilds:objectAtIndex(i),"CCNode")
			if node then
				local act=ActionHelper.createFadeInFadeOutDealyForever(nil,nil,1)
				-- node:setOpacity(0)
				node:runAction(act)
			end
		end
		
		
		
		-- HeroGhostPreviewPanel_SuccAnimation()
	end
	
	
	
	
	
	--显示结果提示
	local function showTips(msgObj)
		if msgObj.rc==1000 then
			-- Tips("转生成功")
			
			if msgObj.dt.hero then
				--更新武将
				DataManager.UpdateHeroInfo(msgObj.dt.hero)
				cclogtab(msgObj.dt.hero)
				-- local heroBean=msgObj.dt.hero
				
				HeroGhostPreviewPanel_SuccAnimation()

             

			else
				Tips("无武将数据!")
			end
			
			
			
		elseif msgObj.rc==2001 then
			Tips("武将不满足下列转生条件：1）品质为5，等级达到100级，3）五星武将")
		elseif msgObj.rc==2002 then
			Tips("武将等级不足")
		elseif msgObj.rc==2003 then
			Tips("武将没有转生数据")
		elseif msgObj.rc==2004 then
			Tips("转生丹数量不足")
		elseif msgObj.rc==2005 then
			Tips("魔之合约数量不足")
		elseif msgObj.rc==2006 then
			Tips("武将数量不足")
		else
			Tips("转生失败:RC="..msgObj.rc)
		end
		self:hideWaiting()
		
		
	end
	
	
	 function resetPerview()
        
        --武将升级信息
        self.panel.txt_blood_from:setString(self.userHeroIdToDel and self.userHeroIdToDel.life or "0")
        self.panel.txt_blood_to:setString("0")
        self.panel.txt_atk_from:setString(self.userHeroIdToDel and self.userHeroIdToDel.physicalAttack or "0")
        self.panel.txt_atk_to:setString("0")
        self.panel.txt_def_from:setString(self.userHeroIdToDel and self.userHeroIdToDel.physicalDefense or "0")
        self.panel.txt_def_to:setString("0")
    end
    
    --将武将预览信息置空
    resetPerview()
	
	
	
	
	
	--预览结果回调
	function HeroGhostPreviewPanel_HeroTransformPreRq(msgObj)
		if msgObj.rc==1000 then
			-- cclogtab(msgObj.dt.hero)
			local heroBean=msgObj.dt.hero
			self.panel.txt_blood_to:setString(heroBean and heroBean.hp or "0")
			self.panel.txt_atk_to:setString(heroBean and heroBean.pha or "0")
			self.panel.txt_def_to:setString(heroBean and heroBean.phd or "0")
			
			
			HeroGhostPreviewPanel_HeroTransformPreAnimation(DataTranslater.tranHero(msgObj.dt.hero))
		else
			Tips("转生数据预览失败")
		end
		self:hideWaiting()
	end
	
	--契约转生结果回调
	function HeroGhostPreviewPanel_ContractTransformRq(msgObj)
		if msgObj.rc==1000 then
			if msgObj.dt.hero then
				local heroBean=DataManager.getHeroById(msgObj.dt.hero.uhid)
                



				local reData=DataManager.getRegenerateFilterByUserHeroId(heroBean.systemHeroId)
				--转生丹
				DataManager.removeToolListAfterMerge(Constant.tool_id_ghost,reData.pillNum)
				-- DataManager.insertToolById(Constant.tool_id_ghost,-reData.pillNum)
				--契约数
				DataManager.removeToolListAfterMerge(Constant.tool_id_ghost_fragment,reData.contractNum)
				-- DataManager.insertToolById(Constant.tool_id_ghost_fragment,-reData.contractNum)
				
				

			end
		end
		showTips(msgObj)
		
	end
	--相同转生结果回调
	function HeroGhostPreviewPanel_HeroTransformRq(msgObj)
		if msgObj.rc==1000 then
			if msgObj.dt.hero then
				local heroBean=DataManager.getHeroById(msgObj.dt.hero.uhid)
				local reData=DataManager.getRegenerateFilterByUserHeroId(heroBean.systemHeroId)
				-- cclog("reData.pillNum:"..reData.pillNum)
				--转生丹
				DataManager.removeToolListAfterMerge(Constant.tool_id_ghost,reData.pillNum)
				--DataManager.insertToolById(Constant.tool_id_ghost,-reData.pillNum)
				
			else
				Tips("删除失败！")
			end
			--删除武将
			if msgObj.dt.uhids then
        		for i=1, #msgObj.dt.uhids do
					if	msgObj.dt.uhids[i] then
						DataManager.RemoveHeroById(msgObj.dt.uhids[i])
					end
        		end
			end
		elseif msgObj.rc==2007 then
			Tips("转生失败，转生材料被锁定")
		end
		showTips(msgObj)
		
	end

	--返回绑定
	self.panel.btn_back_btn.item:registerScriptTapHandler(function() LayerManager.back("HeroGhostPreviewPanel",para.from,{userHeroId = self.userHeroId}) end)
	
	self.panel.button_sure_btn.item:registerScriptTapHandler(function() LayerManager.jump("HomePanel","HomePanel") end)
	
	--魔化按钮
	self.panel.button_ghost_btn.item:registerScriptTapHandler(function()
		HeroGhostPreviewPanel_ShowDialog()
		
	end)

	--帮助
	--local help_btn =  WidgetHelper.createRaiders(2)
	--self.panel.layer:addChild(help_btn)
	--注册帮助监听
	
	
	
	--发送预览请求
	self:showWaiting()
	NetReq.Hero_transformPre(self.userHeroId)

    return self.panel
end

--退出
function HeroGhostPreviewPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroGhostPreviewPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
	end	
end

--显示
function HeroGhostPreviewPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function HeroGhostPreviewPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function HeroGhostPreviewPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
