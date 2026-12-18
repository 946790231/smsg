--转生塔内关卡地图播放器
require("TowerMapTestData")
require("ActionHelper")
require("SoundEffect")

local START_X = -5
local START_Y = 126
local winSize = DirectorGetWinSize()
local CELL_WIDTH = 80
local CELL_HEIGHT = 80

TowerMapPlayer = {}
function TowerMapPlayer:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--初始化地图播放器
--root_layer 地图所依附的层
--map 地图数据
--monsters 地图上的怪物或宝箱
--status 上次进入地图的探索状态
--last_pos 上次停留在地图上的位置
function TowerMapPlayer:init(root_layer,map,floor_id,monsters,status,last_pos,is_show_floor_down)
    self.root_layer = root_layer
    self.map_layer = CCLayer:create()
    self.root_layer:addChild(self.map_layer,3)
    self.is_show_floor_down = is_show_floor_down
    self.floor_id = floor_id
    

    map = map or TowerTestMapData.getData()
    self.map = map
    self.monsters = monsters
    self.status = status
    self.map_grid_view = {} --保存地图中，所有格子的状态
    self.grids = {} --以pos为索引，保存格子状态
    self.grid_width = map.width
    self.grid_height= map.height
    self.me = {} --保存自身状态
    self.me.pos = last_pos or map.startPos --上次所在的位置
    
    --检查地图数据是否无误
    if not self:isMapDataOk(map) then
        ccloge("map data error")
        return
    end
    
    --创建地图网格
    self:createMapGrid(map)
    
    --摆放自身的棋子
    local me_sprite = self:addSpriteToCell(self.me.pos,"tower/me.png",self.grids[self.me.pos].zorder,20,50)
    self.me.me_sprite = me_sprite

    --清除迷雾
    self:clearMask(self.me.pos)
    self:clearMask(map.startPos)
    
    --恢复地图状态
    self:restoreMapStatus(status)

    self.grids[map.startPos].is_reached = true
    self.grids[self.me.pos].is_reached = true
    self:setMapTouchEnabled(true)
end

--处理用户触摸事件
function TowerMapPlayer:ontouch(e,x,y)
    --正在播放动画的过程中，地图不响应点击操作
    if not self:isMapTouchEnabled() then return true end
    
	if e == "began" then
        touch_pos={x=x,y=y}
    elseif e=="moved" then
        if touch_pos then
            if math.abs(x-touch_pos.x)> 10 or math.abs(y-touch_pos.y)>10 then
                touch_pos = nil
            end
        end
    else cclogtab{x=x,y=y}
		if touch_pos then
            self:onItemClickListener(x,y)
		end
    end
    return true
end

