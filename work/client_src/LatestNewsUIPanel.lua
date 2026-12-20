--最新公告
--Erica
--

LatestNewsUIPanel = {
panel=nil,
detail_txt = nil,
}

function LatestNewsUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end
--创建
function LatestNewsUIPanel:Create(automatic)
    local TITLE_H = 30
    local LINE_H = 20
    local LINE_LETTER_COUNT = 22
    local CONTAINER_W = 380
	local CENTER_OFFSET = CONTAINER_W/2-25
    local SCROLL_VIEW_W = 380
    local SCROLL_VIEW_H = 470
	local p_name = "LatestNewsUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	local newsList = {}
    newsList = {{title="游戏公告", detail="正在读取公告…"}}
    --绑定关闭按钮事件
	self.panel.button_txt_sure_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
	
	local touch_pos = {}
	
	function ShowNewItem(tid)
		local item_layer = CCLayer:create()
		local detail = newsList[tid].detail
		local content_h = 0--newsList[tid].detail_height
		local divide_img_height = 40
		local goto_height = 0
		
		local divide_img = CreateCCSprite("latestnews/divide_line.png")
		divide_img:setPosition(CONTAINER_W/2 - 25,0)
		--item_layer:addChild(divide_img,0)
		
		if newsList[tid].isGoto  then
			local function btn_func()
				Tips("Goto！")
			end
			goto_height = 40
			btn = createMenuItem("latestnews/goto_im_normal.png","latestnews/goto_im_pressed.png",CENTER_OFFSET,divide_img_height,btn_func)
			item_layer:addChild(btn)
			
			btn_sprite = CreateCCSprite("latestnews/goto_im_img.png")
			btn_sprite:setPosition(CENTER_OFFSET,divide_img_height)
			item_layer:addChild(btn_sprite)
			btn:setHandlerPriority(-130)
		end
		local str_array = lua_string_split(newsList[tid].detail,"\n")
		local hgh = content_h+goto_height+divide_img_height
		for i=#str_array,1,-1 do
			local line = CreateLabel(str_array[i],nil,16,ccc3(92,54,33),kCCTextAlignmentLeft,CCSize(300,0)) 
			line:setAnchorPoint(ccp(0,0))
			line:setPosition(20,hgh)
			item_layer:addChild(line)
			hgh = hgh + line:getContentSize().height
		end
		
		local title_bg = CreateCCSprite("latestnews/title_bg_img.png")
		local size = title_bg:getContentSize()
		title_bg:setPosition(title_bg:getContentSize().width/2+20,hgh + size.height+10)
		item_layer:addChild(title_bg,0)
		--显示标题
		local title = CreateLabel(newsList[tid].title,nil,16) 
		title:setColor(ccc3(255,255,255))
		title:setAnchorPoint(ccp(0.5,0.5))
		title:setHorizontalAlignment(1)
		title:setPosition(title_bg:getContentSize().width/2,size.height/2)
		title_bg:addChild(title,0)

		item_layer:setContentSize(CCSizeMake(CONTAINER_W,hgh + size.height + 20))
		return item_layer
	end
    
    function showNewsDetail()
        --清空所有内容
        self.containerLayer:removeAllChildrenWithCleanup(true)
		local total_height = 0
		for i=#newsList,1,-1 do
			local item_layer = ShowNewItem(i)
			item_layer:setPosition(0,total_height-25)
			total_height = total_height + item_layer:getContentSize().height
			self.containerLayer:addChild(item_layer)
        end
        
        --设置内容区域偏移
        self.containerLayer:setContentSize(CCSizeMake(CONTAINER_W,total_height))
        self.containerLayer:setPosition(0,SCROLL_VIEW_H - total_height)
    end
	
	--详细信息查看
	function CreateNewsDetailInfo()
		local root_layer = CCLayer:create()
		local scroll_view = CCScrollView:create()
		scroll_view:setAnchorPoint(ccp(0,0))
		scroll_view:setViewSize(CCSizeMake(SCROLL_VIEW_W,SCROLL_VIEW_H))  
		scroll_view:setDirection(1) -- 方向
		scroll_view:setTouchEnabled(true)  
		scroll_view:setContentOffset(ccp(0,0))
		scroll_view:setPosition(65,150) 
		
		--被裁剪的层用于承载内容区域
		local containerLayer = CCLayer:create()
		containerLayer:setAnchorPoint(ccp(0,0))

		scroll_view:setContainer(containerLayer)
        self.containerLayer = containerLayer
		scroll_view:setContentOffset(ccp(0,0))
		return scroll_view
	end
	
	function LatestNewsUIPanel_Ontouch(e,x,y)
		return true
	end
	self.panel.layer:addChild(CreateNewsDetailInfo(),2)
	showNewsDetail()
    local function renderNotice(reply)
        if not self.panel then return end
        if reply.rc == 1000 and reply.dt and reply.dt.enabled then
            newsList = {{title=reply.dt.title, detail=reply.dt.body}}
        elseif automatic then
            self:Hide()
            self:Release()
            return
        else
            newsList = {{title="游戏公告", detail=reply.rc == 1000 and "暂无公告" or "公告读取失败，请重新打开"}}
        end
        showNewsDetail()
    end
    self.onNotice = renderNotice
    SGHRNoticeReply = renderNotice
    NetReqAct("System.getAnnouncement",{})
    --加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	self.panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(LatestNewsUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
	
    return self.panel
end

--退出
function LatestNewsUIPanel:Release()
    if SGHRNoticeReply == self.onNotice then SGHRNoticeReply = nil end
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function LatestNewsUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function LatestNewsUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end