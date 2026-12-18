--装备
--looming
--

FightResultFailed_equipmentUIPanel = {
  height = nil,
  open =nil,
  tuijian = nil,
  status =0,
}


function FightResultFailed_equipmentUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function FightResultFailed_equipmentUIPanel:Create(para)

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
    btnPic = CreateCCSprite("pvp/123_28.png")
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
       parent:Hide() 
       parent:Release()
       LayerManager.jump("FightResultFailedUIPanel",targetPanelName,para)
    end


    --上阵武将
    local function setItem1(num)
      
      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_57.png")
      txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      contentLayer:addChild(txtsprite)
      txtsprite:setString(num..'')
     
      txtsprite:setPosition(-26+30,contentHeight-dessprite:getContentSize().height*0.5+11)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler()
        jumpTo("HomePanel")
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_43.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
      
    end
    
    --武将进阶
    local function setItem2(num)

      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_71.png")
      --txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      --txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      --contentLayer:addChild(txtsprite)
      --txtsprite:setString(num..'')
      --txtsprite:setPosition(-26-46,contentHeight)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler()
        jumpTo("TavernPanel",{subPanelName="TavernTool"})
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_53.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
    end
    
    --武将升级
    local function setItem3(num)
      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_77.png")
      txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      contentLayer:addChild(txtsprite)
      txtsprite:setString(num..'')
      txtsprite:setPosition(-26-60,contentHeight-dessprite:getContentSize().height*0.5+12)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler(num)
        jumpTo("EquipmentPanel")
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_65.png")
      btnPic:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      contentLayer:addChild(btn)
      contentLayer:addChild(btnPic)
      
      contentHeight = contentHeight-dessprite:getContentSize().height
    end
    
    --武将转生
    local function setItem4(num)
      contentHeight = contentHeight-heightDiv
      dessprite = CreateCCSprite("pvp/123_90.png")
      txtsprite = CCLabelBMFont:create("1","fnt/num_18.fnt")
      txtsprite:setAnchorPoint(ccp(0.5,0.5))
      contentLayer:addChild(dessprite)
      contentLayer:addChild(txtsprite)
      txtsprite:setString(num..'')
      txtsprite:setPosition(-26-66,contentHeight-dessprite:getContentSize().height*0.5+12)
      dessprite:setPosition(dessprite:getContentSize().width*0.5-btn_width*0.5,contentHeight-dessprite:getContentSize().height*0.5)
      local function doHandler()
        jumpTo("EquimentUpgradePreUIPanel")
      end
      btn = createMenuItem("common/btn_normal_123_38.png","common/btn_pressed_123_38.png",0,0,doHandler)
      btn:setPosition(120,contentHeight-dessprite:getContentSize().height*0.5)
      btnPic = CreateCCSprite("pvp/123_73.png")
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

    local count1 = DataManager.getNotFullEquipHeroNum(para and para.uhid or nil)
    
     
    if count1 > 0 then 
       self.status =1
       setItem1(count1)
       setItem2(1)
    end
    
    local count2 = DataManager.getCanUpdateEquipNum(para and para.uhid or nil)
    
   if count2 > 0 then
       self.status =1
       setItem3(count2)
    end
    
    local count3 = DataManager.getCanUpgradeEquipNum(para and para.uhid or nil)
   if count3>0 then
       self.status =1 
       setItem4(count3)
   end
    if self.status == 0 then
       setItem5()
    end

     self.height = -contentHeight+heightDiv+btn_height*0.5

    return self.panel
end

function FightResultFailed_equipmentUIPanel:showHandler()
     self.contentLayer:setVisible(true)
end

function FightResultFailed_equipmentUIPanel:hideHandler()
    self.contentLayer:setVisible(false)
end

function FightResultFailed_equipmentUIPanel:getContentHeight()
    if self.open then 
       return self.height
    else
       return 61+25
    end
end

function FightResultFailed_equipmentUIPanel:getContent()
    return self.panel.layer
end

function FightResultFailed_equipmentUIPanel:getSta()
    return self.status
end

function FightResultFailed_equipmentUIPanel:setRecommand()
    self.open = true
   self:showHandler()
   self.tuijian:setVisible(true) 
end

function FightResultFailed_equipmentUIPanel:Release()
   self.panel.layer:removeFromParentAndCleanup(true)
   self.panel = nil
   self.height = nil
   self.open =nil
   self.tuijian = nil
   self.status = 0
end