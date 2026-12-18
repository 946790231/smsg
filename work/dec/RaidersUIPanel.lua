--Erica
--
require("DataManager")

RaidersUIPanel = {
panel=nil,
}

function RaidersUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function RaidersUIPanel:Create(para)
    local currentRaidersid = para.raidersid--要首先默认显示的条目名称
    local TITLE_H = 30
    local LINE_H = 20
    local LINE_LETTER_COUNT = 22
    local CONTAINER_W = 370
	local CENTER_OFFSET = CONTAINER_W/2-25
    local SCROLL_VIEW_W = 415
    local SCROLL_VIEW_H = 460
	local p_name = "RaidersUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	local raidersList = {}
    local anchorsList = {}
    raidersList = DataManager.getRaiders()
	
	function ShowNewItem(rid)
		local item_layer = CCLayer:create()
		local detail = raidersList[rid].detail
		local content_h = raidersList[rid].detail_height
		local divide_img = CreateCCSprite("latestnews/divide_line.png")
		divide_img:setPosition(CONTAINER_W/2 - 25,0)
		local divide_img_height = 10
		--item_layer:addChild(divide_img,0)
		
		local line = CreateLabel(raidersList[rid].detail,nil,16,ccc3(255,255,255),kCCTextAlignmentLeft,CCSize(CONTAINER_W,0)) 
		line:setAnchorPoint(ccp(0,0))
		line:setPosition(40,content_h+divide_img_height+2)
		item_layer:addChild(line)
		content_h = line:getContentSize().height

		local title_bg = CreateCCSprite("latestnews/title_bg_img_1.png")
		title_bg:setPosition(title_bg:getContentSize().width/2+10,content_h+title_bg:getContentSize().height+divide_img_height)
		item_layer:addChild(title_bg,0)
		local question_img = CreateCCSprite("10.UIHelp/question_img.png")
		question_img:setPosition(question_img:getContentSize().width+15,content_h+title_bg:getContentSize().height+divide_img_height)
		item_layer:addChild(question_img,0)
		
		--显示标题
		local title = CreateLabel(raidersList[rid].title,nil,18) 
		title:setColor(ccc3(255,255,255))
		title:setAnchorPoint(ccp(0,0.5))
		title:setHorizontalAlignment(0)
		title:setPosition(question_img:getContentSize().width+35,content_h+title_bg:getContentSize().height+divide_img_height)
		item_layer:addChild(title,0)

		item_layer:setContentSize(CCSizeMake(CONTAINER_W,content_h+title_bg:getContentSize().height+divide_img_height+20))
		return item_layer
	end
    
    function showRaidersDetail()
        --清空所有内容
        self.containerLayer:removeAllChildrenWithCleanup(true)
		local total_height = 0
		for i=#raidersList,1,-1 do
			local item_layer = ShowNewItem(i)
			item_layer:setPosition(0,total_height)
			total_height = total_height + item_layer:getContentSize().height
			self.containerLayer:addChild(item_layer)
            table.insert(anchorsList,{raidersid=raidersList[i].raidersid,y=total_height})
        end
        
        --设置内容区域偏移
        self.containerLayer:setContentSize(CCSizeMake(CONTAINER_W,total_height))
        self.containerLayer:setPosition(0,SCROLL_VIEW_H - total_height)
    end
    
    --滑动并显示某个item
    function moveToShowItem(raidersid)
        if not raidersid then raidersid = 1 end
        for i=#anchorsList,1,-1 do
            if anchorsList[i].raidersid == raidersid then
                local y = anchorsList[i].y
                self.containerLayer:runAction(CCMoveTo:create(0.3,ccp(0,SCROLL_VIEW_H - y)))
                break
            end
        end
    end
	
	--详细信息查看
	function CreateRaidersDetailInfo()
		local root_layer = CCLayer:create()
		local scroll_view = CCScrollView:create()
		scroll_view:setAnchorPoint(ccp(0,0))
		scroll_view:setViewSize(CCSizeMake(SCROLL_VIEW_W,SCROLL_VIEW_H))  
		scroll_view:setDirection(1) -- 方向
		scroll_view:setTouchEnabled(true)  
		scroll_view:setContentOffset(ccp(0,0))
		scroll_view:setPosition(20,135) 
		
		--被裁剪的层用于承载内容区域
		local containerLayer = CCLayer:create()
		containerLayer:setAnchorPoint(ccp(0,0))

		scroll_view:setContainer(containerLayer)
        self.containerLayer = containerLayer
		scroll_view:setContentOffset(ccp(0,0))
		return scroll_view
	end
	
	function RaidersUIPanel_Ontouch(e,x,y)
		return true
	end
	self.panel.layer:addChild(CreateRaidersDetailInfo(),2)
	showRaidersDetail()
	
	self.panel.layer_back_btn.item:registerScriptTapHandler(function() LayerManager.back("RaidersUIPanel","HelpUIPanel") BtnSoundEffect() end)
    
    --移动内容区域到相关锚链接处
    moveToShowItem(currentRaidersid)
	
    return self.panel
end

--退出
function RaidersUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function RaidersUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)		
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function RaidersUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(RaidersUIPanel_Ontouch)
		self.panel.layer:setTouchEnabled(true)
	end
end