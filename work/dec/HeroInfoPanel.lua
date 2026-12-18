--武将信息页逻辑
--looming
--
require("HeroInfoHelper")

HeroInfoPanel = {
panel = nil,
}

local heroBean		--要显示的武将信息
local txt_opacity = 0	--渐变透明度

function HeroInfoPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--创建
function HeroInfoPanel:Create(para)
	local p_name = "HeroInfoUI"
    local panel = Panel:New()
    self.panel = panel
    panel:InitPanel(p_name)
	
	--丰富herobean中的属性，添加技能名称及描述
	heroBean = HeroInfoHelper.buildHeroBeanForHandbook(para.heroBean)
    
    --武将卡牌	
	local tmpCard = HeroCard:New()	--取卡牌
	tmpCard:Init(heroBean)
	tmpCard.card:setPosition(panel.pic_bg:getPosition())
	panel.layer:addChild(tmpCard.card)
    panel.pic_bg:setOpacity(0)
	
	
	
	--隐藏除关闭之外的所有按钮
	panel.button_txt_update_btn:setVisible(false)
	panel.button_txt_upgrade_btn:setVisible(false)
	panel.button_txt_update:setVisible(false)
	panel.button_txt_upgrade:setVisible(false)
	panel.button_charge:setVisible(false)
	panel.button_charge_btn:setVisible(false)
	panel.button_outarray:setVisible(false)
	panel.button_outarray_btn:setVisible(false)
    
    --绑定关闭按钮事件
    panel.button_txt_close_btn.item:registerScriptTapHandler(function() self:Hide() self:Release() BtnSoundEffect() end)
	
	--武将下阵接口网络回调
	function HeroInfoPanel_upgradeCallBack(rc)	
		self:hideWaiting()
		if rc == 1000 then
			Tips("武将下阵成功")
		elseif rc == 2001 then 
			Tips("上阵人数满啦！")
		elseif rc == 2002 then
			Tips("最后一个武将不能下阵")
		elseif rc == 2003 then 
			Tips("主公，无法上阵相同武将噢！")
		else
			Tips("更换武将失败")
		end
		LayerManager.jump("HeroInfoPanel","HomePanel")
	end 
	
	function HeroInfoPanel_outArray()
		self:showWaiting()
		NetReq.ChangeFightHeros(heroBean.userHeroId, 0)	
	end
	
	--底部导航菜单切换回调
    local function ChangeCenter(targetPanelName)        
        if targetPanelName == "HeroUpgradePanel" and DataManager.getUserInfo().level < Config.upgrade_min_level then
            Tips(Config.upgrade_min_level.."级后才能参与进阶")
            return
        end
        LayerManager.jump("HeroInfoPanel",targetPanelName,{userHeroId=heroBean.userHeroId})
    end

	--按钮显示及位置
    if para.onlyShowCloseButton then--如果只显示关闭按钮，则居中
    	panel.button_txt_close:setPosition(panel.button_txt_update:getPosition())
    	panel.button_txt_close_btn:setPosition(panel.button_txt_update:getPosition())
    else
        if para.showChange then --只显示关闭 下阵 更换按钮

			panel.button_charge:setVisible(true)
			panel.button_charge_btn:setVisible(true)
			panel.button_outarray:setVisible(true)
			panel.button_outarray_btn:setVisible(true)
            
            local x,y = panel.button_txt_close_btn:getPosition()
            

			panel.button_charge_btn.item:registerScriptTapHandler(function() LayerManager.jump("HomePanel","ReplaceHeroUIPanel",{heroBean=heroBean}) end)
			panel.button_outarray_btn.item:registerScriptTapHandler(function() HeroInfoPanel_outArray() end)

        else
        	panel.button_txt_update_btn:setVisible(true)
        	panel.button_txt_upgrade_btn:setVisible(true)
        	panel.button_txt_update:setVisible(true)
        	panel.button_txt_upgrade:setVisible(true)
            
    		panel.button_txt_update_btn.item:registerScriptTapHandler(function() ChangeCenter("HeroUpdatePanel") end)
    		panel.button_txt_upgrade_btn.item:registerScriptTapHandler(function() ChangeCenter("HeroUpgradePanel") end)
    
            if not heroBean.can_upgrade then
    			panel.button_txt_upgrade_btn.item:setEnabled(false)
    		end
    		
    		if not heroBean.can_update then
    			panel.button_txt_update_btn.item:setEnabled(false)
    		end
        end
    end
		
    --显示技能信息
    local skillList = HeroInfoHelper.buildSkillDataList(heroBean)
	panel:InitListView(skillList,{item_txt_source_title="skillInfo"},nil,nil,0)
	local items = panel.scroll_view.listview_items
    for i=1,#skillList do 
        if skillList[i].isTitle then
        	items[i].txt_source_title:setColor(ccc3(14,255,2))
        end
    end
	
    --加黑色半透明层
	local tmpLayer = createTranslucentLayer()
	panel.layer:addChild(tmpLayer,-1)
    
    --屏蔽触摸事件
	panel.layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
	panel.layer:setTouchEnabled(true)
    return panel
end



--退出按钮（退到阵容）

--退出
function HeroInfoPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(false)
		self.panel = nil
		self = nil
	end
end

--隐藏
function HeroInfoPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function HeroInfoPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function HeroInfoPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)	
end

function HeroInfoPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
