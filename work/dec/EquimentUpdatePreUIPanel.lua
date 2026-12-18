--装备强化预览逻辑
--Erica
--
EquimentUpdatePreUIPanel = {
panel=nil,
ueid = nil,
equipment_info = {},
pre_info = nil,
waitingUIPanle,
selectHeroId,--武将id，如果有该武将id，则表示页面跳转流程为 阵容->装备格子->装备详情->装备强化
}

function EquimentUpdatePreUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function EquimentUpdatePreUIPanel:Create(para)
	local p_name = "EquimentUpdatePreUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	local tmpCard
	local act_hero_exp_progress
	local act_txt_atk_to
	local level
	local awards_Layer
	if para then
		if para.ueid then
			self.ueid = para.ueid
			self.equipment_info = DataManager.getEquipmentById(self.ueid)
			require("CardManager")
			tmpCard = EquipmentCard:New()
			tmpCard:Init(self.equipment_info)
			tmpCard.card:setPosition(self.panel.title_bg_left:getPosition())
			self.panel.layer:addChild(tmpCard.card)
			self.tmpCard = tmpCard.card
			-- local statu = false
			-- if self.equipment_info.maxLevel == self.equipment_info.equipLevel then statu = true end
			-- self.panel.startupdate_btn.item:setEnabled(not statu)
			-- self.panel.startupdate_btn:setEnabled(not statu)
			-- self.panel.startupdateMAX_btn.item:setEnabled(not statu)
			-- self.panel.startupdateMAX_btn:setEnabled(not statu)
			-- self.panel.pre_btn:setEnabled(statu)
			-- self.panel.pre_btn.item:setEnabled(statu)
            --网络请求获取预览信息
            self:showWaiting()
			NetReq.LoadUpgradePreEquipmentOnline(self.ueid)
		end
        self.selectHeroId = para.selectHeroId
	end
	
	local function Back()
		self.hideWaiting()
        BtnSoundEffect() 
		if para and para.isHome then
			HomePanel_isShowSelectedPos=true
			LayerManager.back("EquimentUpdatePreUIPanel","HomePanel")	
		else
			local paras = {selectType=para.selectType,offy = para.offy}
			LayerManager.back("EquimentUpdatePreUIPanel","EquipmentPanel",paras)	
		end
	end


	--进阶预览
	function EquimentUpdatePreUIPanel_UpgradePre()
		self.ueid = ueid
		LayerManager.jump("EquimentUpdatePreUIPanel","EquimentUpgradePreUIPanel",para)
	end
	
	function EquimentUpdatePreUIPanel_updateAfterBack()
		local guide = ConfigManager.getValueByKey(ConfigManager.equiment_update_pre)
		if self.equipment_info.maxLevel == self.equipment_info.equipLevel and guide ~= nil then
			-- Back()
		end
	end
	
	function EquimentUpdatePreUIPanel_freshPre(equipment_pre)
        self:hideWaiting()
		local show_str
		self.pre_info = equipment_pre
		if equipment_pre.status == 1 then
			RefreshPanelData()
		elseif equipment_pre.status == -1 then
			show_str = "此次强化所需的银币不足"
		elseif equipment_pre.status == -2 then
			show_str = "装备等级已达到品质上限"
		end
        if show_str then
            Tips(show_str)
        end	
        local statu = false
		if self.equipment_info.maxLevel == self.equipment_info.equipLevel then statu = true end
		self.panel.startupdate_btn.item:setEnabled(not statu)
		self.panel.startupdate_btn:setEnabled(not statu)
		self.panel.startupdateMAX_btn.item:setEnabled(not statu)
		self.panel.startupdateMAX_btn:setEnabled(not statu)
		self.panel.pre_btn:setEnabled(statu)
		self.panel.pre_btn.item:setEnabled(statu)
	end

	--显示异常信息
	function showError(rc)
		local show_str	
		if rc == 2001 then
			show_str = "所需的银币不足"
		elseif rc == 2004 then
			show_str = "装备等级已达到品质上限"
		elseif rc == 2003 then
			show_str = "装备等级不能高于用户等级"
		else
			show_str = "强化失败"
		end
		if show_str then
			Tips(show_str)
		end
		local statu = false
		if self.equipment_info.maxLevel == self.equipment_info.equipLevel then statu = true end
		self.panel.startupdate_btn.item:setEnabled(not statu)
		self.panel.startupdate_btn:setEnabled(not statu)
		self.panel.startupdateMAX_btn.item:setEnabled(not statu)
		self.panel.startupdateMAX_btn:setEnabled(not statu)
		self.panel.pre_btn:setEnabled(statu)
		self.panel.pre_btn.item:setEnabled(statu)
	end
	
	function EquimentUpdatePreUIPanel_freshUpdate(rc,equipment_pre)
		self:hideWaiting()
		if rc == 1000 then		
			self.equipment_info = DataManager.getEquipmentById(para.ueid)
			self.pre_info = equipment_pre
			
			Tips("装备强化成功！")
			if level then
				local up_level = self.equipment_info.equipLevel - level
				if up_level > 1 then
					if awards_Layer then
						awards_Layer = nil
					end
					awards_Layer = self:Awards_Layer(self.equipment_info,{up_level},{1})
					self.panel.layer:addChild(awards_Layer,1024)
				else
					if awards_Layer then
						awards_Layer = nil
					end
					awards_Layer = self:Awards_Layer(self.equipment_info,{up_level},{2})
					self.panel.layer:addChild(awards_Layer,1024)
				end
			end
			
		else
            showError(rc)
		end
	end

	function EquimentUpdatePreUIPanel_freshAutoUpdate(rc,equipment_pre,equAutoUpdateList,error)--arg1状态码，arg2强化后装备属性，arg3强化后属性列表，arg4一键强化异常因为某种原因停止强化了
		self:hideWaiting()
		if rc == 1000 then 
			local endError  =  function() showError(error) end --回调函数
			self.equipment_info = DataManager.getEquipmentById(para.ueid)
			self.pre_info = equipment_pre
			Tips("一键装备强化成功！")
			playEquipmentListAction(equAutoUpdateList,endError)
		else
			showError(rc)
		end
	end

	function playEquipmentListAction(equAutoList,endComplete)--根据一个列表播放一组动画 arg1列表，arg2是完成函数
		if level then
			local typeList = {}
			local up_levelList = equAutoList
			for i,v in ipairs(equAutoList) do --处理下类型
				if v > 1 then
					table.insert(typeList,1)
				else
					table.insert(typeList,2)
				end 
			end
			if awards_Layer then
				awards_Layer = nil
			end
			awards_Layer = self:Awards_Layer(self.equipment_info,up_levelList,typeList,endComplete)
			self.panel.layer:addChild(awards_Layer,1024)
		end
	end
	 
	function showPerViewAction()   
		if act_hero_exp_progress then
			self.panel.txt_order:stopAction(act_hero_exp_progress)
			act_hero_exp_progress = nil
			self.panel.txt_order:setOpacity(255)
		end
		if act_txt_atk_to then
			self.panel.txt_atk_to:stopAction(act_txt_atk_to)
			act_txt_atk_to = nil
			self.panel.txt_atk_to:setOpacity(255)
		end
        local level_to_txt = self.pre_info.equipLevel
        self.tmpCard.level_to:setString(level_to_txt)
        
        local arr = CCArray:create()
        arr:addObject(CCFadeOut:create(0.5))
        arr:addObject(CCCallFuncN:create(function()
            self.tmpCard.lv_txt:setVisible(true)
            self.tmpCard.level_to:setVisible(false)
            end))
        arr:addObject(CCFadeIn:create(0.5))
        arr:addObject(CCCallFuncN:create(function()
            self.tmpCard.lv_txt:setVisible(false)
            self.tmpCard.level_to:setVisible(true)
            end))

        act_hero_exp_progress = CCRepeatForever:create(CCSequence:create(arr))
        act_txt_atk_to = ActionHelper.createFadeInFadeOutForever()
		
		self.panel.txt_order:runAction(act_hero_exp_progress)
		self.panel.txt_atk_to:runAction(act_txt_atk_to)		
    end 
	 
	function RefreshPanelData(_next)	
		local name_w
		local name_g
		if self.equipment_info.equType == 1 then
			name_w = 'common/icon_atk.png'
			cclog("self.equipment_info.physicalAttack"..self.equipment_info.physicalAttack)
			self.panel.txt_atk_from:setString(self.equipment_info.physicalAttack and self.equipment_info.physicalAttack or "0")
		elseif self.equipment_info.equType == 2 then
			name_w = 'common/icon_def.png'
			self.panel.txt_atk_from:setString(self.equipment_info.physicalDefense and self.equipment_info.physicalDefense or "0")
		elseif self.equipment_info.equType == 3 then
			name_w = 'common/icon_blood.png'
			self.panel.txt_atk_from:setString(self.equipment_info.life and self.equipment_info.life or "0")
		end
		self.panel.txt_order:setString(self.pre_info and "-"..self.pre_info.recyclePrice or "0")
		self.tmpCard.lv_txt:setString(self.equipment_info.equipLevel)
        local item_icon = CreateCCSprite(name_w)
        self.panel.item_title_img:setTexture(item_icon:getTexture())
        --显示成功率
        level = self.equipment_info.equipLevel
		if _next then
			local next_icon = CreateCCSprite("6.3equiment/startReUpdate_Label.png")
			self.panel.startupdate:setTexture(next_icon:getTexture())
			
			ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step5)
		end
	end	
	
	RefreshPanelData() 
    self.panel.button_txt_strengthen_btn.item:registerScriptTapHandler(function() Back() end)
	self.panel.startupdate_btn.item:registerScriptTapHandler(function() self:StartUpgrade() end)
	self.panel.startupdateMAX_btn.item:registerScriptTapHandler(function() self:StartUpgradeMAX() end)
	self.panel.pre_btn.item:registerScriptTapHandler(function() EquimentUpdatePreUIPanel_UpgradePre() end)
	--帮助
	local help_btn =  WidgetHelper.createRaiders(7)
	self.panel.layer:addChild(help_btn)


	
    --注册帮助监听
	
    return self.panel
