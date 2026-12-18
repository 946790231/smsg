-- 感恩节抽奖逻辑
--
--
GiftDetailsUIPanel = {
panel = nil,
data = nil,
giftList={},
giftLayer = nil,
}

function GiftDetailsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function GiftDetailsUIPanel:Create(para)
   local p_name = "GiftDetailsUI"
	self.panel = Panel:New()
	self.panel:InitPanel(p_name)

  local giftLayer =  CCLayer:create()
  self.giftLayer = giftLayer
  self.panel.layer:addChild(self.giftLayer)
  self.giftLayer:setPositionY(410)

  --创建礼包,传入礼包数据 return 一个礼包
  function GiftDetailsUIPanel_creatGifts(data,num)
    local tool = GetToolHead(data,num)
    return tool
  end

  if para then
    local list = {}
    for i,v in ipairs(para) do
       local info = DataManager.getToolsInfoByToolTypeAndId({toolType = v.tt , toolId = v.tid})
       info.toolNum = v.cnt
       table.insert(list,info)
    end
    self.data = list
  else
    self.data = {}
  end
  --排列位置
  function adjstUI()
    local maxNum = #self.giftList
    local maxContentSize = self.panel.layer:getContentSize()
     local giftContentSize = self.giftList[1] and self.giftList[1]:getContentSize() or 0
    if self.giftList[1] then
       self.giftLayer:setPositionX(maxContentSize.width/2 - (maxNum -1)* giftContentSize.width/2)
     end
  end

  self.giftList = {}
  for i,v in ipairs(self.data) do
      local equ = GiftDetailsUIPanel_creatGifts(v,v.toolNum)
      local bg = CreateCCSprite("events/exchange_bg.png")
      local txt_sprite = CCLabelTTF:create(v.name,"Aril",14)
      giftLayer:addChild(bg)
      giftLayer:addChild(equ)
      giftLayer:addChild(txt_sprite)
      equ:setScale(0.85)
      equ:setPositionX(equ:getContentSize().width * (i - 1))
      bg:setPositionX(equ:getContentSize().width * (i - 1))
      bg:setPositionY(-1 * equ:getContentSize().height/2 - 6)
      txt_sprite:setPositionX(equ:getContentSize().width * (i - 1))
      txt_sprite:setPositionY(-1 * equ:getContentSize().height/2 - 6)
      table.insert(self.giftList,equ)
  end
  adjstUI()
  
  function GiftDetailsUIPanel_Ontouch(e,x,y)
    return true
  end
  --加黑色半透明层
  local tmpLayer = createTranslucentLayer()
  self.panel.layer:addChild(tmpLayer,-1)
  --屏蔽触摸事件
  self.panel.layer:registerScriptTouchHandler(GiftDetailsUIPanel_Ontouch,false,-128,true)
  self.panel.layer:setTouchEnabled(true)
  self.panel.gift_details_sure_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
  self.panel.gift_details_clickOk_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
  return self.panel
end

--退出
function GiftDetailsUIPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
    self.data = nil
    self.giftList={}
    self.giftLayer:removeFromParentAndCleanup(true)
    self.giftLayer = nil
    self = nil
	end
end

--隐藏
function GiftDetailsUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function GiftDetailsUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function GiftDetailsUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function GiftDetailsUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

function GiftDetailsUIPanel:hideCenterPanel()
	if  self.centerUIPanel then
		self.centerUIPanel:Hide()
		self.centerUIPanel:Release()
	end
end
