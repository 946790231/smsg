-- 充值逻辑文件
--
local _GameIllustrationUIPanel

GameIllustrationUIPanel = {
panel = nil,
}

function GameIllustrationUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化入口
function GameIllustrationUIPanel:Create(para)
    local mainScene = para.mainScene
    local winSize = DirectorGetWinSize()
    local currentLine = 0
    local SEGMENT_DELAY = 1.5 --中间分段停顿的时间
    local TOTAL_TIME = 15 --总时间

   	local p_name = "GameIllustrationUI"
	local panel = Panel:New()
    self.panel = panel
	self.panel:InitPanel(p_name)
    
    for i=1,10 do
        panel["txt_img"..i]:setOpacity(0)
    end
    
    function scrollBg()
        panel["illustration_bg"]:runAction(CCMoveTo:create(TOTAL_TIME+SEGMENT_DELAY,ccp(240,200)))
    end
    
    scrollBg()
    
    
    function showNextText()
        currentLine = currentLine + 1
        if currentLine > 10 then
            PerformWithDelay(panel.layer,1.5,startGameWithWhite)
            return
        end
        
        local fadeInTime = TOTAL_TIME/10
        
    
        local actionArr = CCArray:create()
        if currentLine == 7 then--分段加停顿
            actionArr:addObject(CCDelayTime:create(SEGMENT_DELAY))
        end
        actionArr:addObject(CCFadeIn:create(fadeInTime))
        actionArr:addObject(CCCallFunc:create(showNextText))
        local action = CCSequence:create(actionArr)
        
        panel["txt_img"..currentLine]:runAction(action)
    end

    showNextText()

    function startGameWithWhite()
        --切白
        local white = CCLayerColor:create(ccc4(255,255,255,255))
        white:setContentSize(CCSize(winSize.width,winSize.height))
        --屏蔽所有事件
        white:registerScriptTouchHandler(function(e,x,y) return true end,false,-1024,true)
        white:setTouchEnabled(true)
        
        mainScene:addChild(white,1025)
        
        local white_time = 1.2
        mainScene:runAction(CCScaleTo:create(white_time,1.2))
        ActionCallback(white,CCFadeIn:create(white_time),{
            time = white_time,
            onComplete = function()
                mainScene:setScale(1)
                white:setTouchEnabled(false)
                white:removeFromParentAndCleanup(true)  
                self:Hide()
                self:Release()
            end
        })

    end

	function GameIllustrationUIPanel_Ontouch(e,x,y)
--        if currentLine >= 10 then
--            startGameWithWhite()
--        end
		return true
	end
    
    panel.skip_btn_btn.item:registerScriptTapHandler(function() startGameWithWhite() end)

    return self.panel
end


--退出
function GameIllustrationUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
        self = nil
	end
end

--隐藏
function GameIllustrationUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
    MainBGMusic()
end

--显示
function GameIllustrationUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(GameIllustrationUIPanel_Ontouch,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
    FightBGMusic()
end