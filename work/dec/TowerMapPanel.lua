--转生塔内关卡地图层包装
--looming

require("TowerMapPlayer")
require("Constant")
require("TowerMapStatusManager")

TowerMapPanel = {
    isNeedPlayMainMusic = true
}

function TowerMapPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

function TowerMapPanel:Create(para)
    local panel = Panel:New()
    panel:InitPanel("TowerMapUI")
	self.panel = panel
    self.floorId = para.floorId                     --当前楼层id
    self.current_pos = para.current_pos             --打小怪之前，站的地方
    self.is_from_up_floor = para.is_from_up_floor   --是否是下楼
    self.isNeedPlayMainMusic = para.isNeedPlayMainMusic --是否需要重新播方转生塔背景音乐

    if self.isNeedPlayMainMusic == true then
        TowerBGMusic()                                  --播放背景音乐
    end

    local bg_black_layer = CCLayerColor:create(ccc4(0,0,0,255))
    panel.layer:addChild(bg_black_layer,0)
    
    --更新怪物数量
    local function updateTroopCount(troop_count,total_troop_count)
        panel.txt_troop_count_value:setString(troop_count.."/"..total_troop_count)
    end
    
    --更新宝箱数量
    local function updateBoxCount(box_count,total_box_count)
        panel.txt_box_count_value:setString(box_count.."/"..total_box_count)
    end
    
    --更新火的数量
    local function updateToolFireCount()
        local tool_fire = DataManager.getToolById(Constant.tool_id_tower_map_fire)
         panel.txt_fire_value:setString(tool_fire and tool_fire.toolNum or 0)--显示剩余火把数，用于探索行走消耗
    end
    
    --减少，并更新火的数量
    local function updateToolFireCountAfterDecrease()
        DataManager.removeToolListAfterMerge(Constant.tool_id_tower_map_fire,1)
        local tool_fire = DataManager.getToolById(Constant.tool_id_tower_map_fire)
        panel.txt_fire_value:setString(tool_fire and tool_fire.toolNum)--显示剩余火把数，用于探索行走消耗
        
        --魔火动画
        panel.fire_icon:setVisible(false)
        local sprite,action = ActionHelper.createFrameAnim("tower_map_fire")
        panel.tower_map_fire = sprite
        panel.layer:addChild(sprite,128)
        sprite:setPosition(panel.fire_icon:getPosition())
        sprite:setAnchorPoint(ccp(0.5,0.5))
        sprite:runAction(CCSequence:createWithTwoActions(action,CCCallFunc:create(function() panel.fire_icon:setVisible(true) end)))
    end
    
    
    --刷新显示地图
    function TowerMapPanel_refreshMap(floor_data)
        panel.txt_floor_value:setString((floor_data.floor_id or "0").."/100")
        updateBoxCount(floor_data.box_count,floor_data.total_box_count)
        updateTroopCount(floor_data.troop_count,floor_data.total_troop_count)
        updateToolFireCount()
        
        --加载地图数据
        self.map = DataManager.getSystemTowerMap(floor_data.map_id)
        self.monsters = floor_data.monsters
        self.status = TowerMapStatusManager.getTowerMapStatus(floor_data.floor_id,floor_data.map_id) or {} --恢复探索状态
        cclogtab(self.status)
        
        self.towerMapPlayer = TowerMapPlayer:New()
        
        --初始化地图播放器
        local is_show_floor_down = math.mod(self.floorId,5) ~= 1
        if self.is_from_up_floor then--如果上下楼
            self.current_pos = self.map.endPos --将玩家形象放在向上的楼梯处
        end
        self.towerMapPlayer:init(panel.layer,self.map,floor_data.floor_id,self.monsters,self.status,self.current_pos,is_show_floor_down)
        
        local onMoveEndCallbackHolder = {}
        --当移动到目标方格时，回调
        function onMoveEndCallbackHolder.onMoveCallback(cell)
            cclog("move to -> "..cell.pos.."  w="..cell.w.."  h="..cell.h.." onMoveCallback")
            NetReq.Tower_useTool(floor_data.floor_id,floor_data.map_id,cell.pos)
            updateToolFireCountAfterDecrease()
            self:addToReachedList(cell.pos)
        end
        
        --当遇到宝箱时的回调
        function onMoveEndCallbackHolder.onMeetGoldBox(cell)
            cclog("move to -> "..cell.pos.."  w="..cell.w.."  h="..cell.h.." onMeetGoldBox")
            self.current_pos = cell.pos
            self:showWaiting("网络请求中，请稍后")
            NetReq.Tower_openBox(self.monsters[cell.pos].monster_id,floor_data.floor_id,floor_data.map_id,cell.pos)
        end
        
        --当遇到怪物的回调
        function onMoveEndCallbackHolder.onMeetMonster(cell)
            cclog("move to -> "..cell.pos.."  w="..cell.w.."  h="..cell.h.." onMeetMonster")
            self:showWaiting("网络请求中，请稍后")
            self:sendFightNetReq(cell,floor_data)
            self.is_meet_boss = false
            self.current_pos = cell.pos
        end
        
        --当遇到大BOSS时的回调
        function onMoveEndCallbackHolder.onMeetBoss(cell)
            cclog("move to -> "..cell.pos.."  w="..cell.w.."  h="..cell.h.." onMeetBoss")
            self:showWaiting("网络请求中，请稍后")
            self:sendFightNetReq(cell,floor_data)
            self.is_meet_boss = true
            self.current_pos = cell.pos
        end
        
        --当遇到出口时的回调
        function onMoveEndCallbackHolder.onMoveExit(cell)
            if math.mod(self.floorId,5) == 0 then
                LayerManager.jump("TowerMapPanel","CampaignEliteBabelUIPanel")
            else
                LayerManager.jump("TowerMapPanel","TowerMapPanel",{floorId=self.floorId+1})
            end
        end
        
        --当遇到入口时的回调
        function onMoveEndCallbackHolder.onMoveEntry(cell)
            if math.mod(self.floorId,5) ~= 1 then
                LayerManager.jump("TowerMapPanel","TowerMapPanel",{floorId=self.floorId-1,is_from_up_floor=true})
            end
        end
        
        --绑定地图业务事件回调
        self.towerMapPlayer:setOnMoveEndCallbackHolder(onMoveEndCallbackHolder)
        
    end
    
    --收到服务器返回来的楼层数据时回调
    function TowerMapPanel_on_received_enterfloor_response(rc,floor_data)
        self:hideWaiting()
        self.floor_data = floor_data
        if rc == 1000 then
            TowerMapPanel_refreshMap(floor_data)
        else
            Tips("获取地图数据失败！")
            LayerManager.jump("TowerMapPanel","CampaignEliteBabelUIPanel")
        end
    end

    --收到服务器返回来的楼层数据时回调
    function TowerMapPanel_on_received_openbox_response(rc)
        self:hideWaiting()
        if rc == 1000 then
            self.floor_data.box_count = self.floor_data.box_count + 1
            updateBoxCount(self.floor_data.box_count,self.floor_data.total_box_count)
            self:addToReachedList(self.current_pos)
            updateToolFireCountAfterDecrease()
            Tips("发现宝箱,已放入背包！")
        else
            Tips("宝箱打开失败！")
        end
    end
    
    --收到服务器返回来的战斗结果数据
    function TowerMapPanel_OnFightRqCallback(rc,fightResult)
        self:hideWaiting()
        if rc == 1000 then
            self:addToReachedList(self.current_pos)
            updateToolFireCountAfterDecrease()
            self.floor_data.troop_count = self.floor_data.troop_count + 1
            updateTroopCount(self.floor_data.troop_count,self.floor_data.total_troop_count)

			--跳转到战斗界面
            fightResult.floorId = self.floor_data.floor_id
            fightResult.is_meet_boss = self.is_meet_boss
            fightResult.tower_map_current_pos = self.current_pos
         	LayerManager.jump("TowerMapPanel","FightPanel",{fightResult=fightResult})
        else
    		if rc==2001 then
    			Tips("副本不存在！")
    		elseif rc == 2002 then
    			Tips("请先打败前置的副本！")
			elseif rc == 2003 then
    			Tips("体力不足！")
			elseif rc == 2004 then
    			Tips("挑战次数不足")
			elseif rc == 2101 then
    			Tips("武将背包已满")
			elseif rc == 2102 then
    			Tips("装备背包已满")
    		else 
    			Tips("未知错误 rc="..rc)
    		end
         end
    end

    self:showWaiting("网络请求中，请稍后")
    NetReq.Tower_enterFloor(self.floorId)
    
    --撤退按钮
    panel.button_txt_exit_btn.item:registerScriptTapHandler(function() LayerManager.jump("TowerMapPanel","CampaignEliteBabelUIPanel") end)
    
    
    --用户触摸回调
    local function onTouch(e,x,y)
        cclogtab({e=e,x=x,y=y})
        if self.towerMapPlayer then
            self.towerMapPlayer:ontouch(e,x,y)
        end
        return true
    end

    panel.layer:registerScriptTouchHandler(onTouch,false,-128,true)
	panel.layer:setTouchEnabled(true)
    
    local txt_sprite = CCLabelBMFont:create("第"..self.floorId.."层","fnt/num_48.fnt")
    panel.layer:addChild(txt_sprite,1024)
    txt_sprite:setPosition(0,400)
    
    local delay = 0.1
    local t1 = 5/25
    local t2 = 2/25
    local t3 = (13/25)*2.5
    local t4 = 5/25

    local arr1 = CCArray:create()
    arr1:addObject(CCMoveTo:create(t1,ccp(240+10,400)))
    arr1:addObject(CCMoveTo:create(t2,ccp(240,400)))
    arr1:addObject(CCDelayTime:create(t3))
    arr1:addObject(CCMoveTo:create(t4,ccp(480,400)))
    arr1:addObject(CCCallFunc:create(function() txt_sprite:removeFromParentAndCleanup(true) end))
    txt_sprite:runAction(CCSequence:create(arr1))
    
	ConditionGuideManager.CreateGuideLayer(self,ConditionGuideManager.step9)
	
    return panel
