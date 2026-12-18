--出征地图
require("TimerTickLable")
CampaignMap = {}

local cache
local MAP_W = 450
local MAP_H = 556

local MAP_W_OFFSET = 15
local MAP_H_OFFSET = 92

local RES_CONFIG_NORMAL = {
    topFlag = "flag/qizhih_00000.png",
    topFrameFlag = "flag/qizhih_%05d.png",
    openFlag = "flag_blue.png",
    closeFlag = "flag_gray.png",
    nameBg = "name_bg_normal.png",
    killAll="9.UICampaign/kill_all.png",
}

local RES_CONFIG_ELITE = {
    topFlag = "flag_elite/qizhikl_00000.png",
    topFrameFlag = "flag_elite/qizhikl_%05d.png",
    openFlag = "flag_blue_elite.png",
    closeFlag = "flag_gray_elite.png",
    nameBg = "name_bg_elite.png",
    finishFlag="flag_blue_elite.png",
    killAll="9.UICampaign/kill_all.png",
}

function CampaignMap:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    
    
    self.scroll_view = nil
    self.isEliteMap = false
    self.boss_sprite = nil
    self.boss_list = {}
	self.babel_btn = nil
    self.mapBg = nil
    self.resConfig = nil
    self.flagList = {}
    self.up_page = nil
    self.down_page = nil
    self.MAP_TOTLE_COUNT = 1
    self.MAP_COUNT = 1
    self.currentMapId = 1
    self.rootLayer = nil
    self.onMoveNextInLastMapClickCallback = nil
    self.onBossClickCallback = nil
	self.onBabelClickCallback = nil
    self.onsmelthingFurnaceIconClick = nil
    self.progressBar = nil
    self.progressBarFrame = nil
    self.progressBarList = {}
    self.progressBarFrameList = {}
    self.boss_remain_time_lable_list = {}
    self.bossCdTimerTickLableList = {}
    return o
end

--出征普通副本地图
function CampaignMap:createNormalMap(mapList,currentMapId,itemClickCallback)
    self.isEliteMap = false
    return self:createMap(mapList,currentMapId,itemClickCallback,RES_CONFIG_NORMAL)
end

--出征精英副本地图
function CampaignMap:createEliteMap(mapList,currentMapId,itemClickCallback)
    self.isEliteMap = true
    local map = self:createMap(mapList,currentMapId,itemClickCallback,RES_CONFIG_ELITE)
    return map
end

