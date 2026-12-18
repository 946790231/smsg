--化神武将
--zhc(Gavin)
GodUIPanel = {
 	panel = nil,
 	godNum = 0,
 	attLayer = nil,
 	clickList = {},
}

function GodUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function GodUIPanel:Create(para)
	local p_name = "GodUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local userHeroId = para.userHeroId
    if not userHeroId then cclog("function GodUIPanel:Create has a nil value(userHeroId)") end
    self.godNum = DataManager.getMind()

    self.attLayer = CCLayer:create()
    self.panel.layer:addChild(self.attLayer)


    function GodUIPanel_godNum(num)
    	self.panel.has_god_txt:setString(num)
    end


    function GodUIPanel_needGodNum(num)
    	self.panel.need_txt:setString("亮下一个图标需神魂"..num.."点")
    end


    function GodUIPanel_allAtt(b,a,d)
    	self.panel.blood_value:setString(b)
    	self.panel.atk_value:setString(a)
    	self.panel.def_value:setString(d)
    end


    function GodUIPanel_initUI()
    	self.clickList = {}
    	self.heroBean = DataManager.getHeroById(userHeroId)
    	if self.heroCard then
           self.panel.layer:removeChild(self.heroCard,true)
        end 
        if self.heroBean then 
            tmpCard = HeroCard:New()
            tmpCard:Init(self.heroBean)
            tmpCard.card:setPosition(self.panel.button_heroCardBox1_btn:getPosition())  
            self.panel.layer:addChild(tmpCard.card)
            self.heroCard = tmpCard.card
            self.panel.button_heroCardBox1_btn:setOpacity(0)
        else
        	cclog("function GodUIPanel_initUI has a nil(self.heroBean)")
        end
        if not self.heroBean.heroId then cclog("function GodUIPanel_initUI has a nil(self.heroBean.heroId)") return end
        local nextNodeInfo = StaticDataManager.getSystemDeifyNodeInfoByIDAndLevel(self.heroBean.heroId,self.heroBean.systemDeifyid + 1)
        local nodeList = StaticDataManager.getSystemDeifyNodeInfoByID(self.heroBean.heroId)
        if not nextNodeInfo then 
            nextNodeInfo = StaticDataManager.getSystemDeifyNodeInfoByIDAndLevel(self.heroBean.heroId,self.heroBean.systemDeifyid)
        end
        if not nodeList then cclog("function GodUIPanel_initUI has a nil(nodeList)") return end
        --总收益
        local b,a,d = DataManager.getAllAtt(self.heroBean.heroId,self.heroBean.systemDeifyid)
        GodUIPanel_allAtt(b,a,d)
        --点亮下一个图标需要神魂xxx点
        local num = nextNodeInfo and nextNodeInfo.needGodSoulNum or 0
        GodUIPanel_needGodNum(num)

        --拥有神魂
        if not self.godNum then cclog("function GodUIPanel_initUI has a nil value(self.godNum)") end
        GodUIPanel_godNum(self.godNum or 0)

        --神魂等级
        for i=1,6 do
        	if self.heroBean.systemDeifyid >= i then
        		self.panel['node'..i]:setVisible(true)
        	else
        		self.panel['node'..i]:setVisible(false)
        		self.panel['node'..i].data = nodeList[i]
        		table.insert(self.clickList,self.panel['node'..i])
        	end
        end

        --各个节点属性加成
        self.attLayer:removeAllChildrenWithCleanup(true)
        for i=1,6 do
        	local x1,y1 = self.panel['att'..i]:getPosition()
        	local path
            local tt = 0
        	if nodeList[i].type == 1 then
        		path = "common/icon_blood.png"
                tt = nodeList[i].life
        	elseif nodeList[i].type == 2 then
        		path = "common/icon_atk.png"
                tt = nodeList[i].physicalAttack
        	elseif nodeList[i].type == 3 then
        		path = "common/icon_def.png"
                tt = nodeList[i].physicalDefense
        	end
        	local sprite = CreateCCSprite(path)
        	self.attLayer:addChild(sprite)
        	sprite:setPosition(ccp(x1,y1))
        	self.panel['att'..i]:setVisible(false)
            self.panel['add_att_'..i]:setString("+"..tt)
        end


        if self.heroBean.systemDeifyid < 6 then
        	self.panel.hero_inproduce:setString("武将将进化 为神将")
        else
        	self.panel.hero_inproduce:setString("武将已进化 成神将")
        end
    end

    function GodUIPanel_activeNodeCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		Tips("激活节点成功")
    		self.godNum = msgObj.dt.nm
    		GodUIPanel_initUI()
    	elseif msgObj.rc == 2001 then
    		Tips("武将不存在")
    	elseif msgObj.rc == 2002 then
    		Tips("武将不是魔将")
    	elseif msgObj.rc == 2003 then
    		Tips("该节点已激活")
    	elseif msgObj.rc == 2004 then
    		Tips("前置节点未激活")
    	elseif msgObj.rc == 2005 then
    		Tips("神魂不足")
        elseif msgObj.rc == 2006 then
            Tips("等级不够")
    	else
    		Tips("server return other rc"..msgObj.rc)
    	end
    end

    function GodUIPanel_activeNode(uhid,dnl)
    	self:showWaiting()
    	NetReq.Deify_activateNode({uhid = uhid,dnl = dnl})
    end

    GodUIPanel_initUI()
    local touch_pos = nil
    function GodUIPanel_Ontouch(e,x,y)
    	 if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(touch_pos.x -x ) >10 or math.abs(touch_pos.y - y ) >10 then
                    touch_pos = nil
                end
            end
        else 
        	if touch_pos then
        		for i,v in ipairs(self.clickList) do 
        			if v then
        				if isClickSprite(v,touch_pos.x,touch_pos.y) then
        					if not self.heroBean then cclog("function GodUIPanel_Ontouch has a nil value(self.heroBean)") return true end
        					if not self.heroBean.userHeroId then cclog("function GodUIPanel_Ontouch has a nil value(self.heroBean.userHeroId)") return true end
        					if not v.data then cclog("function GodUIPanel_Ontouch has a nil value(v.data)") return end
        					if not v.data.deifyNodeLevel then cclog("function GodUIPanel_Ontouch has a nil value(v.data.deifyNodeLevel)") return end
        					GodUIPanel_activeNode(self.heroBean.userHeroId,v.data.deifyNodeLevel)
        				end
        			end
        		end
        		touch_pos = nil
        	end
        end
        return true
    end


    self.panel.back_btn_btn.item:registerScriptTapHandler(function() LayerManager.back("GodUIPanel","SelectGodHeroUIPanel") end)
    return self.panel
end

--退出
function GodUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function GodUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function GodUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(GodUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

function GodUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function GodUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end