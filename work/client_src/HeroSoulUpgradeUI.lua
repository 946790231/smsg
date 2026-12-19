function HeroSoulUpgradeUIPanelData()
	local spriteList={
		{offset={y=4,x=6,},comment='弹出层背景',pic='common/big_dialog_bg.png',name='pop_bg',hide=0,},
		{offset={y=261,x=1,},comment='标题',name='title',pic='heroSoul/upgrade_title.png',},
		{offset={y=109,x=6,},comment='头像底',pic='9.3.FightResult/victory.png',name='info_bg1',hide=0,},
		{offset={y=136,x=-99,},comment='经验头像',name='exp_icon',pic='common/exp.png',},
		{offset={y=136,x=-99,},comment='经验头像',name='head_icon_1',pic='common/head_color_01.png',},
		{offset={y=136,x=116,},comment='头像',name='head_icon_2',pic='common/head_color_01.png',},
		{offset={y=71,x=117,},comment='属性',name='property',pic='heroSoul/1.png',},
		{offset={y=130,x=13,},comment='充入',name='in',pic='heroSoul/in.png',},
		{offset={y=71,x=-96,},comment='武魂经验',name='heroSoulExp',pic='heroSoul/heroSoulExp.png',},
		{offset={y=-34,x=6,},comment='信息底',pic='heroSoul/info_bg6.png',name='info_bg2',hide=0,},
		{offset={y=-24,x=-109,},comment='exp',name='exp',pic='common/icon_exp.png',},
		{offset={y=-22,x=21,},name='exp_bar',progress={fg='heroSoul/exp_bar_front.png',percent=10,ptype=1,},comment='经验条',pic='heroSoul/exp_bar_bg.png',},
		{offset={y=257,x=190,},name='button_cancel',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-198,x=-85,},name='btn_upgrade',comment='提升一级',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='heroSoul/upgrade_oneLevel.png',},
		{offset={y=-198,x=94,},name='btn_autoUpgrade',comment='一键充入',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='heroSoul/auto_upgrade.png',},
	}
	local txtList={
		{txt='+876543',name='value',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=45,x=119,},},
		{txt='99999',name='exp_num',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=45,x=-96,},},
		{txt='9999/10000',name='exp_value',align=1,offset={y=-23,x=21,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='提升一级需要84120经验',name='exp_info',align=0,color={r=51,g=23,b=6,},offset={y=-51,x=-77,},size=18,},
		{txt='转化武魂可获得经验',name='desc1',align=0,color={r=177,g=18,b=4,},offset={y=-103,x=-151,},size=18,},
		{txt='将经验充入武魂可强化其等级',name='desc2',align=0,color={r=177,g=18,b=4,},offset={y=-127,x=-151,},size=18,},
	}
	return spriteList,txtList
end