--创建地图
function CampaignMap:createMap(mapList,currentMapId,itemClickCallback,resConfig)
    local mapPanel = {}
    if not mapList then return end
    self.MAP_TOTLE_COUNT = 5
    self.MAP_COUNT = #mapList
    self.resConfig = resConfig
    self.currentMapId = currentMapId
        
    cache = CCSpriteFrameCache:sharedSpriteFrameCache()
    cache:addSpriteFramesWithFile("map/map.plist", "map/map.png")
    
    --cur.png
    --层
    local rootLayer = CCLayer:create()
    self.rootLayer = rootLayer
    rootLayer:setAnchorPoint(ccp(0,0))
    
    --顶层方框
    local frame = CreateCCSprite("map/map_frame.png")
    frame:setAnchorPoint(ccp(0,0))
    rootLayer:addChild(frame,100)
    frame:setPosition(3,86) 
    
    --半透明蒙层
    local transLayer = CCLayerColor:create(ccc4(0, 0, 0, 128))
    rootLayer:addChild(transLayer,128)
    transLayer:setContentSize(CCSizeMake(MAP_W,MAP_H))
    transLayer:setAnchorPoint(ccp(0,0))
    transLayer:setPosition(MAP_W_OFFSET,MAP_H_OFFSET)

    
    --scroll_view
    local scroll_view = CCScrollView:create()
    self.scroll_view = scroll_view
    scroll_view:setAnchorPoint(ccp(0,0))
    scroll_view:setViewSize(CCSizeMake(MAP_W,MAP_H))  
    scroll_view:setDirection(1) -- 方向
    scroll_view:setTouchEnabled(false)  
    
    rootLayer:addChild(scroll_view)
    scroll_view:setPosition(MAP_W_OFFSET,MAP_H_OFFSET) 
    
    --被裁剪的层用于承载内容区域
    local containerLayer = CCLayer:create()
    containerLayer:setAnchorPoint(ccp(0,0))
    
    containerLayer:setContentSize(CCSizeMake(MAP_W,MAP_H*2))
    scroll_view:setContainer(containerLayer)
    

    --背景
    local mapBg = CreateBlankCCSprite()
    self.mapBg = mapBg
    mapBg:setAnchorPoint(ccp(0,0))
    containerLayer:addChild(mapBg)
    mapBg:setPosition(0,0)
    
    
    --添加鸟 云 之类的小动画元件
    self:addAnimObject()
    
    --创建地图上的旗帜区块
    for i=1,#mapList do
        self:createFlag(mapList[i],i)
    end

    --精英副本显示boss
    if self.isEliteMap then  self:createBoss(onBossClickCallback) end

	if self.isEliteMap then
		local user_level = DataManager.getUserLevel()
		if user_level >= Config.open_babel_level then
			self:showBabelButton(self.onBabelClickCallback)
		else
			if self.babel_btn then
				self.babel_btn = self:removeBabelFromMap()
			end
		end
	end
	
    --更新向上向下箭头
	self:updataArrow()
	
    function isSpriteClicked(sprite,x,y)
        local contentSize = sprite:getContentSize()
    	local pos_x,pos_y = sprite:getPosition()
    	local mid_w = contentSize.width/2
    	local mid_h = contentSize.height/2
        local mid_x = pos_x
        local mid_y = pos_y
    	if math.abs(x-mid_x) <mid_w and math.abs(y-mid_y)<mid_h then
    		return true
    	end
    	return false
    end
    
    --根据坐标判断是否点击到某个关卡入口
    local function checkClickFlag(x,y)
        for i=1,#self.flagList do
            if isSpriteClicked(self.flagList[i],x,y) then
                return self.flagList[i]
            end
        end
    end

    local function checkClickSmeltingFurnace(x,y)
        if self.smelthingFurnaceIcon then
            if isSpriteClicked(self.smelthingFurnaceIcon,x,y) then
                return self.smelthingFurnaceIcon
            end
        end
    end
	
	local function checkBossClickFlag(x,y)
		if self.boss_list then
            for i,v in ipairs(self.boss_list) do
               if isSpriteClicked(v,x,y) then
                return v
               end
            end
		end
	end
	
	local function checkBabelClick(x,y)
		if self.babel_btn then
			if isSpriteClicked(self.babel_btn,x,y) then
                return self.babel_btn
            end
		end
	end
	
    local function moveMapTo(mapId)
        self.currentMapId = mapId
        scroll_view:setContentOffset(ccp(0,MAP_H * (self.currentMapId-1)*-1))
    end
	
	
    
    local function moveNext()
        cclog("moveNext self.currentMapId="..self.currentMapId)
        if self.currentMapId >= self.MAP_COUNT then
            if self.onMoveNextInLastMapClickCallback then self.onMoveNextInLastMapClickCallback() end
            cclog("is last")
        else
            local actionDown = CCMoveBy:create(0.5, ccp(0,-MAP_H))
            containerLayer:runAction(actionDown)
        
            self.currentMapId = self.currentMapId + 1
        end
		self.currentMapId = self.currentMapId
		self:updataArrow()
    end
    
    local function movePer()
        cclog("movePer self.currentMapId="..self.currentMapId)
        if self.currentMapId <=1 then
            cclog("is frist")
        else
            local actionUp = CCMoveBy:create(0.5, ccp(0,MAP_H))
            containerLayer:runAction(actionUp)
            
            self.currentMapId = self.currentMapId - 1
        end
		self.currentMapId = self.currentMapId
		self:updataArrow()
    end
    
	local touch_pos
    local function ontouch(e,x,y)
		if y < 90 or y > 90 + MAP_H then return true end
        local cpoint = mapBg:convertToNodeSpace(ccp(x,y))
        if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(touch_pos.x -x ) >10 or math.abs(touch_pos.y - y ) >40 then
                    if touch_pos.y > y then
                        moveNext()
                    else
                        movePer()
                    end
                    touch_pos = nil
                end
            end
        else 
            if touch_pos then
				
    		    local flag = checkClickFlag(cpoint.x,cpoint.y)
                if flag then
                    local scene = flag.scene
                    if not scene.isClose then
                        if itemClickCallback then 
                            itemClickCallback(scene.sceneId)
                        end
                    else
                        Tips("未解锁")
                    end
                else
                    for i,v in ipairs(self.boss_list) do
                        local boss_sprite = checkBossClickFlag(cpoint.x,cpoint.y)
                        if boss_sprite then --点击Boss
                            boss_sprite.onclick()
                            break
                        end  
                    end
                    local babel_sprite = checkBabelClick(cpoint.x,cpoint.y)
                    if babel_sprite then --点击Boss
                        babel_sprite.onclick()
                    end
                    local smeltingFurnace = checkClickSmeltingFurnace(cpoint.x,cpoint.y)
                    if smeltingFurnace then
                        smeltingFurnace.onclick()
                    end
				end
                touch_pos = nil
             end
		end
        return true
    end
    
    rootLayer:registerScriptTouchHandler(ontouch)
    rootLayer:setTouchEnabled(true)
    
    moveMapTo(self.currentMapId)
    transLayer:setVisible(false)
    
    
    --以下为对外暴露的接口
    
    --当地图切换作为背景
    function mapPanel.onTurnBackground()
        rootLayer:setTouchEnabled(false)
        transLayer:setVisible(true)
    end
    
    --当地图切换作为前景
    function mapPanel.onTurnForwardground()
        rootLayer:setTouchEnabled(true)
        transLayer:setVisible(false)
    end
    
    --当地图上的怪物部队被攻打次数被重置
    function mapPanel.onResetForceAttackTimes(mapId)
        for i=1,#self.flagList do
            local flag = self.flagList[i]
            if flag.killAllSprite then
                flag.killAllSprite:removeFromParentAndCleanup(true)
                flag.killAllSprite = nil
            end
        end
    end
    
	--当地图ID
    function mapPanel.getCurrentMapId()
		return self.currentMapId
    end
	
    mapPanel.layer = rootLayer    
    return mapPanel
