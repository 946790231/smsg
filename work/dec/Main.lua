-- main逻辑文件
--
collectgarbage("setpause", 100)
collectgarbage("setstepmul", 5000)

require("Constant")
require("Config")
require("log")
require("ConfigManager")
require("Director")
require("UIPanel")
require("Utils")
require("LayerManager")
require("HomePanel")
require("Network")
require("Marquee")
require("DialogPanel")
require("EndGameDialogUIPanel")
require("PointerManager")
require("WaitingUIPanel")
require("IconUtil")
require("AnalyticsUmeng")
require("LayerHelper")
require("UserInfoUIPanel")
require("ActionHelper")
require("SoundEffect")
require("MainMenuUIPanel")
require("JumpFilter")
require("FpsChecker")
require("NotificationManager")
require("ConditionGuideManager")
require("CommonUserGuidePanel")
require("Lang")
require("MsgManager")
local scene
RESPATH = ""
--随机
math.randomseed(os.time())

local winSize  = DirectorGetWinSize()
local director	= CCDirector:sharedDirector()


function Main_getCurSence()
	return scene
end

--显示版本信息
function showVersion(scene)
--    if Config.debug then
--    	if not scene.versionLable then
--    		scene.versionLable = CreateLabel("V",nil,20,ccc3(255,255,255),1) 
--    		scene:addChild(scene.versionLable)
--    		scene.versionLable:setDimensions(CCSize(300,300))
--    	end
--    	scene.versionLable:setPosition(50,300)
--        local version = "V"..(ReadFileContent("version") or 1).."汉"
--    	scene.versionLable:setString(version)	
--    end
end

--显示通知
function Main_showLatestNews()
    require("LatestNewsUIPanel")
	local tmpNotice = LatestNewsUIPanel:New()
	local tmppanel = tmpNotice:Create()
	tmpNotice:Show()
	Main_getCurSence():addChild(tmppanel.layer,2)	
end



function GameStar()

    scene = CCScene:create()
	--背景
    local bg = CreateCCSprite("common/main_bg.png")
    bg:setPosition(winSize.width/2,winSize.height/2)
    scene:addChild(bg)
    
   
    --适配图片
    local framebgHeightR = CreateCCSprite("common/frameHeight.png")
    framebgHeightR:setPosition(winSize.width/2-240-100,winSize.height/2)
    scene:addChild(framebgHeightR)
    local framebgHeightL = CreateCCSprite("common/frameHeight.png")
    framebgHeightL:setPosition(winSize.width/2+240+100,winSize.height/2)
    scene:addChild(framebgHeightL)

    local framebgWidthT = CreateCCSprite("common/frameWidth.png")
    framebgWidthT:setPosition(winSize.width/2,winSize.height/2-400-100)
    scene:addChild(framebgWidthT)
    local framebgWidthB = CreateCCSprite("common/frameWidth.png")
    framebgWidthB:setPosition(winSize.width/2,winSize.height/2+400+100)
    scene:addChild(framebgWidthB)

    --显示版本信息
    --showVersion(scene)
	
	--顶部用户信息
    local userInfoUIPanelControl = UserInfoUIPanel:New()
    local head_panel = userInfoUIPanelControl:Create({mainScene=scene})
    userInfoUIPanelControl:Show()
    scene:addChild(head_panel.layer)
	scene.head_panel = head_panel
    
	--初始化层管理类
	LayerManager.Init(scene)
 
	--添加触摸指示器
	PointerManager.init(scene)
	PointerManager.setShowPointer(true)
	
	
	local mainMenuUIPanel = MainMenuUIPanel:New()
	--底部导航按钮
    local foot_panel = mainMenuUIPanel:Create()
    scene:addChild(foot_panel.layer)
	scene.foot_panel = foot_panel
	--注册android物理按键
	registerKeypadHandler(foot_panel.layer)
	
    RunWithScene(scene)

  
	
	--刷新用户信息
    Main_freshUserInfo()
    
    --显示首页
	mainMenuUIPanel:ChangeCenter("HomePanel")
    
    if UserGuideManager.isFirstEntryGame() then
        --显示游戏开场白
        Main_ShowGameIllustrationUIPanel()
    else--背景音乐
        MainBGMusic()
    end
    if UserGuideManager.isFinish() then
        --最新公告
        local currentTime = os.date("*t")
        local currentDay = currentTime.day
        local loginDay = ConfigManager.getLocalValueByKey("first_login_day")
        if currentDay ~= loginDay then
            ConfigManager.saveLocal("first_login_day",currentDay)
            Main_showLatestNews()
        end 
    end
    -- 游戏加速器检测
    -- FpsChecker.start()
    --显示调试信息
    if Config.debug then DebugLayer.show() end
    require("GMUI")
    GMUI.attach(scene)

