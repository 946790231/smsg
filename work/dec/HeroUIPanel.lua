-- 武将列表逻辑文件
-- wurui
--
require("HeroInfoPanel3")

require("CardManager")

HeroUIPanel = {
panel = nil,
index=nil,
}

function HeroUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
	--self.Init()
    return o
end

--初始化入口
function HeroUIPanel:Create()
    local p_name = "HeroUI"
    self.panel = Panel:New()
	if not self.panel then
		return nil
	end
    self.panel:InitPanel(p_name)

    local idx = {
        item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_do_fight="do_fight",
		item_level_info_value="level"
    }

	-- 解锁返回
	function HeroUIPanel_unlockHeroRq(rc,heroInfo)
		HeroUIPanel:hideWaiting()
		if rc == 1000 then
			Tips("解锁成功")
			self.g_listView_offy = self.panel:getListViewOffY()
			HeroUIPanel_freshList(self.index)
		elseif rc == 2001 then 
			Tips("该武将不存在") 
		elseif rc == 2002 then 
			Tips("该武将未被锁定")
		end		
	end	
	-- 锁定返回
	function HeroUIPanel_lockHeroRq(rc,heroInfo)
		HeroUIPanel:hideWaiting()
		if rc == 1000 then
			Tips("锁定成功")
			self.g_listView_offy = self.panel:getListViewOffY()
			HeroUIPanel_freshList(self.index)
		elseif rc == 2001 then 
			Tips("该武将不存在") 
		elseif rc == 2002 then 
			Tips("该武将已被锁定")
		elseif rc == 2003 then 
			Tips("该武将星级不够锁定")
		end		
	end	
	--列表item点击回调
	local function HeroUIPanel_ItemCall(item,x,y)
		local tmpHeroInfo = HeroInfoPanel3:New()
        local para = {}
        para.heroBean = item.data
		local tmppanel = tmpHeroInfo:Create(para)

		if isSpriteClicked(item.lock,x,y) and item.lock_click  then
			if item.data.lockStatus == 1 then --已经锁定去解锁
				NetReq.Hero_unlockHero(item.data.userHeroId)
    			self.showWaiting("正在解锁武将")
			else
				NetReq.Hero_lockHero(item.data.userHeroId)
				self.showWaiting("正在锁定武将")
			end	
		else
			tmpHeroInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)
		end	
	end
	
	local function OnItemShowCallback(scroll_view,item,data,i)
		-- heroId 136 老军医 100021 校场教头

		if (data.heroStar >= 4 or data.heroId == 136 or data.heroId == 100021) and data.pos == 0 then
			if data.lockStatus and data.lockStatus == 1 then --锁定
				item.unLock:setVisible(false)
				item.lock:setVisible(true)
			else
				item.unLock:setVisible(true)
				item.lock:setVisible(false)
			end	
			item.lock_click = true
		else
			item.unLock:setVisible(false)
			item.lock_click = false	
		end	

		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
		local x,y = item.head_icon:getPosition()
		hero:setPosition(x,y)
		item.userHeroId = data.userHeroId
		item["hero_sprit"] = hero
        if data.stage and data.stage ~= 0 then
			local stageLabel = CCLabelBMFont:create('+'..data.stage,"fnt/num16_img.fnt")
	        stageLabel:setPosition(x+150,y+26)
	        item.itemLayer:addChild(stageLabel)
		end
		
		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
			item["star_"..j.."fg"] = star
		end
		item.level_info_value:setString("Lv."..data.level)
	end	

	-- 点击位置
    function isSpriteClicked(sprit,x,y)
        local hx,hy = sprit:getPosition()
        hx = hx - 15 --x,y为相对于scroll_view的坐标，但sprit相对于屏幕
        hy = hy - 15
        local contentSize = sprit:getContentSize()
        return x > hx and x < hx + contentSize.width and y > hy and y < hy + contentSize.height
    end

	--列表刷新
	function HeroUIPanel_freshList(index) 
		data = DataManager.getHerosByStar(index) or {} --DataManager.getHeroList() or {}	
		--按上阵武将 | 等级、星级、品质降序 | 大财主 | 沙场兵
		HeroListSorter.PositionLevelStarColorDescRichSoldier(data)	
		
		if #data ==0 then
			self.panel.show_none_txt:setVisible(true)
			self.panel.show_none_txt:setString("武将背包里没有"..index.."星将")
		else
			self.panel.show_none_txt:setVisible(false)
		end
		
		self.panel:InitListView(data,idx,OnItemShowCallback,HeroUIPanel_ItemCall,self.g_listView_offy)
		
		
		
		
		self.panel["button_star_"..index.."_btn"].item:setEnabled(false)
		for j=1,5 do
			if index~=j then
					self.panel["button_star_"..j.."_btn"].item:setEnabled(true)
			end
		end
		self.index=index
	end
	
	for i=1,5 do
		data = DataManager.getHerosByStar(i) or {}
		if #data ==0 then
			
		else
			self.index=i
			HeroUIPanel_freshList(i)
			break
		end
	end
    -- HeroUIPanel_freshList(1)
	
	--星级按钮绑定
	for i=1,5 do
		self.panel["button_star_"..i.."_btn"].item:registerScriptTapHandler(function()
			
			HeroUIPanel_freshList(i) BtnSoundEffect()
			
		end)
	end
	
	--按钮绑定
	self.panel.sell_btn_btn.item:registerScriptTapHandler(function() self:SellHero() BtnSoundEffect() end)
	
	
	--兑换武将碎片按钮绑定
	self.panel.exchange_fragments_btn.item:registerScriptTapHandler(function() self:ExchangeFragmentsHero() BtnSoundEffect() end)
	
	local touch_pos = nil	
	function HeroUIPanel_Ontouch(e,x,y)
		return true
	end
	
	local num_top = DataManager.getHeroBagLimit()
	local tol_num = DataManager.getHeroBagNum()
	self.panel.info_value:setString(tol_num.."/"..num_top)
	
    return self.panel
end

--退出
function HeroUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroUIPanel:Hide()
	if self.panel then
		cclog("HomePanel Hide")
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function HeroUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(HeroUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

--出售按钮
function HeroUIPanel:SellHero()
    LayerManager.jump("HeroUIPanel","HeroSellPanel",{index=self.index})
end

--兑换武将碎片按钮
function HeroUIPanel:ExchangeFragmentsHero()
    LayerManager.jump("HeroUIPanel","ExchangeHeroFragmentsUIPanel")
end

function HeroUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function HeroUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end