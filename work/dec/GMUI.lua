-- 单机版 GM 悬浮窗：主城右侧 GM 悬浮球 + 点击展开控制面板
-- 不使用 CCMenu（避免与主城武将轮播的触摸优先级冲突），改为自定义高优先级触摸层 + 矩形命中检测。
GMUI = {}

local function P(cx, cy, k, dx, dy)
    return cx + (dx - 240) * k, cy + (dy - 400) * k
end

local function sendCmd(cmd, val)
    NetReqAct("Gm.cmd", {cmd = cmd, val = val or ""})
end

local function touchInside(x, y, bx, by, hw, hh)
    return x >= bx - hw and x <= bx + hw and y >= by - hh and y <= by + hh
end

function GMUI.attach(scene)
    print("GMUI attach called, scene=" .. tostring(scene))
    if GMUI.root then
        GMUI.root:removeFromParentAndCleanup(true)
        GMUI.root = nil
        GMUI.panel = nil
        GMUI.ballLayer = nil
    end
    local win = DirectorGetWinSize()
    local W, H = win.width, win.height
    local k = W / 480.0
    print("GMUI win size=" .. tostring(W) .. "x" .. tostring(H))

    local root = CCLayer:create()
    root:setPosition(ccp(0, 0))
    GMUI.root = root

    -- 悬浮球坐标（右侧中部）
    local bx, by = W - 46 * k, H * 0.54
    GMUI.ballX, GMUI.ballY, GMUI.ballK = bx, by, k

    local layer = CCLayer:create()
    layer:setContentSize(CCSize(W, H))
    layer:setPosition(ccp(0, 0))
    root:addChild(layer, 1)
    GMUI.ballLayer = layer

    local bg = CreateCCSprite("common/button_120_normal.png")
    bg:setScale(0.62 * k)
    bg:setPosition(ccp(bx, by))
    layer:addChild(bg, 1)

    local lbl = CreateLabel("GM", nil, 30, ccc3(255, 240, 90))
    lbl:setPosition(ccp(bx, by + 1))
    layer:addChild(lbl, 2)

    local captured = false
    local function onBallTouch(e, x, y)
        if e == "began" then
            if touchInside(x, y, bx, by, 44 * k, 30 * k) then
                captured = true
                return true
            end
            captured = false
            return false
        elseif e == "ended" then
            if captured then
                captured = false
                BtnSoundEffect()
                GMUI.show()
                return true
            end
            return false
        elseif e == "moved" then
            return captured
        elseif e == "cancelled" then
            captured = false
            return false
        end
        return false
    end
    layer:registerScriptTouchHandler(onBallTouch, false, -300, false)
    layer:setTouchEnabled(true)

    scene:addChild(root, 9990)
    print("GMUI ball added at " .. tostring(bx) .. "," .. tostring(by) .. " k=" .. tostring(k))
end

function GMUI.hide()
    if GMUI.panel then
        GMUI.panel:removeFromParentAndCleanup(true)
        GMUI.panel = nil
    end
    if GMUI.ballLayer then
        GMUI.ballLayer:setVisible(true)
        GMUI.ballLayer:setTouchEnabled(true)
    end
end