--点击事件处理
function TowerMapPlayer:onItemClickListener(x,y)
    local w = math.ceil((x-START_X)/CELL_WIDTH)
    local h = math.ceil((y-START_Y)/CELL_HEIGHT)
    
    --点击是在地图区域
    if w>=1 and w<=self.grid_width and h>=1 and h<= self.grid_height then
        local fromPos = self.me.pos
        local toPos = w + (h-1)*self.grid_width
        
        if not self.grids[toPos].is_reached then
            local tool_fire = DataManager.getToolById(Constant.tool_id_tower_map_fire)
            if not tool_fire or not tool_fire.toolNum or tool_fire.toolNum <=0 then
                Tips("引路幽火不足，无法前进")
                return
            end
        end
        
        
        local path = self:searchPath(fromPos,toPos)
        if path then
            self:setMapTouchEnabled(false)
            local function callback(cell)
                if not cell.is_reached then --如果格子是没有到达的
                    cell.is_reached = true
                    --移动到了新的空格
                    local monster = self.monsters[cell.pos]
                    if not monster then
                        self.onMoveEndCallbackHolder.onMoveCallback(cell)
                    else
                        --移动到了宝箱处
                        if monster.is_box and not monster.passed then
                            self.onMoveEndCallbackHolder.onMeetGoldBox(cell)
                            self:spriteBlinkToHide(cell.monster_sprite)
                        end
                        
                        --移动到了小怪处
                        if monster.is_troop  then
                            --移动到了大boss处
                            if cell.pos == self.map.endPos then
                                if not monster.passed then
                                    self.onMoveEndCallbackHolder.onMeetBoss(cell)
                                    self:spriteBlinkToHide(self.boss)
                                    if math.mod(self.floor_id,10) == 0 then
                                        Tips("BOSS战")
                                    else
                                        Tips("守关战")
                                    end
                                else
                                    self.onMoveEndCallbackHolder.onMoveExit(cell)
                                end
                            elseif not monster.passed then
                                self.onMoveEndCallbackHolder.onMeetMonster(cell)
                                self:spriteBlinkToHide(cell.monster_sprite)
                                Tips("遭遇战")
                            end
                        end
                        
                        
                    end
                else
                    --移动到了入口处
                    if cell.pos == self.map.startPos then
                        self.onMoveEndCallbackHolder.onMoveEntry(cell)
                    end                
                    
                    --移动到了出口处
                    if cell.pos == self.map.endPos then
                        self.onMoveEndCallbackHolder.onMoveExit(cell)
                    end                
                    
                end
                

                
                self:setMapTouchEnabled(true)
            end
            self:meJumpFollowPath(fromPos,toPos,path,callback)
        else
            self:meJumpInPlace()
        end
    end
end

--闪烁，并隐藏
function TowerMapPlayer:spriteBlinkToHide(sprite)
    local blink_time = 0.5
    local blink = CCBlink:create(blink_time,2)
    local arr = CCArray:create()
    arr:addObject(blink)
    arr:addObject(CCCallFunc:create(function() sprite:setVisible(false) end))
    sprite:runAction(CCSequence:create(arr))
end

--下一步是否可以走到目标格子
function TowerMapPlayer:canJumpOneStepTo(fromPos,toPos)
    --点击是在上下左右四格
    if math.abs(fromPos - toPos) == 1 or math.abs(fromPos - toPos) == self.grid_width then
        --目标格子可走
        if self.grids[toPos].data.empty then
            --到目标格子无墙
            local cell = self.grids[fromPos]
            if (cell.data.top and toPos - fromPos == self.grid_width)
               or (cell.data.bottom and fromPos - toPos == self.grid_width)
               or (cell.data.left and fromPos - toPos == 1)
               or (cell.data.right and fromPos - toPos == -1)
             then
                return true
            end
        end
    end
    return false
end

--寻找可跳转路径
function TowerMapPlayer:searchPath(fromPos,toPos)
    return TowerMapUtil.searchPath(self.grids,fromPos,toPos)
end


--显示脚印
function TowerMapPlayer:showFootprint(fromPos,toPos)
    local cell = self.grids[fromPos]
    cell.footprint_sprite:setVisible(true)
    if not toPos then toPos = fromPos - self.grid_width end--默认向下
    local rotateAngle = 0
    local direction = "down"
    if fromPos - toPos == 1 then
        rotateAngle = 90
        direction = "left"
    elseif fromPos - toPos == -1 then
        rotateAngle = -90
        direction = "right"
    elseif fromPos - toPos == -self.grid_width then
        rotateAngle = 180
        direction = "top"
    end
    --cell.footprint_sprite:setRotation(rotateAngle)
    cell.direction = direction
end

--原地跳动
function TowerMapPlayer:meJumpInPlace()
    local moveUp = CCMoveBy:create(0.05, ccp(0, 10))
    local moveDown = CCMoveBy:create(0.05, ccp(0, -10))
    self.me.me_sprite:runAction(CCSequence:createWithTwoActions(moveUp,moveDown))
end

