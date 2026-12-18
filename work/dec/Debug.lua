--
local ticker_handler = nil
local director	= CCDirector:sharedDirector()
local scheduler	= director:getScheduler()
local isShowing = false

DebugLayer = {} 


--显示内存占用信息
local function showMemoryInfo(layer)
    --lua虚拟机内存占用
    local collectgarbageCount = collectgarbage("count")
    local imageCacheTotalMemory = 0
    local imageCacheCount = 0
    --缓存图片数量，及内存占用量
    if CCTextureCache:sharedTextureCache().dumpCachedTextureInfoTotalMemory then
        imageCacheTotalMemory = CCTextureCache:sharedTextureCache():dumpCachedTextureInfoTotalMemory()
    end

    if CCTextureCache:sharedTextureCache().dumpCachedTextureInfoImageCount then
        imageCacheCount = CCTextureCache:sharedTextureCache():dumpCachedTextureInfoImageCount()
    end
    
    --cclog("Lua:"..math.ceil(collectgarbageCount).."k  imageCacheTotalMemory:"..imageCacheTotalMemory.."k  imageCacheCount:"..imageCacheCount)
    
    if not layer.memoryInfolable then 
        layer.memoryInfolable = CreateLabel("内存",nil,14,ccc3(0,255,0))  
        layer.memoryInfolable:setPosition(10,10)
        layer.memoryInfolable:setAnchorPoint(ccp(0,0))
        layer:addChild(layer.memoryInfolable) 
    end
    
    local function numberFormat(num)
        num = math.ceil(num)
        if num > 1024 then
            return num.."k("..string.format("%2.2f",num/1024).."M)"
        else
            return num.."k"
        end
    end
    
    layer.memoryInfolable:setString("Lua内存："..numberFormat(collectgarbageCount).."\n缓存图片"..imageCacheCount.."张 内存占"..numberFormat(imageCacheTotalMemory))
end

function UpdateDebugLayer(duration)
    local scene = CurrentRunningScene()
   if not scene.debug_layer then 
    	local layer = CCLayerColor:create(ccc4(0,0,0,200))
    	layer:setContentSize(CCSize(300,50))
        --layer = CCLayer:create()
        scene.debug_layer = layer
        scene:addChild(scene.debug_layer,1024) 
        scene.debug_layer:setPosition(0,0)
   end

    showMemoryInfo(scene.debug_layer)
end


local function startTicker()
    if not ticker_handler then
        ticker_handler = scheduler:scheduleScriptFunc(UpdateDebugLayer,0.1,false)
    end
end

local function endTicker()
    if ticker_handler then
        scheduler:unscheduleScriptEntry(ticker_handler)
        ticker_handler = nil
    end
end





--显示debgu信息
function DebugLayer.show()
   
   startTicker()
   isShowing = true
end

--隐藏debug信息
function DebugLayer.hide()
   local scene = CurrentRunningScene()
   if not scene then return end
   
   endTicker()
   
   if scene.debug_layer then 
        scene.debug_layer:removeFromParentAndCleanup(true) 
        scene.debug_layer = nil 
   end
   isShowing = false
end


function DebugLayer.toggle()
    if isShowing then
        DebugLayer.hide()
    else
        DebugLayer.show()
    end
end