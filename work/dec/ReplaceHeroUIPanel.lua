-- 更换武将逻辑
-- wurui
--

ReplaceHeroUIPanel = {
panel = nil,
}

local curPos = 1
function ReplaceHeroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function ReplaceHeroUIPanel:Create(para)
	local p_name = "ReplaceHeroUI"
    self.panel = Panel:New()
    local heroBean = para and para.heroBean
    
	local data = DataManager.getUnFightHeros() or {}
	local dataFight = DataManager.getFightHeros() or {}
    
    --按上阵位置升降
    table.sort(dataFight,function(a,b) return a.pos<b.pos end)
    
    --寻找阵形中，第一个空位
    function getFirstEmptyPos()
        for i=1,6 do 
            if not dataFight[i] or dataFight[i].pos ~= i then
                return i
            end
        end
    end
    
    self.panel:InitPanel(p_name)
	if heroBean then
	    curPos = heroBean.pos
    else
        if DataManager.isFightHerosFull() then --如果上阵人数已满，则选中阵形中最后一个武将所在的位置
            curPos = dataFight[#dataFight].pos
        else--如果有可用空位，寻找阵形中，第一个空位
            curPos = getFirstEmptyPos()
        end
    end
    
	self.panel.gototevern:setVisible(false)
	self.panel.gototevern_btn:setVisible(false)
	if #data == 0 then
		self.panel.show_none_txt:setVisible(true)
		local msg = ""
		msg = "没有可更换的武将"
		self.panel.show_none_txt:setString(msg)
		-- self.panel.no_item_bg_1:setVisible(true)
		-- self.panel.no_item_bg_2:setVisible(true)
		self.panel.gototevern:setVisible(true)
		self.panel.gototevern_btn:setVisible(true)

		self.panel.gototevern_btn.item:registerScriptTapHandler(function() LayerManager.jump("ReplaceHeroUIPanel","TavernPanel") BtnSoundEffect() end)
	end

    local idx = {		
		item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_do_fight="do_fight",
		item_level_info_value="level",
    }
    
	
	--列表item点击回调
	function ReplaceHeroUIPanel_ItemCall(item,x,y)		
		if x > 6 and x < 92 then
			local tmpHeroInfo = HeroInfoPanel3:New()
            local para = {}
            para.heroBean = item.data
            para.onlyShowCloseButton = true
			local tmppanel = tmpHeroInfo:Create(para)
			
			tmpHeroInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)			
		elseif  x > 320 and x < 430  and y<45 then
			if item.do_fight:getString() == "主公，无法上阵相同武将噢！" then
				Tips("主公，无法上阵相同武将噢！")
				return nil
			end
			self:showWaiting()
			if item then
				local eqsDic = DataManager.getEquipmentDicById(item.userHeroId) or {}
				
				NetReq.ChangeFightHeros(item.userHeroId, curPos)
			end			
		end
		
	end
	
	--排序
	HeroListSorter.LevelStarColorDescRichSoldier(data)
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		local x,y = item.head_icon:getPosition()
		hero:setPosition(x,y)
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero

		if data.stage and data.stage ~=0 then
			local stageLabel = CCLabelBMFont:create('+'..data.stage,"fnt/num16_img.fnt")
	        stageLabel:setPosition(x+150,y+26)
	        item.itemLayer:addChild(stageLabel)
		end
		
		for k=1,#dataFight do
			if data.heroId == dataFight[k].heroId then
				if dataFight[k].pos ~= curPos then
					item.do_fight:setString("主公，无法上阵相同武将噢！")
					item.do_fight:setColor(ccc3(255,0,0))
					break
				end
			end
		end

		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
			item["star_"..j.."fg"] = star
		end
		
		item.level_info_value:setString("Lv."..data.level)
		
		
		if heroBean then
			item.exchange:setVisible(true)
		else
			item.go_txt:setVisible(true)
		end
	end	
	
	--列表初始化
    self.panel:InitListView(data,idx,OnItemShowCallback,ReplaceHeroUIPanel_ItemCall)
	self.panel.back_btn_btn.item:registerScriptTapHandler(function() self:Back() BtnSoundEffect() end)
	
	local touch_pos = nil	
	function ReplaceHeroUIPanel_Ontouch(e,x,y)
		return true
	end
	
	--跟换武将接口网络回调
	function ReplaceHeroUIPanel_upgradeCallBack(rc)	
		self:hideWaiting()
		if rc == 1000 then
			if heroBean then
				Tips("更换武将成功")
			else
				Tips("上阵武将成功")
			end
		elseif rc == 2001 then 
			Tips("上阵人数满啦！")
		elseif rc == 2002 then
			Tips("最后一个武将不能下阵")
		elseif rc == 2003 then 
			Tips("主公，无法上阵相同武将噢！")
		else
			Tips("更换武将失败")
		end
        LayerManager.jump("ReplaceHeroUIPanel","HomePanel")
	end 
	
    return self.panel
end


--退出
function ReplaceHeroUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ReplaceHeroUIPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ReplaceHeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(ReplaceHeroUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

--返回按钮
function ReplaceHeroUIPanel:Back()
    LayerManager.back("ReplaceHeroUIPanel","HomePanel")
end

function ReplaceHeroUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function ReplaceHeroUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end