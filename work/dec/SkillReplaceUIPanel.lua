--技能
--Terry
--
--TODO 代码优化：不要传bean及index,数据在传入之前，在父页面，先组装后。长的if else结构的条件，不使用index和数字区分

local needToodId
SkillReplaceUIPanel = {
panel=nil,
detail_txt = nil,
skillName = ""
}

function SkillReplaceUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function SkillReplaceUIPanel:Create(para)
	local p_name = "SkillReplaceUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
		
	--设置查看技能
	local function setSkillInfo(heroBean,index)
		local name = ""
		local desc = ""
		local imgPath = -1
		if index == 1 then --主动
			name = heroBean.planSkillName
			desc = heroBean.planSkill
			imgPath = heroBean.planResId
		elseif index == 2 then
			name = heroBean.normalSkillName
			desc = heroBean.normalSkill
			imgPath = heroBean.normalResId
		elseif index == 3 then --天赋技能
			name = heroBean.skillName1
			desc = heroBean.skillInfo1
			imgPath = heroBean.skillResId1
		elseif index == 4 then --血祭技能
			name = heroBean.ritualSkillName
			desc = heroBean.ritualSkillInfo
			imgPath = heroBean.ritualSkillResId
		elseif index >= 5 then --被动技能
			name = heroBean["passiveName"..(index-4)]
			desc = heroBean["passiveInfo"..(index-4)]
			imgPath = heroBean["passiveResId"..(index-4)]
			
			local skillGroupId = heroBean["skillGroupId"..(index-4)]
			local flag,toolId = DataManager.getUpgradeBookExist(skillGroupId)
			needToodId = toolId --需要的Id
			self.panel.button_left_btn.item:setEnabled(flag)
		end
		self.skillName = name
		self.panel.skill_name:setString(name)
		self.panel.skill_desc:setString(desc)
		
		local skIcon =  CreateCCSprite(string.format("res/tool/%d.png",imgPath))
		panel.layer:addChild(skIcon)
		skIcon:setPosition(self.panel.faguang:getPosition())
	end
	setSkillInfo(para.heroBean,para.index)

	local function setBtnHide()
		self.panel.button_left:setVisible(false)
		self.panel.button_right:setVisible(false)
		self.panel.button_left_btn:setVisible(false)
		self.panel.button_right_btn:setVisible(false)
	end
	
	local function setImage(imgPath)
		local texture=CCTextureCache:sharedTextureCache():addImage(imgPath)
		self.panel.tf_skill_text:setTexture(texture)
	end
	
	if para.showType == "zhudong" then --主动 
		setBtnHide()
		setImage("skill/skill_text.png")
	elseif para.showType == "beidong" then--被动
		setImage("skill/skilled_text.png")
	elseif para.showType == "tianfu" then--天赋
		setBtnHide()
		setImage("skill/tf_skill_text.png")
	elseif para.showType == "putong" then--普通
		setBtnHide()
		setImage("skill/normal_text.png")
	elseif para.showType == "xueji" then--血祭
		setBtnHide()
		setImage("skill/ritual_text.png")
	end
 
	--需要用到needToodId提供外部调用
	function SkillReplaceUIPanel_getToodId()
		return needToodId
	end
	
	function SkillReplaceUIPanel_Hero_upgradeSkill(msgObj)
		self:hideWaiting()
		if msgObj then
			if msgObj.rc == 1000 then
				Tips("升阶成功")
				para.parent:UpdateSkill()
				setSkillInfo(para.heroBean,para.index)
			elseif msgObj.rc == 2001 then
				Tips("没有所需要的技能书")
			end
		end
	end   
	
	function SkillReplaceUIPanel_Hero_forgetSkill(msgObj)
		self:hideWaiting()
		if msgObj then
			if msgObj.rc == 1000 then
				para.parent:UpdateSkill()
				self:Release()
				Tips("遗忘成功")
			end
		end
	end
	--升阶按钮
	local function left_btnCallBack()
		self:showWaiting()
		local ix = para.index-4
		local userHeroId = para.heroBean.userHeroId
		local heroSkillId = para.heroBean["heroId"..ix]
		NetReq.Hero_upgradeSkill(userHeroId,heroSkillId)
		BtnSoundEffect()
	end
	self.panel.button_left_btn.item:registerScriptTapHandler(left_btnCallBack)
	
	--遗忘按钮
	local function right_btnCallBack()
		local function lostSkill_btnCallBack()
			self:showWaiting()
			local ix = para.index-4
			local userHeroId = para.heroBean.userHeroId
			local heroSkillId = para.heroBean["heroId"..ix]
			NetReq.Hero_forgetSkill(userHeroId,heroSkillId)
		end
		DialogPanel.ShowMsg("您确定要遗忘"..self.skillName.."吗？", 1, lostSkill_btnCallBack,nil,nil,"skill/tips_title.png")
		BtnSoundEffect()
	end
	self.panel.button_right_btn.item:registerScriptTapHandler(right_btnCallBack)
	
	--关闭按钮
	local function close_btnCallBack()
		self:Release()
		BtnSoundEffect()
	end
	self.panel.button_close_btn.item:registerScriptTapHandler(close_btnCallBack)
	
    --加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
	local function SkillReplaceUIPanel_Ontouch()
		return true
	end
    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(SkillReplaceUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end

--退出
function SkillReplaceUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function SkillReplaceUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SkillReplaceUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function SkillReplaceUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SkillReplaceUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
