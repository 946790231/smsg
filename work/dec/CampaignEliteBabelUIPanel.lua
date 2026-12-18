--出征怪物部队

require("SweepResultUIPanel")
require("EffectUtils")
require("TowerMapStatusManager")

CampaignEliteBabelUIPanel = {
panel = nil,
scene = nil,
sweep_info = {},
isNeedPlayMainMusic = true,	--如果是跳转到塔地图界面，不重新播放音乐
}
 
 function CampaignEliteBabelUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
 
function CampaignEliteBabelUIPanel:Create(para)
    local p_name = "CampaignEliteBabelUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
    local layer = self.panel.layer

	TowerBGMusic()		--播放背景音乐

	self.showWaiting()
	NetReq.Tower_enter()
	
	function CampaignEliteBabelUIPanel_on_received_net_response(rc,towerList)
		self:hideWaiting()
		if rc == 1000 then
			CampaignEliteBabelUIPanel_refreshUI(towerList)
		else
			Tips("失败!")
		end
	end
	
	function CampaignEliteBabelUIPanel_on_received_reset_response(rc,towerList)
		self:hideWaiting()
		if rc == 1000 then
			Tips("重置成功!")
			TowerMapStatusManager.resetTowerMapStatus()
			CampaignEliteBabelUIPanel_refreshUI(towerList)
		elseif rc == 2001 then
			Tips("金币不足")
		elseif rc == 2002 then
			if DataManager.getVipLevel() < DataManager.getMaxVipLevel() then 
				Tips("重置次数不足，请提升vip等级")
			else
				Tips("重置次数不足")
			end
		else
			Tips("重置失败!")
		end
	end
	
    function CampaignEliteBabelUIPanel_ItemCallback(item,x,y)
		local function CampaignEliteBabelUIPanel_ItemNormalJump()
			cclog("CampaignEliteBabelUIPanel_ItemNormalJump")
			self.isNeedPlayMainMusic = false
			LayerManager.jump("CampaignEliteBabelUIPanel","TowerMapPanel",{floorId=item.data.floor,isNeedPlayMainMusic = self.isNeedPlayMainMusic}) 
		end 
		if item["babel_btn"] then
			if (item.index == 0 and (x > 180 and x < 280)) or (item.index == 1 and (x > 280 and x < 390 )) then
				CampaignEliteBabelUIPanel_ItemNormalJump()
			end
		end
    end
	
	function CampaignEliteBabelUIPanel_ItemFoucusCallback(item,x,y)
		local item_x,item_y = item.campaign_item_bg:getPosition()
		if y > item_y - 55 and y < item_y + 55 then
			if item["babel_btn"] then
				if (item.index == 0 and (x > 180 and x < 280)) then
					local zero_item_bg = CreateCCSprite(item.data.pressedImg)
					item["babel_btn"]:setTexture(zero_item_bg:getTexture())
				elseif (item.index == 1 and (x > 280 and x < 390 )) then
					local one_item_bg = CreateCCSprite(item.data.pressedImg)
					item["babel_btn"]:setTexture(one_item_bg:getTexture())
				end 
			end
		end
    end
	
	 function CampaignEliteBabelUIPanel_ItemUnFoucusCallback(item,x,y)
		local item_x,item_y = item.campaign_item_bg:getPosition()
		if y > item_y - 55 and y < item_y + 55 then
			if item["babel_btn"] then
				if (item.index == 0 and (x > 180 and x < 280)) then
					local zero_item_bg = CreateCCSprite(item.data.normalImg)
					item["babel_btn"]:setTexture(zero_item_bg:getTexture())
				elseif (item.index == 1 and (x > 280 and x < 390 )) then
					local one_item_bg = CreateCCSprite(item.data.normalImg)
					item["babel_btn"]:setTexture(one_item_bg:getTexture())
				end
			end
		end
    end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local babel_btn
		local x,y = item.go_babel:getPosition()

		local function addBabelButton(status,btn_x,btn_y)
			item["babel_btn"]=nil
			if status == 1 then
				if item.data.times == 0 then
					babel_btn = CreateCCSprite("babel/done_btn_normal.png")
					babel_btn:setPosition(btn_x,btn_y)
					item.itemLayer:addChild(babel_btn)
					local gold_bright_sprite = CreateCCSprite("babel/done_btn_normal_shine.png")
					gold_bright_sprite:setPosition(btn_x,btn_y)
					item.itemLayer:addChild(gold_bright_sprite)
					gold_bright_sprite:runAction(ActionHelper.createFadeInFadeOutForever(1,1))
					item.level_num:setFntFile("fnt/num_16_white.fnt")
					item.item_done:setVisible(false)
					item.data.normalImg = "babel/done_btn_normal.png"
					item.data.pressedImg = "babel/done_btn_pressed.png"
					item["babel_btn"] = babel_btn
				else
					item.item_done:setVisible(true)
				end			
			elseif status == 0 then
				babel_btn = CreateCCSprite("babel/enter_btn_normal.png")
				babel_btn:setPosition(btn_x,btn_y)
				item.itemLayer:addChild(babel_btn)
				local arrow_sprite = CreateCCSprite("babel/enter_arrow_img.png")
				arrow_sprite:setPosition(btn_x,btn_y-25)
				item.itemLayer:addChild(arrow_sprite)
				arrow_sprite:runAction(ActionHelper.createMoveActionForever(0,-3))
				item.level_num:setFntFile("fnt/num_16_pr.fnt")
				item.item_done:setVisible(false)
				item.data.normalImg = "babel/enter_btn_normal.png"
				item.data.pressedImg = "babel/enter_btn_pressed.png"
				item["babel_btn"] = babel_btn
			else
				item.level_num:setFntFile("fnt/num_16_pr.fnt")
				item.item_done:setVisible(false)
			end
			if status == -1 then
				item.item_fail:setVisible(true)
			else
				item.item_fail:setVisible(false)
			end	
		end
		local index = data.stage%2
		item.index = index
		if index == 0 then
			--头像
			local heroIcon
			if data.status == 1 and data.times > 0 then
				data.icon = ResourcesManager.getHeroGrayIcon(data.bossImgId)
				heroIcon = GetHeroHeadForGrayHomePanel(data)
			else
				heroIcon = GetHeroHeadForHomePanel(data)
				heroIcon:setScale(0.8)
			end
			local herobg_contentSize = heroIcon:getContentSize()	
			item.itemLayer:addChild(heroIcon)
			local one_item_bg = CreateCCSprite("babel/item_boss_bg_img.png")	   
			item.campaign_item_bg:setTexture(one_item_bg:getTexture())
			heroIcon:setPosition(item.icon_hero_bg_right:getPosition())
			
			item["hero_sprit"] = heroIcon
			x = x-110
		else
			local zero_item_bg = CreateCCSprite("babel/item_normal_bg_img.png")	   
			item.campaign_item_bg:setTexture(zero_item_bg:getTexture())
			item.campaign_name:setVisible(false)
		end
		addBabelButton(item.data.status,x,y)
	end	
	
	local MAP_W = 450
	local MAP_H = 330
	local MAP_W_OFFSET = 15
	local MAP_H_OFFSET = 110
	--添加云动画元件
	
    local function addAnimObject()
        local cloud_list = {}
		for i=1,4 do
			local cloud = {}
            cloud= CreateCCSprite("babel/cloud_img_"..i..".png")
			local adds_c = cloud:getContentSize()
            cloud:setAnchorPoint(ccp(0,0))
            self.panel.scroll_view.container_layer:addChild(cloud)
            local arr = CCArray:create()     
 
            local function callback_resetCould(_index)
                cloud_list[_index]:removeFromParentAndCleanup(true)
                cloud_list[_index] = CreateCCSprite("babel/cloud_img_".._index..".png")
                cloud_list[_index]:setAnchorPoint(ccp(0,0))
                local adds_inner = cloud_list[_index]:getContentSize()
				local index_x = MAP_W + adds_inner.width
				local index_y = math.random(MAP_H) + MAP_H_OFFSET
                cloud_list[_index]:setPosition(index_x,index_y)
                local arr = CCArray:create()
				local time_ = math.random(10)+50+math.floor(adds_inner.width/50)*2
                arr:addObject(CCMoveTo:create(time_,ccp(-adds_inner.width,index_y)))
                arr:addObject(CCCallFuncN:create(function() callback_resetCould(_index)  end))
                local act = CCSequence:create(arr)
                cloud_list[_index]:runAction(act)
                self.panel.scroll_view.container_layer:addChild(cloud_list[_index])
            end
            
            local x = MAP_W+math.random(MAP_W/2) + adds_c.width/2
            local y = math.random(MAP_H) + MAP_H_OFFSET
            cloud:setPosition(x,y)
			local _time = math.random(10)+50+math.floor(adds_c.width/50)*2
            arr:addObject(CCMoveTo:create(_time,ccp(-adds_c.width,y)))
            arr:addObject(CCCallFuncN:create(function() callback_resetCould(i)  end))
            local act = CCSequence:create(arr)
            cloud:runAction(act)
			table.insert(cloud_list,cloud)
        end
    end
	
	function CampaignEliteBabelUIPanel_refreshUI(towerList)
		local isOpenNewForce = para.isOpenNewForce
		local default_num = 5
		local idx = {
			item_campaign_name = "bossName",
			item_level_num = "stageDesc",
		}
		if towerList and #towerList >0 then
			local data = {}
			if #towerList < default_num then
				--拼装数据
				for i=default_num,1,-1 do
					if i > #towerList then
						local floor_item = DataManager.getSystemTowerStageByIndex(i)
						floor_item.floor = (floor_item.index-1)*5 + 1
						floor_item.status = -2
						table.insert(data,floor_item)
					else
						table.insert(data,towerList[i])
					end
				end	
			else
				for i=#towerList,1,-1 do
					table.insert(data,towerList[i])
				end	
			end
			self.data = data
		else
			local data = {}
				--拼装数据
			for i=default_num,1,-1 do
				local floor_item = DataManager.getSystemTowerStageByIndex(i)
				floor_item.floor = (floor_item.index-1)*5 + 1
				if i == 1 then
					floor_item.status = 0
				else
					floor_item.status = -2
				end
				
				table.insert(data,floor_item)
			end	
			self.data = data
		end

		self.panel:InitListView(self.data or {},idx,OnItemShowCallback,CampaignEliteBabelUIPanel_ItemCallback,nil,0,nil,CampaignEliteBabelUIPanel_ItemFoucusCallback,CampaignEliteBabelUIPanel_ItemUnFoucusCallback)
		local scroll_view = self.panel.scroll_view
		if #towerList < 5 then
			scroll_view:setContentOffset(ccp(0,0))
		end
		if isOpenNewForce then--以动画的形式显示新增加的条目
			self.panel.layer:setTouchEnabled(false)
			local x,y = scroll_view.container_layer:getPosition()
			scroll_view:setContentOffset(ccp(0,y+scroll_view.item_h))
			
			local arr = CCArray:create()
			arr:addObject(CCDelayTime:create(0.3))
			arr:addObject(CCMoveBy:create(0.3, ccp(0,-scroll_view.item_h-10)))
			arr:addObject( CCMoveBy:create(0.1, ccp(0,10)))
			arr:addObject( CCCallFuncN:create(function() self.panel.layer:setTouchEnabled(true) end))
			
			local anim = CCSequence:create(arr)
			self.isShowingNewForceAnim = true
			scroll_view.container_layer:runAction(anim)
		end
		if #self.data > 0 then
			addAnimObject()
			local top_frame = CreateCCSprite("common/center_control_bg.png")	 
			top_frame:setPosition(self.panel.map_frame:getPosition())
			self.panel.layer:addChild(top_frame,3)
		end
	
	end
	
	--重置对话框回调
    function BabelRecover(buttonOrder)
    	if buttonOrder==1 then --确定
            self.showWaiting()
			NetReq.Tower_reset()
            --发送重置的请求
        end
    end
	
	local function CampaignEliteBabelUIPanel_resetBabel()
		cclog("CampaignEliteBabelUIPanel_resetBabel is click ")
		DialogPanel.ShowMsg("重置转生塔需要200元宝，是否重置？", 2, BabelRecover)
	end
	
    --CampaignEliteBabelUIPanel_refreshUI()

	self.panel.button_back_btn.item:registerScriptTapHandler(function() LayerManager.jump("CampaignEliteBabelUIPanel","CampaignEliteUIPanel",{currentMapIdToShow = 2}) BtnSoundEffect() end)
	self.panel.button_resetbabel_btn.item:registerScriptTapHandler(CampaignEliteBabelUIPanel_resetBabel)

	--帮助
	local help_btn =  WidgetHelper.createRaiders(10,30,110)
	self.panel.layer:addChild(help_btn,4)
	
	
	local function goToNextStep()
		ConfigManager.save(ConfigManager.KEY_BABEL_FIGHT_GUIDE,1) --争霸做完
		local items = self.panel.scroll_view.listview_items
        if items and items[#items] then
            --点击到最下面条目
        end
		LayerManager.jump("CampaignEliteBabelUIPanel","TowerMapPanel",{floorId=1,isNeedPlayMainMusic = self.isNeedPlayMainMusic})
    end
	
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step21)
	
    return self.panel
end

function CampaignEliteBabelUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function CampaignEliteBabelUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end

--退出
function CampaignEliteBabelUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CampaignEliteBabelUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)

		if self.isNeedPlayMainMusic then
			MainBGMusic()
		end
	end	
end

--显示
function CampaignEliteBabelUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:setTouchEnabled(true)
        --屏蔽触摸事件
    	self.panel.layer:registerScriptTouchHandler(function(e,x,y) return true end)
	end
end

function CampaignEliteBabelUIPanel:makeData()
	local floorlist = {}
	for i=1,20 do
		local floor_item = DataManager.getSystemTowerStageByIndex(i)
		floor_item.floor = (i-1)*5 + 1
		floor_item.status = 0
		table.insert(floorlist,floor_item)
	end	
	return floorlist
end
