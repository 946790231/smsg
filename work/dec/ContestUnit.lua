ContestUnit = {
	

}--擂台赛工具类
QINGLONG_ID = 12801--青龙组ID
BAIHU_ID = 12802--白虎组ID
ZHUQUE_ID = 12803--朱雀组ID
XUANWU_ID = 12804--玄武组ID
LIUSHISI_ID = 64 --六十四强ID
SANSHIER_ID = 32--三十二强ID
SHILIU_ID = 16
BA_ID = 8
SI_ID = 4
ER_ID = 2
YI_ID = 1
XIAZHU_ID = 0

--开始时间动作
function ContestUnit.startTimeAction(panel,time)
	local cc = CreateBlankCCSprite()
    local animation = CCAnimation:createWithSpriteFrames(nil,1)
    local arr = CCArray:create()
    arr:addObject(CCAnimate:create(animation))
    arr:addObject(CCDelayTime:create(0.1))
	arr:addObject(CCCallFunc:create(function()  end))
    local  onlineTimerAction = CCRepeatForever:create(CCSequence:create(arr))
    panel.layer:addChild(cc)
    cc:runAction(onlineTimerAction)
    panel["cc"] = cc
    panel["onlineTimerAction"] = onlineTimerAction
end

--停止倒计时
function ContestUnit.stopTimerAction(panel)
	if panel.cc ~= nil and panel.onlineTimerAction ~= nil then
        panel.cc:stopAction(panel.onlineTimerAction)
        panel.cc:setVisible(false)
        panel.cc = nil
        panel.onlineTimerAction = nil
    end
end

--初始化的时候执行
function ContestUnit.initPanel(panel)
	local panelname = panel.name
	panel.isOpen = false
	ContestUnit.setGroupVisible(panel.panel,false,panel.index)
	ContestUnit.panelAddClick(panel.panel)
	if panelname == "128" then
		ContestUnit.setGroupNameItem(panel.panel,false)
	elseif panelname == "64" then
		
	elseif panelname == "32" then
		
	elseif panelname == "16" then
		
	elseif panelname == "8" then
		
	elseif panelname == "4" then
		
	elseif panelname == "2" then
		
	elseif panelname == "1" then
		
	elseif panelname == "vs" then
		ContestUnit.setButtonVisible(panel.panel,false,panel.index)
	end
end

--添加点击时间
function ContestUnit.panelAddClick(panel,panelname)
	local function cliclk()
		Tips("11111")
	end
	--panel.title_btn.item:registerScriptTapHandler(function() cliclk ()end)
end

--获取各个panel大小
function ContestUnit.getContentSizeHeight(panelname,panel)
	local x = 0
	if panelname == "128" then
		x = 75 + 16 * 35 + 40
	elseif panelname == "64" then
		x = 75 + 32 * 35
	elseif panelname == "32" then
		x = 75 + 16 * 35
	elseif panelname == "16" then
		x = 75 + 8 * 35
	elseif panelname == "8" then
		x = 75 + 4 * 35
	elseif panelname == "4" then
		x = 75 + 2 * 35
	elseif panelname == "2" then
		x = 75 + 1 * 35
	elseif panelname == "1" then
		x = 75 + 1 * 35
	elseif panelname == "vs" then
		x = 75 + 62 * 8
	end
	if panel.isOpen == false then
		x = 75
	end
	return x
end

--使用在擂台赛类里面
function ContestUnit.setButtonVisible(panel,visible,index)--这个方法只在下注界面使用
	for i=1,index or 8 do
		if panel["group"..i.."_button_1"] then
			panel["group"..i.."_button_1"]:setVisible(visible)
			panel["group"..i.."_button_1_btn"].item:setVisible(visible)
		end
		if panel["group"..i.."_button_2"] then
			panel["group"..i.."_button_2"]:setVisible(visible)
			panel["group"..i.."_button_2_btn"].item:setVisible(visible)
		end
	end
end

--设置组
function ContestUnit.setGroupVisible(panel,visible,index)
	for i=1,index do
		if panel["user_group"..i] then
			panel["user_group"..i]:setVisible(visible)
		end
		if panel["user_group"..i.."_name1"] then
			panel["user_group"..i.."_name1"]:setVisible(visible)
		end
		if panel["user_group"..i.."_name2"] then
			panel["user_group"..i.."_name2"]:setVisible(visible)
		end
		if panel["user_group"..i.."1_txt"] then
			panel["user_group"..i.."1_txt"]:setVisible(visible)
		end
		if panel["user_group"..i.."2_txt"] then
			panel["user_group"..i.."2_txt"]:setVisible(visible)
		end
	end
end

--设置下注可见性
function ContestUnit.setPourVisible(panel,visible,index)
	for i=1,index or 8 do
		if panel["user_group"..i.."_haspour1"] then
			panel["user_group"..i.."_haspour1"]:setVisible(visible)
		end
		if panel["user_group"..i.."_haspour2"] then
			panel["user_group"..i.."_haspour2"]:setVisible(visible)
		end
		if panel["user_group"..i.."_pour1_txt"] then
			panel["user_group"..i.."_pour1_txt"]:setVisible(visible)
		end
		if panel["user_group"..i.."_pour2_txt"] then
			panel["user_group"..i.."_pour2_txt"]:setVisible(visible)
		end
	end
end

--显示名字
function ContestUnit.setGroupName(panel,nameList)
	for i,v in ipairs(nameList) do
		if panel["user_group"..i.."1_txt"] then
			panel["user_group"..i.."1_txt"]:setString(v)
		end
		if panel["user_group"..i.."2_txt"] then
			panel["user_group"..i.."2_txt"]:setVisible(v)
		end
	end
end

--设置pour的数字
function ContestUnit.setPourNum(panel,numList)
   for i,v in ipairs(numList) do
   		if panel["user_group"..i.."_pour1_txt"] then
			panel["user_group"..i.."_pour1_txt"]:setVisible(visible)
		end
		if panel["user_group"..i.."_pour2_txt"] then
			panel["user_group"..i.."_pour2_txt"]:setVisible(visible)
		end
   end
end

--设置组名的可见性
function ContestUnit.setGroupNameItem(panel,visible)
	if panel.group_name then
		panel.group_name:setVisible(visible)
	end
end

--改变组名图片的内容
function ContestUnit.setGroupTextture(panel,groupid)
	local path = "contest/zhuque_group.png"
	if groupid == QINGLONG_ID then
		path = "contest/qinglong_group.png"
	elseif groupid == BAIHU_ID then
		path = "contest/baihu_group.png"
	elseif groupid == ZHUQUE_ID then
		path = "contest/zhuque_group.png"
	elseif groupid == XUANWU_ID then
		path = "contest/xuanwu_group.png"
	end
	if panel.group_name then
		local texture=CCTextureCache:sharedTextureCache():addImage(path)
		panel.group_name:setTexture(texture)
	end
end