--[[
    MarqueeWar.lua 
    跑马灯
    aloha aloha.wuhui@gmail.com

    Created by aloha on 6/6/13.

--]]
local winSize = DirectorGetWinSize()
MarqueeWar={
    status=nil,
    data = {},--{{{txt="sdfasdfasd"}},{{txt="sdfasdfasd"},{txt="dfsdfasdf",cor={r=255,g=192,b=0}}}},
    visible = false
}

function MarqueeWar.pushData(msg)
    local msg = msg or ""
    --local t = Json.Decode(msg)
    table.insert(MarqueeWar.data,msg)
end


function MarqueeWar.Run()
    if MarqueeWar.status and MarqueeWar.status == "occupated" then
        return
    end    
    local data = MarqueeWar.data
    if #data >0 and MarqueeWar.status ~= "occupated" then
        MarqueeWar.status = "occupated"
        if not  MarqueeWar.visible then
            MarqueeWar.layer:setVisible(true)
            MarqueeWar.visible = true
        end
        local txts = table.remove(data,1) 
        local txt_sprite =CreateBlankCCSprite()
        txt_sprite:setPosition(0,0)
        txt_sprite:setAnchorPoint(ccp(0.5,0.5))
        MarqueeWar.layer:addChild(txt_sprite)
        local width = 0 --20*string.len(txt)
        local height = -1 
        for k,v in ipairs(txts) do
            local color = v.cor or {r=255,g=255,b=255}
            local tmp = CreateLabel(v.txt,nil,20,ccc3(color.r,color.g,color.b),0)
            if height == -1 then
                height = tmp:getContentSize().height
            end
            tmp:setPosition(width,MarqueeWar.h/2)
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
                MarqueeWar.status = "available"
                MarqueeWar.layer:removeChild(txt_sprite,true)
            end
        })
        
    else   
        if MarqueeWar.visible then
            MarqueeWar.layer:setVisible(false)
            MarqueeWar.visible = false
        end
    end
end

function MarqueeWar.Init(x,y,w,h)
    MarqueeWar.x = x or 0
    MarqueeWar.y = y or winSize.height/2 + 270
    MarqueeWar.w = w or winSize.width
    MarqueeWar.h = h or 25
    local layer = CCLayerColor:create(ccc4(0,0,0,128))
    
    layer:setContentSize(CCSize(MarqueeWar.w,MarqueeWar.h))
    layer:setPosition(0,MarqueeWar.y)
    MarqueeWar.layer = layer
    MarqueeWar.update_func = ScheduleScriptFunc(MarqueeWar.Run,0.5,false)
    --ScheduleScriptFunc(VirtualServer.System_pushMsg,10,false) --测试用
    
    MarqueeWar.visible = false
    layer:setVisible(false)
    return layer
end


function MarqueeWar.Close()
    if MarqueeWar.update_func then
        UnscheduleScriptEntry(MarqueeWar.update_func)
    end
    -- MarqueeWar.layer:removeFromParentAndCleanup(true)
    MarqueeWar.layer = nil
end

