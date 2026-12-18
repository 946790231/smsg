--装备
--looming
--

FightResultFailed_playerUIPanel = {
  height = nil,
  open =nil,
  tuijian = nil,
  status =0,
}


function FightResultFailed_playerUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function FightResultFailed_playerUIPanel:Create(para)
    local p_name = "EmptyUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)

    local parent = para.parent
      self.open = false
    --点击选择
     --点击选择
    local function btnClick()
       if self.open then
          self.open = false
          self:hideHandler()
            if parent then
            parent:refreshUI()
          end
       else
          self.open = true
          self:showHandler()
          if parent then
            parent:refreshUI()
          end
       end
    end

    
    local btn = createMenuItem("pvp/btn_normal123_21.png","pvp/btn_pressed123_45.png",0,0,btnClick)
    btnPic = CreateCCSprite("pvp/123_89.png")
    
    self.panel.layer:addChild(btn)
    self.panel.layer:addChild(btnPic)

    self.tuijian = CreateCCSprite("pvp/123_79.png")
    self.panel.layer:addChild(self.tuijian)
    self.tuijian:setPosition(115,4)
    self.tuijian:setVisible(false)

    local btn_width = 325
    local btn_height = 61

    local contentLayer = CCLayer:create()
    self.panel.layer:addChild(contentLayer)
    self.contentLayer = contentLayer
    local btnsize = btn:getContentSize()
    local heightDiv = 25

    contentLayer:setPosition(0,0)

    local contentHeight = -btn_height*0.5
    

    local function jumpTo(targetPanelName,para)
       if targetPanelName == "CampaignEliteUIPanel" and DataManager.getUserInfo().level < Config.elite_min_level then
              Tips(Config.elite_min_level.."级后才能参与剧情副本")
       return
       end
       parent:Hide() 
       parent:Release()
       LayerManager.jump("FightResultFailedUIPanel",targetPanelName,para)
    end

    --上阵武将
    local function setItem1(num)
      
      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/190_40.png")
      --txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      --txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      --ontentLayer:addChild(txtsprite)
     
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler()
        --判断进入条件
        jumpTo("CampaignDuplicateUIPanel",{sceneId=parent.sceneId,isOpenNewForce=false})
      end
      btn = createMenuItem("pvp/123_82.png","pvp/123_82.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_92.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
      
    end
    
  
    contentLayer:setVisible(false)

    local level = DataManager.getUserLevel()
    
    if level <140 then 
       self.status = 1
    end
    setItem1(1)

     self.height = -contentHeight+heightDiv+btn_height*0.5

    return self.panel
end

function FightResultFailed_playerUIPanel:showHandler()
     self.contentLayer:setVisible(true)
end

function FightResultFailed_playerUIPanel:hideHandler()
    self.contentLayer:setVisible(false)
end

function FightResultFailed_playerUIPanel:getContentHeight()
    if self.open then 
       return self.height
    else
       return 61+25
    end
end


function FightResultFailed_playerUIPanel:getContent()
    return self.panel.layer
end


function FightResultFailed_playerUIPanel:getSta()
    return self.status
end

function FightResultFailed_playerUIPanel:setRecommand()
    self.open = true
   self:showHandler()
   self.tuijian:setVisible(true) 
end

function FightResultFailed_playerUIPanel:Release()
   self.panel.layer:removeFromParentAndCleanup(true)
   self.panel = nil
   self.height = nil
   self.open =nil
   self.tuijian = nil
   self.status = 0
end