--装备页逻辑
--Erica
--
require("NetRequestHelper")
require("EquipmentInfoUIPanel")
require("EquipmentListSorter")
require("EquimentUpdatePreUIPanel")
require("EquimentUpgradePreUIPanel")
require("EquipmentTab")
require("SendMsgUIPanel")

EquipmentPanel = {
panel=nil,
g_selectType,	--状态
ueid = nil,
titleBtn=nil,
g_listView_offy,--偏移量
sendMsgUIPanel = nil,
}

function EquipmentPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function EquipmentPanel:Create(para)
    local p_name = "EquipmentUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
   	
	g_selectType = 1
	if para then
		if para.selectType then
			g_selectType = para.selectType
		end
		
		if para.offy then
			self.g_listView_offy = para.offy
		end
	end


	local idx = {
		item_in_value="in_value",
        item_atck_value="physicalAttack",
        -- item_elev_value="equipLevel",
        item_hero_name="heroName",
		-- item_head_icon ="icon",
		item_equi_name = "equipName",
    }

    --发送成功回调
    function EquipmentPanel_netSendCall(msgObj)
    	self:hideWaiting()
    	if msgObj.rc == 1000 then
    		Tips("使用成功")
    		self.g_listView_offy = self.panel:getListViewOffY()
			EquipmentPanel_freshList(g_selectType)
    	elseif msgObj.rc == 2001 then
    		Tips("材料不足")
    	else
    		Tips("服务器返回rc"..msgObj.rc)
    	end
    end

    --发喇叭窗口回调
    function EquipmentPanel_callSendMsg(act,data)
    	if act == "yes" then
    		self:showWaiting()
    		NetReq.System_sendMsg({msg = data})
    	end
    	if self.sendMsgUIPanel ~= nil then
    		self.sendMsgUIPanel = nil
    	end
	end

    --发喇叭函数
    function EquipmentPanel_sendMsg()
    	if self.sendMsgUIPanel == nil then
			self.sendMsgUIPanel = SendMsgUIPanel:New()
			self.sendMsgUIPanel:Create({callback = EquipmentPanel_callSendMsg})
			self.sendMsgUIPanel:Show()
			self.panel.layer:addChild(self.sendMsgUIPanel.panel.layer)
		end
	end
	
	--返回
	function EquipmentPanel_ItemCall(item,x,y)
		if x > 6 and x < 92 then
			if item.data.type == 2001 then
				local tmpEquipmentInfo = EquipmentInfoUIPanel:New()
				local tmppanel = tmpEquipmentInfo:Create(item.data.userEquipID,true,false)
				
				tmpEquipmentInfo:Show()
				self.panel.layer:addChild(tmppanel.layer)	
			end
		elseif x > 200 and x < 314 then
			if item.data.type == 2001 then
				-- if item.data.maxLevel == item.data.equipLevel then 
					-- EquipmentPanel_UpgradePre(item.data.userEquipID)
				-- end
				if DataManager.getUserLevel() >= Config.Equiment_dexterous then
					if item.data.equipColor > 1 then
						EquipmentPanel_concisiion(item.data.userEquipID)
					else
                       Tips("需蓝色品质以上，洗练可提高装备属性")
					end
				else
				Tips("40级开启，可洗练装备，提高装备属性")
				end
			end
		elseif x > 320 and x < 414 then
			if item.data.type == 2001 then
				-- if item.data.equipLevel < item.data.maxLevel then
				 if item.data.equipColor == 7 then
				 	EquipmentPanel_Zhuling(item.data.userEquipID)
				 else
				 	EquipmentPanel_UpdatePre(item.data.userEquipID)
				 end
				-- end
			elseif item.data.type == 4001 or item.data.type == 7001 or item.data.type == 9001 then
				local isOpen = true
				local isEqu = DataManager.isReachEquipBagLimit()
				local isHer = DataManager.isReachHeroBagLimit()
				if item.data.checkType == 1 then
				elseif item.data.checkType == 2 and isEqu then
					isOpen = false
					Tips("装备背包已满，无法打开")
				elseif item.data.checkType == 3 and isHer then
					isOpen = false
					Tips("武将背包已满，无法打开")
				elseif item.data.checkType == 4 then	
					if isEqu then
						isOpen = false
						Tips("装备背包已满，无法打开")
					elseif isHer then
						isOpen = false
						Tips("武将背包已满，无法打开")	
					end
				end
				
				if isOpen then
					EquipmentPanel_OpenGiftBox(item.data.toolId)
				end
			elseif item.data.type == 10001 then
				EquipmentPanel_sendMsg()
			end
		end
	end

	local function getParas(ueid)
		local paras = {ueid=ueid,selectType=g_selectType,
					  offy = self.panel:getListViewOffY()}
		return paras
	end

	--注灵
	function EquipmentPanel_Zhuling(ueid)
		local para = {}
		para.ueid = ueid
		para.selectType= g_selectType
		para.offy = self.panel:getListViewOffY()
		para.comeFrom = "EquipmentPanel"
		LayerManager.jump("EquipmentPanel","ZhuLingUIPanel",para)
	end

	--洗练
	function EquipmentPanel_concisiion(ueid)
		self.ueid = ueid
		LayerManager.jump("EquipmentPanel","EquimentConcisionUIPanel",getParas(ueid))
	end

	--强化预览
	function EquipmentPanel_UpdatePre(ueid)
		self.ueid = ueid
		LayerManager.jump("EquipmentPanel","EquimentUpdatePreUIPanel",getParas(ueid))
	end
	
		--进阶预览
	function EquipmentPanel_UpgradePre(ueid)
		self.ueid = ueid
		LayerManager.jump("EquipmentPanel","EquimentUpgradePreUIPanel",getParas(ueid))
	end
	
	--打开礼包	
	function EquipmentPanel_OpenGiftBox(toolId)
		--对话框回调
		local function EquipmentPanel_ResumePowerOK(buttonOrder)
			if buttonOrder==1 then --确定
				self:showWaiting()
				NetReq.openGiftBox(toolId)
			end
		end
		local tool = StaticDataManager.getToolById(toolId)
		local checkType = tool.checkType
		--if toolId == 30010 or toolId == 30011 or toolId == 40017 then
		if checkType == 5 then
			local user_info = DataManager.getUserInfo()
			if  math.floor(user_info.power) == DataManager.getPowerLimitByLevel(user_info.vipLevel) then
				Tips("体力已经是满的咯！")
				return
			end
			local add_strth =  0
			if toolId == 30010 then
				add_strth = 50
			elseif toolId == 30011 then
				add_strth = 100
			elseif toolId == 40017 then
				add_strth = 100
			end
			if math.floor(user_info.power + add_strth) > DataManager.getPowerLimitByLevel(user_info.vipLevel) then
				Tips("使用后超出体力上限部分会消失哦！")
				DialogPanel.ShowMsg("使用后超出体力上限部分会消失哦！", 2, EquipmentPanel_ResumePowerOK)
				return
			end
			 
		end
		self:showWaiting()
		NetReq.openGiftBox(toolId)
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local equipment
		if data.type == 2001 then
			local equipStar = data.equipStar or 0
			item.userEquipID = data.userEquipID
			
			if data.equType == 1 then
				item.info_to_txt:setString("攻击+")
				item.atck_value:setString(data.physicalAttack)
			elseif data.equType == 2 then
				item.info_to_txt:setString("防御+")
				item.atck_value:setString(data.physicalDefense)
			elseif data.equType == 3 then
				item.info_to_txt:setString("生命+")
				item.atck_value:setString(data.life)
			end
			
			local state = false
			if data.maxLevel == data.equipLevel then state = true end
			item.updata_pre_btn:setVisible(true)
			item.updata_dis_btn:setVisible(false)
			item.upgrade_pre_btn:setVisible(true)
			item.upgrade_dis_btn:setVisible(false)
			item.open_tool:setVisible(false)
			item.open_tool_btn:setVisible(false)
			item.upgrade_pre:setVisible(true)	
			item.updata_pre:setVisible(false)
			item.updata_zhuLing:setVisible(false)
			if data.equipColor == 7 then 
				item.updata_zhuLing:setVisible(true)
				item.updata_pre:setVisible(false)
			else
				item.updata_zhuLing:setVisible(false)
				item.updata_pre:setVisible(true)
			end
			equipment = GetEquipmentHead(data)			
		else
			item.open_tool:setVisible(false)
			item.open_tool_btn:setVisible(false)
			if data.type == 4001 or data.type == 7001 or data.type == 9001 or data.type == 10001 then
				item.open_tool:setVisible(true)
				item.open_tool_btn:setVisible(true)
			end
			item.upgrade_pre:setVisible(false)
			item.upgrade_pre_btn:setVisible(false)
			item.updata_pre:setVisible(false)
			item.updata_pre_btn:setVisible(false)
			item.updata_dis_btn:setVisible(false)
			item.updata_zhuLing:setVisible(false)
			item.upgrade_dis_btn:setVisible(false)
			item.info_to_txt:setVisible(false)
			item.in_value:setVisible(false)
			item.atck_value:setVisible(false)
			item.hero_name:setVisible(false)
	
			item.num_txt:setVisible(true)
			item.des_txt:setVisible(true)
						
			item.equi_name:setString(data.name)
			item.num_txt:setString("X"..data.toolNum)
			item.des_txt:setString(data.description)
			equipment = GetToolHead(data)
		end

		item.itemLayer:addChild(equipment)
		equipment:setPosition(item.head_icon:getPosition())
		
		item["equipment_sprit"] = equipment
		item.data = data
	end	
	
	function EquipmentPanel_freshList(_type) 
		self.panel.show_none_txt:setVisible(false)
		self.data = DataManager.getEquipmentListByType(_type)
		if self.sendMsgUIPanel then
			self.sendMsgUIPanel:Release()
		end
		if _type < 4 then
			local num_top = DataManager.getEquipBagLimit()
			local tol_num = DataManager.getEquipBagNum()
			self.panel.info_value:setString(tol_num.."/"..num_top)			
			--已穿戴，（强化等级，星级、颜色）降序排列
			EquipmentListSorter.IsDressedLevelColorStarDesc(self.data)
		end
		
		--[[
		if _type == 0 then
			local tool_list = DataManager.getToolList()
			for k=1,#tool_list do
				table.insert(self.data,tool_list[k])
			end
		end]]
		
		if #self.data == 0 then
			self.panel.show_none_txt:setVisible(true)
			local msg = ""
			if _type == 1 then
				msg = "没有可选择的武器"
			elseif _type == 2 then
				msg = "没有可选择的防具"
			elseif _type == 3 then
				msg = "没有可选择的马匹"
			elseif _type == 4 then
				msg = "没有可选择的材料"
			elseif _type == 5 then
				msg = "没有可选择的道具"
			elseif _type == 6 then
				msg = "没有可选择的技能书"
			end
			self.panel.show_none_txt:setString(msg)
		end
		self.panel:InitListView(self.data,idx,OnItemShowCallback,EquipmentPanel_ItemCall,self.g_listView_offy)
	end
		
	function DoBtn_click(i)
		self.g_listView_offy = nil
		g_selectType = i
		EquipmentPanel_freshList(g_selectType)
	end
	
			
	function EquipmentPanel_showRankItemPanel(select_idx)
    	DoBtn_click(select_idx)
    end
	
	--添加tab
	self.equipTab = EquipmentTab:New()
	local topranktab_layer = self.equipTab:create(EquipmentPanel_showRankItemPanel)	
    self.panel.layer:addChild(topranktab_layer)
    --默认选中第7个
	
    self.equipTab:selectTab(g_selectType)
	
	function EquipmentPanel_freshList_on_received_net_response(rc,msgObj)
		self:hideWaiting()
		if rc == 1000 then		
			Tips("材料打开成功")
			self.g_listView_offy = self.panel:getListViewOffY()
			EquipmentPanel_freshList(g_selectType)	
			local dropList = {}
			local _tool
			if msgObj.dt.tid then
                _tool = DataManager.getToolById(msgObj.dt.tid)
			end
			if _tool.animation == "1" then
				if msgObj.dt.dr then
					local heroList = msgObj.dt.dr.hls --掉落武将列表
					local equipList = msgObj.dt.dr.eqs--掉落装备列表
					local toolList = msgObj.dt.dr.tls--掉落材料列表
					--组装数据
					if heroList then
						for i=1,#heroList do
							local temp_item = {}
							temp_item = heroList[i]
							temp_item.showType = 1
							table.insert(dropList,temp_item)
						end

                           ---抽取到五星将的分享
		                for i,v in ipairs(heroList) do
		                	local vhero = DataManager.getHeroById(v.uhid)
		                	if vhero.heroStar >= 5 then 
		                       require("ShowOffUIPanel")
		                       local sp = ShowOffUIPanel:New()
		                       local panel = sp:Create({head="今日人品爆发，在《神魔三国》的礼包开出五星武将"..vhero.heroName.."，超强成长，超炫技能！！"})
		                       self.panel.layer:addChild(panel.layer)
		                       break
		                	end
		                end


					end
					if equipList then
						for i=1,#equipList do
							local temp_item = {}
							temp_item = equipList[i]
							temp_item.showType = 2
							table.insert(dropList,temp_item)
						end
					end
					if toolList then
						for i=1,#toolList do
							local temp_item = {}
							temp_item = toolList[i]
							temp_item.showType = 3
							table.insert(dropList,temp_item)
						end
					end	
					dropList.coin = msgObj.dt.dr.co and msgObj.dt.dr.co or 0
				end	
				
				local awards_Layer = self:OpenGiftBox_Layer(dropList,_tool)
				self.panel.layer:addChild(awards_Layer,1024)	
			else
				Tips("使用成功！")
			end

			--消耗材料提醒
			if msgObj.dt.ldr then
				local heroList = msgObj.dt.ldr.hls --掉落武将列表
				local equipList = msgObj.dt.ldr.eqs--掉落装备列表
				local toolList = msgObj.dt.ldr.tls--掉落材料列表
				local rdropList = {}
				if heroList and #heroList > 0 then
					for i=1,#heroList do
						local temp_item = {}
						temp_item = heroList[i]
						temp_item.showType = 1
						table.insert(rdropList,temp_item)
					end
				end
				if equipList and #equipList > 0 then
					for i=1,#equipList do
						local temp_item = {}
						temp_item = equipList[i]
						temp_item.showType = 2
						table.insert(rdropList,temp_item)
					end
				end
				if toolList and #toolList > 0 then
					for i=1,#toolList do
						local temp_item = {}
						temp_item = toolList[i]
						temp_item.showType = 3
						table.insert(rdropList,temp_item)
					end
				end
				if rdropList and #rdropList > 0 then
					local tipsString = "消耗："
					for i,v in ipairs(rdropList) do
						if v.showType == 1 then 	--英雄
							local heroInfo = DataManager.getToolsInfoByToolTypeAndId({toolType = 3001 ,toolId = v.shid})
							tipsString = tipsString..heroInfo.name.."x1 "
						elseif v.showType == 2 then --装备
							local equInfo = DataManager.getToolsInfoByToolTypeAndId({toolType = 2001 ,toolId = v.seid})
							tipsString = tipsString..equInfo.name.."x1 "
						elseif v.showType == 3 then --道具
							local toolInfo = DataManager.getToolById(v.tid)
							tipsString = tipsString..toolInfo.name.."x"..v.cnt.." "
						end
					end
					Tips(tipsString)
				end
			end		
		elseif rc == 2001 then
			Tips("没有该宝箱")
		elseif rc == 2002 then
			Tips("没有打开宝箱需要的钥匙")
		else
			Tips("宝箱打开失败")
		end
	end	

    self.panel.button_sell_btn.item:registerScriptTapHandler(function() LayerManager.jump("EquipmentPanel","EquimentSellPanel",{ueid=self.ueid}) BtnSoundEffect()  end)
	
	EquipmentPanel_freshList(g_selectType) 
	
	function EquipmentUIPanel_Ontouch(e,x,y)
		return true
	end
	
	if para and para.isGuide then
		ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step3)
	end
	
    return self.panel
