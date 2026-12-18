--争霸战斗结果逻辑
--looming
--

PkResultUIPanel = {
panel=nil,
forcesId=1,
senceId=1,
}


function PkResultUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function PkResultUIPanel:Create(para)
    local p_name = "PkResultUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    require('ShareUIPanel')
    local share = ShareUIPanel:New()
    para.head = para.head or ''
    local panel =share:Create({head=("这是今天在《神魔三国》的争霸中取得战绩。")})
    --self.panel.layer:addChild(panel.layer)
    
    panel.layer:setPosition(0,-45)

    local layer = panel.layer
    local fightResult = para.fightResult
    self.forcesId = fightResult.forcesId --怪物部队ID    
    local result = fightResult.result
    local dropList = fightResult.dropList or {}

    local layer = self.panel.layer
    local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
   
    function PkResultUIPanel_Ontouch(e,x,y) cclog("PkResultUIPanel_Ontouch touch",e,x,y)
        return true
    end
    
    local function PkResultUIPanel_Callback_on_button_sure_clicked()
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
    
    -- self.panel.sure_btn.item:registerScriptTapHandler(PkResultUIPanel_Callback_on_button_sure_clicked)
    -- self.panel.sure_btn:setHandlerPriority(-130)
    
    -- self.panel.button_txt_sure_btn.item:registerScriptTapHandler(PkResultUIPanel_Callback_on_button_sure_clicked)
    -- self.panel.button_txt_sure_btn:setHandlerPriority(-130)
    self.panel.button_close_btn.item:registerScriptTapHandler(PkResultUIPanel_Callback_on_button_sure_clicked)
    self.panel.button_close_btn:setHandlerPriority(-130)
    

    self:ShowWin(dropList,result) --成功
	
    return self.panel
end


function PkResultUIPanel:ShowWin(dropList,result)
    local scoreAdd = dropList.sc or 0
    local newRank = dropList.rk or 0
    local newGroupRank = dropList.grk or 0

    
    local oldGroupRank = DataManager.getGroupRank()
    local oldRank = DataManager.getRank()
    local oldScore = DataManager.getScore()
    local pkLimit = DataManager.getPkTimeLimit()
    --显示胜利挑战结果
    -- self.panel.txt_rank:setString(newRank.."  ↑"..(oldRank - newRank))
    self.panel.txt_rank:setString(newRank)
    self.panel.txt_group_rank:setString(newGroupRank)
    self.panel.txt_up:setString(dropList.urk)
    self.panel.txt_up2:setString(dropList.ugrk)
    -- self.panel.txt_rank_add:setString(oldRank - newRank)
	self.panel.txt_score:setString(oldScore.." +"..scoreAdd)
    -- self.panel.win_txt_score_add:setString("+"..scoreAdd)
    self.panel.pk_limit:setString(pkLimit)
end


--退出
function PkResultUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function PkResultUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
    MainBGMusic()
end

--显示
function PkResultUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(PkResultUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_succ")
    
end
