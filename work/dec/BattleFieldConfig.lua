
BattleFieldConfig = {}

local b = BattleFieldConfig

function getPosition(i)
    local c = ((i+2) % 3) + 1
    local x = 480/4*c
    local r = math.floor((i-1)/3)+1 -- 行
    if r>2 then r = r+0.5 end
    
    local y = 800 / 5 * r + 50
    
    return x,y
end

for i=12, 1,-1 do
    b[i] = {}
    
    local r = math.floor((i-1)/3)+1 -- 行
    local px,py = getPosition(i)

    
    --卡套布局参数
    b[i].c = {x=0, y=-r*80, z=r*60,p={x=px,y=py}}
    
    --武将布局参数
    py = py-5*(4-r)
    b[i].h = {x=0, y=0, z=r*100,p={x=px,y=py}}
    
end