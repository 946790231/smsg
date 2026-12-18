TowerMapUtil = {}

local WIDTH = 6
local HEIGHT = 7

function TowerMapUtil.createRadomMap()
    while true do
        local map = {}
        
        map.width = WIDTH
        map.height = HEIGHT
        
        local grid = {}
        map.grid = grid
        local mask = {}
        map.block_mask = mask --1为可摆放东西，0为不可以
        
        --初始地图
        for i=1,WIDTH*HEIGHT do
            table.insert(grid,{pos=i,top=true,bottom=true,left=true,right=true,deck_id=0,empty=true})
            if i<=WIDTH or i> WIDTH*(HEIGHT-1) then
                table.insert(mask,0)
            else
                table.insert(mask,1)
            end
        end
        
        --递归分隔地图，生成迷宫
        function divisionMap(x1,y1,x2,y2,grid)
            if x2 - x1 <=1 or y2 - y1 <= 1 then
                return
            end
            
            --两条连线的交点
            local x0 = x1 + math.random(x2-x1-1)
            local y0 = y1 + math.random(y2-y1-1)
            
            --随机选择：两条连线按交点划分的四个线段上的缺口
            local break_point_x_left = x1 + math.random(x0-x1)      --左：所要删除的单位线段的终点（从左向右）
            local break_point_x_right = x0 + math.random(x2-x0)     --右：所要删除的单位线段的终点（从左向右）
            local break_point_y_bottom = y1 + math.random(y0-y1)    --下：所要删除的单位线段的终点（从下向上）
            local break_point_y_top = y0 + math.random(y2-y0)       --上：所要删除的单位线段的终点（从下向上）
            
            
            --随机选择：四条线段中，哪条不开口
            local none_break = math.random(4) --1.左 2.右 3.下 4.上
            
            function getPosFromRightTopXY(x,y)
                local pos = x -1 + WIDTH*(y-1-1)
                --cclog("x="..x.." y="..y.."--------"..pos)
                return pos
            end
            
            --建左墙
            for i=x1+1,x0 do
                grid[getPosFromRightTopXY(i,y0)].top = false
                grid[getPosFromRightTopXY(i,y0+1)].bottom = false
                
                if i==break_point_x_left and none_break ~=1 then --左
                    grid[getPosFromRightTopXY(i,y0)].top = true
                    grid[getPosFromRightTopXY(i,y0+1)].bottom = true
                end
            end
            
            --建右墙
            for i=x0+1,x2 do
                grid[getPosFromRightTopXY(i,y0)].top = false
                grid[getPosFromRightTopXY(i,y0+1)].bottom = false
                
                if i==break_point_x_right and none_break ~=2 then --左
                    grid[getPosFromRightTopXY(i,y0)].top = true
                    grid[getPosFromRightTopXY(i,y0+1)].bottom = true
                end
            end
            
            --建下墙
            for i=y1+1,y0 do
                grid[getPosFromRightTopXY(x0,i)].right = false
                grid[getPosFromRightTopXY(x0+1,i)].left = false
                
                if i==break_point_y_bottom and none_break ~=3 then --下
                    grid[getPosFromRightTopXY(x0,i)].right = true
                    grid[getPosFromRightTopXY(x0+1,i)].left = true
                end
            end
            
            --建上墙
            for i=y0+1,y2 do
                grid[getPosFromRightTopXY(x0,i)].right = false
                grid[getPosFromRightTopXY(x0+1,i)].left = false
                
                if i==break_point_y_top and none_break ~=4 then --上
                    grid[getPosFromRightTopXY(x0,i)].right = true
                    grid[getPosFromRightTopXY(x0+1,i)].left = true
                end
            end

            --递归处理由墙分隔出来的四个区间
            divisionMap(x1,y1,x0,y0,grid)
            divisionMap(x1,y0,x0,y2,grid)
            divisionMap(x0,y1,x2,y0,grid)
            divisionMap(x0,y0,x2,y2,grid)
            
        end
        
        divisionMap(1,1,WIDTH+1,HEIGHT+1,grid)
        
        --在除第一行，与最后一行之外的区域，选择4面都是墙位置，随机摆放1到2个路障
        local dead_corners = {}
        for i=WIDTH+1, WIDTH*HEIGHT do
            local count = 0
            if not grid[i].left then count = count+1 end
            if not grid[i].right then count = count+1 end
            if not grid[i].bottom then count = count+1 end
            if not grid[i].top then count = count+1 end
            if count==3 then
                table.insert(dead_corners,i)
            end
        end
        
        for i=1,#dead_corners do
            t = dead_corners[i]
            local pos = math.random(#dead_corners)
            dead_corners[i] = dead_corners[pos]
            dead_corners[pos] = t
        end
        
        --生成的地图中，必须要有一个死角，用于存放大boss
        if #dead_corners > 0 then
            --挑选路障道具
            local function chooseDeckId()
                return 1
            end
            
            map.startPos = math.random(WIDTH) + (HEIGHT-1) * WIDTH
            map.endPos = dead_corners[1]
            
            if dead_corners[2] then mask[dead_corners[2]] = 0 grid[dead_corners[2]].empty=false grid[dead_corners[2]].deck_id=chooseDeckId() end
            if dead_corners[3] then mask[dead_corners[3]] = 0 grid[dead_corners[3]].empty=false grid[dead_corners[3]].deck_id=chooseDeckId() end
            
            mask[map.startPos] = 0
            mask[map.endPos] = 0
        
            return map
        end
    end
end


--寻找可走路径
function TowerMapUtil.searchPath(cellGrid,fromPos,toPos)

    --cclog("++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n\n\n")
    if fromPos == toPos or not cellGrid[toPos].is_bright then return nil end
    
    local paths = {}
    local opened = {}
    local closed = {}
    
    --将障碍性装饰位置置为不可走
    for i=1,#cellGrid do
        closed[i] = not cellGrid[i].data.empty
    end
    
    --计算某位置左右下上的位置编号
    local function getLeft(pos)
        local ret = pos-1
        local cell = cellGrid[pos]
        if not cell.is_bright then return -1 end
        if cell.data.left == false then return -1 end
        if math.mod(pos,WIDTH) == 1 then return -1 end
        if not cellGrid[ret] and ret~=toPos then return -1 end
        if closed[ret] then return -1 end
        return ret
    end
    
    local function getRight(pos)
        local ret = pos+1
        local cell = cellGrid[pos]
        if not cell.is_bright then return -1 end
        if cell.data.right == false then return -1 end
        if math.mod(pos,WIDTH) == 0 then return -1 end
        if not cellGrid[ret] and ret~=toPos then return -1 end
        if closed[ret] then return -1 end
        return ret
    end
    
    local function getBottom(pos)
        local ret = pos-WIDTH
        local cell = cellGrid[pos]
        if not cell.is_bright then return -1 end
        if cell.data.bottom == false then return -1 end
        if ret < 1 then return -1 end
        if not cellGrid[ret].is_reached and ret~=toPos then return -1 end
        if closed[ret] then return -1 end
        return ret
    end
    
    local function getTop(pos)
        local ret = pos+WIDTH
        local cell = cellGrid[pos]
        if not cell.is_bright then return -1 end
        if cell.data.top == false then return -1 end
        if ret > WIDTH*HEIGHT then return -1 end
        if not cellGrid[ret] and ret~=toPos then return -1 end
        if closed[ret] then return -1 end
        return ret
    end
    
    table.insert(opened,1,fromPos)
    currentPath = {}
    
    local function isOpened(pos)
        for k,v in ipairs(opened) do
            if v == pos then return true end
        end
        return false
    end
    
    local function addToOpened(pos)
        table.insert(opened,1,pos)
    end
    
    
    function searchNext()
        local fromPos = table.remove(opened,1)
        closed[fromPos] = true
        table.insert(currentPath,fromPos)
        --cclogtab(currentPath)
        if fromPos == toPos then 
            table.insert(paths,DeepCopy(currentPath))
            --cclog("----------------------------------")
        end
        local left = getLeft(fromPos)
        local right = getRight(fromPos)
        local bottom = getBottom(fromPos)
        local top = getTop(fromPos)
        
        if left ~= -1 and not isOpened(left) then 
            addToOpened(left) 
            searchNext() 
        end
        if right ~= -1 and not isOpened(right) then 
            addToOpened(right)
            searchNext() 
        end
        if bottom ~= -1 and not isOpened(bottom) then 
            addToOpened(bottom) 
            searchNext() 
        end
        if top ~= -1 and not isOpened(top) then 
            addToOpened(top) 
            searchNext() 
        end
        
        table.remove(currentPath,#currentPath)
    end
    
    --深度优先搜索
    while #opened > 0 do
        searchNext()
    end
    
    if #paths == 0 then return nil end

    local shortest_path = paths[1]
    for i=2,#paths do
        if #paths[i] < #shortest_path then
            shortest_path = paths[i]
        end
    end
    --cclogtab(shortest_path)
    return shortest_path
end