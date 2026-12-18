require("TowerMapUtil")
require("Json")

local towerTestMapData = [[
{
    "block_mask":[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
	"width":6,
	"height":7,
    "startPos":37,
    "endPos":1,
	"grid":
	[
        {"pos":1,"top":false,"bottom":false,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":2,"top":true,"bottom":false,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":3,"top":true,"bottom":false,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":4,"top":true,"bottom":false,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":5,"top":true,"bottom":false,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":6,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":7,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":8,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":9,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":10,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":11,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":12,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":13,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":14,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":15,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":16,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":17,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":18,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":19,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":20,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":21,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":22,"top":true,"bottom":false,"left":false,"right":true,"deck_id":1,"empty":false},
        {"pos":23,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":24,"top":true,"bottom":true,"left":false,"right":true,"deck_id":0,"empty":true},
        {"pos":25,"top":true,"bottom":false,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":26,"top":true,"bottom":true,"left":false,"right":false,"deck_id":0,"empty":true},
        {"pos":27,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":28,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":29,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":30,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":31,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":32,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":33,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":34,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":35,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":36,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":37,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":38,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":39,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":40,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
        {"pos":41,"top":true,"bottom":true,"left":true,"right":true,"deck_id":1,"empty":false},
        {"pos":42,"top":true,"bottom":true,"left":true,"right":true,"deck_id":0,"empty":true},
	]
}
]]

TowerTestMapData = {}
function TowerTestMapData.getData()
    --return Json.Decode(towerTestMapData)
    
--    for i=1,200 do
--        WriteFile("tower_map/"..i..".json",TowerMapUtil.createRadomMap())
--    end
    return TowerMapUtil.createRadomMap()
end