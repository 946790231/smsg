

--战斗结果失败页
--looming
--

ForTheSpritFightResultFailed_heroUIPanel = {
  height = nil,
  open =nil,
  tuijian = nil,
  status =0,
}


function ForTheSpritFightResultFailed_heroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function ForTheSpritFightResultFailed_heroUIPanel:Create(para)
    local p_name = "EmptyUI"
    local panel = Panel:New()
    self.panel = panel 
    self.panel:InitPanel(p_name)
    
    local parent = para.parent
    self.open = false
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
    btnPic = CreateCCSprite("pvp/123_24.png")
    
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
    
  
    local function jumpTo(targetPanelName)
       if parent then 
          parent:Hide() 
          parent:Release()
       end
       LayerManager.jump("FightResultFailedUIPanel",targetPanelName)
    end


    --上阵武将
    local function setItem1(num)
      
      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_30.png")
      txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      contentLayer:addChild(txtsprite)
      txtsprite:setString(num..'')
     
      txtsprite:setPosition(-30,contentHeight-dessprite:getContentSize().height*0.5)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler()
        jumpTo("ReplaceHeroUIPanel")
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_41.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
      
    end
    
    --武将进阶
    local function setItem2(num)

      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_35.png")
      txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      contentLayer:addChild(txtsprite)
      txtsprite:setString(num..'')
      txtsprite:setPosition(-26-46,contentHeight-dessprite:getContentSize().height*0.5)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler()
           jumpTo("SelectUpgradeHeroUIPanel")
        
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_52.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
    end
    
    --武将升级
    local function setItem3(num)
      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_50.png")
      txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      contentLayer:addChild(txtsprite)
      txtsprite:setString(num..'')
      txtsprite:setPosition(-26-46,contentHeight-dessprite:getContentSize().height*0.5)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler(num)
        jumpTo("SelectUpdateHeroUIPanel")
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_64.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
    end
    
    --武将转生
    local function setItem4(num)
      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_63.png")
      txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      contentLayer:addChild(txtsprite)
      txtsprite:setString(num..'')
      txtsprite:setPosition(-26-46,contentHeight-dessprite:getContentSize().height*0.5)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler()
        jumpTo("SelectGhostHeroUIPanel")
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_72.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
    end

    local function setItem5()
        contentHeight = contentHeight-heightDiv
        dessprite = CreateCCSprite("pvp/123_09.png")
        dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
        contentLayer:addChild(dessprite)
        contentHeight = contentHeight-dessprite:getContentSize().height
    end

    contentLayer:setVisible(false)
  
    local count = DataManager.getFightHerosCount(para and para.uhid or nil)
	  local canFightHeroNum = 0
    if count < canFightHeroNum then 
      self.status = 1
       setItem1(canFightHeroNum-count)
    end

    local upgradeHeros = DataManager.getUpgradeHeros(para and para.uhid or nil)
    if #upgradeHeros>0 then
       self.status = 1
       setItem2(#upgradeHeros)
    end

    count = DataManager.getCanLevelUpHerosNum(para and para.uhid or nil)

    if count >0 then 
       self.status = 1
       setItem3(count)
   end
    
    count = DataManager.getCanGhostHerosNum(para and para.uhid or nil)
    if count>0 then
      self.status = 1
      setItem4(count)
    end

    if self.status == 0 then 
      setItem5()
    end



    self.height = -contentHeight+heightDiv+btn_height*0.5

    return self.panel
end

function ForTheSpritFightResultFailed_heroUIPanel:showHandler()
     self.contentLayer:setVisible(true)
end

function ForTheSpritFightResultFailed_heroUIPanel:hideHandler()
    self.contentLayer:setVisible(false)
end

function ForTheSpritFightResultFailed_heroUIPanel:getContentHeight()
    if self.open then 
       return self.height
    else
       return 61+25
    end
end


function ForTheSpritFightResultFailed_heroUIPanel:getContent()
    return self.panel.layer
end


function ForTheSpritFightResultFailed_heroUIPanel:getSta()
    return self.status
end

function ForTheSpritFightResultFailed_heroUIPanel:setRecommand()
   self.open = true
   self:showHandler()
   self.tuijian:setVisible(true) 
end

function ForTheSpritFightResultFailed_heroUIPanel:Release()
   self.panel.layer:removeFromParentAndCleanup(true)
   self.panel = nil
   self.height = nil
   self.open =nil
   self.tuijian = nil
   self.status = 0
end