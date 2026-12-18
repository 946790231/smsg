function HeroExtends2UIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='背景',name='task_panel1',pic='common/pop_setting_bg.png',},
		{offset={y=231,x=-4,},name='title_txt',comment='武将传承',pic='heroExtends/title_tradition.png',},
		{offset={y=238,x=-168,},name='button_txt_strengthen',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-45,x=0,},name='cxt_bg',comment='背景',pic='6.3equiment/cxt_bg.png',},
		{offset={y=61,x=-115,},comment='被传承武将',name='button_heroCardBox1',btn={p='common/fight_card.png',d='',n='common/fight_card.png',},pic='',},
		{offset={y=61,x=114,},name='button_heroCardBox2',comment='传承武将',btn={p='common/fight_card.png',d='',n='common/fight_card.png',},pic='',},
		{offset={y=-75,x=-156,},name='extend_desc',comment='传承介绍',pic='heroExtends/txt_infor.png',},
		{offset={y=-155,x=2,},name='desc_bg',comment='传承介绍底框',pic='9.25.GhostHero/box_img.png',},
		{offset={y=-155,x=5,},comment='传承介绍内容',name='desc_content',pic='heroExtends/txt.png',},
		{offset={y=-135,x=-174,},comment='等级',pic='common/level_img.png',name='level',hide=1,},
		{offset={y=-177,x=-172,},comment='血',pic='common/icon_blood.png',name='hp',hide=1,},
		{offset={y=-132,x=39,},comment='攻击',pic='common/icon_atk.png',name='atk',hide=1,},
		{offset={y=-179,x=40,},comment='防御',pic='common/icon_def.png',name='def',hide=1,},
		{offset={y=-252,x=-107,},name='goldExtend',comment='元宝传承',btn={hide=1,p='common/button194_red_pressed.png',d='common/button194_disable.png',n='common/button194_red_normal.png',},pic='heroExtends/btn_txt_goldtr.png',},
		{offset={y=-253,x=114,},name='normalExtend',comment='普通传承',btn={p='common/button194_red_pressed.png',d='common/button194_disable.png',n='common/button194_red_normal.png',},pic='heroExtends/btn_txt_normaltr.png',},
		{offset={y=-75,x=-156,},name='value_desc',comment='属性预览',pic='heroExtends/txt_sx.png',hide=1},
		{offset={y=-255,x=2,},name='startExtend',comment='开始传承',btn={p='common/button194_red_pressed.png',d='common/button194_disable.png',n='common/button194_red_normal.png',},pic='heroExtends/btn_txt_starttr.png',},
	}
	local txtList={
		{txt='8665321',name='level_info_value',hide=1,align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-134,x=-148,},size=16,},
		{txt='+21261',name='txt_level_to',hide=1,align=0,offset={y=-134,x=-71,},atlas={fnt='fnt/add_num_16.fnt',},size=16,},
		{txt='8665322',name='blood_value',hide=1,align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-179,x=-148,},size=16,},
		{txt='+21262',name='txt_blood_to',hide=1,align=0,offset={y=-179,x=-70,},atlas={fnt='fnt/add_num_16.fnt',},size=16,},
		{txt='8665323',name='atk_value',hide=1,align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-130,x=58,},size=16,},
		{txt='+21263',name='txt_atk_to',hide=1,align=0,offset={y=-131,x=145,},atlas={fnt='fnt/add_num_16.fnt',},size=16,},
		{txt='8665324',name='def_value',hide=1,align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-178,x=58,},size=16,},
		{txt='+21264',name='txt_def_to',hide=1,align=0,offset={y=-178,x=145,},atlas={fnt='fnt/add_num_16.fnt',},size=16,},
	}
	return spriteList,txtList
end