end

function registerKeypadHandler(layer)
	layer:setKeypadEnabled(true)
	layer:registerScriptKeypadHandler(onKeypad)
end

local isShowingExitConfirmDialog = false
--退出确认
function Keypad_confirm_callBack(buttonOrder)    
    if buttonOrder==1 then --确定
        UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"Keypad_confirm_callBack_NO")
        isShowingExitConfirmDialog = false
        --取消
    else
		UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"Keypad_confirm_callBack_YES")
        CCDirector:sharedDirector():endToLua()
        isShowingExitConfirmDialog = false
    end
end

function onKeypad(event)
    if event == "backClicked" then
		if catchBackPressed() then
		else
			if not isShowingExitConfirmDialog then
				UmengLogEventLua(TAG_LOG_EVENT_ID_KV,"Keypad_confirm_callBack")
				isShowingExitConfirmDialog = true
				EndGameDialogUIPanel.ShowMsg(Keypad_confirm_callBack)
			end
		end
     elseif event == "menuClicked" then
        if Config.debug then DebugLayer.toggle() end
     end
end

--刷新用户信息
function Main_freshUserInfo(delayForUpdateUI)
	if scene.head_panel then
        if delayForUpdateUI then
            PerformWithDelay(scene.head_panel.layer,delayForUpdateUI,function() scene.head_panel.refresh() end)
        else
            scene.head_panel.refresh()
        end	
    end
    if UserInfoDetailPanel_freshUserInfo then
			UserInfoDetailPanel_freshUserInfo()
	end
end

--刷新Menu信息
function Main_freshMenuData()
	if scene.foot_panel then
        scene.foot_panel.refreshMenuTask()
    end
end


