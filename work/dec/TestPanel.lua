require("LogEngine")


scene = CCScene:create()


RunWithScene(scene)
-- require('CreateUserNamePanel')
-- local panelc = CreateUserNamePanel:New()
-- local panel = panelc:Create({})
-- panelc:Show()
local layer = CCLayer:create()
scene:addChild(layer)

local marquee = Marquee.Init()
layer:addChild(marquee,-1,10)
local parent = marquee:getParent()
parent:removeChild(marquee,true)
parent:addChild(tolua.cast(marquee,"CCLayerColor"))
-- uisprite = CCLabelBMFont:create("1234","fnt/equment_update.fnt")
-- layer:addChild(uisprite)
-- uisprite:setPosition(240,400)
-- uisprite:setColor(ccc3(183,0,0))

--panel.layer:setPosition(240,400)
-- require('MutliScrollView')
-- require('ButtonScrollView')
-- -- local panelc2 = AddUpRechargeUIPanel:New()

-- -- local panel2 = panelc2:Create()

-- -- scene:addChild(panel2.layer)

-- local multiScrollView = MutliScrollView:New()

-- local multiScrollViewPanel = multiScrollView:Create({width = 480,height = 380})


-- for i=1,9 do

-- 	local buttonScrollView = ButtonScrollView:New()

-- 	buttonScrollView:Create({index = 1,data = {}})

-- 	multiScrollView:addBtnScrollView(buttonScrollView)
	
-- end

-- multiScrollView:initUI()


-- layer:addChild(multiScrollViewPanel.layer)

-- multiScrollViewPanel.layer:setPosition(0,400)
-- require("ContestEndUIPanel")
-- local cc = ContestEndUIPanel:New()
-- cc:Create()
-- layer:addChild(cc.panel.layer)


-- panel2.layer:setPosition(240,400-panelc:getContentHeight())



-- local bg = CCSprite:create("loading/splash_bg.png")
-- bg:setPosition(240,400)

-- --gameLayer:addChild(bg)

-- local gameLayer = CCLayer:create()

-- scene:addChild(gameLayer)


-- -- local pSprite=CCSprite:create("HelloWorld.png")


-- -- pSprite:setPosition(winSize.width/2,winSize.height/2)

-- -- pSprite:setAnchorPoint(ccp(0.5,0.5))


-- -- local labelTTF = CCLabelTTF:create("不露声色", front or g_FontName, frontSize or 20) 
-- -- labelTTF:setColor(ccc3(225,0,22))
-- -- labelTTF:setPosition(winSize.width/2,winSize.height/2)
-- -- labelTTF:setAnchorPoint(ccp(0,0))


-- local containerLayer = CCLayer:create()

-- --containerLayer:setContentSize(CCSizeMake(200,200))

-- containerLayer:addChild(bg)

-- -- ll:addChild(labelTTF)

-- -- ll:addChild(pSprite)

-- local size = containerLayer:getContentSize()




-- logger(size.width,size.height)

-- local scroll_view = CCScrollView:create()

-- scroll_view:setViewSize(CCSizeMake(480,400))  
-- scroll_view:setDirection(1) -- 方向
-- --scroll_view:setTouchEnabled(false)  
-- --scroll_view:setContentOffset(ccp(0,-200))
-- scroll_view:setPosition(0,0) 
-- --scroll_view:setContentSize(CCSizeMake(SCROLL_VIEW_W,SCROLL_VIEW_H))
-- --被裁剪的层用于承载内容区域
-- -- local containerLayer = CCLayer:create()
-- --containerLayer:setAnchorPoint(ccp(0.5,0.5))




-- containerLayer:setContentSize(CCSizeMake(480,800))--设置滚动区域的大小

-- containerLayer:setPosition(0,-400)
-- scroll_view:setContainer(containerLayer)
-- --gameLayer:addChild(containerLayer)
-- gameLayer:addChild(scroll_view)

-- scroll_view:setPosition(0,0)