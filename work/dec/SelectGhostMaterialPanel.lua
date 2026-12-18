--选择魔化武将材料
--van
--

require("HeroListSorter")

SelectGhostMaterialPanel = {
panel = nil,
from,
userHeroId,--选择魔化武将ID
listview_items,
selectHeroIdCount=0,
heroIdList={},--选择魔化材料ID
sameNum,
}

function SelectGhostMaterialPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function SelectGhostMaterialPanel:Create(para)
	local p_name = "SelectGhostMaterialUI"
    self.userHeroId = para and para.userHeroId
    
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)
	local heroBean
	if para and para.userHeroId then
		-- cclog("para.userHeroId:"..para.userHeroId)
		heroBean=DataManager.getHeroById(para.userHeroId) or {}
	end
	
	self.sameNum=para.sameNum or 1
	self.heroIdList={}
	
	local data = DataManager.getGhostSameHeros(heroBean) or {}
    self.panel.list_data = data

    local idx = {
        item_item_name="heroName",		
        item_atk_value="physicalAttack",
        item_def_value="physicalDefense",
        item_blood_value="life",
        item_level_info_value="level",
    }

	--列表item点击回调
	function SelectGhostMaterialPanel_ItemCall(item,x,y)		
		if x > 6 and x < 92 then
			--点击头像
			local tmpHeroInfo = HeroInfoPanel3:New()
            local para = {}
            para.heroBean = item.data
            para.onlyShowCloseButton = true
			local tmppanel = tmpHeroInfo:Create(para)
			
			tmpHeroInfo:Show()
			self.panel.layer:addChild(tmppanel.layer)	
		
		else
			
			if item.data.isSelect then
				item.select_btn:setVisible(false)
				item.data.isSelect = false
                self.selectHeroIdCount  =self.selectHeroIdCount - 1
				
				--删除id
				for i=1,#self.heroIdList do
					if self.heroIdList[i] == item.data.userHeroId then
						table.remove(self.heroIdList,i)
					end
				end
			else
                if self.selectHeroIdCount < self.sameNum then 
    				item.select_btn:setVisible(true)
    				item.data.isSelect = true
                    self.selectHeroIdCount = self.selectHeroIdCount + 1
					--添加id
					local isAdd=true
					for i=1,#self.heroIdList do
						if self.heroIdList[i] == item.data.userHeroId then
							isAdd=false
						end
					end
					if isAdd then
						table.insert(self.heroIdList,item.data.userHeroId)
					end
                else
                    Tips("只需选择"..self.sameNum.."个")
                end
			end
		end
	end
	
	--上阵武将 | 等级、星级、品质降序
    HeroListSorter.PositionLevelStarColorDesc(data)
	
	if #data ==0 then
        self.panel.show_none_txt:setVisible(true)
		-- self.panel.no_item_bg_1:setVisible(true)
		-- self.panel.no_item_bg_2:setVisible(true)
        -- self.panel.show_none_txt:setString("只有符合以下条件的武将可以进行转生:\n1.五星或以上武将\n2.等级到达100级")
    else
        self.panel.show_none_txt:setVisible(false)
		-- self.panel.no_item_bg_1:setVisible(false)
		-- self.panel.no_item_bg_2:setVisible(false)
    end
    
	local function OnItemShowCallback(scroll_view,item,data,i)
		local hero = GetHeroHead(data)
		item.itemLayer:addChild(hero)
        item.itemLayer:reorderChild(hero,100)
        --必须明确增加对新增元素的引用，否则图片对象会对系统临时回收
        item["hero_sprit"] = hero
        local x,y = item.head_icon:getPosition()
		hero:setPosition(x,y)
		item.userHeroId = data.userHeroId

		if data.stage and data.stage ~= 0 then
			local stageLabel = CCLabelBMFont:create('+'..data.stage,"fnt/num16_img.fnt")
	        stageLabel:setPosition(x+150,y+26)
	        item.itemLayer:addChild(stageLabel)
		end
		
		if data.isSelect then
			item.select_btn:setVisible(true)
		else
			item.select_btn:setVisible(false)
		end

		local stars = data.heroStar or 0
		for j=1,stars do
			local star = CreateCCSprite('common/star.png')
			star:setPosition(item["star_"..j]:getPosition())
			item.itemLayer:addChild(star)
            item.itemLayer:reorderChild(star,100)
            --必须明确增加对新增元素的引用，否则图片对象会对系统临时回收
            item["star_"..j.."fg"] = star
		end
		item.level_info_value:setString("Lv."..data.level)
	end	
	--列表初始化
	self.panel:InitListView(data,idx,OnItemShowCallback,SelectGhostMaterialPanel_ItemCall)	

    --返回
    local function SelectGhostMaterialPanel_Back()
        BtnSoundEffect()
        LayerManager.back("SelectGhostMaterialPanel","HeroGhostPanel",{userHeroId=para.userHeroId})
    end
	--返回按钮
	self.panel.back_btn_btn.item:registerScriptTapHandler(SelectGhostMaterialPanel_Back)
	
	--确定按钮
	self.panel.sure_btn_btn.item:registerScriptTapHandler(function() 
		LayerManager.jump("SelectGhostMaterialPanel","HeroGhostPreviewPanel",{userHeroId=para.userHeroId,list=self.heroIdList}) 
		BtnSoundEffect() 
	end)
	
	local touch_pos = nil
	function SelectGhostMaterialPanel_Ontouch(e,x,y)
		return true
	end
	
    return self.panel
end

--退出
function SelectGhostMaterialPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self.heroIdList=nil
		self = nil
        userHeroId = nil
		
    else
        cclog("SelectGhostMaterialPanel:Release() panel is nil")
	end
end

--隐藏
function SelectGhostMaterialPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function SelectGhostMaterialPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(SelectGhostMaterialPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end

