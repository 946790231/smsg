--百人斩
--Terry
--
ShareUIPanel = {
  content=nil,
  channel = nil,
  url=nil,
  head=nil,
}

function ShareUIPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function ShareUIPanel:Create(para)
	local p_name = "ShareUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
    self.head = para.head
    
  

    
    function ShareUIPanel_getApkUrlRq(msgObj)
    	  self:hideWaiting()
    	  local content = ''..self.head..DataManager.getShareContent(true)
        share(self.channel,content)
    end


    local function reqApkAndShareHandler(channel)
          self.channel = channel
          local url = DataManager.getApkUrl()
          if url then 
              local content = ''..self.head..DataManager.getShareContent(true)
              share(channel,content)
          else 
              self:showWaiting()
              NetReq.System_getApkUrl()
          end
    end


    local function shareClickHandler(i,item)
        if ConfigManager.getPid() =='1009' then 
           Tips(T.get("该功能暂未开放"))

           return 
        end

        if item == self.panel.fshare_btn.item then 
               reqApkAndShareHandler(3)
        end
    end

    self.panel.fshare_btn:setTouchPriority(-133)
    self.panel.fshare_btn.item:registerScriptTapHandler(shareClickHandler)--点击点赞响应

	
    return self.panel
end

--退出
function ShareUIPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function ShareUIPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function ShareUIPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function ShareUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function ShareUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
