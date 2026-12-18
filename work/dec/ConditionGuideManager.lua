ConditionGuideManager={}
--步骤的随机的，数字不代表先后
ConditionGuideManager.step1 = 1 --技能
ConditionGuideManager.step2 = 2 --技能训练 
ConditionGuideManager.step3 = 3 --装备列表
ConditionGuideManager.step4 = 4 --装备强化
ConditionGuideManager.step5 = 5 --装备进阶
ConditionGuideManager.step6 = 6 
ConditionGuideManager.step7 = 7 
ConditionGuideManager.step8 = 8 
ConditionGuideManager.step9 = 9 
ConditionGuideManager.step10 = 10
ConditionGuideManager.step11 = 11
ConditionGuideManager.step12 = 12
ConditionGuideManager.step13 = 13
ConditionGuideManager.step14 = 14 
ConditionGuideManager.step15 = 15 
ConditionGuideManager.step16 = 16 
ConditionGuideManager.step17 = 17 
ConditionGuideManager.step18 = 18 
ConditionGuideManager.step19 = 19 
ConditionGuideManager.step20 = 20
ConditionGuideManager.step21 = 21
ConditionGuideManager.step22 = 22
ConditionGuideManager.step23 = 23 --帮派引导

function ConditionGuideManager.CreateGuideLayer(para,step)
	local function MakeGuideLayer(rx,ry,rw,rh,dx,dy,txt,callback,isPointer)
		if isPointer == nil then
			isPointer = false
		end
		
		local comPara = {}
		comPara.rect ={}
		comPara.dialog = {}
		comPara.dialog.cnt = txt --对话的内容
		comPara.rect.w = rw --创建带方形孔的半透明层，x,y为孔左下角坐标，w,h为孔的宽高
		comPara.rect.h = rh --
		comPara.rect.x = rx
		comPara.rect.y = ry
		comPara.dialog.x = dx --对话框的X坐标
		comPara.dialog.y = dy --对话框的X坐标
		comPara.isPointer = isPointer
		comPara.callBack = callback --回调
		local cg = CommonUserGuidePanel:New()
		local cgPanel = cg:Create(comPara)
		para.panel.layer:addChild(cgPanel.layer,1024)
	end
	
	function guideFunc1()
		local function callback2()
			ConfigManager.save(ConfigManager.learn_skill_guide2,1) --训练技能
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.learn_skill_guide1,1) --训练技能
			MakeGuideLayer(143,118,195,55,0,200,{"已学习的技能，可以通过【训练技能】刷新数值"},callback2)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.learn_skill_guide1)
		if guide == nil then
			MakeGuideLayer(35,200,410,80,0,300,{"点击空【技能框】，选择耗一本技能书就可以学习啦"},callback1)
		end
	end
	
	function guideFunc2()
		local function callback3()
			ConfigManager.save(ConfigManager.train_skill_guide3,1) --训练技能
		end
		
		local function callback2()
			ConfigManager.save(ConfigManager.train_skill_guide2,1) --训练技能
			MakeGuideLayer(161,162,157,56,0,350,{"点击【训练】，就可以刷新技能属性了"},callback3)
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.train_skill_guide1,1) --训练技能
			MakeGuideLayer(258,548,90,28,0,350,{"【训练】、【锁定】技能都要消耗银币"},callback2)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.train_skill_guide1)
		if guide == nil then
			MakeGuideLayer(348,547,61,61,0,350,{"不想刷新的技能，点这里【锁定】就可以啦"},callback1)
		end
	end
	function guideFunc3()
		local function callback1()
			local ueid = para.data[1].userEquipID
			ConfigManager.save(ConfigManager.equiment_upgrade_btn,1) --升阶功能
			LayerManager.jump("EquipmentPanel","EquimentUpgradePreUIPanel",{ueid=ueid,isGuide=true})
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.equiment_upgrade_btn)
		if guide == nil then
			MakeGuideLayer(242,440,96,44,0,200,{"我军缴获的进阶材料魂，正可以用来进阶装备呢"},callback1)
		end
	end
	function guideFunc4()
		local function callback4()
			para:StartUpgrade()
			ConfigManager.save(ConfigManager.equiment_upgrade_pre4,1) --进阶
		end
		
		local function callback3()
			ConfigManager.save(ConfigManager.equiment_upgrade_pre3,1) --进阶
			MakeGuideLayer(250,208,158,57,0,300,{"现在我们【开始进阶】吧"},callback4,true)
		end
		
		local function callback2()
			ConfigManager.save(ConfigManager.equiment_upgrade_pre2,1) --进阶
			MakeGuideLayer(69,208,158,57,0,300,{"达到VIP6后，可以直接用【元宝进阶】，不消耗材料哦"},callback3)
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.equiment_upgrade_pre1,1) --进阶
			MakeGuideLayer(305,317,98,112,0,120,{"装备达到等级要求，消耗对应颜色的材料就可以进阶"},callback2)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.equiment_upgrade_pre1)
		if guide == nil then
			MakeGuideLayer(250,475,202,34,0,120,{"装备进阶后属性会提升，并且可以强化到更高等级"},callback1)
		end
	end
	function guideFunc5()
		local guide = ConfigManager.getValueByKey(ConfigManager.equiment_update_pre)
		if para.equipment_info.equipLevel == Config.equimet_level and not guide then
			local function update_callBackFun()
				NetReq.Activity_receiveRookieGuideGiftBag(Constant.guide_equipment_id)
				ConfigManager.save(ConfigManager.equiment_update_pre,1)
				LayerManager.jump("EquimentUpdatePreUIPanel","EquimentUpgradePreUIPanel",{ueid = para.ueid})

			end
			MakeGuideLayer(165,110,130,65,0,320,{"主公，已有装备达到进阶条件"},update_callBackFun,true)
		end
	end
	
	
	function guideFunc6()
		ConfigManager.save(ConfigManager.newPerform_elite,1) --11剧情副本
	end
	
	
	function guideFunc7()
		local function CommonUserGuide()
			ConfigManager.save(ConfigManager.compaign_elite,1) --剧情副本功能
		end
		
		local guide1 = ConfigManager.getValueByKey(ConfigManager.compaign_elite)
		local guide2 = ConfigManager.getValueByKey(ConfigManager.newPerform_elite)
		if guide1 == nil and guide2 == 1 then
			MakeGuideLayer(0,0,0,0,0,0,{"打通这张地图的剧情，就可以进入下一张地图了哦",
										"剧情关卡会掉落不同品质的装备，装备进阶材料",
										"剧情关卡不消耗体力，每天只能成功攻打1次，失败不计次数"},callback1)
		end
	end
	
	
	function guideFunc8()
		-- local function HpRecover()
		-- 	LayerManager.jump("TaskPanel","HomePanel")
		-- end
		
		-- local function callback1()
		-- 	if para.data then
		-- 		para:showWaiting()
		-- 		NetReq.getTasksOnline(para.data[1].taskid)
		-- 		ConfigManager.save(ConfigManager.KEY_HERO_GET_5,1) --升阶功能
		-- 		DialogPanel.ShowMsg("已经可以上阵第3个武将，让华雄上阵吧", 1, HpRecover,"1.userInfoDetail/user_look.png",nil,"dialog/dialog_task_name.png")
		-- 	end
		-- end

		-- local guide = ConfigManager.getValueByKey(ConfigManager.KEY_HERO_GET_5)
		-- local cur_Perform = getCurPerform()
		-- if not guide and cur_Perform == 5 then
		-- 	MakeGuideLayer(330,505,100,50,0,0,{"点击【领取】，让华雄加入麾下吧"},callback1)
		-- end
	end
	
	
	function guideFunc9()
		local function callback3()
			ConfigManager.save(ConfigManager.KEY_TOWER_GUIDE_2,1) 
		end
		
		local function callback2()
			ConfigManager.save(ConfigManager.KEY_TOWER_GUIDE_1,1) --进入做完
			MakeGuideLayer(170,10,145,50,0,300,{"想离开转生塔时，点击【撤退】就可以了"},callback3)
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_TOWER_GUIDE,1) --进入做完
			MakeGuideLayer(316,270,80,80,0,460,{"每层都有守关怪，打过守关怪可以进入下一层"},callback2)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_TOWER_GUIDE)
		if not guide then
			MakeGuideLayer(160,600,80,80,0,300,{"塔里神秘莫测，要用【引路幽火】才能移到到新的格子","引路幽火可通过转生塔掉落、每日上线领取、集市购买获得"},callback1)
		end	
	end
	
	function guideFunc10()
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_TOP_RANK,1) --升阶功能
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_TOP_RANK)
		if guide == nil then
			MakeGuideLayer(0,0,0,0,0,0,{"在这里可以看服务器排名前十的玩家","排行榜分类为多个，点击对应的按钮就可以查看了"},callback1)
		end
	end
	
	function guideFunc11()
		local function callback2()
			para.parent:TavernFeast()
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_TAVERN_TOOL,1) --训练技能
			MakeGuideLayer(360,543,70,40,0,0,{"累计充值到一定金额会开放VIP特权，我们去了解下吧"},callback2,true)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_TAVERN_TOOL)
		if not guide then
			MakeGuideLayer(255,543,70,40,0,0,{"道具可以提供便捷功能，或在短的时间内提升实力","有些道具一天只能购买一个哦"},callback1)
		end
	end
	
	function guideFunc12()
		local function callback2()
			ConfigManager.save(ConfigManager.fight_hero_uprade_2,1)
			SelectMergeHeroPanel_DoSelect() BtnSoundEffect()
		end
		local function callback1()
			MakeGuideLayer(350,610,120,50,0,400,{"选择好后，点击【确定】可以进入进阶预览界面"},callback2,true)
		end
		
		local guide=ConfigManager.getValueByKey(ConfigManager.fight_hero_uprade_2)
		if not guide then
			MakeGuideLayer(20,175,420,420,0,0,{"进阶需要材料武将，把我军俘获4名敌人押上来吧"},callback1)
		end
	end
	
	function guideFunc13()
		local function callback2()
			LayerManager.jump("PkUIPanel","ExchangeUIPanel")
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_PK_GUIDE,1) --争霸做完
			MakeGuideLayer(360,600,117,64,0,400,{"积分可以【兑换】奖励呢"},callback2,true)
		end

		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_PK_GUIDE)
		if not guide then
			MakeGuideLayer(0,80,480,25,0,140,{"排名越靠前，获得的积分越多哦!"},callback1,false)
		end
	end
	
	function guideFunc14()
		local function callback2()
			para.parent:TavernHero()
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_TAVERN_INNER,1) --训练技能
			MakeGuideLayer(155,543,70,40,0,0,{"主公还可以在【武将】里直接招募更高品质的合伙人"},callback2,true)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_TAVERN_INNER)
		if guide == nil then
			MakeGuideLayer(50,545,70,40,0,0,{"武将们都喜欢来【酒馆】，主公可以来这里招兵买马",
												  "主公可以在【广交豪杰】和【大摆宴席】物色到更高星的武将哦"},callback1)
		end
	end
	
	function guideFunc15()
		local function callback1()
			-- NetReq.Activity_receiveRookieGuideGiftBag(Constant.guide_hero_id)
			LayerManager.jump("HomePanel","SelectMergeHeroPanel",{userHeroId=para.userHeroId})
			SoundEffect.playSoundEffect("heroup")
			ConfigManager.save(ConfigManager.fight_hero_uprade_1,1)
		end
		local guide=ConfigManager.getValueByKey(ConfigManager.fight_hero_uprade_1)
		if  not guide and  para.hero_upgrade then
			MakeGuideLayer(280+30-180,320,174-70,64,0,100,{"武将【进阶】后，等级和属性都会提升"},callback1,true)
		end
	end
	
	function guideFunc16()
		local function HreoUpgPerview_upgrade()
			if para.userHeroIdToDel and #para.userHeroIdToDel == 4 then
				para:showWaiting()
				NetReq.Hero_upgrade(para.userHeroId,false,para.userHeroIdToDel)
			else
				Tips("主公，进阶材料不够噢！")
			end
		end
		local function callback1()
			 HreoUpgPerview_upgrade() 
			 BtnSoundEffect()
			 ConfigManager.save(ConfigManager.fight_hero_uprade_3,1)
		end
		
		local guide=ConfigManager.getValueByKey(ConfigManager.fight_hero_uprade_3)
		if not guide then
			MakeGuideLayer(150,130,200,55,0,200,{"点击【开始进阶】，提升武将的品质吧"},callback1,true)
		end
	end
	
	function guideFunc17()
		local function callback1()
			NetReq.Activity_receiveRookieGuideGiftBag(Constant.guide_hero_id)
			ConfigManager.save(ConfigManager.fight_hero_uprade_0,1)
			LayerManager.jump("HomePanel","HomePanel")
		end
			
		local guide=ConfigManager.getValueByKey(ConfigManager.fight_hero_uprade_0)
		if not guide and para.userHeroIdToDel and 
			para.userHeroIdToDel.level== para.userHeroIdToDel.maxLevel and 
			para.userHeroIdToDel.pos>0 then 
			MakeGuideLayer(0,0,80,80,0,200,{"恭喜主公，有武将达到进阶条件，回【首页】看看"},callback1,true)
		end
	end
	
	function guideFunc18()
		local function callback2()
			para.parent:TavernTool()
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_TAVERN_HERO,1) --训练技能
			MakeGuideLayer(255,543,70,40,0,0,{"主公，【道具】市场里有许多好东西，我们去看看吧。"},callback2,true)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_TAVERN_HERO)
		if guide == nil then
			MakeGuideLayer(155,543,70,40,0,0,{"素材卡包可以获得武将进阶所需的卡牌","武将卡包可以获得4星以上的武将"},callback1)
		end
	end
	
	function guideFunc19()
		local function callback2()
			LayerManager.jump("ExchangeUIPanel","PkUIPanel")
		end
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_EXCHANGE_GUIDE,1) --兑换做完
			MakeGuideLayer(360,600,117,64,0,400,{"主公，我们回去参与【争霸】，打他们个落花流水吧"},callback2,true)
		end

		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_EXCHANGE_GUIDE)
		if not guide then
			MakeGuideLayer(0,330,480,100,0,450,{"可以兑换的物品种类很多也很实用!","只要积分足够，可以兑换到打造极品武将的材料呢!"},callback1)
		end
	end
	
	function guideFunc20()
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_EVENT_ACTION,1) --升阶功能
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_EVENT_ACTION)
		if not guide then
			MakeGuideLayer(0,0,0,0,0,0,{"每天12：00-14：00和18：00-20：00是饭点，可以吃包子恢复体力",
										"根据登录和活跃，可以领取各种丰厚奖励",
										"收集契约碎片可以兑换武将，武将每天都会刷新",
										"这里有各种大礼包，拥有激动码或首次充值即可免费领取啦"},callback1)
		end
	end
	
	function guideFunc21()
		local function callback2()
			ConfigManager.save(ConfigManager.KEY_BABEL_FIGHT_GUIDE,1) --争霸做完
			local items = para.panel.scroll_view.listview_items
			if items and items[#items] then
				--点击到最下面条目
			end
			LayerManager.jump("CampaignEliteBabelUIPanel","TowerMapPanel",{floorId=1,isNeedPlayMainMusic = para.isNeedPlayMainMusic})
		end
		
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_BABEL_GUIDE,1) --进入做完
			MakeGuideLayer(300,100,107,95,0,300,{"点击这里，我们进入转生塔里看看吧"},callback2,true)
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_BABEL_GUIDE)
		if not guide then
			MakeGuideLayer(0,0,0,0,0,300,{"转生塔可以掉落魔之契约、转生丹、技能书!","转生塔共有100层，每层每天只能通过1次"},callback1)
		end
	end
	
	function guideFunc22()
		local function callback1()
			ConfigManager.save(ConfigManager.KEY_CAMPAIGN_ACTIVITY,1) --升阶功能
		end
		
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_CAMPAIGN_ACTIVITY)
		if not guide then
			MakeGuideLayer(0,0,0,0,0,0,{"根据等级的提升会不断开放新活动","每天的活动有成功次数限制哦，失败不计算次数"},callback1)
		end
	end

	function guideFunc23()
		local function callback2()
			ConfigManager.save(ConfigManager.KEY_FACTION_GUIDE,1)
			MakeGuideLayer(340,613,130,50,0,120,{"点击【创建】，输入主公梦寐以求的名字（不能超过8个中文长度哦），支付100万银币，就可以开始广招豪杰，壮大您的势力了！！"})
		end
		local function callback1()
			MakeGuideLayer(340,541,96,50,0,100,{"点击【申请】，即可向帮主提交申请，帮主确认后，主公就可以成为这个大家庭的成员啦！！"},callback2)
		end
		local guide = ConfigManager.getValueByKey(ConfigManager.KEY_FACTION_GUIDE)
		if not guide then
			MakeGuideLayer(0,90,480,320,0,0,{"点击可查看其他帮派的信息。"},callback1)
		end
	end

	--触发新手引导
	if Config.isOpenConditionGuide then
		local func = loadstring("return guideFunc"..step.."()")()
	end
end