--跳一格
function TowerMapPlayer:meJumpOneStep(fromPos,toPos,onMoveCallback)
    self:showFootprint(fromPos,toPos)
    local w = math.mod(toPos-1,self.grid_width)+1
    local h = math.ceil(toPos/self.grid_width)
    cclogtab({w=w,h=h})
    local tmpPos = w + (h-1)*self.grid_width
    local jumpTo = CCJumpTo:create(0.1, ccp(START_X + (w-1)*CELL_WIDTH+20  + CELL_WIDTH/2, START_Y + (h-1)*CELL_HEIGHT+50  + CELL_HEIGHT/2 ), 20, 1)
    local callback = CCCallFunc:create(
        function()
            self.me.pos = toPos
            self.map_layer:reorderChild(self.me.me_sprite,self.grids[self.me.pos].zorder)
            self:clearMask(tmpPos)
           --移动回调
            if onMoveCallback then
                onMoveCallback()
            end
        end
    )
    SoundEffect.playSoundEffect("tower_map_jump")
    self.me.me_sprite:runAction(CCSequence:createWithTwoActions(jumpTo,callback))
end

--沿着路径跳格
function TowerMapPlayer:meJumpFollowPath(fromPos,toPos,path,onMoveToPathEndCallback)
    local function nextStep(path,curStep,onMoveToPathEndCallback)
        if #path == curStep then
            if onMoveToPathEndCallback then onMoveToPathEndCallback(self.grids[self.me.pos]) end
            return
        end
        self:meJumpOneStep(path[curStep],path[curStep+1],function() nextStep(path,curStep+1,onMoveToPathEndCallback) end)
    end
    nextStep(path,1,onMoveToPathEndCallback)
end

--创建地图网格
function TowerMapPlayer:createMapGrid(map)
    for i=1,#map.grid do
        local cell_data = map.grid[i]
        local cell = self:createCellAddToMapLayer(cell_data)
        if not self.map_grid_view[cell.w] then self.map_grid_view[cell.w] = {} end
        self.map_grid_view[cell.w][cell.h] = cell
        self.grids[cell_data.pos] = cell
                
        --设置入口 必在上方
        if map.startPos == cell_data.pos then
            if self.is_show_floor_down then
                self:addSpriteToCell(map.startPos,"tower/floor_down.png",cell.zorder)
            else
                local gate_sprite = self:addSpriteToCell(map.startPos,"tower/gate.png",cell.zorder,3,CELL_HEIGHT/2-20)
                gate_sprite:setAnchorPoint(ccp(0.5,0))
            end
        end
        
        --设置出口 必在下方
        if map.endPos == cell_data.pos then
            local monster = self.monsters[map.endPos]
            if monster and not monster.passed then
                if cell.w > self.grid_width/2 then
                   self.boss = self:addSpriteToCell(map.endPos,"tower/boss_right.png",cell.zorder,0,0)
                else
                   self.boss = self:addSpriteToCell(map.endPos,"tower/boss_left.png",cell.zorder,0,0)
                end
            else--boss已打过了
                if cell.w > self.grid_width/2 then
                    local boss = self:addSpriteToCell(map.endPos,"tower/boss_right_dead.png",cell.zorder,0,0)
                else
                    local boss = self:addSpriteToCell(map.endPos,"tower/boss_left_dead.png",cell.zorder,0,0)
                end
            end
        end
        
    end
    
    --每个格子只负责生成自己左上角的墙，生成后，需创建引用指向，右边和下面的格子的墙
    for i=1,#map.grid do
        local cell = self.grids[map.grid[i].pos]
        if not (math.mod(cell.pos,self.grid_width) == 0) then
            cell.wall_right = self.grids[cell.pos+1].wall_left
        end
        
        if cell.pos > self.grid_width then
            cell.wall_bottom = self.grids[cell.pos - self.grid_width].wall_top
        end
    end

    --摆放随机装饰 不超过4个
    for i=1,4 do
        local tmpPos = math.random(42)

    end

