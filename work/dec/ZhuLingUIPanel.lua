ZhuLingUIPanel = {
	panel,
	_type = 1,
	tmpCard,
	zhuLingData,
}
require("SelectionOfMaterialsUIPanel")
function ZhuLingUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function ZhuLingUIPanel:Create(para)
    local p_name = "ZhuLingUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local equipmentInfo = DataManager.getEquipmentById(para.ueid)
    local userHeroID = equipmentInfo.userHeroId
    local userHero = DataManager.getHeroById(userHeroID)
    local tmpCard
    local addTxt 
    local removeTxt
    local white = ccc3(255,255,255)
    local green = ccc3(0,255,0)
    local red = ccc3(255,0,0)
    local add_succNum2 = 0
	local add_succNum3 = 0
    require("CardManager")
	tmpCard = EquipmentCardAction:New()
	tmpCard:Init(equipmentInfo)
	tmpCard.card:setPosition(self.panel.button_heroCardBox1_btn:getPosition())
	self.panel.layer:addChild(tmpCard.card)
	self.tmpCard = tmpCard.card

	local define = StaticDataManager.getSystemDeifyDefineInfoByEquId(equipmentInfo.equipId)
	if not define then cclog("function ZhuLingUIPanel:Create() has a nil value(define)") return end
	local lingInfo = StaticDataManager.getSystemDeifyAttrAndLevel(define.deifyId,equipmentInfo.star)
	if not lingInfo then cclog("function ZhuLingUIPanel:Create() has a nil value(lingInfo)") return end

	local function ZhuLingUIPanel_createNumberWithColor(txt1,color1,txt2,color2,size)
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


    local function tranTool(v)
    	local t  = {}
    	t = StaticDataManager.getToolById(v.tid)
    	t.toolNum = v.cnt
    	t.pro = v.pro
    	return t
	end

	function setSuccNumIFunc()
		local succ = self.zhuLingData.da.ra + add_succNum2
		if succ > 100 then succ = 100 end
		self.panel.succ_txt:setString(succ..'%')
	end

	function ZhuLingUIPanel_initUIPanel()
		if self.addTxt then
			self.addTxt:removeFromParentAndCleanup(true)
			self.addTxt = nil
		end
		if self.removeTxt then
			self.removeTxt:removeFromParentAndCleanup(true)
			self.removeTxt = nil
		end
		local addInfo = StaticDataManager.getSystemDeifyAttrAndLevel(define.deifyId,equipmentInfo.star+1)
		local removeInfo = StaticDataManager.getSystemDeifyAttrAndLevel(define.deifyId,equipmentInfo.star-1)
		if addInfo ~= nil then
			self.addTxt = ZhuLingUIPanel_createNumberWithColor(addInfo.attack,white,"("..addInfo.attack- lingInfo.attack..")",green,14)
		else
			self.addTxt = ZhuLingUIPanel_createNumberWithColor(lingInfo.attack,white,"(Max)",green,14)
		end
		if removeInfo ~= nil then
			self.removeTxt = ZhuLingUIPanel_createNumberWithColor(removeInfo.attack,white,"("..lingInfo.attack - removeInfo.attack..")",red,14)
		else
			cclog("has a nil value(removeInfo)")
		end
		if self.addTxt then
			self.panel.layer:addChild(self.addTxt)
		end
		if self.removeTxt then
			self.panel.layer:addChild(self.removeTxt)
		end
		local addx,addy = self.panel.add_succ:getPosition()
		if self.addTxt then
			self.addTxt:setPosition(addx+20,addy)
		end
		local removex,removey = self.panel.add_fail:getPosition()
		if self.removeTxt then
			self.removeTxt:setPosition(removex+20,removey)
		end


		--技能
		self.panel.skill_name:setString("无")
		--效果
		self.panel.skill_desc:setString("无")


		if equipmentInfo.star == 7 then --最大星级数
			local icon1 = CreateCCSprite("common/iconbox_unknow.png")
			local icon2 = CreateCCSprite("common/iconbox_unknow.png")
			local icon3 = CreateCCSprite("common/iconbox_unknow.png")
			self.panel.head_img1:setTexture(icon1:getTexture())
			self.panel.head_img2:setTexture(icon2:getTexture())
			self.panel.head_img3:setTexture(icon3:getTexture())
			self.panel.name_text1:setString('无')
			self.panel.name_text2:setString('无')
			self.panel.name_text3:setString('无')
			self.panel.name_num1:setString("0/0")
			self.panel.canSelect_img2:setVisible(false)
			self.panel.canSelect_img3:setVisible(false)
			return
		end

		--注灵图
		ZhuLingUIPanel_setImg1(self.zhuLingData.ul,self.zhuLingData.hul)
		ZhuLingUIPanel_select2()
		ZhuLingUIPanel_select3()
		setSuccNumIFunc()
	end

	function ZhuLingUIPanel_setImg1(info,hul)
		local icon = GetToolHead(tranTool(info))
		self.panel.head_img1:setTexture(icon:getTexture())
		self.panel.name_text1:setString(tranTool(info).name)
		self.panel.name_num1:setString(hul.."/"..tranTool(info).toolNum)
		if hul < tranTool(info).toolNum then
			self.panel.name_num1:setFntFile("fnt/num_14_img_red.fnt")
		else
			self.panel.name_num1:setFntFile("fnt/num_14_img.fnt")
		end
	end

	
	function ZhuLingUIPanel_select2(info)
		if info and info.toolNum ~= 0 then
			local icon = GetToolHead(info)
			self.panel.head_img2:setTexture(icon:getTexture())
			self.panel.name_text2:setString(info.name)
			self.panel.canSelect_img2:setVisible(false)
		else
			local icon = CreateCCSprite("common/iconbox.png")
			self.panel.head_img2:setTexture(icon:getTexture())
			self.panel.name_text2:setString(' ')
			self.panel.canSelect_img2:setVisible(true)
		end
		self.panel.head_img2.data = info
		add_succNum2 = info and info.pro or 0
		setSuccNumIFunc()
	end

	function ZhuLingUIPanel_select3(info,succ)
		if info and info.toolNum ~= 0 then
			local icon = GetToolHead(info)
			self.panel.head_img3:setTexture(icon:getTexture())
			self.panel.name_text3:setString(info.name)
			self.panel.canSelect_img3:setVisible(false)
		else
			local icon = CreateCCSprite("common/iconbox.png")
			self.panel.head_img3:setTexture(icon:getTexture())
			self.panel.name_text3:setString(' ')
			self.panel.canSelect_img3:setVisible(true)
		end
		self.panel.head_img3.data = info
		add_succNum3 = info and info.pro or 0
		setSuccNumIFunc()
	end
	

	function ZhuLingUIPanel_zhulingPre(msgObj)
		self:hideWaiting()
		self.zhuLingData = {}
		if msgObj.rc == 1000 then
			self.zhuLingData = msgObj.dt
			ZhuLingUIPanel_initUIPanel()
		end
	end

	function ZhuLingUIPanel_zhuling()
		local data = {}
		data.ueid = equipmentInfo.userEquipID
		if not data.ueid then cclog("function ZhuLingUIPanel_zhuling has a nil value(data.ueid)") end
		data.suid = self.panel.head_img2.data and self.panel.head_img2.data.toolId or 0
		data.pid = self.panel.head_img3.data and self.panel.head_img3.data.toolId or 0
		self:showWaiting()
		NetReq.Deify_anima(data)
	end


	function ZhuLingUIPanel_zhulingCall(msgObj)
		self:hideWaiting()
		if msgObj.rc == 1000 then
			self.zhuLingData.da = msgObj.dt.da
			self.zhuLingData.ul = msgObj.dt.ul
			self.zhuLingData.sls = msgObj.dt.sls
			self.zhuLingData.pls = msgObj.dt.pls
			self.zhuLingData.ul = msgObj.dt.ul
			self.zhuLingData.hul = msgObj.dt.hul
			equipmentInfo = DataManager.getEquipmentById(para.ueid)
			lingInfo = StaticDataManager.getSystemDeifyAttrAndLevel(define.deifyId,equipmentInfo.star)
			ZhuLingUIPanel_initUIPanel()
			tmpCard.info = equipmentInfo
			if msgObj.dt.iss == 1 then
				tmpCard:addStar(equipmentInfo.star)
				Tips("注灵成功，星数加1")
			elseif msgObj.dt.iss == 2 then
				Tips("注灵失败，星数不变")
			elseif msgObj.dt.iss == 3 then
				Tips("注灵失败，星数减1")
				tmpCard:removeStar(equipmentInfo.star)
			end
		elseif msgObj.rc == 2001 then
			Tips("材料不足，请主公努力收集") 
		elseif msgObj.rc == 2002 then
			Tips("增加成功率道具不足")
		elseif msgObj.rc == 2003 then
			Tips("保护材料道具不足")
		elseif msgObj.rc == 2004 then
			Tips("神器已经是最高等级")
		elseif msgObj.rc == 2005 then
			Tips("装备不存在")
		else
			Tips("server return rc error rc ="..msgObj.rc)
		end
	end


	function Head_img2Call(data)
		ZhuLingUIPanel_setEventEmbed(true)
		ZhuLingUIPanel_select2(data)
	end

	function Head_img3Call(data)
		ZhuLingUIPanel_setEventEmbed(true)
		ZhuLingUIPanel_select3(data)
	end

	function ZhuLingUIPanel_setEventEmbed(value)
		self.panel.layer:setTouchEnabled(value)
		self.panel.button_txt_strengthen_btn.item:setEnabled(value)
		self.panel.zhuLing_btn_btn.item:setEnabled(value)
	end

	function ZhuLingUIPanel_touchSelect(x,y)
		if equipmentInfo.star == 7 then return end
		if isClickSprite(self.panel.head_img2,x,y) then --点击第二个
			ZhuLingUIPanel_setEventEmbed(false)
			local s = SelectionOfMaterialsUIPanel:New()
			local l = s:Create({data = self.zhuLingData.sls,callback = Head_img2Call})
			self.panel.layer:addChild(l.layer,10)
		end
		if isClickSprite(self.panel.head_img3,x,y) then  --点击第三个
			ZhuLingUIPanel_setEventEmbed(false)
			local s = SelectionOfMaterialsUIPanel:New()
			local l = s:Create({data = self.zhuLingData.pls,callback = Head_img3Call})
			self.panel.layer:addChild(l.layer,10)
		end
	end


	local touch_pos
	function ZhuLingUIPanel_Ontouch(et,x,y)
		if et == "began" then
			touch_pos={x=x,y=y}
		elseif et == "moved" then
			if touch_pos then
                if math.abs(touch_pos.x -x ) >10 or math.abs(touch_pos.y - y ) >10 then
                    touch_pos = nil
                end
            end
		else	
			if touch_pos then     
				ZhuLingUIPanel_touchSelect(touch_pos.x,touch_pos.y)
                touch_pos = nil
    		end
		end
		return true
	end

	function ZhuLingUIPanel_back()
		if para.comeFrom == nil then
			LayerManager.back("ZhuLingUIPanel","SelectionOfGodUIPanel",para)
		elseif para.comeFrom == "HomePanel" then
			HomePanel_isShowSelectedPos=true
			LayerManager.back("ZhuLingUIPanel",para.comeFrom,para)
		else
			LayerManager.back("ZhuLingUIPanel",para.comeFrom,para)
		end
	end

	local paraData = {}
	-- paraData.uhid = userHeroID
	paraData.tp = self._type
	paraData.did = equipmentInfo.equipId
	paraData.ueid = equipmentInfo.userEquipID
	self:showWaiting()
	NetReq.Deify_animaPre(paraData)
	self.panel.zhuLing_btn_btn.item:registerScriptTapHandler(function() ZhuLingUIPanel_zhuling() end)
    self.panel.button_txt_strengthen_btn.item:registerScriptTapHandler(function() ZhuLingUIPanel_back() end)
    self.panel.layer:registerScriptTouchHandler(ZhuLingUIPanel_Ontouch)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function ZhuLingUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function ZhuLingUIPanel:Hide()
	self.panel.layer:setVisible(false)
	
end

--显示
function ZhuLingUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function ZhuLingUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ZhuLingUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end