end



--创建地图上的旗帜区块
function CampaignMap:createFlag(map,idx)
    local mapBg = self.mapBg
    local resConfig = self.resConfig
    --背景
    local bg = CreateCCSprite(ResourcesManager.getMapBgName(map.id))

    bg:setAnchorPoint(ccp(0,0))
    mapBg:addChild(bg)
    bg:setPosition(0,(idx-1)*MAP_H)
    
    --向map中添加旗帜
    local sl = map.sceneList
    local pl = map.posList
    for i=1,#sl do
        local s = sl[i]
        local p = pl[i]
                    
        local flag 
        local animation
        
        if s.isTop then
            flag = CCSprite:createWithSpriteFrameName(resConfig.topFlag)
            local animFrames = CCArray:createWithCapacity(3)
            for j = 0,10 do 
                local framePath = string.format(resConfig.topFrameFlag, j)
                local frame = cache:spriteFrameByName(framePath)
                animFrames:addObject(frame)
            end
            animation = CCAnimation:createWithSpriteFrames(animFrames, 0.1)
        elseif s.isOpen then
            flag = CCSprite:createWithSpriteFrameName(resConfig.openFlag)
        else
            flag = CCSprite:createWithSpriteFrameName(resConfig.closeFlag)
        end

        --判断是不是剧情副本，如果是剧情副本判断是不是突击完成，如果是则显示突击完成标识
        local isNeed = DataManager.isFinishLastEliteForce(s.senceId)
        
        mapBg:addChild(flag)
        flag:setAnchorPoint(ccp(0.5,0.5))
        flag:setPosition(p.x,p.y+(idx-1)*MAP_H)
        if animation then
            flag:runAction( CCRepeatForever:create( CCAnimate:create(animation) ) )
        end
        
        local nameSpriteBg = CCSprite:createWithSpriteFrameName(resConfig.nameBg)
        mapBg:addChild(nameSpriteBg)
        nameSpriteBg:setAnchorPoint(ccp(0.5,0.5))
        nameSpriteBg:setPosition(p.x-35,p.y-5+(idx-1)*MAP_H)

        local nameSprite = CCSprite:createWithSpriteFrameName(ResourcesManager.getSceneNameImgPath(s.sceneId))
        mapBg:addChild(nameSprite)
        nameSprite:setAnchorPoint(ccp(0.5,0.5))
        nameSprite:setPosition(p.x-39,p.y-8+(idx-1)*MAP_H)
        
        --全部怪物部队已被打掉的标记
        if s.is_kill_all_forces_in_secen then
            local killAllSprite = CreateCCSprite(resConfig.killAll)
            mapBg:addChild(killAllSprite)
            killAllSprite:setAnchorPoint(ccp(0.5,0.5))
            killAllSprite:setPosition(p.x+5,p.y+(idx-1)*MAP_H-15)
            flag.killAllSprite = killAllSprite
        end
        
        flag.scene = s

        table.insert(self.flagList,flag)
    end