function LoadingScene()
    scene = CCScene:create()
    local layer = CCLayer:create()
    local bg = CreateCCSprite("loading/splash_bg.png")
    bg:setPosition(winSize.width/2,winSize.height/2)
    layer:addChild(bg)
	local version_number = CreateLabel("",nil,20,ccc3(219,139,100))
    layer:addChild(version_number)
    version_number:setPosition(ccp(winSize.width/2,87))
    local icbc_number = CreateLabel("",nil,20,ccc3(219,139,100))
    layer:addChild(icbc_number)
    icbc_number:setPosition(ccp(winSize.width/2,67))
    local panel_exist = true
    local function loading_over()
        if Config.UIDebug then
           TestLayer()
        else
           GameStar()
        end
    end
    
    -- local loading_txt = CreateCCSprite("loading/loading.png")
    -- loading_txt:setPosition(winSize.width/2,124)
    -- layer:addChild(loading_txt)

    -- 加
    local jia_txt = CreateCCSprite("loading/jia.png")
    local jia_arr=CCArray:create()
    jia_arr:addObject(CCMoveBy:create(0.2,ccp(0,5)))
    jia_arr:addObject(CCMoveBy:create(0.16,ccp(0,-5)))
    jia_arr:addObject(CCMoveBy:create(0.64,ccp(0,0)))
    jia_txt:runAction(CCRepeatForever:create(CCSequence:create(jia_arr)))
    jia_txt:setPosition(winSize.width/2-30,124-3)
    layer:addChild(jia_txt)

    -- 载
    local zai_txt = CreateCCSprite("loading/zai.png")
    local zai_arr=CCArray:create()
    zai_arr:addObject(CCMoveBy:create(0.2,ccp(0,0)))
    zai_arr:addObject(CCMoveBy:create(0.16,ccp(0,5)))
    zai_arr:addObject(CCMoveBy:create(0.16,ccp(0,-5)))
    zai_arr:addObject(CCMoveBy:create(0.48,ccp(0,0)))
    zai_txt:runAction(CCRepeatForever:create(CCSequence:create(zai_arr)))
    zai_txt:setPosition(winSize.width/2+25-30,124-3)
    layer:addChild(zai_txt)

    -- 中
    local zhong_txt = CreateCCSprite("loading/zhong.png")
    local zhong_arr=CCArray:create()
    zhong_arr:addObject(CCMoveBy:create(0.36,ccp(0,0)))
    zhong_arr:addObject(CCMoveBy:create(0.16,ccp(0,5)))
    zhong_arr:addObject(CCMoveBy:create(0.16,ccp(0,-5)))
    zhong_arr:addObject(CCMoveBy:create(0.32,ccp(0,0)))
    zhong_txt:runAction(CCRepeatForever:create(CCSequence:create(zhong_arr)))
    zhong_txt:setPosition(winSize.width/2+50-30,124-3)
    layer:addChild(zhong_txt)

    -- 点1
    function getPoint()
        local point = CreateCCSprite("loading/dian.png")
        -- local point_arr=CCArray:create()
        -- point_arr:addObject(CCFadeIn:create(0.24))
        -- point_arr:addObject(CCDelayTime:create(0.56))
        -- point_arr:addObject(CCFadeOut:create(0.2))
        -- point:runAction(CCRepeatForever:create(CCSequence:create(point_arr)))
        return point
    end
    
    local pointLayer = CCSprite:create()
    layer:addChild(pointLayer)

    local point1 = getPoint()
    point1:setPosition(winSize.width/2+70-30,115-3)
    pointLayer:addChild(point1)

    local point2 = getPoint()
    point2:setPosition(winSize.width/2+85-30,115-3)
    pointLayer:addChild(point2)
    
    local point3 = getPoint()
    point3:setPosition(winSize.width/2+100-30,115-3)
    pointLayer:addChild(point3)

    local arr = CCArray:create()
    arr:addObject(CCDelayTime:create(0.1))
    arr:addObject(CCCallFunc:create(function()
        point1:setVisible(false)
        point2:setVisible(false)
        point3:setVisible(false)
    end))
    arr:addObject(CCDelayTime:create(0.18))
    arr:addObject(CCCallFunc:create(function()
        point1:setVisible(true)
        point2:setVisible(false)
        point3:setVisible(false)
    end))
    arr:addObject(CCDelayTime:create(0.2))
    arr:addObject(CCCallFunc:create(function()
        point1:setVisible(true)
        point2:setVisible(true)
        point3:setVisible(false)
    end))
    arr:addObject(CCDelayTime:create(0.16))
    arr:addObject(CCCallFunc:create(function()
        point1:setVisible(true)
        point2:setVisible(true)
        point3:setVisible(true)
    end))
    arr:addObject(CCDelayTime:create(0.1))
    pointLayer:runAction(CCRepeatForever:create(CCSequence:create(arr)))
    
    -- 进度条背景框
    local loadingbg  = CreateCCSprite("loading/loading_progress_bg.png")
	loadingbg:setPosition(winSize.width/2,177)
    layer:addChild(loadingbg)
    
    
    local fg = CreateCCSprite("loading/loading_progress_fg.png")
    --fg:addChild(huan)
    -- 进度条
    local loading = CCProgressTimer:create(fg)
	loading:setType(1)
    loading:setMidpoint(CCPoint(0, 1))
	loading:setBarChangeRate(CCPoint(1, 0))
	loading:setPosition(loadingbg:getPosition())
	loading:setPercentage(0)
    layer:addChild(loading)
    
    local act = CCProgressTo:create(1, 70)
    
    local light =CreateCCSprite("loading/loading_progress_light.png")
     

    light:setPosition(loadingbg:getPositionX(),loadingbg:getPositionY()+15)
 
    
    local huan = CreateCCSprite("loading/loading_progress_huan.png") 
    
    local scroll_view = CCScrollView:create()
    scroll_view:setAnchorPoint(ccp(0,0))
    
    scroll_view:setViewSize(CCSizeMake(395,45))  
    scroll_view:setDirection(1) -- 方向
    scroll_view:setTouchEnabled(true)  
    scroll_view:setContentOffset(ccp(0,0))
    scroll_view:setPosition(43,155) 
    local containerLayer = CCLayer:create()
    scroll_view:setContainer(containerLayer)
    containerLayer:addChild(huan)
    layer:addChild(scroll_view)
    layer:addChild(light)
    
    local bg2 = CreateCCSprite("loading/loading_progress_bg2.png")
    layer:addChild(bg2)
    bg2:setPosition(loadingbg:getPosition())
    huan:setPosition(loadingbg:getPositionX(),22)
    
    local waitNet =false
    local handler = nil
    local maskHandler = nil
    local vitualPercent = 70

    

     --释放sceduler
    local function disposeScheduler()
      if handler then 
         UnscheduleScriptEntry(handler)
      end
    end
  
    --数据请求与初始化
    local function dataInit()
        waitNet=true
        DataManager.init()
        NetInit()
    end
    -- 当一切准备完毕
    local function allReady()
        local onComplete=function()
            disposeScheduler()

            jia_txt:removeFromParentAndCleanup(true)
            zai_txt:removeFromParentAndCleanup(true)
            zhong_txt:removeFromParentAndCleanup(true)
            pointLayer:removeFromParentAndCleanup(true)
            loadingbg:removeFromParentAndCleanup(true)
            loading:removeFromParentAndCleanup(true)
            loading_over()


            if EndGameDialogUIPanel then
                EndGameDialogUIPanel:Release()
                isShowingExitConfirmDialog=false
            end
        end
        onComplete()
    end

    -- 进度改变
    local function gameInitProgressHandler()
        --非等待网络时候改变进度
        if waitNet == false then 
            local percent = loading:getPercentage()+1
            loading:setPercentage(percent)
            local wid = 394/100*percent
            scroll_view:setViewSize(CCSizeMake(wid,45))


            if percent == vitualPercent then 
               dataInit()
            elseif percent> 100 then  
               allReady() --进度完成
            end
        end

        if  huan:getPositionX()>=420 then 
            huan:setPositionX(240)
        else
            huan:setPositionX(huan:getPositionX()+4)
        end
     
    end
   

    -- 开始播放进度，根据进度阶段处理
    if loading then 
        handler = ScheduleScriptFunc(gameInitProgressHandler,nil)
    end


    function Main_LoadingFinish() cclog("LoadingFinish")
        if not loading then
            loading_over()
            return
        end
    
        if panel_exist then 
           waitNet = false
        else
           disposeScheduler()
        end
    end

    scene:addChild(layer)
    
	--注册android物理按键
	registerKeypadHandler(layer)
    RunWithScene(scene)

    --生成文件标识cocos2d已启动，java代码定时轮循该文件。发现文件存在时，则隐藏加载界面
    WriteFile("loadingTagFile","ok")
