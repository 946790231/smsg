--转生塔内地图，临时状态保存
require("Config")
require("ConfigManager")
TowerMapStatusManager={}
local _status_dic
local user_id = DataManager.getUserPlayerId()
local _MapStatusFile = Config.UserSettingFile..(user_id and ("_"..user_id) or "").."_MapStatus"
local _status_dic_to_save

function TowerMapStatusManager.getTowerMapStatus(floorId,systemMapId)
    if not _status_dic then _status_dic = ReadFileContentTableFromWritablePath(_MapStatusFile) end
    if _status_dic then
        local date_str = tostring(math.floor(DataManager.getServerSystemTimeNow()/(1000*60*60*24)))
        --只读取当天的状态
        if _status_dic[date_str] then
            return _status_dic[date_str][floorId.."_"..tostring(systemMapId)]
        else
            return nil
        end
    end
end

function TowerMapStatusManager.saveTowerMapStatus(floorId,systemMapId,status)
    if not _status_dic then _status_dic = ReadFileContentTableFromWritablePath(_MapStatusFile) end
    if not _status_dic then _status_dic={} end
    local date_str = tostring(math.floor(DataManager.getServerSystemTimeNow()/(1000*60*60*24)))
    if not _status_dic[date_str] then _status_dic[date_str] = {} end
    _status_dic[date_str][floorId.."_"..tostring(systemMapId)]=status

    --只保存当天的状态
    -- local _status_dic_to_save = {}
    -- _status_dic_to_save[date_str] = {}
    
    -- 当天第一次进入转生塔清除文件
    local enterTowerDay = ConfigManager.getLocalValueByKey("first_enter_tower")
    if date_str ~= enterTowerDay then
        ConfigManager.saveLocal("first_enter_tower",date_str)
        TowerMapStatusManager.resetTowerMapStatus()
    end 

    if not _status_dic_to_save then _status_dic_to_save = ReadFileContentTableFromWritablePath(_MapStatusFile) end
    if not _status_dic_to_save then _status_dic_to_save = {} end
    if not _status_dic_to_save[date_str] then _status_dic_to_save[date_str] = {} end    
    _status_dic_to_save[date_str][floorId.."_"..tostring(systemMapId)]=status
    WriteFile(_MapStatusFile,_status_dic_to_save)
end

--清除塔内探索状态
function TowerMapStatusManager.resetTowerMapStatus()
    _status_dic = nil
    WriteFile(_MapStatusFile,_status_dic)
end