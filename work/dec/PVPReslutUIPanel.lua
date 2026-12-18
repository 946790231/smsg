--百人斩
--Terry
--
PVPReslutUIPanel = {
panel=nil,
}

function PVPReslutUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function PVPReslutUIPanel:Create(para)
	local p_name = "PVPReslutUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)

     require('ShareUIPanel')
    local share = ShareUIPanel:New()
    para.head = para.head or ''
    local panel =share:Create({head=("这是今天在《神魔三国》的百人斩中取得战绩。")})
    --self.panel.layer:addChild(panel.layer)
    panel.layer:setPosition(ccp(0,-45))
	
	self.panel.win_num1:setString(para.mwc) --最高连胜次数
	self.panel.win_num2:setString(para.wt) --胜利次数
	self.panel.win_num3:setString(para.ft) --失败次数
	self.panel.win_num4:setString(para.co) --获得的总的银币奖励
	--退出
	local function exit_btnCallBakc()
		LayerManager.back("PVPUIPanel","HomePanel")
	end
	self.panel.exit_btn.item:registerScriptTapHandler(exit_btnCallBakc)
	
	local hero_tool_list = {}

	if para.dr.gd and para.dr.gd ~= 0 then
		local info={name="金币",color=5,num=para.dr.gd,icon="events/gold_10.png"  }
		info.tp = 1
		table.insert(hero_tool_list,info)
	end

	if para.dr.mi and para.dr.mi ~= 0 then
		local info={name="神魂",color=5,color=5,num=para.dr.mi,icon="res/tool_icon/9.png"}
		info.tp = 1
		table.insert(hero_tool_list,info)
	end

	if para.dr then
		for i,v in ipairs(para.dr.hls) do
			local info = DeepCopy(v)
			info.tp = 1001
			table.insert(hero_tool_list,info)
		end
		for i,v in ipairs(para.dr.tls) do
			local info = DeepCopy(v)
			info.tp = 1002
			table.insert(hero_tool_list,info)
		end
		for i,v in ipairs(para.dr.eqs) do
			local info = DeepCopy(v)
			info.tp = 1003
			table.insert(hero_tool_list,info)
		end
	end


	for i=1,4 do
		local info = hero_tool_list[i]
		if info then
			local name
			local num
			local path
			local color = 1
			if info.tp == 1001 then
				name = info.hn
				num = "x1"
				path = DataManager.getHeroBySystemHeroId(info.shid) and DataManager.getHeroBySystemHeroId(info.shid).icon or nil
				color =  DataManager.getHeroBySystemHeroId(info.shid) and DataManager.getHeroBySystemHeroId(info.shid).color or 1
			elseif info.tp == 1002 then
				local staticTool =  DeepCopy(StaticDataManager.getToolById(info.tid))
				num = "x"..info.cnt
				name = staticTool.name
				path = staticTool.icon
				color = staticTool.color or 1
			elseif info.tp == 1003 then
				local staticTool = DataManager.getEquipmentBySystemId(info.seid)
				num = "x1"
				name = staticTool.equipName
				path = staticTool.icon
				color = staticTool.equipColor or 1
			elseif info.tp == 1 then
				num = info.num
				name = info.name
				path = info.icon
				color = info.color or 1
			end
			if name then
				self.panel['name_text'..i]:setString(name)
			end
			if num then
				self.panel['tool_num'..i]:setString(num)
			end
			if path then
				local icon = CreateCCSprite(path)
				self.panel['head_img'..i]:setTexture(icon:getTexture())
				local color_icon = CreateCCSprite("10.UIHelp/handbook_icon_frame_"..color..".png")
				self.panel["iconbox"..i]:setTexture(color_icon:getTexture())
			end
		else
			self.panel['head_img'..i]:setVisible(false)
			self.panel['iconbox'..i]:setVisible(false)
			self.panel['exchange_bg'..i]:setVisible(false)
			self.panel['tool_num'..i]:setVisible(false)
			self.panel['name_text'..i]:setVisible(false)
		end
	end

	local function PVPReslutUIPanel_Ontouch()
		return true
	end
	    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(PVPReslutUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function PVPReslutUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function PVPReslutUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function PVPReslutUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end