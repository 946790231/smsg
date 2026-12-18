function HeroGhostPreviewUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=-46,x=0,},name='info_option',comment='武将背景',pic='4.2.HeroUpgradePerview/show_info_bg.png',},
		{offset={y=238,x=-168,},name='btn_back',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=58,x=113,},name='info_bg',comment='预览属性背景',pic='2.2.hero_info/info_bg.png',},
		{offset={y=-139,x=1,},comment='背景',name='info_yulan',pic='9.25.GhostHero/box_img2.png',},
		{offset={y=230,x=0,},comment='标题',name='title_txt',pic='9.25.GhostHero/title_hero_ghost.png',},
		{offset={y=58,x=-104,},comment='框背景',name='button_heroCardBox',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},pic='',},
		{offset={y=-241,x=11,},comment='魔化按钮',name='button_ghost',btn={p='common/button194_red_pressed.png',d='common/button194_disable.png',n='common/button194_red_normal.png',},pic='9.25.GhostHero/button_ghost.png',},
		{offset={y=-241,x=11,},comment='确定按钮',name='button_sure',btn={p='common/button194_red_pressed.png',d='common/button194_disable.png',n='common/button194_red_normal.png',},pic='common/sure_txt2.png',},
		
		{offset={y=-140,x=3,},comment='转生信息',name='txt_msg',pic='9.25.GhostHero/txt_msg.png',},
		{offset={y=-140,x=3,},comment='转生成功',pic='9.25.GhostHero/txt_succ.png',name='txt_succ',hide=1,},
		{offset={y=88,x=25,},comment='hp',name='hp',pic='common/icon_blood.png',},
		{offset={y=44,x=24,},comment='atk',name='atk',pic='common/icon_atk.png',},
		{offset={y=4,x=24,},comment='def',name='def',pic='common/icon_def.png',},
		{offset={y=135,x=122,},comment='def',name='武将属性',pic='9.25.GhostHero/txt_hero_att.png',},
		{offset={y=88,x=122,},comment='arr1',name='arr1',pic='9.25.GhostHero/arrow.png',},
		{offset={y=44,x=122,},comment='arr2',name='arr2',pic='9.25.GhostHero/arrow.png',},
		{offset={y=4,x=122,},comment='arr3',name='arr3',pic='9.25.GhostHero/arrow.png',},
	}
	local txtList={
		{txt='99999',name='txt_blood_from',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=88,x=68,},},
		{txt='99999',name='txt_blood_to',align=0,atlas={fnt='fnt/add_num_16.fnt',},offset={y=88,x=138,},},
		{txt='99999',name='txt_atk_from',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=44,x=68,},},
		{txt='99999',name='txt_atk_to',align=0,atlas={fnt='fnt/add_num_16.fnt',},offset={y=44,x=138,},},
		{txt='99999',name='txt_def_from',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=4,x=68,},},
		{txt='99999',name='txt_def_to',align=0,atlas={fnt='fnt/add_num_16.fnt',},offset={y=4,x=138,},},
	}
	return spriteList,txtList
end