end

--在最后一张地图上，尝试显示更多地图时的回调
function CampaignMap:setOnMoveNextInLastMapClickCallback(onMoveNextInLastMapClickCallback)
    self.onMoveNextInLastMapClickCallback = onMoveNextInLastMapClickCallback
end
    
function CampaignMap:showBabelButton()
	local mapBg = self.mapBg
	local towerX,towerY
	show_mapId = 2
	towerX = 400
	towerY = 400 +(show_mapId-1)*MAP_H
	local babel_btn = CreateCCSprite("9.UICampaign/babel_img.png")
	babel_btn:setAnchorPoint(ccp(0,0))
	babel_btn:setPosition(towerX,towerY)
	function babel_btn.onclick() 
        if self.onBabelClickCallback then self.onBabelClickCallback() end
    end
	self.babel_btn = babel_btn
	local function showTowerAction(isShowAppare)
		if isShowAppare then
			local tower_appare,tower_appare_action = ActionHelper.createFrameAnim("tower_appare")
			tower_appare:runAction(tower_appare_action)
			tower_appare:setPosition(towerX,towerY)
			tower_appare_img = tower_appare
			babel_btn.tower_appare_img = tower_appare_img
			mapBg:addChild(babel_btn.tower_appare_img)
			PerformWithDelay(babel_btn,1.3, function() local tower_action,tower_action_action = ActionHelper.createFrameAnim("tower_action")
			tower_action:runAction(tower_action_action)
			tower_action:setPosition(towerX,towerY)
			tower_normal_img = tower_action
			babel_btn.tower_normal_img = tower_normal_img
			mapBg:addChild(babel_btn.tower_normal_img) end)
		else
			PerformWithDelay(babel_btn,0, function() 
			local tower_action,tower_action_action = ActionHelper.createFrameAnim("tower_action")
			tower_action:runAction(tower_action_action)
			tower_action:setPosition(towerX,towerY)
			tower_normal_img = tower_action
			babel_btn.tower_normal_img = tower_normal_img
			mapBg:addChild(babel_btn.tower_normal_img) end)
		end
	end
	tower_name_img = CreateCCSprite("9.UICampaign/babel_name_img.png")
	tower_name_bg = CreateCCSprite("9.UICampaign/babel_name_bg.png")
	tower_name_img:setPosition(towerX-50,towerY)
	tower_name_bg:setPosition(towerX-50,towerY)
	babel_btn.tower_name_bg = tower_name_bg
	babel_btn.tower_name_img = tower_name_img
	mapBg:addChild(babel_btn)
	mapBg:addChild(babel_btn.tower_name_bg)
	mapBg:addChild(babel_btn.tower_name_img)
	
	local isShowedTowerAppareAction = ConfigManager.getLocalValueByKey(ConfigManager.KEY_TOWER_ACTION) == 1
	if not isShowedTowerAppareAction then
		ConfigManager.saveLocal(ConfigManager.KEY_TOWER_ACTION,1)
		showTowerAction(true)
	else
		showTowerAction(false)
	end
	return babel_btn