end

--创建完角色后的文字字幕动画
function Main_ShowGameIllustrationUIPanel()
    cclog("GameIllustrationUIPanel")
    require("GameIllustrationUIPanel")
	local tmpUI =  GameIllustrationUIPanel:New()
	local tmpPanel = tmpUI:Create({mainScene=Main_getCurSence()})
	Main_getCurSence():addChild(tmpPanel.layer,1025)
	tmpUI:Show()
end

--创建角色
function CreateUserHero(para)
    cclog("CreateUserHero")
	local tmpUI =  CreateUserHeroPanel:New()
	local tmpPanel = tmpUI:Create(para)
	
	Main_getCurSence():addChild(tmpPanel.layer)
	tmpUI:Show()
end

--输入昵称
function Main_CreateUserName()
    cclog("Main_CreateUserName")
    require("CreateUserNamePanel")
	local tmpUI =  CreateUserNamePanel:New()
	local tmpPanel = tmpUI:Create()
	
	Main_getCurSence():addChild(tmpPanel.layer)
	tmpUI:Show()
end

--创建角色新手引导
function Main_CreateUserGuide(para)
    cclog("CreateUserGuideUIPanel")
    require("CreateUserGuideUIPanel")
	local tmpUI =  CreateUserGuideUIPanel:New()
	local tmpPanel = tmpUI:Create(para)
	Main_getCurSence():addChild(tmpPanel.layer,128)
	tmpUI:Show()
end


function __G__TRACKBACK__(msg)
    print("\n\n\n----------------------------------------")
    --Tips("脚本错误："..tostring(msg),13,ccc3(255,0,0))
    --DialogPanel.ShowMsg("脚本错误："..tostring(msg))
    local errorLog = msg.."\n"..debug.traceback()
    --将脚本异常信息输出到屏幕
    Main_logToUi(errorLog)
    --将脚本异常信息发送到服务器
    NetHttpReq.sendErrorLog(errorLog)
    --将脚本异常打印到命令行
    print(errorLog)
    print("----------------------------------------\n\n\n")
end

function TestLayer()

   
    -- scene = CCScene:create()
    
    
    -- RunWithScene(scene)

    require("TestPanel")
   


end
--BattleField_run
--LoadingScene
--以下是测试临时用
--require("BattleField")
--TestFight
--require("FightLogic")
--TestFight LoadingScene
t = {a=1,}
xpcall(LoadingScene,__G__TRACKBACK__)
