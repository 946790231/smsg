function HeroUpgradeUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题：武将进阶',pic='4.2.HeroUpgradePerview/title_hero_upgrade.png',},
		{offset={y=12,x=0,},comment='框背景',name='button_heroCardBox',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},pic='',},
        
		{offset={y=-10,x=0,},comment='选择进阶武将',name='pic_heroCard',pic='4.hero_upgrade/select_upgrade_hero_txt_img.png',},
		{offset={y=-155,x=0,},name='button_upgradePro',comment='进阶预览按钮',btn={p='3.1hero_update/button_select_pressed.png',d='',n='3.1hero_update/button_select_normal.png',},pic='4.hero_upgrade/select_meger_hero_txt.png',},
		
	}
	local txtList={
		{txt='请选择4个同颜色的武将',color={b=255,g=255,r=255,},align=1,offset={y=-204,x=0,},name='select_tip',size=16,},

	}
	return spriteList,txtList
end