end

--播放动画
function EquimentUpdatePreUIPanel:showStreamAnimation(layer,_type,calfunc,x,y,eq,up_level,_type,endComplete)
	local winSize = DirectorGetWinSize()
    
    
    local animSpriteHammer,actionHammer = ActionHelper.createFrameAnim("hammer")
    local animSpriteHammerFireLeft,actionHammerFireLeft = ActionHelper.createFrameAnim("hammer_fire")
    local animSpriteHammerFireRight,actionHammerFireRight = ActionHelper.createFrameAnim("hammer_fire")
    local animSpriteBuff,actionBuff = ActionHelper.createFrameAnim("buff_good")
    local ccSprite = CreateCCSprite()
    ccSprite:setOpacity(0)


    animSpriteHammer:setPosition(x,y)
    animSpriteBuff:setPosition(x,y)
    animSpriteHammerFireRight:setPosition(x+50,y+20)
    animSpriteHammerFireLeft:setPosition(x-45,y+25)
    
    layer:addChild(animSpriteHammerFireRight)
    layer:addChild(animSpriteHammerFireLeft)
    layer:addChild(animSpriteHammer)
    layer:addChild(animSpriteBuff)
    layer:addChild(ccSprite)
    
    local animF_run_time = 0.06
 	
	local arr_1 = CCArray:create()
    arr_1:addObject(CCDelayTime:create(animF_run_time*4))
    arr_1:addObject(actionHammerFireRight)
    local sq_1 = CCSequence:create(arr_1)
	
	local arr_2 = CCArray:create()
	arr_2:addObject(CCDelayTime:create(animF_run_time*20))
    arr_2:addObject(actionHammerFireLeft)
    local sq_2 = CCSequence:create(arr_2)
	
	

	local arr_3 = CCArray:create()
	local time =  (#up_level + 1)/2
	local time1 = CCDelayTime:create(1.98)
	local time2 = CCDelayTime:create(time+1.98)
	arr_3:addObject(time1)
	arr_3:addObject(actionBuff)
    local sq_3 = CCSequence:create(arr_3)

    local arr_4 = CCArray:create()
    arr_4:addObject(time2)
    local sq_4 = CCSequence:create(arr_4)
	
	
	function moveLastFromLayer()
		animSprite_f3:removeFromParentAndCleanup(true)
		if calfunc then
			calfunc()
		end
	end
	
	function moveFromLayer(animSprite)
		animSprite:removeFromParentAndCleanup(true)
	end
	
	eq:setOpacity(255)
	local arr = CCArray:create()
	local mv_to_left = CCMoveTo:create(animF_run_time,ccp(x-8,y))
    local mv_back = CCMoveTo:create(animF_run_time,ccp(x,y))
	local mv_to_right = CCMoveTo:create(animF_run_time,ccp(x+8,y))
    arr:addObject(CCDelayTime:create(animF_run_time*4))
	arr:addObject(mv_to_left)
    arr:addObject(mv_back)
	arr:addObject(CCDelayTime:create(animF_run_time*3))
	arr:addObject(mv_to_left)
    arr:addObject(mv_back)
	arr:addObject(CCDelayTime:create(animF_run_time*10))
	arr:addObject(mv_to_right)
    arr:addObject(mv_back)
	arr:addObject(CCDelayTime:create(animF_run_time*3))
	arr:addObject(mv_to_right)
    arr:addObject(mv_back)
	eq:runAction(CCSequence:create(arr))
	
	animSpriteHammer:runAction(CCSequence:createWithTwoActions(actionHammer,CCCallFunc:create(function() self:showAddValueAnimation(up_level,_type,x,y,endComplete) end)))
	animSpriteHammerFireRight:runAction(sq_1)
	animSpriteHammerFireLeft:runAction(sq_2)
	animSpriteBuff:runAction(sq_3)
	ccSprite:runAction(CCSequence:createWithTwoActions(sq_4,CCCallFunc:create(function()  calfunc() end)))
	
end


function EquimentUpdatePreUIPanel:Awards_Layer(data,up_level,_type,endComplete)
	local winSize = DirectorGetWinSize()
    local layer = CCLayerColor:create(ccc4(0,0,0,180))
	local x = winSize.width/2
	local y = winSize.height/2+35
	local y_offset = 180
    layer:setContentSize(CCSize(winSize.width,winSize.height))
	
    function remove_self()
		RefreshPanelData("next")
        layer:removeFromParentAndCleanup(true)
    end
	
    function ontouch(e,x,y)
		--remove_self()
        return true
    end
	
    layer:registerScriptTouchHandler(ontouch,false,-128,true)
    layer:setTouchEnabled(true)
	
	local imgId = data.imgId 
	local card_img = ResourcesManager.getTool(imgId)
    local eq = CreateCCSprite(card_img)
    eq:setPosition(x,y)
    layer:addChild(eq)
	self:showStreamAnimation(layer,1,remove_self,x,y,eq,up_level,_type,endComplete)
    return layer
end

--增加体力
function EquimentUpdatePreUIPanel:showAddValueAnimation(txt,_type,x,y,endComplete)
    --删除adds
    local spriteList = {}
    local function removeAdds() 
    	while #spriteList > 0 do
    		local v = table.remove(spriteList , 1)
    		v:removeFromParentAndCleanup(true) 
            v=nil
            if #spriteList == 0 then
            	EquimentUpdatePreUIPanel_updateAfterBack()
            	if endComplete then
            		endComplete()
           		end
            end
    	end
    end

    if #spriteList > 0 then
        removeAdds()
    end
    local tmplayer = CCDirector:sharedDirector():getRunningScene()
    if not tmplayer then cclog("Cannot show add : "..txt) return end
    local winSize= DirectorGetWinSize()
    for i,v in ipairs(txt) do
    	local nodes = CCnODE
    	local text = '+'..v
    	local typeText = _type[i]
    	local adds
		if typeText == 1 then 
			adds = CreateCCSprite("6.3equiment/updateout_img.png")
		elseif typeText == 2 then 
			adds = CreateCCSprite("6.3equiment/update_img.png")
		end
	    local len = string.len(text)
	    local bg_c = adds:getContentSize()
	    local txt_sprite = CCLabelBMFont:create(text,"fnt/equment_update.fnt") 
	    local adds_c = adds:getContentSize()
		local add_x = x-adds_c.width/4
		local add_y = y-40
	    adds:setPosition(add_x,add_y)
		txt_sprite:setPosition(adds_c.width/2+15*len,adds_c.height/2-2)
		txt_sprite:setAnchorPoint(ccp(0,0.5))
		adds:addChild(txt_sprite)
	    tmplayer:addChild(adds, 1024)
	    adds:setVisible(false)

	 

	     --出现后消失动画
	    local fadein_t = 0.2 * i 
	    local move_time = 0.5
	    local fadeout_t = 0.5
	    local fadein = CCFadeIn:create(fadein_t)
	    local move = CCMoveTo:create(move_time,ccp(add_x,add_y+80))
	    local fadeout = CCFadeOut:create(fadeout_t)
	    local actionBuff = ActionHelper.createFrameAnim("buff_good")
	    local arr = CCArray:create()
	    arr:addObject(fadein)
	    arr:addObject(CCCallFuncN:create(function() adds:setVisible(true) end))
	    arr:addObject(move)
	    arr:addObject(fadeout)
	    local arr2 = CCArray:create()
	    arr2:addObject(CCFadeIn:create(0.5+fadein_t))
	    arr2:addObject(CCFadeOut:create(fadeout_t))
	    if i == #txt then
	   		arr:addObject(CCCallFuncN:create(removeAdds))
	   	else
	   	end
	    local sq = CCSequence:create(arr)
		local sq_2 = CCSequence:create(arr2)
	    adds['action'] = sq
	    adds['actionc'] = sq_2
	    adds:runAction(adds.action)
	    txt_sprite:runAction(adds.actionc)
	    table.insert(spriteList,adds)
    end
end

--退出
function EquimentUpdatePreUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function EquimentUpdatePreUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function EquimentUpdatePreUIPanel:Show()
	self.panel.layer:setVisible(true)
end

--开始强化
function EquimentUpdatePreUIPanel:StartUpgrade()
	NetReq.LoadUpgradeEquipmentOnline(self.ueid)
	self:showWaiting()
end

--一键强化
function EquimentUpdatePreUIPanel:StartUpgradeMAX()
	--判断用户是否到达VIP1
	local user_info_vipLevel = DataManager.getUserInfo().vipLevel or 0
	if user_info_vipLevel > 1 then
		NetReq.Equipment_autoUpgrade(self.ueid)
		self:showWaiting()
	else--弹出一个Tips提醒用户
		Tips("VIP2开放一键强化功能")
		return
	end

end

function EquimentUpdatePreUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function EquimentUpdatePreUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end