end

-- 恢复地图状态
function TowerMapPlayer:restoreMapStatus(status)
    if status and status.reached_list then
        for k,v in ipairs(status.reached_list) do
            local pos = v
            self:showFootprint(pos,nil)  --显示脚印
            self:clearMask(pos)          --消除迷雾
            self.grids[pos].is_reached = true  --标记为已到达
        end
    end
end

--清除迷雾
function TowerMapPlayer:clearMask(pos)
    local w = math.mod(pos-1,self.grid_width)+1
    local h = math.ceil(pos/self.grid_width)
    local pos_list_around = {}
    local cell = self.grids[pos]
    --4个方位
    table.insert(pos_list_around,{w=w,h=h})
    if cell.data.right then table.insert(pos_list_around,{w=w+1,h=h}) end
    if cell.data.left then table.insert(pos_list_around,{w=w-1,h=h}) end
    if cell.data.top then table.insert(pos_list_around,{w=w,h=h+1}) end
    if cell.data.bottom then table.insert(pos_list_around,{w=w,h=h-1}) end
    
    self.grids[pos].toggle_bg_to_bright()

    for i=1,#pos_list_around do
        local pos_around = pos_list_around[i]
        if pos_around.w>=1 and pos_around.w<=self.grid_width and pos_around.h>=1 and pos_around.h<= self.grid_height then--如果是合法的格子
            local tmpPos = pos_around.w + (pos_around.h-1)*self.grid_width
            local cell = self.grids[tmpPos]
            cell.toggle_bg_to_bright()
            
        end
    end
    
end

--添加元素到地图
function TowerMapPlayer:addSpriteToCell(pos,sprite_name,zorder,offsetx,offsety)
    local w = math.mod(pos-1,self.grid_width)+1
    local h = math.ceil(pos/self.grid_width)
    local x = START_X + (w-1)*CELL_WIDTH + CELL_WIDTH/2
    local y = START_Y + (h-1)*CELL_HEIGHT + CELL_HEIGHT/2
    
    offsetx = offsetx or 0
    offsety = offsety or 0
    local s = CreateCCSprite(sprite_name)
    s:setAnchorPoint(ccp(0.5,0.5))
    s:setPosition(x+offsetx,y+offsety)
    self.map_layer:addChild(s,zorder or 2) 
    return s
end

--添加元素到地图
function TowerMapPlayer:addSpriteToCellWidthoutCreate(pos,sprite,zorder,offsetx,offsety)
    local w = math.mod(pos-1,self.grid_width)+1
    local h = math.ceil(pos/self.grid_width)
    local x = START_X + (w-1)*CELL_WIDTH + CELL_WIDTH/2
    local y = START_Y + (h-1)*CELL_HEIGHT + CELL_HEIGHT/2
    
    offsetx = offsetx or 0
    offsety = offsety or 0
    sprite:setAnchorPoint(ccp(0.5,0.5))
    sprite:setPosition(x+offsetx,y+offsety)
    self.map_layer:addChild(sprite,zorder or 2) 
    return sprite
end

