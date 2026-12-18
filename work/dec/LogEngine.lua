local debugtofile = true
function logger(...)
     if not arg then arg = "cclog() -> log arg is nil" end
     if Config.debug then
        if debugtofile then
            local file_path = "debug.log"
            local os = CCApplication:sharedApplication():getTargetPlatform() 
            if os and os == kTargetAndroid then 
                file_path = "/sdcard/ldsg_debug.log"
            end
            local f = io.open(file_path,"a+")
            f:write(string.format(...))
            f:write("\n")
            f:flush()
            f:close()
        else
            print(...)
        end
    end
   
        local f = io.open("debug_dev.log","a+")
          for k,v in pairs{...} do
                f:write("  |  ")
                f:write(serialize(v))
            end
            f:write("\n")
            f:flush()
            f:close()
end



function serialize(obj)  
    local lua = ""  
    local t = type(obj)  
    if t == "number" then  
        lua = lua .. obj  
    elseif t == "boolean" then  
        lua = lua .. tostring(obj)  
    elseif t == "string" then  
        lua = lua .. string.format("%q", obj)  
    elseif t == "table" then  
        lua = lua .. "{\n"  
    for k, v in pairs(obj) do  
        lua = lua .. "[" .. serialize(k) .. "]=" .. serialize(v) .. ",\n"  
    end  
    local metatable = getmetatable(obj)  
        if metatable ~= nil and type(metatable.__index) == "table" then  
        for k, v in pairs(metatable.__index) do  
            lua = lua .. "[" .. serialize(k) .. "]=" .. serialize(v) .. ",\n"  
        end  
    end  
        lua = lua .. "}"  
    elseif t == "nil" then  
        return nil  
    else  
        error("can not serialize a " .. t .. " type.")  
    end  
    return lua  
end  
  
function unserialize(lua)  
    local t = type(lua)  
    if t == "nil" or lua == "" then  
        return nil  
    elseif t == "number" or t == "string" or t == "boolean" then  
        lua = tostring(lua)  
    else  
        error("can not unserialize a " .. t .. " type.")  
    end  
    lua = "return " .. lua  
    local func = loadstring(lua)  
    if func == nil then  
        return nil  
    end  
    return func()  
end  
