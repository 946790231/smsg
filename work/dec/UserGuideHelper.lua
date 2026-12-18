--新手引导控件构造
--looming

require("GuideNpcWords")

UserGuideHelper = {}


--新手引导npc
function UserGuideHelper.CreateGuideNpc(msgArr,callback,isShowNext)
    local p_name = "GuideNpcUI"
    local panel = Panel:New()
    local msgId = 1
    panel:InitPanel(p_name)
    
    --显示下一条npc对话信息
    local function nextMsg()
        panel.txt_msg:setString(msgArr[msgId%#msgArr+1])
        msgId = msgId + 1
    end
    
    panel.npc_bg_btn.item:registerScriptTapHandler(function() if callback then callback() else nextMsg() end end)
    
    panel.txt_msg:setAnchorPoint(ccp(0,1))
	panel.txt_msg:setDimensions(CCSize(240,150))
	-- panel.npc_bg_btn:setVisible(false)
	
    --npc名字
    local npcName = "小秘书"

    if msgArr.npcName ~= nil then
        npcName = msgArr.npcName
    end

    if npcName then npcName = npcName..":" end
    panel.txt_name:setString(npcName or "npc:")
    
    if isShowNext then
        local moveDown = CCMoveBy:create(0.16,ccp(0,-6))
        local moveUp = CCMoveBy:create(0.08,ccp(0,6))
        panel.next_cur:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(moveDown,moveUp)))
    else
        panel.next_cur:setVisible(false)
        panel.next_btn:setVisible(false)
    end
    
    --更换npc形象
    if msgArr.npcName ~= nil then
        local npcSprite = CreateCCSprite("npc/zhuge.png")
        panel.npc_img:setTexture(npcSprite:getTexture())
    end
    
    nextMsg()
    return panel
end


--创建在右部的新手引导npc
function UserGuideHelper.CreateGuideNpcRight(msgArr,callback,isShowNext)
    local p_name = "GuideNpcRightUI"
    local panel = Panel:New()
    local msgId = 1
    panel:InitPanel(p_name)
    
    --显示下一条npc对话信息
    local function nextMsg()
        panel.txt_msg:setString(msgArr[msgId%#msgArr+1])
        msgId = msgId + 1
    end
    
    panel.npc_bg_btn.item:registerScriptTapHandler(function() if callback then callback() else nextMsg() end end)
    
    panel.txt_msg:setAnchorPoint(ccp(0,1))
    --npc名字
    local npcName = "魔·吕布"

    if npcName then npcName = npcName..":" end
    panel.txt_name:setString(npcName or "npc:")
    panel.npc_bg:setOpacity(0.0)  --避免重叠导致背景透明度不符
    
    if isShowNext then
        local moveDown = CCMoveBy:create(0.16,ccp(0,-6))
        local moveUp = CCMoveBy:create(0.08,ccp(0,6))
        panel.next_cur:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(moveDown,moveUp)))
    else
        panel.next_cur:setVisible(false)
        panel.next_btn:setVisible(false)
    end
    
    --更换npc形象
--    local npcSprite = CreateCCSprite()
--    panel.layer:addChild(npcSprite)
--    npcSprite:setPosition(panel.npc_img:getPosition())
--    panel.npc_img:setVisible(false)

   
    
    nextMsg()
    return panel
end


--新手引导指示器
--local para{
--    x=204,
--    y=546,
--    px=238,
--    py=476,
--    frameName="frame55_55",
--    pointerDeraction="bottom",
--    callback=clickCallback
--}

function UserGuideHelper.CreatePointer(layer,para)
	local pointer = CreateCCSprite("userguide/pointer.png")
	layer:addChild(pointer,125)
	pointer:setPosition(para.px,para.py)
	return pointer
end

function UserGuideHelper.CreateClickHerePointer(layer,para)
    if para.frameName then
    local framePic = "userguide/"..para.frameName..".png"
    local frame = createMenuItem(framePic,framePic,para.x,para.y,para.callback)
    layer:addChild(frame)
    frame:setPosition(para.x,para.y)
    frame:setHandlerPriority(-130)
    end
    local pointerAnim
	local starAnim
    local pointer = CreateCCSprite("userguide/pointer.png")