--创建地图网格
function TowerMapPlayer:createCellAddToMapLayer(cell_data)
    local pos = cell_data.pos
    local w = math.mod(pos-1,self.grid_width)+1
    local h = math.ceil(pos/self.grid_width)
    local x = START_X + (w-1)*CELL_WIDTH + CELL_WIDTH/2
    local y = START_Y + (h-1)*CELL_HEIGHT + CELL_HEIGHT/2
    local zorder = self.grid_height-h+100
    
    local cell = {}
    cell.x = x
    cell.y = y
    cell.w = w
    cell.h = h
    cell.pos = cell_data.pos
    cell.zorder = zorder
    
    cell.data = cell_data --{"pos":12,"top":true,"bottom":true,"left":true,"right":true,"deck_id":-1},
    
    cell.bg_id = math.random(3)
    cell.is_deep = math.mod(math.mod(pos,self.grid_width),2) == math.mod(math.ceil(pos/self.grid_width),2)
    
    cell.bg_sprite = self:addSpriteToCell(pos,"tower/cell_bg_black_"..cell.bg_id..".png",2)
    cell.is_bright = false
    
    --脚印
    cell.footprint_sprite = self:addSpriteToCell(cell.pos,"tower/footprint.png",2)
    cell.footprint_sprite:setVisible(false)
    cell.direction = "none"
    cell.is_reached = false

    
    function cell.toggle_bg_to_bright()
        if cell.is_bright then return end
        cell.is_bright = true
        
        local sprite = CreateCCSprite("tower/cell_bg_"..(cell.is_deep and "deep_" or "")..cell.bg_id..".png")
        cell.bg_sprite:setTexture(sprite:getTexture())
        if cell.wall_top then cell.wall_top:setVisible(true) end
        if cell.wall_left then cell.wall_left:setVisible(true) end
        if cell.wall_bottom then cell.wall_bottom:setVisible(true) end
        if cell.wall_right then cell.wall_right:setVisible(true) end
        
        --摆放实体道具
        if cell.data.deck_id and cell.data.deck_id ~= 0 then
            if cell.data.deck_id == 1 then --火把
                local deck_torch = self:addSpriteToCell(cell.pos,"tower/deck_"..cell.data.deck_id..".png",zorder,0,30)
                local sprite,action = ActionHelper.createFrameAnim("tower_torch")
                sprite:setPosition(deck_torch:getPosition())
                self.map_layer:addChild(sprite,zorder)
                deck_torch:setVisible(false)
                sprite:runAction(action)
            end
        end
        
        --显示怪物 或 宝箱
        if cell.pos ~= self.map.endPos then --过关boss特殊处理，不在此显示
            local monster = self.monsters[cell.pos]
            if monster then
                if monster.is_troop and not monster.passed then      --对象类型，0:怪物, 1:宝箱
                    local sprite,action = ActionHelper.createFrameAnim("monster")
                    cell.monster_sprite = self:addSpriteToCellWidthoutCreate(cell.pos,sprite,zorder,0,0)
                    sprite:runAction(action)
                elseif monster.is_box and not monster.passed then
                    cell.monster_sprite = self:addSpriteToCell(cell.pos,"tower/gold_box.png",zorder,0,0)
                end
            end
        end
        
        --显示草
        if math.random(42) <= 5 then
            self:addSpriteToCell(cell.pos,"tower/grass.png",zorder,math.random(25)-10,30)
        end
    end
    
    --因为墙是共用的，所以规定每个格子，只管理自己左和上方的墙
    if (not cell.data.top) and cell.pos <= self.grid_width * (self.grid_height-1) then --最上一行，不显示上墙
        cell.wall_top = self:addSpriteToCell(cell.pos,"tower/wall_top.png",zorder) 
        cell.wall_top:setVisible(false)
    end
    
    if (not cell.data.left) and not(math.mod(cell.pos,self.grid_width)==1) then --最左边不的列不显示左墙
        cell.wall_left = self:addSpriteToCell(cell.pos,"tower/wall_left.png",zorder) 
        cell.wall_left:setVisible(false)
    end
        
    return cell
end

--设置移动动作回调
function TowerMapPlayer:setOnMoveEndCallbackHolder(onMoveEndCallbackHolder)
    self.onMoveEndCallbackHolder = onMoveEndCallbackHolder
end

function TowerMapPlayer:setMapTouchEnabled(is_map_can_touch)
    self.is_map_touch_enabled = is_map_can_touch
end

function TowerMapPlayer:isMapTouchEnabled()
    return self.is_map_touch_enabled
end

--检验地图数据格式是否正确
function TowerMapPlayer:isMapDataOk(map)
    local isOk =  map and map.grid and map.width*map.height == #map.grid
    
    return isOk
end


