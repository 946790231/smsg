--装备进阶预览逻辑
--Erica
--
require("CardManager")
local CARD_TAG1 = 136
local CARD_TAG2 = 137
EquimentUpgradePreUIPanel = {
panel=nil,
ueid = nil,
equipment_info = {},
pre_info = nil,
tool_info = nil,
waitingUIPanle,
gold_num=0,
}

function EquimentUpgradePreUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function EquimentUpgradePreUIPanel:Create(para)
	local p_name = "EquimentUpgradePreUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	local tmpCard
	local act_hero_exp_progress
	local act_txt_atk_to
	
	local function createCard(data,tag)
		self.panel.layer:removeChildByTag(tag,true)
		local tcard = EquipmentCard:New()
		tcard:Init(data)
		tcard.card:setPosition(self.panel.card_bg:getPosition())
		tcard.card:setTag(tag)
		self.panel.layer:addChild(tcard.card)
		return tcard.card
	end
	
	if para then
		if para.ueid == nil then 
		   local equip = DataManager.getCanUpgradeEquip()
           para.ueid = equip.userEquipID
		end
		if para.ueid then
			self.ueid = para.ueid
			self.equipment_info = DataManager.getEquipmentById(self.ueid)
			self.tool_info = DataManager.getToolByEquId(self.equipment_info.equipId)
			
			self.tmpCard = createCard(self.equipment_info,CARD_TAG1)
			--[[require("CardManager")
			tmpCard = EquipmentCard:New()
			tmpCard:Init(self.equipment_info)
			tmpCard.card:setPosition(self.panel.card_bg:getPosition())
			local level_to = CCLabelBMFont:create("0","fnt/num16_green_img.fnt")
			level_to:setAnchorPoint(ccp(0.5,0.5))
			level_to:setPosition(tmpCard.card.lv_txt:getPosition())
			level_to:setVisible(false)
			tmpCard.card:addChild(level_to)		
			tmpCard.card.level_to = level_to
			self.panel.layer:addChild(tmpCard.card)
			self.tmpCard = tmpCard.card]]
			if self.tool_info then
				local tool = GetToolHead(self.tool_info)
				self.panel.layer:addChild(tool)
				tool:setPosition(self.panel.mer_1:getPosition())
				if self.tool_info.toolNum >= self.tool_info.needtoolNum then
					self.panel.txt_order:setFntFile("fnt/task_finished_num.fnt")
				else
					self.panel.txt_order:setFntFile("fnt/task_unfinished_num.fnt")
				end
			
				self.panel.txt_order:setString(self.tool_info.toolNum.."/"..self.tool_info.needtoolNum)
			end
            --网络请求获取预览信息
            self:showWaiting()
			NetReq.Equipment_mergePre(self.ueid)
		end
	end
	
	local function Back()
        BtnSoundEffect() 
		if para and  para.isHome then
			HomePanel_isShowSelectedPos=true
			LayerManager.back("EquimentUpgradePreUIPanel","HomePanel")	
		else
			local paras = {selectType=para.selectType,offy = para.offy}
			LayerManager.back("EquimentUpgradePreUIPanel","EquimentUpdatePreUIPanel",para)	
		end
	end
	
	function EquimentUpgradePreUIPanel_freshPre(equipment_pre,num,status)
        self:hideWaiting()
		local show_str
		local isShowAnim = true
		if status == -3 then
			isShowAnim = false
		end
		self.pre_info = equipment_pre
		self.gold_num=num
		RefreshPanelData(isShowAnim)
	end
	
	
	--元宝进阶对话框回调
	function GoldUpdateCallBack(buttonOrder)
        cclog("对话框回调:"..buttonOrder)
    	if buttonOrder==1 then --确定
            cclog("元宝进阶确定")
			NetReq.Equipment_merge(self.ueid,1)
            self:showWaiting()
        end
    end
    
    --元宝进阶二次确认框
    function GoldUpdate()
    	DialogPanel.ShowMsg("消耗"..self.gold_num.."元宝,进行装备进阶！", 1, GoldUpdateCallBack,nil,nil,"dialog/dialog_GoldUpdate_Label.png")
    end
	
	function EquimentUpgradePreUIPanel_freshUpgrade(rc,equipment_pre,status,is_upgrade_with_gold)
		self:hideWaiting()
		if rc == 1000 then		
			local temp_info = self.pre_info
			self.equipment_info = DataManager.getEquipmentById(para.ueid)
			self.pre_info = equipment_pre
		
            if not is_upgrade_with_gold then--非元宝进阶，才会删除材料
			    DataManager.removeToolListAfterMerge(self.tool_info.toolId,self.tool_info.needtoolNum)
            end
			--粒子效果
			self.tmpCard = createCard(temp_info,CARD_TAG1)
			showSuccAnim()
			
			local isShowAnim = true
			if status == -3 then
				isShowAnim = false
			end
            RefreshPanelData(isShowAnim)
			
			Tips("装备进阶成功！")
		else
            local show_str	
            if rc == 2001 then
    			show_str = "装备等级不足"
    		elseif rc == 2002 then
    			show_str = "材料不足"
			elseif rc == 2003 then
				show_str = "VIP等级不足"
			elseif rc == 2004 then
				show_str = "元宝不足"
    		else
    			show_str = "进阶失败"
            end
            if show_str then
                Tips(show_str)
            end
			
		end
	end
	 
	function showPerViewAction()
		self.panel.layer:removeChildByTag(CARD_TAG2,true)
		if act_txt_atk_to then
			self.panel.txt_atk_to:stopAction(act_txt_atk_to)
			act_txt_atk_to = nil
			self.panel.txt_atk_to:setOpacity(255)
		end
         --预览卡牌
		--[[
		local tmpCard = EquipmentCard:New()
		tmpCard:Init(self.pre_info)
        self.panel.layer:addChild(tmpCard.card,CARD_TAG)
		tmpCard.card:setPosition(self.panel.card_bg:getPosition())
        self.equPerCard = tmpCard.card]]
		self.equPerCard = createCard(self.pre_info,CARD_TAG2)
    
        act_txt_atk_to = ActionHelper.createCardShineForever(0.8,0.8,0.5)
        act_hero_per_card = ActionHelper.createCardShineForever(0.8,0.8,0.5)
		act_hero_per_card_2 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
		act_hero_per_card_3 = ActionHelper.createCardShineForever(0.8,0.8,0.5)
        
        self.act_hero_per_card = act_hero_per_card
        
        self.panel.txt_atk_to:runAction(act_txt_atk_to)
		self.equPerCard.hero_name:runAction(act_hero_per_card)
		self.equPerCard.eq:runAction(act_hero_per_card_2)
        self.equPerCard:runAction(act_hero_per_card_3)
    end
	
	--成功动画回调
    local function upgradeSuccAnimCallback()
        Back()
    end
	
	--播放动画
    function showSuccAnim()
        --播放进阶成功动画
        local animSprite,action = ActionHelper.createFrameAnim("equiment_upgrade")
        animSprite:runAction(action)
		animSprite:setPosition(self.panel.card_bg:getPosition())
		self.panel.layer:addChild(animSprite,1024)
        
    
        --插入吞噬成功的文字动画
        if not self.panel.UpgradeSucTxt then
            self.panel.UpgradeSucTxt = CreateCCSprite("particle/jscg.png")	
        	self.panel.layer:addChild(self.panel.UpgradeSucTxt,1024)
        end
        local sprite = self.panel.UpgradeSucTxt
        sprite:setPosition(ccp(240,480))
        sprite:setOpacity(0)
        sprite:runAction(ActionHelper.createFadeInMoveUpOneTime(upgradeSuccAnimCallback))
    end
	
	function RefreshPanelData(isShowAnim)	
		local name_w
		local name_g
		self.tool_info = DataManager.getToolByEquId(self.equipment_info.equipId)
		if self.tool_info then
			local tool = GetToolHead(self.tool_info)
			self.panel.layer:addChild(tool)
			tool:setPosition(self.panel.mer_1:getPosition())
			if self.tool_info.toolNum >= self.tool_info.needtoolNum then
				self.panel.txt_order:setFntFile("fnt/task_finished_num.fnt")
			else
				self.panel.txt_order:setFntFile("fnt/task_unfinished_num.fnt")
			end
			self.panel.txt_order:setString(self.tool_info.toolNum.."/"..self.tool_info.needtoolNum)
		end
		if self.equipment_info.equType == 1 then
			name_w = 'common/icon_atk.png'
			self.panel.txt_atk_from:setString(self.equipment_info.physicalAttack and self.equipment_info.physicalAttack or "0")
			self.panel.txt_atk_to:setString(self.pre_info.physicalAttack and "+"..(self.pre_info.physicalAttack-self.equipment_info.physicalAttack) or "+0")
		elseif self.equipment_info.equType == 2 then
			name_w = 'common/icon_def.png'
			self.panel.txt_atk_from:setString(self.equipment_info.physicalDefense and self.equipment_info.physicalDefense or "0")
			self.panel.txt_atk_to:setString(self.pre_info.physicalDefense and "+"..(self.pre_info.physicalDefense - self.equipment_info.physicalDefense) or "+0")
		elseif self.equipment_info.equType == 3 then
			name_w = 'common/icon_blood.png'
			self.panel.txt_atk_from:setString(self.equipment_info.life and self.equipment_info.life or "0")
			self.panel.txt_atk_to:setString(self.pre_info.life and "+"..(self.pre_info.life - self.equipment_info.life) or "+0")
		end
		self.tmpCard.lv_txt:setString(self.equipment_info.equipLevel)
        local item_icon = CreateCCSprite(name_w)
        self.panel.item_title_img:setTexture(item_icon:getTexture())
		if isShowAnim then
			self.panel.txt_atk_to:setVisible(true)
			--加入材料icon以及材料数据
			showPerViewAction()
			self.panel.top_tip_txt:setVisible(false)
		else
			if act_txt_atk_to then
				self.panel.txt_atk_to:stopAction(act_txt_atk_to)
				self.panel.txt_atk_to:setOpacity(255)
				act_txt_atk_to = nil
			end
			if act_hero_per_card_3 and self.equPerCard then
				self.equPerCard:stopAction(act_hero_per_card_3)
				act_hero_per_card_3 = nil
				self.equPerCard:setOpacity(255)
			end
			if act_hero_per_card and self.equPerCard then
				self.equPerCard.hero_name:stopAction(act_hero_per_card)
				self.equPerCard.hero_name:setOpacity(255)
				act_hero_per_card = nil
			end
			if act_hero_per_card_2 and self.equPerCard then
				self.equPerCard.eq:stopAction(act_hero_per_card_2)
				self.equPerCard.eq:setOpacity(255)
				act_hero_per_card_2 = nil
			end
			self.panel.txt_atk_to:setVisible(false)
			self.panel.top_tip_txt:setVisible(true)
		end
	end	


	--帮助
	local help_btn =  WidgetHelper.createRaiders(8)
	self.panel.layer:addChild(help_btn)
	


    self.panel.button_txt_strengthen_btn.item:registerScriptTapHandler(function() Back() end)
	self.panel.startupdate_btn.item:registerScriptTapHandler(function() self:StartUpgrade() end)
	
	self.panel.goldupdate_btn.item:registerScriptTapHandler(function() self:GoldUpgrade() end)

	
	--注册帮助监听
	
	
	--隐藏元宝进阶按钮
	-- self.panel.goldupdate:setVisible(false)
	-- self.panel.goldupdate_btn:setVisible(false)
	-- self.panel.startupdate:setPositionX(240)
	-- self.panel.startupdate_btn:setPositionX(240)
    
	--新手引导
	if para and para.isGuide then
		ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step4)
	end
		
    return self.panel
end

--退出
function EquimentUpgradePreUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function EquimentUpgradePreUIPanel:Hide()
	self.panel.layer:setVisible(false)
end

--显示
function EquimentUpgradePreUIPanel:Show()
	self.panel.layer:setVisible(true)
end

--开始进阶
function EquimentUpgradePreUIPanel:StartUpgrade()
	NetReq.Equipment_merge(self.ueid)
	self:showWaiting()
end

--元宝进阶
function EquimentUpgradePreUIPanel:GoldUpgrade()
	-- NetReq.Equipment_merge(self.ueid)
	local vipLevel=DataManager.getVipLevel()
	if vipLevel<6 then
		-- GoldUpdate()
		Tips("您的VIP等级不足,请升级至VIP6")
	else
		GoldUpdate()
	end
	
end

function EquimentUpgradePreUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function EquimentUpgradePreUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end