end


function CampaignMap:removeBabelFromMap(layer,babel_btn)
	if self.babel_btn then
		layer:removeChild(babel_btn.tower_appare_img,true)
		babel_btn.tower_appare_img = nil
		layer:removeChild(babel_btn.tower_normal_img,true)
		babel_btn.tower_normal_img = nil
		layer:removeChild(babel_btn.tower_name_img,true)
		babel_btn.tower_name_img = nil
		layer:removeChild(babel_btn.tower_name_bg,true)
		babel_btn.tower_name_bg = nil
		layer:removeChild(babel_btn,true)
		self.babel_btn = nil
	end
end
	
--boss被点击时的回调
function CampaignMap:setOnBossClickCallback(onBossClickCallback)
    self.onBossClickCallback = onBossClickCallback
end

--转生塔被点击时的回调
function CampaignMap:setOnBabelClickCallback(onBabelClickCallback)
    self.onBabelClickCallback = onBabelClickCallback
end

--清除boss
function CampaignMap:removeBoss()
    while #self.boss_list > 0 do
        local boss_sprite =  self.boss_list[1]
        if boss_sprite then
            boss_sprite:setVisible(false)
            table.remove(self.boss_list,1)
            boss_sprite = nil
        end
        local progressBar = self.progressBarList[1]
        if progressBar then
            progressBar:setVisible(false)
            table.remove(self.progressBarList,1)
            progressBar = nil
        end
        local progressBarFrame = self.progressBarFrameList[1]
        if progressBarFrame then
            progressBarFrame:setVisible(false)
           table.remove(self.progressBarFrameList,1)
           progressBarFrame = nil
        end
        local boss_remain_time_lable = self.boss_remain_time_lable_list[1]
         if boss_remain_time_lable then
            boss_remain_time_lable:setVisible(false)
            table.remove(self.boss_remain_time_lable_list,1)
            boss_remain_time_lable = nil
        end 
    end
end

--更新boss信息
function CampaignMap:updateBoss()
    self:endTick()
    self:removeBoss()
    self:createBoss()
    self:startTick()
end

--set炼炉器的回调函数
function CampaignMap:setOnsmelthingFurnaceIconClick(call)
    self.onsmelthingFurnaceIconClick = call
end


--添加炼炉器
function CampaignMap:createSmeltingFurnace()
    local show_mapId = 7
    local mapBg = self.mapBg
    local x = 350  y = 390
    local smelthingFurnaceIcon = CreateCCSprite("SmeltingFurnace/smeltingFurnace_icon.png")
    smelthingFurnaceIcon:setPosition(ccp(x,y+(show_mapId-1)*MAP_H))
    mapBg:addChild(smelthingFurnaceIcon)
    local action = ActionHelper.createMoveActionForever(0,10,1)
    smelthingFurnaceIcon:runAction(action)
    function smelthingFurnaceIcon.onclick() 
        if self.onsmelthingFurnaceIconClick then 
            self.onsmelthingFurnaceIconClick() 
        end
    end
    self.smelthingFurnaceIcon = smelthingFurnaceIcon
end