end


--退出
function EquipmentPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function EquipmentPanel:Hide()
	if self.panel then
		cclog("EquipmentPanel Hide")
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function EquipmentPanel:Show()
	if self.panel then
		cclog("EquipmentPanel Show")
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(EquipmentUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end


--播放动画
function EquipmentPanel:showStreamAnimation(layer,calfunc,_type,x,y,data)
	local winSize = DirectorGetWinSize()

    local animSprite
    local animAction
	if _type == 1 then
		animSprite,animAction  = ActionHelper.createFrameAnim("obtain_material")
	elseif _type == 2 then
		animSprite,animAction  = ActionHelper.createFrameAnim("obtain_egg")
	end      
    
	animSprite:setPosition(x,y)
	layer:addChild(animSprite)
    
	local function showcardAnim(data,calfunc)
		local list = self:Cal_List()
		local scale = 0.7-0.03*(#data)
		local card_item = {}
		for k,v in ipairs(data) do
			local card = {}
			if v.showType == 1 then
				card = HeroCard:New() --big
				card:Init(v,1) 
			elseif v.showType == 2 then
				local equ_info = DataManager.getEquipmentById(v.ueid)
				card = EquipmentCard:New() --big
				card:Init(equ_info,1) 	
			elseif v.showType == 3 then
				card = MaterialCard:New() --big
				card:Init(v,1) 
			end
			
			card.card:setPosition(x,y)
			
			card.info = v
			local arry = CCArray:create()
			card.card:setScale(0)
			local k1 = 0
			if k > #list then
				k1 = #list
			else
				k1 = k
			end
			local mv = CCMoveTo:create(0.2,ccp(list[k1].x,list[k1].y))
			local scaleto = CCScaleTo:create(0.2,1.2*scale)
			local scalereback = CCScaleTo:create(0.1,1*scale)
			local arr = CCArray:create()
			arr:addObject(scaleto)
			arr:addObject(scalereback)
			local sq_3 = CCSequence:create(arr)
			
			ActionCallback(card.card,sq_3,{
				onComplete=function()
				end
			})
			ActionCallback(card.card,mv,{
				onComplete=function()
				end
			})
			card_item = card.card
			layer:addChild(card.card)
		end
		PerformWithDelay(card_item,1.5, calfunc)
	end
	
	
	function moveLastFromLayer()
		--播放卡牌掉落
		animSprite:removeFromParentAndCleanup(true)
		if #data == 0 then
			if calfunc then
				calfunc()
			end
		end
	end
	
	function DelayShowAnimCard()
		if #data > 0 then
			showcardAnim(data,calfunc)
		end
		if data.coin > 0 then
			Tips("获得"..data.coin.."银币")
		end
	end
	
	function moveFromLayer(animSprite)
		animSprite:removeFromParentAndCleanup(true)
	end
	animSprite:runAction(CCSequence:createWithTwoActions(animAction,CCCallFunc:create(function() moveLastFromLayer()  end)))

	local animSprite_1 = CreateBlankCCSprite()
	animSprite_1:setPosition(x,y)
	layer:addChild(animSprite_1)
	PerformWithDelay(animSprite_1,0.5, DelayShowAnimCard)
end


function EquipmentPanel:OpenGiftBox_Layer(dropList,tool)

	local winSize = DirectorGetWinSize()
    local layer = CCLayerColor:create(ccc4(0,0,0,180))
	local x = winSize.width/2
	local y = winSize.height/2
	local y_offset = 180
    layer:setContentSize(CCSize(winSize.width,winSize.height))
	
    function OpenGiftBox_remove_self()
        layer:removeFromParentAndCleanup(true)
    end
	
    function ontouch(e,x,y)
		--remove_self()
        return true
    end
	
    layer:registerScriptTouchHandler(ontouch,false,-128,true)
    layer:setTouchEnabled(true)
	if tool and (tool.type == 4001 or tool.type == 7001 or tool.type == 9001) then--4001为彩蛋
		self:showStreamAnimation(layer,OpenGiftBox_remove_self,2,x,y,dropList) -- 包含两种动画，1--材料，2--彩蛋
	end
	
	--材料	self:showStreamAnimation(layer,OpenGiftBox_remove_self,1,x,y,dropList)

    return layer
end

function EquipmentPanel:Cal_List()
	local data_list = {}
	local point_1 = {}
	point_1.x = 240 point_1.y = 365
	local point_2 = {}
	point_2.x = 110 point_2.y = 365
	local point_3 = {}
	point_3.x = 370 point_3.y = 365
	local point_4 = {}
	point_4.x = 240 point_4.y = 520
	local point_5 = {}
	point_5.x = 240 point_5.y = 210
	local point_6 = {}
	point_6.x = 110 point_6.y = 520
	local point_7 = {}
	point_7.x = 370 point_7.y = 520
	local point_8 = {}
	point_8.x = 110 point_8.y = 210
	local point_9 = {}
	point_9.x = 370 point_9.y = 210
	table.insert(data_list,point_1)
	table.insert(data_list,point_2)
	table.insert(data_list,point_3)
	table.insert(data_list,point_4)
	table.insert(data_list,point_5)
	table.insert(data_list,point_6)
	table.insert(data_list,point_7)
	table.insert(data_list,point_8)
	table.insert(data_list,point_9)
	return data_list
end
	
function EquipmentPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function EquipmentPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
	
