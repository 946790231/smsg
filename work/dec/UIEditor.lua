--MyRequire "lua.configuration"
-- avoid memory leak
collectgarbage("setpause", 100)
collectgarbage("setstepmul", 5000)

function cclog(...)
    if debugtofile then
        local f = io.open(writablePath.."debug.log","a+")
        f:write(string.format(...))
        f:write("\n")
        f:flush()
        f:close()
    else
        print(string.format(...))
    end
end

require("Debug")
require("Director")
require("Utils")

--MyRequire("Json")
--UI编辑器
RESPATH = ""


local LAYER_NAME = "FactionHomePageUI"
local BG = "faction/6.png"



Config.FontName = "fnt/simhei.ttf" -- 黑体
Color_White={r=255,g=255,b=255}
local sceneGame = CCScene:create()
local layer = CCLayer:create()
local PATH_ZHANZHEN =  "ui_dazao/"
local PATH_UI ="UI/"
local winSize = DirectorGetWinSize()
local midWidth = winSize.width/2
local midHeigth = winSize.height/2


function UIEditor(layerName)
    if layerName then
        LAYER_NAME = layerName
    end
    require(LAYER_NAME)

    local panelName = LAYER_NAME.."PanelData" cclog("panelName:"..panelName)
    local spriteList,txtList,scroll_info = loadstring("return "..panelName.."()")()
    if scroll_info and type(scroll_info) == 'string' then
        scroll_info = Json.Decode(scroll_info)
    end
    local bg = CreateCCSprite(RESPATH..BG)
    bg:setAnchorPoint(ccp(0.5,0.5))
    bg:setPosition(midWidth,midHeigth)
    layer:addChild(bg)
    
    local listSprite = {}
    for k,v in ipairs(spriteList) do        
        local pos = v.offset or {x=0,y=0}
        local scale= v.scale
        local hide = v.hide
        local zorder = v.zorder
        local flip = v.flip
        local rota  = v.rota --旋转
        local color = v.color --通道混合
        local btn = v.btn
        local pic = v.pic
        local tmp_pic
        if btn then            
            tmp_pic = CreateCCSprite(btn.n)
            tmp_pic:setPosition(midWidth+pos.x,midHeigth+pos.y)
            layer:addChild(tmp_pic)
        end
        if pic == '' then
            pic = btn.n
        end


        local uisprite 
        local btn = v.btn
        local uisprite = CreateCCSprite(pic)
        uisprite:setPosition(midWidth+pos.x,midHeigth+pos.y)
        if scale then --缩放
            if scale.x then
                uisprite:setScaleX(scale.x)
            end
            if scale.y then
                uisprite:setScaleY(scale.y)
            end
        end
        if hide and hide==1 then
            uisprite:setVisible(false)
        end
        if zorder then
            layer:reorderChild(uisprite,zorder)
        end
        if flip then
            if flip.x then
                uisprite:setFlipX(true)
            end
            if flip.y then
                uisprite:setFlipY(true)
            end
        end
        if rota then
            uisprite:setRotation(rota)
        end
        if color then
            uisprite:setColor(ccc3(color.r,color.g,color.b))
        end
