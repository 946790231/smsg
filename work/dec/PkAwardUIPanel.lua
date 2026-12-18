--争霸战斗结果逻辑
--looming
--

PkAwardUIPanel = {
panel=nil,
forcesId=1,
senceId=1,
}


function PkAwardUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function PkAwardUIPanel:Create(para)
    local p_name = "PkAwardUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    

    local layer = panel.layer
    local result = para.result
 

    local layer = self.panel.layer
    local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    local awardInfo = para.awardInfo or ''
    
    self.panel.award_info_txt:setString(awardInfo)

    
    local drop = para.drop

   
    function PkAwardUIPanel_Ontouch(e,x,y) cclog("PkAwardUIPanel_Ontouch touch",e,x,y)
        return true
    end
    
    local function PkAwardUIPanel_Callback_on_button_sure_clicked()
       BtnSoundEffect() 
       self:Hide() 
       self:Release() 
       --跳转到争霸
       LayerManager.jump("PkAwardUIPanel","PkUIPanel")
    end

    self.panel.txt_co:setString('X'..drop.co) --设置银币数量

    self.panel.txt_co:setPositionY(self.panel.txt_co:getPositionY()+30)
    
    function getIcons(drop)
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

        function getIcon(type,id,cnt)
            local icon = nil

            if type == 1 then 

                  icon = showHeroIcon(id)
            elseif type ==2 then 
                  icon = showEquimentIcon(id)
            elseif type ==3 then
                  icon = showToolIcon(id,cnt)
            end
            return icon
        end


        local heroList = drop.hls--获得的武将列表
        local equipList = drop.eqs--获得的装备列表
        local toolList = drop.tls--获得的材料列表

        local spriteList ={}

        for i,v in ipairs(heroList) do
            table.insert(spriteList,getIcon(1,v.shid))
        end

        for i,v in ipairs(equipList) do
            table.insert(spriteList,getIcon(2,v.seid))
        end
        
         for i,v in ipairs(toolList) do
            table.insert(spriteList,getIcon(3,v.tid,v.cnt))
        end

        return spriteList
    end

   
    local icons = getIcons(drop)

    local posX = 113
    local posY = 368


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





    self.panel.sure_btn.item:registerScriptTapHandler(PkAwardUIPanel_Callback_on_button_sure_clicked)
    self.panel.sure_btn:setHandlerPriority(-130)
    
    self.panel.button_close_btn.item:registerScriptTapHandler(PkAwardUIPanel_Callback_on_button_sure_clicked)
    self.panel.button_close_btn:setHandlerPriority(-130)
    
	
    return self.panel
end





--退出
function PkAwardUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function PkAwardUIPanel:Hide()
	self.panel.layer:setVisible(false)
    self.panel.layer:setTouchEnabled(false)
    --战斗结果页隐藏后，开始播放主背景音乐
    MainBGMusic()
end

--显示
function PkAwardUIPanel:Show()
	self.panel.layer:setVisible(true)
    self.panel.layer:registerScriptTouchHandler(PkAwardUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    --战斗胜利音效
    StopBGMusic()
    SoundEffect.playSoundEffect("fight_succ")
    
end
