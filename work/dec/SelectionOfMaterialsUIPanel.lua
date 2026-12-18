SelectionOfMaterialsUIPanel = {
	panel,
}

function SelectionOfMaterialsUIPanel:New(o)
	o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function SelectionOfMaterialsUIPanel:Create(para)
    local p_name = "SelectionOfMaterialsUI"
    self.panel = Panel:New()
    self.panel:InitPanel(p_name)

    local function tranTool(v)
        local t  = {}
        t = StaticDataManager.getToolById(v.tid)
        t.toolNum = v.cnt
        t.pro = v.pro
        return t
    end

    local function OnItemShowCallback(scroll_view,item,data,i)
        local data = tranTool(data)
        item.data = data
        local icon = GetToolHead(item.data)
        item.head_img1:setTexture(icon:getTexture())
        item.name_text:setString(item.data.name)
        item.desc_text:setString(item.data.description)
        item.txt_num:setString("X"..item.data.toolNum)
    end

    local function SelectionOfMaterialsUIPanel_itemCall(item,x,y)
        if item.data then
            if para.callback then
                if item.data.toolNum == 0 then
                    Tips("没有该材料")
                end
                para.callback(item.data)
            end
            self:Hide()
            self:Release()
        end
    end
    


    self.panel.dialog_top_close_btn_btn.item:registerScriptTapHandler(function() if para.callback then para.callback() end self:Hide() self:Release() end)
    -- self.panel.layer:registerScriptTouchHandler(function(e,x,y)return true end)
    -- self.panel.layer:setTouchEnabled(true)
    self.panel:InitListView(para.data,{},OnItemShowCallback,SelectionOfMaterialsUIPanel_itemCall)
    return self.panel
end

--退出
function SelectionOfMaterialsUIPanel:Release()
	self.panel.layer:removeFromParentAndCleanup(true)
	self.panel = nil
	self = nil
end

--隐藏
function SelectionOfMaterialsUIPanel:Hide()
	self.panel.layer:setVisible(false)
	
end

--显示
function SelectionOfMaterialsUIPanel:Show()
	self.panel.layer:setVisible(true)
end

function SelectionOfMaterialsUIPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function SelectionOfMaterialsUIPanel:hideWaiting()
    WaitingUIPanel_Hide()
end