--添加Boss
function CampaignMap:createBoss()
    local mapBg = self.mapBg
    local bossData = DataManager.getBossListData()
    if not bossData then return end
    for i,v in ipairs(bossData) do
        local show_mapId = v.mapId
        local haveBoss = v.existing
        local times = v.times
        local cd = v.cd
        local function getBossPosition(mapId)
            local pointList = {
                {x=70,y=380},
                {x=380,y=140},
                {x=60,y=400},
                {x=170,y=270},
                {x=60,y=450},
                {x=60,y=450},
                {x=60,y=350},
            }
            if mapId > #pointList then
                return {x=60,y=450}
            else
                return pointList[mapId]
            end
        end

        if haveBoss then
            --boss形象
            local postion = getBossPosition(show_mapId)
            local boss_sprite,boss_sprite_action=ActionHelper.createFrameAnim("boss_icon")
            
            self.boss_list = table.insert(self.boss_list,boss_sprite) 
            --boss_sprite:setScale(0.7)
            mapBg:addChild(boss_sprite)
            boss_sprite:setPosition(postion.x,postion.y+(show_mapId-1)*MAP_H)
            local bossAction = ActionHelper.createMoveActionForever(0,10)
            boss_sprite:runAction(boss_sprite_action)
            boss_sprite:setAnchorPoint(ccp(0.5,0.5))
            
            function boss_sprite.onclick() 
                if self.onBossClickCallback then 
                    self.onBossClickCallback() 
                end
            end
            --进度条
            local progressBar = nil
            if times ~=nil and times > 0 then
                progressBar = CreateCCSprite("boss/"..times..".png")
                table.insert(self.progressBarList , progressBar)
                progressBar:setScale(0.75)
                progressBar:setPosition(postion.x,postion.y-50+(show_mapId-1)*MAP_H)
                mapBg:addChild(progressBar)
            end
            local progressBarFrame = CreateCCSprite("boss/times_frame.png")
            table.insert(self.progressBarFrameList , progressBarFrame)
            progressBarFrame:setScale(0.75)
            progressBarFrame:setPosition(postion.x,postion.y-50+(show_mapId-1)*MAP_H)
            mapBg:addChild(progressBarFrame)
            
            --boss冷却倒计时
            local remainTime = cd - DataManager.getServerSystemTimeNow()
            if cd > 0 and remainTime>0 then
                local remainTimeStr = Utils.remainTimeToStringHHMMSS(remainTime)
                local boss_remain_time_lable = CreateLabel(remainTime,nil,15,ccc3(183,0,0))

                boss_remain_time_lable:setString(Utils.remainTimeToStringHHMMSS(remainTime))
                boss_remain_time_lable:setPosition(postion.x,postion.y-70+(show_mapId-1)*MAP_H)
                mapBg:addChild(boss_remain_time_lable)
                table.insert(self.boss_remain_time_lable_list,boss_remain_time_lable)

                local bossCdTimerTickLable = TimerTickLable:New()
                bossCdTimerTickLable:create(boss_remain_time_lable,cd,1,"MM:SS")
                bossCdTimerTickLable:setOnEndCallback(function()
                    --boss解除冷却
                    cclog("boss out cd")
                    if boss_remain_time_lable then
                        boss_remain_time_lable:setString(" ")
                    end
                end)
                table.insert(self.bossCdTimerTickLableList,bossCdTimerTickLable)
                bossCdTimerTickLable:startTick()
                --倒计时，统一由CampaignMap:startTick()启动
            end
        end
    end
end