end

--保存地图探索状态
function TowerMapPanel:addToReachedList(pos)
    if not self.status then self.status = {} end
    if not self.status.reached_list then self.status.reached_list={} end
    for k,v in ipairs(self.status.reached_list) do
        if v==pos then return end
    end
    table.insert(self.status.reached_list,pos)
    TowerMapStatusManager.saveTowerMapStatus(self.floor_data.floor_id,self.floor_data.map_id,self.status)
end

--请求战斗
function TowerMapPanel:sendFightNetReq(cell)
    --遍历找出每个武将的位置
    local fightHeroIds = {}
    
    local data = DataManager.getFightHeros()
    for k,v in ipairs(data) do
		fightHeroIds[v.pos] = v.userHeroId
    end
    timeStamp = os.time()..string.format("%04d",1)
    NetReq.Tower_fight(self.monsters[cell.pos].monster_id,cell.pos,self.floor_data.floor_id,self.floor_data.map_id,0,fightHeroIds[1],fightHeroIds[2],fightHeroIds[3],fightHeroIds[4],fightHeroIds[5],fightHeroIds[6],timeStamp)
end

--退出
function TowerMapPanel:Release()
	if self.panel then
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function TowerMapPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
	end	
end

--显示
function TowerMapPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
	end
end

function TestTower()
    local scene = CCScene:create()
	local towerMapPanelControl = TowerMapPanel:New()
	local panel = towerMapPanelControl:Create()
	towerMapPanelControl:Show()
	scene:addChild(panel.layer,2)
    RunWithScene(scene)
end

function TowerMapPanel:showWaiting(msg)
	WaitingUIPanel_Show(msg)
end

function TowerMapPanel:hideWaiting()
    WaitingUIPanel_Hide()
end
