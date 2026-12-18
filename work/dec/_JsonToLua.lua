require("Utils")
require("log")
require("Director")

--读取目录
local function ListFile ( dir, ext, recursive )
    -- set default
    dir = dir or '.'
    ext = ext or '*.*'                      -- *.* file / directory
    local rec = recursive and '/s' or ''   -- search sub directory

    -- trim quote proc
    dir = string.gsub( dir, "[\\/]", '\\' )
    dir = string.find( dir, '^%b""$') and string.sub( dir, 2, -2 ) or dir
    dir = string.find( dir, '.+\\$') and string.sub( dir, 1, -2 ) or dir

    if string.find( ext, "^[\\/]$" ) then  -- directory flag /ad
        ext = '/ad'
    else                                    -- file flag /a-d and ext *.* or etc.
        ext = '/a-d '..ext
    end
	--依赖操作系统
    -- in linux use ls
    local cmd = "pushd %q &dir %s /b %s &popd"
    cmd = string.format( cmd, dir, ext, rec )

    local t = {}
    local list = io.popen( cmd )
    for line in list:lines() do
        line = recursive and line or dir..'\\'..line
        t[#t+1] = line
        --print(line)
    end
    list:close()

    return t
end


local function printChinese ( path, index )
    local file = io.open(path, 'r')
    if not file then
        print( "Invalid path: ", index, path )
        return
    end

    local text = file:read('*all')
    if not text then
        print( "Nil text path: ", index, path )
        file:close()
        return
    end

    print( string.format( "[%03d] Text of %q", index, path ) )
    for seg in string.gmatch( text,  "[^%w%p%s%c]+" ) do -- allow tab \t to replace %c to \\r\\n
        print( seg )
    end
    file:close()
end



--写文件
local function WriteLuaFile(path,data_table,mode)
    cclog("wirte ---> "..path)
    local f =io.open(path,mode or "w") --io.open(dataPath..luafile,mode or "w")
    if f then
        local lua_script_str =tableToString(data_table) 
        lua_script_str = string.gsub(lua_script_str, "\n", "\\n")
        lua_script_str = string.gsub(lua_script_str, "\r", "")
        f:write(lua_script_str)
        f:flush()
        f:close()
    end
    return true
end


function ToolFunc(data)
	-- cclog("tool")
	
	data.idx={} 
	for k,v in ipairs(data.toolId) do
		-- cclog(v)
		-- cclog("data.toolId:"..data[k].toolId)
		-- local idxData={[tostring(v)]=k}
		-- cclogtab(idxData)
		-- table.insert(data.idx,idxData)
		
		data.idx[tostring(v)]=k
	end
	-- cclogtab(data.idx)
end

local TransFun={
-- ["tool.json"]=ToolFunc,
}





function JsonFileToLuaFile()
	cclog("JsonFileToLuaFile")
	local fileUtils = CCFileUtils:sharedFileUtils()
    local dataPath =  fileUtils:getWritablePath()    --"F:\\gx\\client\\Resources\\static_data_client"
	-- cclog("dataPath:"..dataPath)
	
	
	local jsonPath="\\static_data"
	
	local t = ListFile(dataPath..jsonPath,"*.json", true )
	-- cclog(t[1])
	
	
	
	-- cclogtab(t)
	for index, path in ipairs(t) do
	-- if index==1 then
	-- local str_check=ReadFileContent(path)
	-- cclog("str_check:"..str_check)
	-- local check=Json.Encode(str_check)
	-- if check==nil then
		-- cclog("error!is not json data format!")
		-- return
	-- end
	-- end
	local data = ReadFileContentTable(path)
    if not data then error(jsonfile.." is not json data format") end
	
	-- cclog(path)
	local _,_,fileName=string.find(path,".*\\(.*.json)")
	-- if fileName==""
	-- cclog(fileName)
	local func=TransFun[fileName]
	if func then
		func(data)
		-- local writeFullPath=string.gsub(path,".json",".lua")
		-- cclog(writeFullPath)
		-- WriteLuaFile(writeFullPath,data)
	end
	-- local writeFullPath=string.gsub(path,".json",".lua")
	--local writeFullPath=string.gsub(path,".json","_lua.json")
	-- cclog(writeFullPath)
	WriteLuaFile(path,data)
    end
	
	
   cclog("done")
end


function Main()
    -- local scene = CCScene:create()
	-- local size=DirectorGetWinSize()
	-- 输入路径
	-- local labelInput=CCLabelTTF:create("源文件路径:","Aril",20)
	-- local input=CCEditBox:create(CCSize(250,45),"login/login_input.png")
	-- input:setPosition(ccp(size.width/2,size.height-200))
	-- labelInput:setPosition(ccp(size.width/2-input:getContentSize().width,size.height-200))
	
	-- scene:addChild(labelInput)
	-- scene:addChild(input)
	
	-- 输出路径
	-- local labelOutput=CCLabelTTF:create("输出文件路径:","Aril",20)
	-- local Output=CCEditBox:create(CCSize(250,45),"login/login_input.png")
	-- Output:setPosition(ccp(size.width/2,size.height/2))
	-- Output:setPlaceHolder("留空为源路径")
	-- labelOutput:setPosition(ccp(size.width/2-Output:getContentSize().width,size.height/2))
	
	-- scene:addChild(labelOutput)
	-- scene:addChild(Output)
	
	-- local menu=CCMenu:create()
	-- local startBtn=CCMenuItemFont:create("开始")
	-- menu:addChild(startBtn)
	-- startBtn:setPosition(ccp(size.width/2,200))
	-- scene:addChild(menu)
	
    -- RunWithScene(scene)
end

function __G__TRACKBACK__(msg)
    print("\n\n\n----------------------------------------")
    local errorLog = msg.."\n"..debug.traceback()
    print(errorLog)
    print("----------------------------------------\n\n\n")
end

xpcall(JsonFileToLuaFile,__G__TRACKBACK__)