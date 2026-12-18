--[[
    Marquee.lua 
    跑马灯
    aloha aloha.wuhui@gmail.com

    Created by aloha on 6/6/13.

--]]
local winSize = DirectorGetWinSize()
Marquee={
    status=nil,
    data = {},--{{{txt="sdfasdfasd"}},{{txt="sdfasdfasd"},{txt="dfsdfasdf",cor={r=255,g=192,b=0}}}},
    visible = false
}

function Marquee.pushData(msg)
    local msg = msg or ""
    --local t = Json.Decode(msg)
    table.insert(Marquee.data,msg)
end


function Marquee.Run()
    if Marquee.status and Marquee.status == "occupated" then
        return
    end    
    local data = Marquee.data
    if #data >0 and Marquee.status ~= "occupated" then
        Marquee.status = "occupated"
        if not  Marquee.visible then
            Marquee.layer:setVisible(true)
            Marquee.visible = true
        end
        local txts = table.remove(data,1) 
        local txt_sprite =CreateBlankCCSprite()
        txt_sprite:setPosition(0,0)
        txt_sprite:setAnchorPoint(ccp(0.5,0.5))
        Marquee.layer:addChild(txt_sprite)
        local width = 0 --20*string.len(txt)
        local height = -1 
        for k,v in ipairs(txts) do
            local color = v.cor or {r=255,g=255,b=255}
            local tmp = CreateLabel(v.txt,nil,20,ccc3(color.r,color.g,color.b),0)
            if height == -1 then
                height = tmp:getContentSize().height
            end
            tmp:setPosition(width,Marquee.h/2)
            width = width + tmp:getContentSize().width
            txt_sprite:addChild(tmp)
        end
        
        local txt_spriteSize = txt_sprite:getContentSize()
        txt_sprite:setPosition(winSize.width,txt_spriteSize.height/2)
        
        local _time = (winSize.width + width)/120
        local action = CCMoveTo:create(_time,ccp(-width,txt_spriteSize.height/2))
        ActionCallback(txt_sprite,action,{
            time=_time,
            onComplete=function()                
                Marquee.status = "available"
                Marquee.layer:removeChild(txt_sprite,true)
            end
        })
        
    else   
        if Marquee.visible then
            Marquee.layer:setVisible(false)
            Marquee.visible = false
        end
    end
end

function Marquee.Init(x,y,w,h)
    Marquee.x = x or 0
    Marquee.y = y or winSize.height/2 + 270
    Marquee.w = w or winSize.width
    Marquee.h = h or 25
    local layer = CCLayerColor:create(ccc4(0,0,0,128))
    
    layer:setContentSize(CCSize(Marquee.w,Marquee.h))
    layer:setPosition(0,Marquee.y)
    Marquee.layer = layer
    Marquee.update_func = ScheduleScriptFunc(Marquee.Run,0.5,false)
    --ScheduleScriptFunc(VirtualServer.System_pushMsg,10,false) --测试用
    
    Marquee.visible = false
    layer:setVisible(false)
    return layer
end


function Marquee.Close()
    if Marquee.update_func then
        UnscheduleScriptEntry(Marquee.update_func)
    end
    Marquee.layer:removeFromParentAndCleanup(true)
    Marquee.layer = nil
end

