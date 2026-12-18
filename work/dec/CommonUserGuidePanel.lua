--通用新手引导
--Terry
--
--dome
--[[
	local comPara = {}
	comPara.rect ={}
	comPara.dialog = {}
	comPara.dialog.cnt = {} --对话的内容
	comPara.rect.w = 60 --创建带方形孔的半透明层，x,y为孔左下角坐标，w,h为孔的宽高
	comPara.rect.h = 60 --
	comPara.rect.x = 210
	comPara.rect.y = 370
	comPara.dialog.x = 0 --对话框的X坐标
	comPara.dialog.y = 0 --对话框的X坐标
	comPara.callBack = CommonUserGuide --回调
	comPara.isPointer = true --是否手指
	comPara.isFilpY = false
]]
require("ActionHelper")
CommonUserGuidePanel = {

}

function CommonUserGuidePanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function CommonUserGuidePanel:Create(para)
	local p_name = "CommonUserGuideUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	if para == nil then
		para = {}
	end
	
	if para.rect == nil then
		para.rect = {}
		para.rect.w = 0
		para.rect.h = 0
		para.rect.x = 0
		para.rect.y = 0
	end
	
	if para.dialog == nil then
		para.dialog = {}
		para.dialog.cnt = {}
		para.dialog.x = 0
		para.dialog.y = 0
	end
	
	local w = para.rect.w
	local h = para.rect.h
	local x = para.rect.x
	local y = para.rect.y
	
	local ax = para.dialog.x
	local ay = para.dialog.y
	local cnt = para.dialog.cnt
	
	local index = 1
	local count = #cnt
	local callBack = para.callBack
	local isPointer = para.isPointer
	local isPenetrate = para.isPenetrate
	local isFilpY = para.isFilpY
	
	local leftLayer = CCLayerColor:create(ccc4(0,0,0,128))
	leftLayer:setContentSize(CCSize(x,800))
	leftLayer:setPosition(ccp(0,0))
	self.panel.layer:addChild(leftLayer)
	
	local rightLayer = CCLayerColor:create(ccc4(0,0,0,128))
	rightLayer:setContentSize(CCSize(480-x-w,800))
	rightLayer:setPosition(ccp(x+w,0))
	self.panel.layer:addChild(rightLayer)
	
	local topLayer = CCLayerColor:create(ccc4(0,0,0,128))
	topLayer:setContentSize(CCSize(w,800-y-h))
	topLayer:setPosition(ccp(x,y+h))
	self.panel.layer:addChild(topLayer)
	
	local bottomLayer = CCLayerColor:create(ccc4(0,0,0,128))
	bottomLayer:setContentSize(CCSize(w,y))
	bottomLayer:setPosition(ccp(x,0))
	self.panel.layer:addChild(bottomLayer)
	
	local bgSprite = CreateCCSprite("userguide/cnt_bg.png")
	bgSprite:setAnchorPoint(ccp(0.5,0))
	bgSprite:setPosition(ccp(240,ay))
	self.panel.layer:addChild(bgSprite)
	
	if not isPointer then
		local arrowSprite = CreateCCSprite("userguide/arrow.png")
		arrowSprite:setPosition(ccp(440,35))
		bgSprite:addChild(arrowSprite)
		
		local lineSprite = CreateCCSprite("userguide/line.png")
		lineSprite:setPosition(ccp(440,20))
		bgSprite:addChild(lineSprite)
		
		local moveLeftAction = ActionHelper.createMoveActionForever(0,5)
		arrowSprite:runAction(moveLeftAction)
	end
	
	local wmSprite = CreateCCSprite("userguide/small_wm_bg.png")
	wmSprite:setAnchorPoint(ccp(0,0))
	wmSprite:setPosition(ccp(10,10))
	bgSprite:addChild(wmSprite)
	
	local tipsLabel = CreateLabel("小秘书",nil,18,ccc3(255,255,255),kCCTextAlignmentLeft,nil)
	tipsLabel:setPosition(ccp(240,130))
	bgSprite:addChild(tipsLabel)
	
	local cxtLabel = CreateLabel(cnt[index],nil,18,ccc3(255,255,255),kCCTextAlignmentLeft,CCSize(220,80))
	cxtLabel:setPosition(ccp(240,75))
	bgSprite:addChild(cxtLabel)

	
	self.panel.pointer:setVisible(isPointer)
	if isPointer then
		local moveLeftAction = ActionHelper.createMoveActionForever(0,5)
		self.panel.pointer:runAction(moveLeftAction)
	end
	
	self.panel.pointer:setAnchorPoint(ccp(0,0.5))
	local sz = self.panel.pointer:getContentSize()
	if isFilpY then
		self.panel.pointer:setFlipY(true)
		self.panel.pointer:setPosition(ccp(x+w/2,y+h/2+sz.height/2))
	else
		self.panel.pointer:setPosition(ccp(x+w/2,y+h/2-sz.height/2))
	end
	
	local function CommonUserGuidePanel_Ontouch(et,ex,ey)
		if et == "began" then
		elseif et == "moved" then
		
		else
			if (x < ex and x+w > ex and y < ey and y+h > ey and isPointer) or (not isPointer) then
				if callBack then
					if index >= count then
						callBack()
						self:Release()
					else
						index = index + 1
						cxtLabel:setString(cnt[index])
					end
				else
					self:Release()
				end
			end
		end
		return true
	end
	
	self.panel.layer:registerScriptTouchHandler(CommonUserGuidePanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function CommonUserGuidePanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CommonUserGuidePanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CommonUserGuidePanel:Show()

	if DataManager.getUserLevel() == 1 then 
		return
	end

	if self.panel then
		self.panel.layer:setVisible(true)
	end
end