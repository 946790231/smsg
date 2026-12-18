--缓存管理
require("CacheConfig")
require("CacheStrategy")

CacheManager = {}

local cache_set = {}
local loaded_but_not_cache_list = {}
local loaded_texture_frame_but_not_cache_list = {}

local function doCache(path,isSpriteFrames)
    cache_set[path] = isSpriteFrames and 0 or 1
end

local function doPurgeTexture(path)
    CCTextureCache:sharedTextureCache():removeTextureForKey(path)
end

local function doPurgeTextureFrame(path)
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFrameByName(path)
end


function CacheManager.cacheTexture(path)
    if CacheStrategy.isNeedCache(path,isSpriteFrames) then
        doCache(path,isSpriteFrames)
    else
        loaded_but_not_cache_list[path]=true
    end
end

function CacheManager.cacheTextureFrame(path)
    if CacheStrategy.isNeedCache(path,isSpriteFrames) then
        doCache(path,isSpriteFrames)
    else
        loaded_texture_frame_but_not_cache_list[path] = true
    end
end

function CacheManager.purge()
    for k,v in pairs(loaded_but_not_cache_list) do
        doPurgeTexture(k)
        loaded_but_not_cache_list[k] = nil
    end
    
    for k,v in pairs(loaded_texture_frame_but_not_cache_list) do
        doPurgeTextureFrame(k)
        loaded_texture_frame_but_not_cache_list[k] = nil
    end
    
end


--预加载图片
function CacheManager.perLoader(perLoaderImages,onProgressCallback,onFinishCallback)
    --此功能依赖c++中提供的异步加载功能，暂未实现
end