--	local star = CreateCCSprite("userguide/star.png")
    
--    local delay1 = CCDelayTime:create(0.2)
--    local op_start = CCCallFunc:create(function() star:setOpacity(math.floor(40/100*255)) end)
--    local fadeIn = CCFadeIn:create(0.08)
--    local fadeOut = CCFadeOut:create(0.08)
--    local delay2 = CCDelayTime:create(0.05)
--    
--    local starAnimArr = CCArray:create()
--    starAnimArr:addObject(delay1)
--    starAnimArr:addObject(op_start)
--    starAnimArr:addObject(fadeIn)
--    starAnimArr:addObject(fadeOut)
--    starAnimArr:addObject(delay2)
--    starAnim = CCRepeatForever:create(CCSequence:create(starAnimArr))
    
    if para.pointerDeraction == "top" then
        -- pointer:setFlipY(true)
        pointer:setRotation(-90)
        local moveDown = CCMoveBy:create(0.25,ccp(-10,-10))
        local moveUp = CCMoveBy:create(0.16,ccp(10,10))
        pointerAnim = CCRepeatForever:create(CCSequence:createWithTwoActions(moveDown,moveUp))
        
--		star:setPosition(para.px-44,para.py-42)
    else
        local moveDown = CCMoveBy:create(0.25,ccp(10,-10))
        local moveUp = CCMoveBy:create(0.16,ccp(-10,10))
        pointerAnim = CCRepeatForever:create(CCSequence:createWithTwoActions(moveDown,moveUp))
        
--		star:setPosition(para.px-44,para.py+42)
    end
	
--    layer:addChild(star)
--	star:setOpacity(0)
--	star:runAction(starAnim)
	
	
    pointer:setPosition(para.px,para.py)
    pointer:setAnchorPoint(ccp(0.5,0.5))
    layer:addChild(pointer)
    pointer:runAction(pointerAnim)
	
	
end


--创建带方形孔的半透明层，x,y为孔左下角坐标，w,h为孔的宽高
function UserGuideHelper.CreateMask(x,y,w,h)
    local rootLayer = CCLayer:create()
    local ws = DirectorGetWinSize()
    local hh = ws.height
    local ww = ws.width
	
	-- local c9sprite=CCScale9Sprite:create("common/editbox_bg.png")
	-- rootLayer:addChild(c9sprite)
	-- c9sprite:setPosition(ccp(x,y))
    
    local layerInfo = {
        {x=0,y=0,w=x,h=y},
        {x=x,y=0,w=w,h=y},
        {x=x+w,y=0,w=ww-x-w,h=y},
        
        {x=0,y=y,w=x,h=h},
        
        {x=x+w,y=y,w=ww-x-w,h=h},
        
        {x=0,y=y+h,w=x,h=hh-h-y},
        {x=x,y=y+h,w=w,h=hh-h-y},
        {x=x+w,y=y+h,w=ww-x-w,h=hh-h-y},
    }
    
    for i=1,#layerInfo do
        local info = layerInfo[i]
    	local layer = CCLayerColor:create(ccc4(0,0,0,128))
    	layer:setContentSize(CCSize(info.w,info.h))
        layer:setPosition(info.x,info.y)
        layer:setAnchorPoint(ccp(0,0))
    	rootLayer:addChild(layer,120)
    end
    return rootLayer   
end

--手型指示移动
-- mx,my移动的距离
-- animCallback回调函数
-- movetime 移动时间
function UserGuideHelper.CreatePointerMoveAction(mx,my,animCallback,movetime)
    local movetime = movetime or 0.6
    local arr=CCArray:create()
    arr:addObject(CCMoveBy:create(movetime,ccp(mx,my)))
    arr:addObject(CCCallFunc:create(animCallback))
    return CCSequence:create(arr)
end 
