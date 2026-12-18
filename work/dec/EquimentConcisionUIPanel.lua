require("CardManager")
EquimentConcisionUIPanel = {
	panel,
	slectTP = 0,
	data,
}

function EquimentConcisionUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


function EquimentConcisionUIPanel:Create(para)
	local p_name = "EquimentConcisionUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    local function Back()
    	if para and para.isHome then
    		HomePanel_isShowSelectedPos=true
			LayerManager.back("EquimentUpdatePreUIPanel","HomePanel")	
		else
	    	local paras = {selectType=para.selectType,offy = para.offy}
			LayerManager.back("EquimentConcisionUIPanel","EquipmentPanel",para)	
		end
    end

    local function selectTab(index)
    	self.panel.yellow1:setVisible(false)
    	self.panel.yellow2:setVisible(false)
    	self.panel.yellow3:setVisible(false)
    	if index == 1 then
    		self.slectTP = self.panel.empty1.data.polishType
    		self.panel.yellow1:setVisible(true)
    	elseif index == 2 then
    		self.slectTP = self.panel.empty2.data.polishType
    		self.panel.yellow2:setVisible(true)
    	elseif index == 3 then
    		self.slectTP = self.panel.empty3.data.polishType
    		self.panel.yellow3:setVisible(true)
    	else
    		self.slectTP = self.panel.empty1.data.polishType
    		self.panel.yellow1:setVisible(true)
    	end
    end

    local function isClickSpriteY(sprite,y)
    	local contentSize = sprite:getContentSize()
		local pos_x,pos_y = sprite:getPosition()
		local mid_w = contentSize.width/2*sprite:getScaleX()
		local mid_h = contentSize.height/2*sprite:getScaleY()
		if math.abs(y-pos_y)<mid_h then
			return true
		end
		return false
    end


    local function clickTab(x,y)
    	if x > 50 and x < 250 then
    		if isClickSpriteY(self.panel.empty1,y) then
	    		selectTab(1)
	    		return
	        end
	        if isClickSpriteY(self.panel.empty2,y) then
	    		selectTab(2)
	    		return
	        end
	        if isClickSpriteY(self.panel.empty3,y) then
	    		selectTab(3)
	    		return
	        end
    	end
    end

    local touch_pos
    local function EquimentConcisionUIPanel_Ontouch(e,x,y)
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
        		clickTab(touch_pos.x,touch_pos.y)
        	end
        end
        return true
    end


    local function EquimentConcisionUIPanel_createNumberWithColor(txt1,color1,txt2,color2,size)
    	local label1 = CreateLabel(txt1,nil,size,color1,kCCTextAlignmentLeft) 
    	local label2 = CreateLabel(txt2,nil,size,color2,kCCTextAlignmentLeft)
    	local sp = CreateBlankCCSprite()
    	local cs = label1:getContentSize()
    	sp:addChild(label1)
    	sp:addChild(label2)
    	label1:setPosition(ccp(0,0))
    	label2:setPosition(ccp(cs.width,1))
    	return sp
    end


    if para then
    	if para.ueid then
    		self.ueid = para.ueid
			self.equipment_info = DataManager.getEquipmentById(self.ueid)
			tmpCard = EquipmentCard:New()
			tmpCard:Init(self.equipment_info)
			tmpCard.card:setPosition(self.panel.card_bg:getPosition())
			self.panel.layer:addChild(tmpCard.card)
			self.tmpCard = tmpCard.card
    	end
    end

    --三个类型进行绑定
    self.panel.empty1.data = StaticDataManager.getSystemPolishConsumeByType(1)
    self.panel.empty2.data = StaticDataManager.getSystemPolishConsumeByType(2)
    self.panel.empty3.data = StaticDataManager.getSystemPolishConsumeByType(3)

    local white = ccc3(255,255,255)
    local red = ccc3(255,0,0)
    local green = ccc3(0,255,0)


    function EquimentConcisionUIPanel_getColorAndAddOrSubtract(value)
    	if value > 0 then
    		return green,"+"
    	elseif value < 0 then
    		return red,""
    	else
    		return white,"+"
    	end
    end

    function EquimentConcisionUIPanel_refleshUI()
    	self.panel.exchange_buttton:setVisible(true)
	   	self.panel.concision_button:setVisible(true)
	    self.panel.exchange_buttton_btn.item:setVisible(true)
	    self.panel.concision_button_btn.item:setVisible(true)
	    self.panel.concision_button_mid_btn.item:setVisible(false)
	    self.panel.concision_button_mid:setVisible(false)
	    self.panel.att_atk_txt:setVisible(false)
	    self.panel.att_blood_txt:setVisible(false)
	    self.panel.att_def_txt:setVisible(false)
	    self.panel.att_atk_txt_max:setVisible(false)
	    self.panel.att_blood_txt_max:setVisible(false)
	    self.panel.att_def_txt_max:setVisible(false)


	     --洗练石
	    local tool_stone = DataManager.getToolById(11068)
	    local tool_num = tool_stone and tool_stone.toolNum or 0
	    self.panel.have_concision_txt:setString(tool_num)


	    --三个洗练消耗消费
	    self.panel.putong_txt_value:setString(self.panel.empty1.data.polishStone)
	    self.panel.yinbi_txt_value:setString(self.panel.empty2.data.polishStone)
	    self.panel.gaoji_txt_value:setString(self.panel.empty3.data.polishStone)
	    self.panel.yinbi_value:setString(self.panel.empty2.data.copper)
	    self.panel.jinbi_value:setString(self.panel.empty3.data.gold)

	    if self.att_atk_txt then
			self.att_atk_txt:removeFromParentAndCleanup(true)
			self.att_atk_txt = nil
		end

		if self.att_blood_txt then
			self.att_blood_txt:removeFromParentAndCleanup(true)
			self.att_blood_txt = nil
		end

		if self.att_def_txt then
			self.att_def_txt:removeFromParentAndCleanup(true)
			self.att_def_txt = nil
		end
	    

	    if not self.att_atk_txt then
	    	local color, str= EquimentConcisionUIPanel_getColorAndAddOrSubtract(self.data.at)
	    	self.att_atk_txt = EquimentConcisionUIPanel_createNumberWithColor("+"..self.equipment_info.userEquipPolish.physicsAttack + self.data.at,white,"("..str..self.data.at..")",color)
	    	local x,y = self.panel.att_atk_txt:getPosition()
	    	self.att_atk_txt:setPosition(ccp(x,y))
	    end

	    if not self.att_blood_txt then
	    	local color,str = EquimentConcisionUIPanel_getColorAndAddOrSubtract(self.data.li)
	    	self.att_blood_txt = EquimentConcisionUIPanel_createNumberWithColor("+"..self.equipment_info.userEquipPolish.life + self.data.li,white,"("..str..self.data.li..")",color)
	    	local x,y = self.panel.att_blood_txt:getPosition()
	    	self.att_blood_txt:setPosition(ccp(x,y))
	    end

	    if not self.att_def_txt then
	    	local color,str = EquimentConcisionUIPanel_getColorAndAddOrSubtract(self.data.de)
	    	self.att_def_txt = EquimentConcisionUIPanel_createNumberWithColor("+"..self.equipment_info.userEquipPolish.physicsDefense + self.data.de,white,"("..str..self.data.de..")",color)
	    	local x,y = self.panel.att_def_txt:getPosition()
	    	self.att_def_txt:setPosition(ccp(x,y))
	    end

	    self.panel.layer:addChild(self.att_atk_txt)
	    self.panel.layer:addChild(self.att_blood_txt)
	    self.panel.layer:addChild(self.att_def_txt)

    end

    function EquimentConcisionUIPanel_intiUI()
    	self.panel.concision_button_mid_btn.item:setVisible(true)
	    self.panel.concision_button_mid:setVisible(true)
    	self.panel.exchange_buttton:setVisible(false)
	   	self.panel.concision_button:setVisible(false)
	    self.panel.exchange_buttton_btn.item:setVisible(false)
	    self.panel.concision_button_btn.item:setVisible(false)
	    self.panel.att_atk_txt:setVisible(true)
	    self.panel.att_blood_txt:setVisible(true)
	    self.panel.att_def_txt:setVisible(true)
	    self.panel.att_atk_txt_max:setVisible(true)
	    self.panel.att_blood_txt_max:setVisible(true)
	    self.panel.att_def_txt_max:setVisible(true)
		self.equipment_info = DataManager.getEquipmentById(self.ueid)
		self.equipment_limit = StaticDataManager.getSystemPolishLimitByEquimentID(self.equipment_info.equipId)
		tmpCard = EquipmentCard:New()
		tmpCard:Init(self.equipment_info)
		tmpCard.card:setPosition(self.panel.card_bg:getPosition())
		self.panel.layer:addChild(tmpCard.card)
		if self.tmpCard then
			self.tmpCard:removeFromParentAndCleanup(true)
		end
		self.tmpCard = tmpCard.card

		if self.att_atk_txt then
			self.att_atk_txt:removeFromParentAndCleanup(true)
			self.att_atk_txt = nil
		end

		if self.att_blood_txt then
			self.att_blood_txt:removeFromParentAndCleanup(true)
			self.att_blood_txt = nil
		end

		if self.att_def_txt then
			self.att_def_txt:removeFromParentAndCleanup(true)
			self.att_def_txt = nil
		end
	    

	  
	    self.panel.att_atk_txt:setString("+"..self.equipment_info.userEquipPolish.physicsAttack)
	    self.panel.att_blood_txt:setString("+"..self.equipment_info.userEquipPolish.life)
	    self.panel.att_def_txt:setString("+"..self.equipment_info.userEquipPolish.physicsDefense)
	    self.panel.att_atk_txt_max:setString("(Max "..self.equipment_info.userEquipPolish.attackLimit..")")
	    self.panel.att_blood_txt_max:setString("(Max "..self.equipment_info.userEquipPolish.lifeLimit..")")
	    self.panel.att_def_txt_max:setString("(Max "..self.equipment_info.userEquipPolish.defenseLimit..")")
	    --三个洗练消耗消费
	    self.panel.putong_txt_value:setString(self.panel.empty1.data.polishStone)
	    self.panel.yinbi_txt_value:setString(self.panel.empty2.data.polishStone)
	    self.panel.gaoji_txt_value:setString(self.panel.empty3.data.polishStone)
	    self.panel.yinbi_value:setString(self.panel.empty2.data.copper)
	    self.panel.jinbi_value:setString(self.panel.empty3.data.gold)

	    --洗练石
	    local tool_stone = DataManager.getToolById(11068)
	    local tool_num = tool_stone and tool_stone.toolNum or 0
	    self.panel.have_concision_txt:setString(tool_num)

        if self.equipment_info.userEquipPolish.physicsAttack >= self.equipment_info.userEquipPolish.attackLimit and
           self.equipment_info.userEquipPolish.life >= self.equipment_info.userEquipPolish.lifeLimit  and
           self.equipment_info.userEquipPolish.physicsDefense >= self.equipment_info.userEquipPolish.physicsDefense then
            self.panel.concision_button_mid_btn.item:setEnabled(false)
            self.panel.exchange_buttton_btn.item:setEnabled(false)
            self.panel.concision_button_btn.item:setEnabled(false)
       end

    end
    EquimentConcisionUIPanel_intiUI()
    selectTab(1)

    --保存回调
    function EquimentConcisionUIPanel_saveAttCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		EquimentConcisionUIPanel_intiUI()
    		Tips("保存属性成功")
    	elseif msgObj.rc == 2001 then
    		Tips("装备不存在")
    	elseif msgObj.rc == 2002 then
    		Tips("装备没有洗练副属性")
    	else
    		Tips("server return error rc="..msgObj.rc)
    	end
    end

    --洗练回调
    function EquimentConcisionUIPanel_polishCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		Tips("洗练成功")
    		self.data = msgObj.dt
    		EquimentConcisionUIPanel_refleshUI()
    	elseif msgObj.rc == 2001 then
    		Tips("洗练石不足")
    	elseif msgObj.rc == 2002 then
    		Tips("银币不足")
    	elseif msgObj.rc == 2003 then
    		Tips("元宝不足")
    	elseif msgObj.rc == 2004 then
    		Tips("装备品质不足")
        elseif msgObj.rc == 2005 then
            Tips("主将等级不足40级")
    	else
    		Tips("server return error rc="..msgObj.rc)
    	end
    end
   	
   	--保存
   	function EquimentConcisionUIPanel_saveAtt()
   		if not self.ueid then cclog("function EquimentConcisionUIPanel_polish has a nil value(self.ueid)") end
   		self:showWaiting()
   		NetReq.Equipment_savePolish({ueid = self.ueid})
   	end

    --洗练
    function EquimentConcisionUIPanel_polish()
   		if not self.ueid then cclog("function EquimentConcisionUIPanel_polish has a nil value(self.ueid)") end
   		if not self.slectTP then cclog("function EquimentConcisionUIPanel_polish has a nil value(self.slectTP)") end
   		self:showWaiting()
   		NetReq.Equipment_polish({ueid = self.ueid,tp = self.slectTP})
    end

    --帮助
	local help_btn =  WidgetHelper.createRaiders(15)
	self.panel.layer:addChild(help_btn)

   	self.panel.exchange_buttton_btn.item:registerScriptTapHandler(function() EquimentConcisionUIPanel_saveAtt()  end)
   	self.panel.concision_button_btn.item:registerScriptTapHandler(function() EquimentConcisionUIPanel_polish() end)
   	self.panel.concision_button_mid_btn.item:registerScriptTapHandler(function() EquimentConcisionUIPanel_polish() end)
    self.panel.button_txt_strengthen_btn.item:registerScriptTapHandler(function() Back() end)
    self.panel.layer:registerScriptTouchHandler(EquimentConcisionUIPanel_Ontouch)
    self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function EquimentConcisionUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function EquimentConcisionUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function EquimentConcisionUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function EquimentConcisionUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function EquimentConcisionUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end