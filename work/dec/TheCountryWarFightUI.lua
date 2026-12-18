function TheCountryWarFightUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},comment='界面bg',name='main_bg',pic='common/main_bg.png',},
		{offset={y=347,x=0,},comment='titlebg',name='title_bg',pic='war/war_title_bg.png',},
		{offset={y=-28,x=0,},comment='warmap',name='war_map_bg',pic='war/war_map_bg.png',},
		{offset={y=227,x=-77,},comment='war_time_txt',name='war_time_txt',pic='war/war_start_time.png',},
		{offset={y=-352,x=-153,},name='button_coin_inspire',comment='元宝鼓舞按钮',btn={p='war/warmap_pre.png',d='war/warmap_dis.png',n='war/warmap_nor.png',},pic='war/coin_inspire.png',},
		{offset={y=-352,x=-2,},name='button_coin_look',comment='元宝侦查按钮',btn={p='war/warmap_pre.png',d='war/warmap_dis.png',n='war/warmap_nor.png',},pic='war/coin_look.png',},
		{offset={y=-352,x=150,},name='button_exit_war',comment='退出国战按钮',btn={p='war/warmap_pre.png',d='war/warmap_dis.png',n='war/warmap_nor.png',},pic='war/exit_war.png',},
		{offset={y=348,x=-194,},comment='country_name_img',name='country_name_img',pic='war/country_wei.png',},
		{offset={y=348,x=37,},name='button_reduce_cd',comment='减少CD按钮',btn={p='war/action_cd_pre.png',d='war/action_cd_dis.png',n='war/action_cd_nor.png',},pic='war/action_cd_txt.png',},
		{offset={y=310,x=100,},name='button_exchange',comment='声望兑换',btn={p='war/exchang_pre.png',d='',n='war/exchang_nor.png',},pic='war/exchang_txt.png',},
		{offset={y=310,x=190,},name='button_rank',comment='击杀排行按钮',btn={p='war/war_enter_pre.png',d='',n='war/war_enter_nor.png',},pic='war/rank_title.png',},
		{offset={y=193,x=-194,},comment='声望',name='shengwang',pic='war/shengwang_txt.png',},
	}
	local txtList={
		{txt='个人防御胜利:0/10',comment='个人防御胜利',name='personal_de_win',align=0,color={r=255,g=255,b=255,},offset={y=378,x=-135,},size=12,},
		{txt='个人攻击胜利:0',comment='个人攻击胜利',name='personal_at_win',align=0,color={r=255,g=255,b=255,},offset={y=346,x=-135,},size=12,},
		{txt='领奖冷却中 00:00',comment='领奖冷却中',name='award_cd',align=0,color={r=255,g=255,b=255,},offset={y=378,x=36,},size=12,},
		{txt='00:00',comment='行动冷却中',name='action_cd',align=0,color={r=255,g=255,b=255,},offset={y=346,x=103,},size=12,},
		{txt='鼓舞次数:0/10',comment='鼓舞冷却中',name='inspire_cd',align=0,color={r=255,g=255,b=255,},offset={y=313,x=-72,},size=12,},
		{txt='00:00:00',name='war_end_time',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=226,x=25,},size=12,},
		{txt='0',name='shengwang_txt',align=0,atlas={fnt='fnt/num_16_yellow.fnt',},offset={y=190,x=-169,},size=12,},
	}
	return spriteList,txtList
end