--添加随机动态元素
function CampaignMap:addAnimObject()
--        local bird = CCSprite:createWithSpriteFrameName("bird.png")
--        scroll_view:addChild(bird)
--        bird:setPosition(math.random(MAP_W),math.random(MAP_H))
--        local birdActArr = CCArray:create()
--        bird:runAction(CCRepeatForever:create(CCSequence:create(birdActArr)))
    for i=1,5 do
        local cloud = CCSprite:createWithSpriteFrameName("cloud_"..(i%3+1)..".png")
        cloud:setAnchorPoint(ccp(0,0))
        self.scroll_view:addChild(cloud)
        local arr = CCArray:create()     

        function callback_resetCould()
            cloud:removeFromParentAndCleanup(true)
            cloud = CCSprite:createWithSpriteFrameName("cloud_"..(i%3+1)..".png")
            cloud:setAnchorPoint(ccp(0,0))
            local x = MAP_W + MAP_W_OFFSET + 100
            local y = math.random(MAP_H)+MAP_H_OFFSET
            cloud:setPosition(x,y)
            local arr = CCArray:create()
            arr:addObject(CCMoveTo:create(math.random(30)+30,ccp(MAP_W_OFFSET - 100,y)))
            arr:addObject(CCCallFuncN:create(callback_resetCould))
            local act = CCSequence:create(arr)
            cloud:runAction(act)
            self.scroll_view:addChild(cloud)
        end
        
        local x = math.random(MAP_W) + MAP_W_OFFSET + 100
        local y = math.random(MAP_H) + MAP_H_OFFSET
        cloud:setPosition(x,y)
        arr:addObject(CCMoveTo:create(math.random(30)+30,ccp(MAP_W_OFFSET - 100,y)))
        arr:addObject(CCCallFuncN:create(callback_resetCould))
        local act = CCSequence:create(arr)
        cloud:runAction(act)
    end
end


--更新向中向下箭头
function CampaignMap:updataArrow()
    local up_page = self.up_page
    local down_page = self.down_page
    local rootLayer = self.rootLayer
    
	local moveDownAction = ActionHelper.createMoveActionForever(0,-5)
	local moveUpAction = ActionHelper.createMoveActionForever(0,5)
	local order_num = self.MAP_COUNT - self.currentMapId	
	
	if self.MAP_COUNT <= self.MAP_TOTLE_COUNT then 
			if self.currentMapId == 1 then
				if self.currentMapId ~= self.MAP_COUNT then
					if up_page == nil then
						up_page = CCSprite:createWithSpriteFrameName("change_page.png")
						up_page:setAnchorPoint(ccp(0,0))
						up_page:setRotation(180)
						up_page:setPosition(250,600)
						rootLayer:addChild(up_page,100)
						up_page:runAction(moveDownAction)
					end
					rootLayer:removeChild(down_page,true)
					down_page = nil
				end
			elseif self.currentMapId == self.MAP_COUNT then
				if down_page == nil then
					down_page = CCSprite:createWithSpriteFrameName("change_page.png")
					down_page:setAnchorPoint(ccp(0,0))
					down_page:setPosition(210,100)
					rootLayer:addChild(down_page,100)
					down_page:runAction(moveUpAction)
				end	
				rootLayer:removeChild(up_page,true)
				up_page = nil
			else
				if up_page == nil then
					up_page = CCSprite:createWithSpriteFrameName("change_page.png")
					up_page:setAnchorPoint(ccp(0,0))
					up_page:setRotation(180)
					up_page:setPosition(250,600)
					rootLayer:addChild(up_page,100)
					up_page:runAction(moveDownAction)
				end
				if down_page == nil then
					down_page = CCSprite:createWithSpriteFrameName("change_page.png")
					down_page:setAnchorPoint(ccp(0,0))
					down_page:setPosition(210,100)
					rootLayer:addChild(down_page,100)
					down_page:runAction(moveUpAction)
				end
			end
	end
    
    self.up_page = up_page
    self.down_page = down_page
end


--关闭倒计时
function CampaignMap:endTick()
    if self.bossCdTimerTickLableList then
         for i,v in ipairs(self.bossCdTimerTickLableList) do
            v:endTick()
            v:release()
        end 
    end
end

--开启倒计时
function CampaignMap:startTick()
    if self.bossCdTimerTickLableList then
        for i,v in ipairs(self.bossCdTimerTickLableList) do
           v:startTick()
        end 
    end
end

