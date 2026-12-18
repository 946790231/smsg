--复活
--looming
--
TheCountryWarRefightUIPanel = {
panel = nil,
fightLayer = nil,--self.panel使用的战报层
liftText = nil,--time
alertDialogPanel = nil,
}

function TheCountryWarRefightUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function TheCountryWarRefightUIPanel:Create(para)
    local p_name = "EmptyUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    function addLayer()
	    local layer = CCLayer:create()
	    layer:setContentSize(CCSize(480,800))
	    local layerColor = CCLayerColor:create(ccc4(0,0,0,128)) --黑色颜色层  作为bg
	    layerColor:setContentSize(CCSize(480,800))
        local function removeCD()
            self:showWaiting()
            NetReq.War_clearLiftCD()
        end
	    function btnClick ()
            self.alertDialogPanel = DialogPanel.ShowMsg("是否消耗40元宝马上复活",1,removeCD)
	    end
	    local button = createMenuItem('war/lift_nor.png', 'war/lift_pre.png',240,400, btnClick, nil,"war/lift_dis.png")
	    local cc = CreateCCSprite("war/lift_txt.png")
	    cc:setPosition(ccp(240,400))
	    local text = CCLabelBMFont:create("00:00:00","fnt/num_24.fnt")
	    text:setPosition(ccp(240,460))
	    self.liftText = text
	    local bg = CreateCCSprite("war/lift_kuang.png")
	    bg:setPosition(ccp(240,400))
	    layer:addChild(text,2)
	    layer:addChild(button,1)
	    layer:addChild(cc,2)
	    layer:addChild(layerColor)
	    layer:addChild(bg)
	    self.panel.layer:addChild(layer)
	end
	addLayer()

    local layer1 = CCLayer:create()
	self.fightLayer = layer1
    self.panel.layer:addChild(layer1)
       --创建出战报信息
    function TheCountryWarRefightUIPanel_fightResultCall()
        if  self and self.panel and self.fightLayer then 
            self.fightLayer:removeFromParentAndCleanup(true)
            self.fightLayer = nil
            local clayer = CCLayer:create()
            local fight = DataManager.getFight()--获取战报
            local selfList = {}
            for i,v in ipairs(fight) do
                local selfJian = self:createJian(fight[i])
                table.insert(selfList,selfJian)
            end
            local offx = 300
            local offy = 610
            for i,v in ipairs(selfList) do
                clayer:addChild(selfList[i])
                selfList[i]:setPosition(ccp(offx+i*45,offy))
            end
            self.fightLayer = clayer
            self.panel.layer:addChild(clayer)
        end
        if TheCountryWarFightUIPanel_fightResultCall then
            TheCountryWarFightUIPanel_fightResultCall()
        end
    end
    TheCountryWarRefightUIPanel_fightResultCall()


  
    return self.panel
end

--创建出剑的
function TheCountryWarRefightUIPanel:createJian(data)
     local function jian_click()
         local data = data
         self:createFightResult(data)
     end
     local button = createMenuItem('war/jian_nor.png', 'war/jian_pre.png',240,400, jian_click, nil,"war/jian_dis.png")
     button.data = data
     return button
end

--点击战报的时候
function TheCountryWarRefightUIPanel:createFightResult(data)
    DataManager.removeFight(data)
    TheCountryWarRefightUIPanel_fightResultCall()
    local function clickFight()
        local fightResult =  DataTranslater.tranWarFight(data)
        LayerManager.jump("TheCountryWarFightUIPanel","FightPanel",{fightResult=fightResult})
    end
    local value = ""
    function getCountry()
        if tonumber(data.acid) == TheCountryWarUnit_Shuguo_ID then value = "蜀国"
        elseif tonumber(data.acid) == TheCountryWarUnit_Wuguo_ID then value = "吴国"
        elseif tonumber(data.acid) == TheCountryWarUnit_Qunxiong_ID then value = "群雄"
        elseif tonumber(data.acid) == TheCountryWarUnit_Weiguo_ID then value = "魏国"
        end
    end
    getCountry() 
    local country = value
    local name = data.aun
    if data.result == 1 then 
         DialogPanel.ShowMsg(country.."玩家"..name.."攻打了你，你赢了，城池安然无恙",1,clickFight,"war/chakan.png")
    else
         DialogPanel.ShowMsg("你被"..country.."玩家"..name.."打败了，被送回大本营!",1,clickFight,"war/chakan.png")
    end
end


--关闭所有窗口
function TheCountryWarRefightUIPanel:closeAllDialog()
    if self and self.alertDialog then
         self.alertDialog:Release()
    end
end

--设置倒计时
function TheCountryWarRefightUIPanel:setLiftText(value)
	if self.liftText then
		self.liftText:setString(value)
	end
end


--退出
function TheCountryWarRefightUIPanel:Release()
    self:closeAllDialog()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TheCountryWarRefightUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function TheCountryWarRefightUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(function() return true end,false,-128,true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function TheCountryWarRefightUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TheCountryWarRefightUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end