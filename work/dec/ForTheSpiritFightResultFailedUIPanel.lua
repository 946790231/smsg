--战斗结果失败页
--looming
--

ForTheSpiritFightResultFailedUIPanel = {
panel=nil,
forcesId=1,
sceneId=1,
panelList=nil,
containerLayer=nil,
}


function ForTheSpiritFightResultFailedUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ForTheSpiritFightResultFailedUIPanel:refreshUI()
    local posx = 240
    local posy = -31
    local height = 0
    local tujian = nil
    for i,v in ipairs(self.panelList) do
        --设置推荐
        if v:getSta() == 1 and tuijian == nil then 
           tuijian = v
           v:setRecommand()
        end
        local content = v:getContent()
        content:setPosition(posx,posy-height)
        height = height + v:getContentHeight()
    end

    for i,v in ipairs(self.panelList) do
         local content = v:getContent()
        content:setPosition(content:getPositionX(),content:getPositionY()+height)
    end
    tuijian = nil
    self.containerLayer:setContentSize(CCSizeMake(480,height))
    self.containerLayer:setPosition(0,454-height)
    
end

--初始化入口
function ForTheSpiritFightResultFailedUIPanel:Create(para)
    local p_name = "FightResultFailedUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    self.panelList = {}

    local containerLayer = CCLayer:create()
    self.containerLayer = containerLayer

    local scroll_view = CCScrollView:create()

    scroll_view:setViewSize(CCSizeMake(480,454))  
    scroll_view:setDirection(1) -- 方向
    scroll_view:setTouchEnabled(true)  
    scroll_view:setPosition(0,105)
    scroll_view:setAnchorPoint(ccp(0,-1))

    self.panel.layer:addChild(scroll_view)

    scroll_view:setContainer(containerLayer)
    
    require('ForTheSpritFightResultFailed_heroUIPanel')
    local heroPanelc = ForTheSpritFightResultFailed_heroUIPanel:New()
    local heroPanel = heroPanelc:Create({parent=self,uhid=DataManager.getBattleUhid()})
    containerLayer:addChild(heroPanel.layer)
    table.insert(self.panelList,heroPanelc)
    
    require('FightResultFailed_equipmentUIPanel')
    local equipmentPanelc = FightResultFailed_equipmentUIPanel:New()
    local equipmentPanel = equipmentPanelc:Create({parent=self,uhid=DataManager.getBattleUhid()})
    containerLayer:addChild(equipmentPanel.layer)
    table.insert(self.panelList,equipmentPanelc)

    -- require('FightResultFailed_wineUIPanel')
    -- local winePanelc = FightResultFailed_wineUIPanel:New()
    -- local winePanel = winePanelc:Create({parent=self})
    -- containerLayer:addChild(winePanel.layer)
    -- table.insert(self.panelList,winePanelc)

    require('FightResultFailed_playerUIPanel')
    local playerPanelc = FightResultFailed_playerUIPanel:New()
    local playerPanel = playerPanelc:Create({parent=self})
    containerLayer:addChild(playerPanel.layer)
    table.insert(self.panelList,playerPanelc)

    self:refreshUI()
    



    local layer = panel.layer
    local fightResult = para.fightResult
    self.forcesId = fightResult.forcesId --怪物部队ID
    self.sceneId = DataManager.getSceneId(self.forcesId) --怪物场景id
    self.uhid = DataManager.getBattleUhid()
    
	local function failAction()
        --增加升级                            
        local failaction = self.panel.failaction
        failaction:setVisible(true)
        local winSize = DirectorGetWinSize()
        local arr = CCArray:create()
        local scale = CCScaleTo:create(0.1,2)
        local _delay = CCDelayTime:create(0.4)
        local scale2 = CCScaleTo:create(0.1,1)
        arr:addObject(scale)
        arr:addObject(_delay)
        arr:addObject(scale2)
        local sq = CCSequence:create(arr)
        failaction:runAction(sq)
    end
	if fightResult.result == 2 then
		local sprite = CreateCCSprite("9.3.FightResult/title_fight_draw.png") 
		self.panel.title_fight:setTexture(sprite:getTexture())
		failAction()
	else
		local sprite = CreateCCSprite("9.3.FightResult/title_fight_failed.png") 
		self.panel.title_fight:setTexture(sprite:getTexture())
	end
    local dropList = para.dropList or {}
    if type(dropList)=='string' then
        cclog("EROR! ForTheSpiritFightResultFailedUIPanel dropList is a string")
    end

	
    local layer = self.panel.layer
    local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)

    
    local function ForTheSpiritFightResultFailedUIPanel_Callback_on_button_sure_clicked()
		BtnSoundEffect() 
        self:Hide() 
        self:Release() 
		--跳转到怪物部队页
       if DataManager.isInEliteCampaignScene(self.forcesId) then --精英副本
            LayerManager.jump("ForTheSpiritFightResultFailedUIPanel","CampaignEliteUIPanel")
       elseif DataManager.isInActivityCampaignScene(self.forcesId) then --活动副本
            LayerManager.jump("ForTheSpiritFightResultFailedUIPanel","CampaignDuplicateUIPanel",{sceneId=self.sceneId})
       elseif DataManager.isInNormalCampaignScene(self.forcesId) then --普通副本
            LayerManager.jump("ForTheSpiritFightResultFailedUIPanel","CampaignUIPanel",{sceneId=self.sceneId,isOpenNewForce=false})
       elseif DataManager.isInTowerMap(self.forcesId) then --转生塔
            LayerManager.jump("ForTheSpiritFightResultFailedUIPanel","CampaignEliteBabelUIPanel",{isOpenNewForce=false})
       elseif DataManager.isInBossFight(self.forcesId) then
            LayerManager.jump("ForTheSpiritFightResultFailedUIPanel","CampaignEliteUIPanel")
       elseif DataManager.isGodFight(self.forcesId) then
            local hero = DataManager.getHeroById(self.uhid)
            if not hero then cclog("function FightResultUIPanel_Callback_on_button_sure_clicked has a nil value(hero)") return end
            local define = StaticDataManager.getSystemDeifyDefineInfoByHeroId(hero.heroId)
            if not define then cclog("FightResultUIPanel_Callback_on_button_sure_clicked has a nil value(define)") return end
            LayerManager.jump("FightResultUIPanel","CampaignEliteUIPanel",{uhid = self.uhid,currentMapIdToShow = 7,godSceneId=define.forcesId})
       else
            ccloge("forcesId="..self.forcesId.." not in any scene")
       end
    end
    
    self.panel.button_txt_sure_btn.item:registerScriptTapHandler(ForTheSpiritFightResultFailedUIPanel_Callback_on_button_sure_clicked)
    self.panel.button_txt_sure_btn:setHandlerPriority(-130)

	
    return self.panel
end


--退出
function ForTheSpiritFightResultFailedUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil

    for i,v in ipairs(self.panelList) do
       v:Release()
       v=nil
    end
    self.panelList=nil
    self.containerLayer=nil
	self = nil
end

--隐藏
function ForTheSpiritFightResultFailedUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
    MainBGMusic()
end

--显示
function ForTheSpiritFightResultFailedUIPanel:Show()
	self.panel.layer:setVisible(true)
 --    self.panel.layer:registerScriptTouchHandler(ForTheSpiritFightResultFailedUIPanel_Ontouch,false,-128,true)
	-- self.panel.layer:setTouchEnabled(true)
    --战斗失败音效
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_failed")
end
