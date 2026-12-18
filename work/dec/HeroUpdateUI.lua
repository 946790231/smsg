function HeroUpdateUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=-46,x=0,},name='info_option',pic='4.2.HeroUpgradePerview/show_info_bg.png',comment='武将背景',},
		{offset={y=230,x=0,},name='title_txt',comment='标题：武将升级',pic='3.1hero_update/heroUpdate_Label.png',},
		{offset={y=12,x=0,},comment='框背景',name='button_heroCardBox',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},pic='',},
        
		{offset={y=-10,x=0,},name='task_panel2',scale={x=0.85,y=0.85,},comment='选择升级武将',pic='3.1SelectUpdateSoldier/soldiersupdate_txt_img.png',},
		{offset={y=-155,x=0,},name='button_select_hero_to_eat',comment='选择吞噬武将',btn={p='3.1hero_update/button_select_pressed.png',d='',n='3.1hero_update/button_select_normal.png',},pic='3.2UISelectEngulfSoldier/selectengulfsoldier_txt_img.png',},
		
		{offset={y=-155,x=-100,},name='continue_txt',comment='继续吞噬武将',btn={p='common/button154_red_pressed.png',d='common/button154_disable.png',n='common/button154_red_normal.png',},pic='3.1hero_update/continue.png'},
		
		{offset={y=-155,x=100,},name='button_upgradePro',comment='进阶预览按钮',btn={p='common/button154_red_pressed.png',d='',n='common/button154_red_normal.png',},pic='2.2.hero_info/button_txt_upgrade.png',},
		{offset={y=-155,x=0,},name='tip_bg',comment='提示消息',pic='9.25.GhostHero/box_img2.png',hide=1},
		{offset={y=-155,x=0,},name='tip_hero',comment='提示消息',pic='2.1.hero/tip_hero.png',hide=1},
		{offset={y=-155,x=0,},name='tip_ghost_hero',comment='提示消息',pic='2.1.hero/tip_ghost_hero.png',hide=1},
		
		
	}
	local txtList={
		{txt='请选择最多5个被吞噬的武将',color={b=255,g=255,r=255,},align=1,offset={y=-204,x=0,},name='select_tip',size=16,hide=1},
	}
	return spriteList,txtList
end