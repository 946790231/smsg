--缓存管理策略
require("CacheConfig")

CacheStrategy = {}

local cache_level = 1

local cache_dir = CacheConfig.cache_dir

function CacheStrategy.isNeedCache(path)
    for k,v in pairs(cache_dir) do
        if string.find(path,v) then return true end
    end
    return false
end