--        else
--            local n = btn.n
--            local p = btn.p
--            local d = btn.d
--            uisprite = createMenuItem(n,p,midWidth+pos.x,midHeigth+pos.y)
--        end
        table.insert(listSprite,uisprite)
        --progress
        layer:addChild(uisprite)
        local progress  = v.progress
        if progress then
            local pg = CCProgressTimer:create(CreateCCSprite(progress.fg))
    		pg:setType(progress.ptype)
    		pg:setMidpoint(CCPoint(0, 1))
    		pg:setBarChangeRate(CCPoint(1, 0))
    		pg:setPosition(midWidth+pos.x,midHeigth+pos.y)
    		pg:setPercentage(progress.percent)
            layer:addChild(pg)
            uisprite.pg = pg
        end
        
        if btn then
            uisprite.btn = tmp_pic
        end
    end
    local color =ccc3(255,255,255)
    local listtxt = {}
    for k,v in ipairs(txtList) do
        local color = v.color or Color_White
        local align = v.align
        local size = v.size
        local atlas = v.atlas
        local uisprite
        if atlas then
            uisprite = CCLabelBMFont:create(v.txt,atlas.fnt) --CCLabelAtlas:create(v.txt,atlas.pic,atlas.w,atlas.h,atlas.startat)
            if align then
                if align==kCCTextAlignmentLeft then --左对齐
                    uisprite:setAnchorPoint(ccp(0,0.5))
                elseif align==kCCTextAlignmentRight then --右对齐
                    uisprite:setAnchorPoint(ccp(1,0.5))
                elseif align==kCCTextAlignmentCenter then --居中对齐
                    uisprite:setAnchorPoint(ccp(0.5,0.5))
                end
            end
        else
            uisprite= CreateLabel(v.txt,nil,size,ccc3(color.r,color.g,color.b),align) 
        end
        local pos = v.offset or {x=0,y=0}
        local hide = v.hide --是否隐藏
        local btn = v.btn
        local dimension = v.dimension
        uisprite:setPosition(midWidth+pos.x,midHeigth+pos.y)
        if hide and hide==1 then
            uisprite:setVisible(false)
        end
        local zorder = v.zorder
        if zorder then
            layer:reorderChild(uisprite,zorder)
        end
        if btn then
            local button = createMenuItem(RESPATH..btn.n, RESPATH..btn.p,midWidth+pos.x,midHeigth+pos.y)
            layer:addChild(button)
            layer:reorderChild(uisprite)
            uisprite.btn = button
        end

        if dimension and (not atlas)  then
            uisprite:setDimensions(CCSize(dimension.w,dimension.h))
            if dimension.ap then
                uisprite:setAnchorPoint(ccp(dimension.ap.x,dimension.ap.y))
            end
        end
        table.insert(listtxt,uisprite)
        if btn then
            local n = btn.n
            local p = btn.p
            local d = btn.d
            local tmp_pic = CreateCCSprite(n) --createMenuItem(n,p,midWidth+pos.x,midHeigth+pos.y)
            tmp_pic:setPosition(midWidth+pos.x,midHeigth+pos.y)
            layer:addChild(tmp_pic)
            uisprite.btn = tmp_pic
        end
        layer:addChild(uisprite)    
            
    end
    
    local function btnFunc() cclog("dfadsfa")
        local f = io.open(string.format("%s.lua",LAYER_NAME),"w")
        f:write(string.format("function %sPanelData()\n",LAYER_NAME))
        f:write("\tlocal spriteList={\n")
        for k,v in ipairs(listSprite) do
            local posx,posy = v:getPosition()
            local offsetx = math.floor(posx - midWidth)
            local offsety = math.floor(posy  - midHeigth)
            spriteList[k].offset.x = offsetx
            spriteList[k].offset.y = offsety
            f:write(string.format("\t\t%s,\n",tableToStringForUIEditor(spriteList[k])))

            f:flush()
        end
        f:write("\t}\n")
        f:flush()
        f:write("\tlocal txtList={\n")
        for k,v in ipairs(listtxt) do
            local posx,posy = v:getPosition()
            local offsetx = posx - midWidth
            local offsety = posy  - midHeigth
            local tmp = txtList[k]
            tmp.offset.x = math.floor(offsetx)
            tmp.offset.y = math.floor(offsety)
            f:write(string.format("\t\t%s,\n",tableToStringForUIEditor(tmp)))
            f:flush()
        end
        f:write("\t}\n")
        
        if scroll_info then --有滚动
            f:write("\tlocal scroll_info=")
            --f:write(Json.Encode(scroll_info))
