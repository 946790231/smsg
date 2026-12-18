--战报panel
--zhc（Gavin）
RepairReportUIPanel = {
	panel = nil,
	reportLayer = nil,
	pos = {{x=310,y=520},{x=355,y=520},{x=405,y=520}},
	comeFrom = nil
}
function RepairReportUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function RepairReportUIPanel:Create(para)
	local p_name = "EmptyUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
    self.comeFrom = para.comeFrom
    self.reportLayer = CCLayer:create()
    self.panel.layer:addChild(self.reportLayer)
    self:update()
    return self.panel
end

 --创建胜利的战报
function RepairReportUIPanel:createWin(data)
	local function callback()
		local fightResult = DataTranslater.tranRepairerReport(data)
		fightResult.comeFrom = self.comeFrom
		LayerManager.jump("RepairRoomUIPanel","FightPanel",{fightResult=fightResult})
	end
	local function btnClick()
		local tip = "你被玩家"..data.atu.."攻击了，你胜利了，可继续在此修炼"
		DialogPanel.ShowMsg(tip, 1, callback,"war/chakan.png",nil,"Repair/zhanbao_title.png")
    	DataManager.removeRepairReportInfo(data)
    	self:update()
    end
    local button = createMenuItem('Repair/win_nor.png', 'Repair/win_pre.png',0,0, btnClick, nil,"war/lift_dis.png")
    return button
end

 --创建输的战报
function RepairReportUIPanel:createFaild(data)
	local function callback()
		local fightResult = DataTranslater.tranRepairerReport(data)
		fightResult.comeFrom = self.comeFrom
		LayerManager.jump("RepairRoomUIPanel","FightPanel",{fightResult=fightResult})
	end
	local function btnClick()
		local tip = "你被玩家"..data.atu.."攻击了，你失败了，被踢出修炼室，您此次共修炼"..data.cd.."分钟，获得神魂"..data.snum.."点"
		DialogPanel.ShowMsg(tip, 1, callback,"war/chakan.png",nil,"Repair/zhanbao_title.png")
    	DataManager.removeRepairReportInfo(data)
    	self:update()
    end
    local button = createMenuItem('war/jian_nor.png', 'war/jian_pre.png',0,0, btnClick, nil,"war/lift_dis.png")
    return button
end

--创建修炼完成的战报
function RepairReportUIPanel:createOver(data)
	local function callback()

	end
	local function btnClick()
		local tip = "恭喜您成功地完成一次修炼，总获得神魂"..data.snum.."点，请再接再厉！"
		DialogPanel.ShowMsg(tip, 1, callback,nil,nil,"Repair/zhanbao_title.png")
    	DataManager.removeRepairReportInfo(data)
    	self:update()
    end
    local button = createMenuItem('Repair/msg_nor.png', 'Repair/msg_pre.png',0,0, btnClick, nil,"war/lift_dis.png")
    return button
end

--更新方法
function RepairReportUIPanel:update()
	self.reportLayer:removeAllChildrenWithCleanup(true)
	local reportList = {}
	local buttonList = {}
	local rp1 = DataManager.getRepairReportInfoByType(1)
	local rp2 = DataManager.getRepairReportInfoByType(2)
	local rp3 = DataManager.getRepairReportInfoByType(3)
	if rp1 then
		table.insert(reportList,rp1)
	end
	if rp2 then
		table.insert(reportList,rp2)
	end
	if rp3 then
		table.insert(reportList,rp3)
	end
	for i,v in ipairs(reportList) do
		local button = nil
		if v.type == 1 then
			button = self:createWin(v)
		elseif v.type == 2 then
			button = self:createFaild(v)
		elseif v.type == 3 then
			button = self:createOver(v)
		end
		table.insert(buttonList,button)
	end
	for i,v in ipairs(buttonList) do
		self.reportLayer:addChild(v)
		local pos = self.pos[i]
		v:setPosition(ccp(pos.x,pos.y))
	end
end

--退出
function RepairReportUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RepairReportUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RepairReportUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end