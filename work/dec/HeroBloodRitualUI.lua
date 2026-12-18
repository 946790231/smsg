function HeroBloodRitualUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='task_panel1',comment='背景',pic='common/pop_setting_bg.png',},
		{offset={y=229,x=0,},name='title_txt',comment='武将传承',pic='ritual/txt_title_xueji.png',},
		{offset={y=238,x=-168,},name='button_back',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-45,x=0,},comment='背景',name='cxt_bg',pic='6.3equiment/cxt_bg.png',},
		{offset={y=3,x=49,},name='title_txt',comment='武将传承',pic='ritual/txt_des_effect.png',},
		{offset={y=-76,x=-158,},name='txt_des_cailiao',comment='材料描述文字',pic='ritual/txt_des_cailiao.png',},
		{offset={y=123,x=53,},name='txt_des_rituallevel',comment='材料描述文字',pic='ritual/txt_des_rituallevel.png',},
		{offset={y=147,x=53,},name='txt_des_takemoney',comment='话费money描述',pic='ritual/txt_des_takemoney.png',},
		{offset={y=58,x=-105,},comment='被传承武将',name='button_heroCardBox1',btn={p='common/fight_card.png',d='',n='common/fight_card.png',},pic='',},
		{offset={y=-251,x=2,},name='startRitual',comment='开始血祭',btn={p='common/button194_red_pressed.png',d='common/button194_disable.png',n='common/button194_red_normal.png',},pic='ritual/startRitual.png',},
		{offset={y=92,x=30,},comment='血',name='hp',pic='common/icon_blood.png',},
		{offset={y=60,x=30,},comment='攻击',name='atk',pic='common/icon_atk.png',},
		{offset={y=27,x=30,},comment='防御',name='def',pic='common/icon_def.png',},
		{offset={y=-155,x=2,},name='desc_bg',comment='传承介绍底框',pic='9.25.GhostHero/box_img.png',},
	}
	local txtList={
		{txt='',name='txt_money',align=0,atlas={fnt='fnt/red_num_16.fnt',},offset={y=147,x=95,},size=16,},
		{txt='',name='level_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=122,x=95,},size=16,},
		{txt='',name='txt_level_to',align=0,offset={y=125,x=148,},atlas={fnt='fnt/num_18.fnt',},size=16,},
		{txt='',name='blood_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=93,x=48,},size=16,},
		{txt='',name='txt_blood_to',align=0,offset={y=93,x=134,},atlas={fnt='fnt/add_num_16.fnt',},size=16,},
		{txt='',name='atk_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=61,x=48,},size=16,},
		{txt='',name='txt_atk_to',align=0,offset={y=60,x=134,},atlas={fnt='fnt/add_num_16.fnt',},size=16,},
		{txt='',name='def_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=29,x=48,},size=16,},
		{txt='',name='txt_def_to',align=0,offset={y=28,x=134,},atlas={fnt='fnt/add_num_16.fnt',},size=16,},
		{txt='',name='ritual_effect',dimension={w=184,h=60,},color={b=255,g=255,r=255,},align=0,offset={y=-45,x=18,},size=16,},
	}
	return spriteList,txtList
end