--            for k,v in pairs(scroll_info) do
--                local t = type(v)
--                if t=='string' then
--                    f:write(k.."=\""..v.."\",")
--                else
--                    f:write(k.."="..v..",")
--                end
--            end
            f:write(string.format("%s\n",tableToStringForUIEditor(scroll_info)))
            f:write("\t\n")
            f:write("\treturn spriteList,txtList,scroll_info\n")
        else
            f:write("\treturn spriteList,txtList\n")
        end
        f:write("end")
        f:flush()
        f:close()
        Tips("保存成功")
    end
    layer:addChild(createMenuItem(RESPATH.."btn_2.png", RESPATH.."btn_1.png",winSize.width-100,700,btnFunc),1024)
    local save = CreateLabel("保存",nil,20,ccc3(255,0,0))
    save:setPosition(winSize.width-100,700)
    layer:addChild(save,1024)

  

    
    local tips_txt = CreateLabel("坐标:",nil,nil,nil,0)
   
    tips_txt:setPosition(50,240)
    layer:addChild(tips_txt)
    local chosenSprite
    local preChosenSprite -- 上一个选中的
    local function ontouch(eventType,x,y)
        if eventType == "began" then 
            for k,v in ipairs(listSprite) do
                local contentSize = v:getContentSize()
                local posx,posy = v:getPosition()
                local midw =  contentSize.width/2
                local midh = contentSize.height/2
                if math.abs(x-posx)<midw and math.abs(y-posy) <midh then
                    chosenSprite = v
                    touchBeginPoint = {x = x, y = y}
                    
                end
            end
            
            for k,v in ipairs(listtxt) do
                local contentSize = v:getContentSize()
                local posx,posy = v:getPosition()
                local midw =  contentSize.width/2
                local midh = contentSize.height/2
                if math.abs(x-posx)<midw and math.abs(y-posy) <midh then
                    chosenSprite = v
                    touchBeginPoint = {x = x, y = y}
                    
                    return true
                end
            end
            if chosenSprite then
                local tmp_x,tmp_y = chosenSprite:getPosition()
                tips_txt:setString(string.format("坐标x:%d,y:%d",tmp_x,tmp_y ))

                chosenSprite:setColor(ccc3(255,0,0))
            end

            --标注是哪个精灵选中
            if preChosenSprite then
                if preChosenSprite ~= chosenSprite then
                    preChosenSprite:setColor(ccc3(255,255,255))
                    preChosenSprite = chosenSprite
                end
            else
                preChosenSprite = chosenSprite
            end

            return true
        elseif eventType == "moved" then
            if touchBeginPoint then
                local cx, cy = chosenSprite:getPosition()
                chosenSprite:setPosition(cx + x - touchBeginPoint.x,
                                      cy + y - touchBeginPoint.y)                
                if chosenSprite.btn then
                    chosenSprite.btn:setPosition(cx + x - touchBeginPoint.x,
                                      cy + y - touchBeginPoint.y)
                end
                if chosenSprite.pg then
                    chosenSprite.pg:setPosition(cx + x - touchBeginPoint.x,
                                      cy + y - touchBeginPoint.y)
                end
                touchBeginPoint = {x = x, y = y}
                if chosenSprite then
                    local tmp_x,tmp_y = chosenSprite:getPosition()
                    tips_txt:setString(string.format("坐标x:%d,y:%d",tmp_x,tmp_y ))
                end


            end
        else
            touchBeginPoint = nil
        end
        return true
    end
        local function tomove(i)
        local offsetx=0
        local offsety = 0
        if i == 1 then --left
            offsetx=-1
        elseif i==2 then --right
            offsetx=1
        elseif i== 3 then --top
            offsety = 1
        elseif i == 4 then --buttom
            offsety = -1
        end
        
        --[[for k,v in ipairs(listSprite) do
            local contentSize = v:getContentSize()
            local posx,posy = v:getPosition()
            v:setPosition(posx+offsetx,posy+offsety)
        end

        for k,v in ipairs(listtxt) do
            local contentSize = v:getContentSize()
            local posx,posy = v:getPosition()
            v:setPosition(posx+offsetx,posy+offsety)
        end
        --]]
        if chosenSprite then
             local x,y = chosenSprite:getPosition()
             local tox = x+offsetx
             local toy = y+offsety
             chosenSprite:setPosition(tox,toy)                
            if chosenSprite.btn then
                chosenSprite.btn:setPosition(tox,toy)
            end
            if chosenSprite.pg then
                chosenSprite.pg:setPosition(tox,toy)
            end
            tips_txt:setString(string.format("坐标x:%d,y:%d",tox,toy ))
        end
    end
    local d = {
        '←','→','↑','↓'
    }
    
    local button_pos = {}
    button_pos[1] = {50,700}
    button_pos[2] = {170,700}
    button_pos[3] = {110,750}
    button_pos[4] = {110,650}
    
    local i = 1
    for k,v in ipairs(d) do 
        layer:addChild(createMenuItem(RESPATH.."btn_2.png", RESPATH.."btn_1.png",button_pos[i][1],button_pos[i][2],function() tomove(k) end),1024)
        local direct = CreateLabel(v,nil,20,ccc3(255,0,0))
        direct:setPosition(button_pos[i][1],button_pos[i][2])
        layer:addChild(direct,1024)
        i = i + 1
    end
    
    layer:registerScriptTouchHandler(ontouch)
    layer:setTouchEnabled(true)
    sceneGame:addChild(layer)
    RunWithScene(sceneGame)
end


function TestUIEditor()
    local sceneGame = CCScene:create()
    local panelName = LAYER_NAME.."PanelData" cclog("panelName:"..panelName)
    local spriteList,txtList = loadstring("return "..panelName.."()")()
    local layer = CCLayer:create()
    for k,v in ipairs(spriteList) do
        local uisprite = CreateCCSprite(v.pic)
        local pos = v.offset or {x=0,y=0}
        local scale= v.scale
        local hide = v.hide
        uisprite:setPosition(midWidth+pos.x,midHeigth+pos.y)
        if scale then --缩放
            if scale.x then
                uisprite:setScaleX(scale.x)
            end
            if scale.y then
                uisprite:setScaleY(scale.y)
            end
        end
        if hide==1 then
            uisprite:setVisible(false)
        end
        layer:addChild(uisprite)
    end
    local color =ccc3(255,255,255)
    for k,v in ipairs(txtList) do
        local color = v.color or Color_White
        local align = v.align
        local size = v.size
        local uisprite = CreateLabel(v.txt,nil,size,ccc3(color.r,color.g,color.b),align) 
        local pos = v.offset or {x=0,y=0}
        local hide = v.hide --是否隐藏
        uisprite:setPosition(midWidth+pos.x,midHeigth+pos.y)
        if hide==1 then
            uisprite:setVisible(false)
        end
        layer:addChild(uisprite)
    end
    sceneGame:addChild(layer)
    RunWithScene(sceneGame)
end

function __G__TRACKBACK__(msg)
    print("\n\n\n----------------------------------------")
    print("LUA ERROR: " .. tostring(msg) .. "\n")
    print(debug.traceback())
    print("----------------------------------------\n\n\n")
end

xpcall(UIEditor,__G__TRACKBACK__)