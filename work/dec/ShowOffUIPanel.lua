--百人斩
--Terry
--
ShowOffUIPanel = {
  head=nil
}

function ShowOffUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function ShowOffUIPanel:Create(para)
	local p_name = "ShowOffUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
    
    require('ShareUIPanel')
    local share = ShareUIPanel:New()
    para.head = para.head or ''
    local panel =share:Create({head=(para.head..'\n')})
    --self.panel.layer:addChild(panel.layer)

       --构造内容
    local function structContent()
     	local content =  self.head..'\n'..DataManager.getShareContent(false)
     	return content
    end

	
	local SCROLL_VIEW_W = 310
    local SCROLL_VIEW_H = 170
	
	self.head = para.head or ''

	-- --退出
	local function exit_btnCallBakc()
		--LayerManager.back("PVPUIPanel","HomePanel")
		self:Release()
	end

	self.panel.exit_btn.item:registerScriptTapHandler(exit_btnCallBakc)
	
	local line = CreateLabel('',nil,20,ccc3(92,54,33),kCCTextAlignmentLeft,CCSize(300,185)) 
	--line:setAnchorPoint(ccp(0,0))
    
    --NetReq.System_getApkUrl()

	--self.panel.layer:addChild(line)

	-- local scroll_view = CCScrollView:create()
	-- scroll_view:setAnchorPoint(ccp(0,0))
	-- scroll_view:setViewSize(CCSizeMake(SCROLL_VIEW_W,SCROLL_VIEW_H))  
	-- scroll_view:setDirection(1) -- 方向
	-- scroll_view:setTouchEnabled(true)  
	-- scroll_view:setContentOffset(ccp(0,0))
	-- scroll_view:setPosition(86,370) 
	-- --scroll_view:setContentSize(CCSizeMake(SCROLL_VIEW_W,SCROLL_VIEW_H))
	-- --被裁剪的层用于承载内容区域
	-- local containerLayer = CCLayer:create()
	-- containerLayer:setAnchorPoint(ccp(0,0))
 --    --containerLayer:setContentSize(CCSizeMake(310,175))--设置滚动区域的大小
	-- scroll_view:setContainer(containerLayer)
 --    self.containerLayer = containerLayer
	-- scroll_view:setContentOffset(ccp(0,0))


 --    self.containerLayer:addChild(line)
    
 --    --line:setString(content)
 --    self.panel.layer:addChild(scroll_view)
 --    require("LogEngine")
 
    self.panel.layer:addChild(line)
	--self.panel.layer:addChild(CreateNewsDetailInfo(),2)
    --self.containerLayer:setContentSize(CCSizeMake(310,175))
    
 

    line:setString(structContent())
    line:setPosition(86,540-73)
    --self.containerLayer:setPosition()

	local function ShowOffUIPanel_Ontouch()
		return true
	end
	    --屏蔽触摸事件
	self.panel.layer:registerScriptTouchHandler(ShowOffUIPanel_Ontouch,false,-128,true)
	self.panel.layer:setTouchEnabled(true)
    return self.panel
end

--退出
function ShowOffUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ShowOffUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ShowOffUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end