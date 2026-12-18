--争霸战斗结果逻辑
--looming
--

PkResultFailedUIPanel = {
panel=nil,
forcesId=1,
senceId=1,
}


function PkResultFailedUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function PkResultFailedUIPanel:Create(para)
    local p_name = "PkResultFailedUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    local layer = panel.layer
    local fightResult = para.fightResult
    self.forcesId = fightResult.forcesId --怪物部队ID    
    local result = fightResult.result
    local dropList = fightResult.dropList or {}
    
    local layer = self.panel.layer
    local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    --训练场 直接跳转31004
	-- self.panel.failed_btn_traincourse_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() LayerManager.jump("PkResultFailedUIPanel","CampaignUIPanel") end)   
 --    self.panel.failed_btn_equiment_update_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() LayerManager.jump("PkResultFailedUIPanel","EquipmentPanel") end)
 --    self.panel.failed_btn_hero_update_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() LayerManager.jump("PkResultFailedUIPanel","SelectUpdateHeroUIPanel") end)
 --    self.panel.failed_btn_tavern_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() LayerManager.jump("PkResultFailedUIPanel","TavernPanel",{subPanelName="TavernEncounter"}) end)
    

   
	local function failAction()
        --增加升级                            
        -- local failaction = self.panel.failaction
        -- failaction:setVisible(true)
        -- local winSize = DirectorGetWinSize()
        -- local arr = CCArray:create()
        -- local scale = CCScaleTo:create(0.1,2)
        -- local _delay = CCDelayTime:create(0.4)
        -- local scale2 = CCScaleTo:create(0.1,1)
        -- arr:addObject(scale)
        -- arr:addObject(_delay)
        -- arr:addObject(scale2)
        -- local sq = CCSequence:create(arr)
        -- failaction:runAction(sq)
    end
	
	if result == 2 then
		local sprite = CreateCCSprite("9.3.FightResult/title_fight_draw.png") 
		self.panel.title_fight:setTexture(sprite:getTexture())
		failAction()
	else
		local sprite = CreateCCSprite("pk/title_txt_failed.png") 
		self.panel.title_fight:setTexture(sprite:getTexture())
	end
	
    function PkResultFailedUIPanel_Ontouch(e,x,y) cclog("PkResultFailedUIPanel_Ontouch touch",e,x,y)
        return true
    end
    
    local function PkResultFailedUIPanel_Callback_on_button_sure_clicked()
       BtnSoundEffect() 
        self:Hide() 
        self:Release() 
       --跳转到争霸
       if DataManager.getPkPage() == 2 then 
          LayerManager.jump("PkResultUIPanel","PkTotalRankUIPanel")
       else
          LayerManager.jump("PkResultUIPanel","PkUIPanel")
       end
    end
    
    self.panel.button_txt_sure_btn.item:registerScriptTapHandler(PkResultFailedUIPanel_Callback_on_button_sure_clicked)
    self.panel.button_txt_sure_btn:setHandlerPriority(-130)

    self.panel.button_close_btn.item:registerScriptTapHandler(PkResultFailedUIPanel_Callback_on_button_sure_clicked)
    
    -- self.panel.failed_btn_equiment_update_btn:setHandlerPriority(-130)
    -- self.panel.failed_btn_hero_update_btn:setHandlerPriority(-130)
    -- self.panel.failed_btn_traincourse_btn:setHandlerPriority(-130)
    -- self.panel.failed_btn_tavern_btn:setHandlerPriority(-130)
     self:ShowWin(dropList) --成功
    return self.panel
end

function PkResultFailedUIPanel:ShowWin(dropList,result)
    local scoreAdd = dropList.sc or 0
    local newRank = dropList.rk or 0
    local oldRank = DataManager.getRank()
    local oldScore = DataManager.getScore()
    local pkLimit = DataManager.getPkTimeLimit()
    
    --显示胜利挑战结果
    self.panel.txt_score:setString(oldScore.." +"..scoreAdd)
    self.panel.pk_limit:setString(pkLimit)
end


--退出
function PkResultFailedUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function PkResultFailedUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
    MainBGMusic()
end

--显示
function PkResultFailedUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(PkResultFailedUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗失败音效
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_failed")
end