function GMUI.show()
    if GMUI.panel then return end
    if GMUI.ballLayer then
        GMUI.ballLayer:setVisible(false)
        GMUI.ballLayer:setTouchEnabled(false)
    end

    local win = DirectorGetWinSize()
    local W, H = win.width, win.height
    local cx, cy = W / 2, H / 2
    local k = W / 480.0

    local layer = CCLayer:create()
    layer:setContentSize(CCSize(W, H))
    layer:setPosition(ccp(0, 0))

    -- 遮罩
    local mask = CCLayerColor:create(ccc4(0, 0, 0, 170))
    mask:setContentSize(CCSize(W, H))
    layer:addChild(mask, 1)

    -- 面板背景
    local bg = CreateCCSprite("common/big_dialog_409_647.png")
    local bgX, bgY = P(cx, cy, k, 240, 400)
    bg:setPosition(ccp(bgX, bgY))
    bg:setScale(k)
    layer:addChild(bg, 2)

    -- 标题
    local title = CreateLabel("单机 GM 控制台", nil, math.floor(24 * k), ccc3(255, 225, 110))
    local tx, ty = P(cx, cy, k, 240, 682)
    title:setPosition(ccp(tx, ty))
    layer:addChild(title, 5)

    -- 关闭按钮（右上角红叉）
    local closeX, closeY = P(cx, cy, k, 432, 694)
    local closeSpr = CreateCCSprite("common/button_close_normal.png")
    closeSpr:setScale(0.72 * k)
    closeSpr:setPosition(ccp(closeX, closeY))
    layer:addChild(closeSpr, 8)

    local hits = {}
    local function addBtn(dx, dy, text, cb)
        local x, y = P(cx, cy, k, dx, dy)
        local spr = CreateCCSprite("common/button174_normal.png")
        spr:setPosition(ccp(x, y))
        spr:setScale(k)
        layer:addChild(spr, 4)
        local lbl = CreateLabel(text, nil, 22, ccc3(255, 255, 255))
        lbl:setPosition(ccp(x, y + 1))
        layer:addChild(lbl, 5)
        hits[#hits + 1] = {x = x, y = y, hw = 84 * k, hh = 36 * k, cb = cb}
    end

    local colL, colR = 142, 338
    local rowY = {640, 578, 516, 454, 392, 330, 268}

    addBtn(colL, rowY[1], "元宝 +10万", function() sendCmd("add_gold", "100000") end)
    addBtn(colR, rowY[1], "银币 +100万", function() sendCmd("add_copper", "1000000") end)

    addBtn(colL, rowY[2], "体力 +100", function() sendCmd("add_power", "100") end)
    addBtn(colR, rowY[2], "军令 +100", function() sendCmd("add_order", "100") end)

    addBtn(colL, rowY[3], "武将全满级", function() sendCmd("max_heroes") end)
    addBtn(colR, rowY[3], "补发25神将", function() sendCmd("grant_gods") end)

    addBtn(colL, rowY[4], "解锁全关卡", function() sendCmd("unlock_all_scene") end)
    addBtn(colR, rowY[4], "发一套红装", function() sendCmd("grant_equips") end)

    addBtn(colL, rowY[5], "发常用道具", function() sendCmd("grant_tools") end)
    addBtn(colR, rowY[5], "发全部材料", function() sendCmd("grant_materials") end)

    addBtn(colL, rowY[6], "重置任务", function() sendCmd("refresh_task") end)
    addBtn(colR, rowY[6], "刷新数据", function() sendCmd("push_user") end)

    addBtn(colL, rowY[7], "重置存档", function()
        GMUI.hide()
        DialogPanel.ShowMsg("确定重置存档为新号？当前进度会清空", 2, function(order)
            if order == 1 then
                sendCmd("reset_save")
            end
        end)
    end)

    local tip = CreateLabel("点按钮立即生效并自动刷新", nil, math.floor(16 * k), ccc3(230, 230, 230))
    local tipX, tipY = P(cx, cy, k, 240, 208)
    tip:setPosition(ccp(tipX, tipY))
    layer:addChild(tip, 5)

    local function onPanelTouch(e, x, y)
        if e ~= "began" then
            return true
        end
        if touchInside(x, y, closeX, closeY, 30 * k, 30 * k) then
            BtnSoundEffect()
            GMUI.hide()
            return true
        end
        for i = 1, #hits do
            local b = hits[i]
            if touchInside(x, y, b.x, b.y, b.hw, b.hh) then
                BtnSoundEffect()
                b.cb()
                return true
            end
        end
        return true
    end
    layer:registerScriptTouchHandler(onPanelTouch, false, -600, true)
    layer:setTouchEnabled(true)

    GMUI.panel = layer
    local scene = Main_getCurSence() or CurrentRunningScene()
    scene:addChild(layer, 9999)
end
