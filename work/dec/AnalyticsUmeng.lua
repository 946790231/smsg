------------------------------------------
-- 文件名称:    AnalyticsUmeng.lua
-- 文件标识:   
-- 内容摘要:    工具
-- 其它说明:
-- 当前版本:    0.1
-- 作    者:    AlohaWu aloha.wuhui@gmail.com
-- 完成日期:    10:44 2013/6/3
------------------------------------------
TAG_LOG_EVENT_ID            = 0
TAG_LOG_EVENT_ID_KV         = 1
TAG_LOG_ONLINE_CONFIG       = 2
TAG_LOG_EVENT_ID_DURATION   = 3
TAG_LOG_EVENT_BEGIN         = 4
TAG_LOG_EVENT_END           = 5
TAG_MAKE_ME_CRASH           = 6

UMENG_BARRACK                                               =	"Barrack"	--主页兵营	
UMENG_BUYCORN                                               =	"BuyCorn"	--购买银币
UMENG_BUYFULLPOWER                                          =	"BuyFullPower"	--体力补满
UMENG_BUYHEROBAG                                            =	"BuyHeroBag"	--武将背包扩充
UMENG_CAMPAIGNACTIVITYUIPANEL                               =	"CampaignActivityUIPanel"	--活动副本	
UMENG_CAMPAIGNUIPANEL                                       =	"CampaignUIPanel"	--首页导航出征
UMENG_CREATEUSERNAMEPANEL_RAND                              =	"CreateUserNamePanel_Rand"	--创建角色名字随机
UMENG_EQUIPMENTPANEL                                        =	"EquipmentPanel"	--主页装备	
UMENG_HELPUIPANEL                                           =	"HelpUIPanel"	--首页导航帮助
UMENG_HEROUIPANEL                                           =	"HeroUIPanel"	--主页武将
UMENG_HOMEPANEL                                             =	"HomePanel"	--首页导航主页
UMENG_KEYPAD_CONFIRM_CALLBACK_NO                            =	"Keypad_confirm_callBack_NO"	--取消退出
UMENG_PKUIPANEL                                             =	"PkUIPanel"	--首页导航争霸
UMENG_TASKPANEL                                             =	"TaskPanel"	--主页任务	
UMENG_TAVERNPANEL                                           =	"TavernPanel"	--首页导航酒馆
UMENG_BEGIN_GAME_BTN                                        =	"begin_game_btn"	--登录游戏
UMENG_BUTTON_ELITE_BTN                                      =	"button_elite_btn"	--普通副本	
UMENG_BUTTON_ELITE_BTN_ELITE                                =	"button_elite_btn_elite"	--精英副本	
UMENG_BUTTON_HERO4                                          =	"button_hero4"	--董卓
UMENG_CSFAQ_BTN_BTN                                         =	"csfaq_btn_btn"	--客服FAQ	
UMENG_GET_SERVER_LIST                                       =	"get_server_list"	--获取服务器列表
UMENG_GET_SERVER_LIST_ERROR                                 =	"get_server_list_error"	--获取服务器列表异常
UMENG_LOADING                                               =	"loading"	--loading页
UMENG_LOADING_FINISH                                        =	"loading_finish"	--loading完成
UMENG_LOGIN_CENTER_SUCCESS                                 	=	"login_center_success"	--成功登录用户中心
UMENG_LOGIN_GAME_SERVER                                     =	"login_game_server"	--登录游戏服务器
UMENG_LOGIN_GAME_SERVER_SUCCESS	                            =	"login_game_server_success"	--成功登录游戏服务器
UMENG_LOGIN_GAME_SERVER_TIME_ERROR                          =	"login_game_server_time_error"	--获取时间戳异常
UMENG_NOTICE_BTN_BTN	                                    =	"notice_btn_btn"	--最新公告	
UMENG_REGIST_BTN_BTN                                        =	"regist_btn_btn"	--帐号（更换）	
UMENG_SELECT_GAMECENTER_BTN	                                =	"select_gamecenter_btn"	--选服
UMENG_SOUND_BTN_BTN                                         =	"sound_btn_btn"	--声音、音效	
UMENG_TQ_BTN_BTN                                            =	"tq_btn_btn"	--图鉴	
UMENG_TRY_LOGIN_CENTER                                      =	"try_login_center"	--登录用户中心
UMENG_BEGIN_GAME_BTN                                        =	"begin_game_btn"	--登录游戏
UMENG_GET_SERVER_LIST                                       =	"get_server_list"	--获取服务器列表
UMENG_LOADING                                               =	"loading"	--loading页
UMENG_LOADING_FINISH                                        =	"loading_finish"	--loading完成
UMENG_LOGIN_CENTER_SUCCESS	                                =	"login_center_success"	--成功登录用户中心
UMENG_LOGIN_GAME_SERVER                                     =	"login_game_server"	--登录游戏服务器
UMENG_LOGIN_GAME_SERVER_SUCCESS                             =	"login_game_server_success"	--成功登录游戏服务器
UMENG_TRY_LOGIN_CENTER                                      =	"try_login_center"	--登录用户中心
UMENG_BARRACK                                               =	"Barrack"	--主页兵营	
UMENG_BATTLEARRAYUIPANEL_ITEMCALL                           =	"BattleArrayUIPanel_ItemCall"	--阵容武将格
UMENG_BUYCORN                                               =	"BuyCorn"	--购买银币
UMENG_BUYEQUIPMENTBAG                                       =	"BuyEquipmentBag"	--装备背包扩充
UMENG_BUYFULLPOWER                                          =	"BuyFullPower"	--体力补满
UMENG_BUYHEROBAG                                            =	"BuyHeroBag"	--武将背包扩充
UMENG_CAMPAIGNACTIVITYUIPANEL	                            =	"CampaignActivityUIPanel"	--活动副本
UMENG_CAMPAIGNUIPANEL                                       =	"CampaignUIPanel"	--首页导航出征
UMENG_CREATEUSERNAMEPANEL_RAND	                            =	"CreateUserNamePanel_Rand"	--创建角色名字随机
UMENG_EQUIPMENTPANEL                                        =	"EquipmentPanel"	--主页装备
UMENG_HELPUIPANEL                                           =	"HelpUIPanel"	--首页导航帮助
UMENG_HEROUIPANEL                                           =	"HeroUIPanel"	--主页武将
UMENG_HOMEPANEL                                             =	"HomePanel"	--首页导航主页
UMENG_KEYPAD_CONFIRM_CALLBACK_NO                            =	"Keypad_confirm_callBack_NO"	--取消退出
UMENG_PKUIPANEL                                             =	"PkUIPanel"	--首页导航争霸
UMENG_SELECTUPDATEHEROUIPANEL                               =	"SelectUpdateHeroUIPanel"	--主页升级
UMENG_SELECTUPGRADEHEROUIPANEL	                            =	"SelectUpgradeHeroUIPanel"	--主页进阶
UMENG_TASKPANEL                                             =	"TaskPanel"	--主页任务	
UMENG_TAVERNPANEL                                           =	"TavernPanel"	--首页导航酒馆
UMENG_TAVERNRECHARGE                                        =	"TavernRecharge"	--充值
UMENG_TAVERNRECRUIT_1_1                                     =	"TavernRecruit_1_1"	--大摆筵席_招募_1
UMENG_TAVERNRECRUIT_1_9                                     =	"TavernRecruit_1_9"	--大摆筵席_招募_9
UMENG_TAVERNRECRUIT_2_1                                     =	"TavernRecruit_2_1"	--广交豪杰_招募_1
UMENG_TAVERNRECRUIT_2_9                                     =	"TavernRecruit_2_9"	--广交豪杰_招募_9
UMENG_TAVERNRECRUIT_3_1                                     =	"TavernRecruit_3_1"	--市井偶遇_招募_1
UMENG_TAVERNRECRUIT_3_9                                     =	"TavernRecruit_3_9"	--市井偶遇_招募_9
UMENG_BEGIN_GAME_BTN                                        =	"begin_game_btn"	--登录游戏
UMENG_BUTTON_ELITE_BTN                                      =	"button_elite_btn"	--普通副本
UMENG_BUTTON_ELITE_BTN_ELITE                                =	"button_elite_btn_elite"	--精英副本
UMENG_BUTTON_HERO1                                          =	"button_hero1"	--曹操
UMENG_BUTTON_HERO2                                          =	"button_hero2"	--刘备
UMENG_BUTTON_HERO3                                          =	"button_hero3"	--孙权
UMENG_BUTTON_HERO4                                          =	"button_hero4"	--董卓
UMENG_CSFAQ_BTN_BTN                                         =	"csfaq_btn_btn"	--客服FAQ
UMENG_GET_SERVER_LIST                                       =	"get_server_list"	--获取服务器列表
UMENG_GET_SERVER_LIST_ERROR                                 =	"get_server_list_error"	--获取服务器列表异常
UMENG_ITEM_CLOSEHERO                                        =	"item_closeHero"	--阵容未开格
UMENG_LOADING                                               =	"loading"	--loading页
UMENG_LOADING_FINISH                                        =	"loading_finish"	--loading完成
UMENG_LOGIN_CENTER_SUCCESS	                                =	"login_center_success"	--成功登录用户中心
UMENG_LOGIN_GAME_SERVER                                     =	"login_game_server"	--登录游戏服务器
UMENG_LOGIN_GAME_SERVER_ERROR                               =	"login_game_server_error"	--登录游戏服务器失败
UMENG_LOGIN_GAME_SERVER_SUCCESS	                            =	"login_game_server_success"	--成功登录游戏服务器
UMENG_LOGIN_GAME_SERVER_TIME_ERROR	                        =	"login_game_server_time_error"	--获取时间戳异常
UMENG_NOTICE_BTN_BTN                                        =	"notice_btn_btn"	--最新公告
UMENG_ACTIVATION_BTN_BTN                                    =   "activation_btn_btn"    --激活码
UMENG_REGIST_BTN_BTN                                        =	"regist_btn_btn"	--帐号（更换）
UMENG_SELECT_GAMECENTER_BTN	                                =	"select_gamecenter_btn"	--选服
UMENG_SELECT_SERVER_CALLBACK                                =	"select_server_callback"	--用户选服回调
UMENG_SMALL_CARD_1_BTN                                      =	"small_card_1_btn"	--阵容武器
UMENG_SMALL_CARD_2_BTN                                      =	"small_card_2_btn"	--阵容防具
UMENG_SMALL_CARD_3_BTN                                      =	"small_card_3_btn"	--阵容马匹
UMENG_SOUND_BTN_BTN                                         =	"sound_btn_btn"	--声音、音效	
UMENG_TQ_BTN_BTN                                            =	"tq_btn_btn"	--图鉴
UMENG_TRY_LOGIN_CENTER                                      =	"try_login_center"	--登录用户中心
UMENG_KEYPAD_CONFIRM_CALLBACK_YES                           =   "Keypad_confirm_callBack_YES"	--确定退出	
UMENG_SELECTHERO_BTN_BTN                                    =   "selecthero_btn_btn"	--阵容武将	
UMENG_BUYVIPID_1                                            =   "BuyVipID_1"	--猛将VIP卡	
UMENG_BUYVIPID_2                                            =   "BuyVipID_2"	--名将VIP月卡	
UMENG_BUYVIPID_3                                            =   "BuyVipID_3"	--神将VIP月卡	
UMENG_TRY_CENTERLOGIN_ERROR                                 =   "try_centerlogin_error"	--登录用户中心异常	
UMENG_BATTLEARRAYUIPANEL                                    =   "BattleArrayUIPanel"	--首页导航阵容	
UMENG_KEYPAD_CONFIRM_CALLBACK                               =   "Keypad_confirm_callBack" --返回键
local _version 
function UmengLogEventLua(tag,logEvent,kv) 
    local tag = tag or TAG_LOG_EVENT_ID_KV
    local dic = CCDictionary:create()
    kv = kv or {}
    kv.level = DataManager.getUserLevel() or 1
    kv.gold = DataManager.getUserInfoGold() or 0
    --_version = _version or ReadFileContent("version")
    kv.version = _version or 0
    if kv then
        for k,v in pairs(kv) do
            dic:setObject(CCString:create(v),k)
        end
    end
    local os = CCApplication:sharedApplication():getTargetPlatform() 
    if os~= kTargetWindows then --移动平台
        UmengLogEvent(tag,logEvent,dic)
    end
    --t = nil
    --kv = kv or {}
    --kv.logEvent = logEvent
    --kv.level = DataManager.getUserLevel()
    --NetReqAct("Stat.log",{tp=0,edt=Json.Encode(kv)})
end
