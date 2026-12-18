function BattleHeroInfoUIPanelData()
	local spriteList={
		{offset={y=24,x=0,},name='pop_bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=113,x=-52,},comment='图片背景',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},name='pic_bg',pic='common/unknown_card.png',},
		{offset={y=282,x=0,},comment='标题：武将信息',name='title_material',pic='2.2.hero_info/title_battle_hero.png',},
		{offset={y=-90,x=0,},comment='图片背景',name='pic_bg2',pic='2.2.hero_info/hero_att_bg.png',},
		{offset={y=-88,x=-62,},comment='等级背景',name='level_bg',pic='common/showinfo_bg.png',},
		{offset={y=-51,x=-62,},comment='血背景',name='hp_bg',pic='common/showinfo_bg.png',},
		{offset={y=-88,x=99,},comment='攻击背景',name='atk_bg',pic='common/showinfo_bg.png',},
		{offset={y=-51,x=99,},comment='防御背景',name='def_bg',pic='common/showinfo_bg.png',},
		{offset={y=-51,x=-141,},comment='等级',name='level',pic='common/level_img.png',},
		{offset={y=-52,x=23,},comment='血',name='hp',pic='common/icon_blood.png',},
		{offset={y=-88,x=-136,},comment='攻击',name='atk',pic='common/icon_atk.png',},
		{offset={y=-88,x=24,},comment='防御',name='def',pic='common/icon_def.png',},
		{offset={y=-126,x=-146,},comment='经验',name='exp',pic='common/icon_exp.png',},
		{offset={y=277,x=185,},name='button_close',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-201,x=-90,},name='button_out',comment='下阵',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='2.2.hero_info/out_from_array.png',},
		{offset={y=-201,x=90,},name='button_replace',comment='更换',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='2.2.hero_info/replace.png',},
		{offset={y=193,x=117,},name='weapon_bg',scale={y=0.85,x=0.85,},comment='武器框背景',pic='common/head_frame_bg.png',},
		{offset={y=112,x=119,},name='equipment_bg',scale={y=0.85,x=0.85,},comment='防具背景',pic='common/head_frame_bg.png',},
		{offset={y=30,x=119,},name='hourse_bg',scale={y=0.85,x=0.85,},comment='马匹背景',pic='common/head_frame_bg.png',},
		{offset={y=195,x=117,},name='txt_weapon',scale={y=0.85,x=0.85,},comment='武器',pic='2.2.hero_info/txt_weapon.png',},
		{offset={y=114,x=118,},name='txt_equipment',scale={y=0.85,x=0.85,},comment='防具',pic='2.2.hero_info/txt_equipment.png',},
		{offset={y=32,x=118,},name='txt_hourse',scale={y=0.85,x=0.85,},comment='马匹',pic='2.2.hero_info/txt_hourse.png',},
		{offset={y=195,x=117,},name='eq_icon_1',scale={y=0.85,x=0.85,},comment='武器框',btn={scale=0.85,p='common/head_color_01.png',d='',n='common/head_color_01.png',},pic='common/head_color_01.png',},
		{offset={y=114,x=118,},name='eq_icon_2',scale={y=0.85,x=0.85,},comment='防具框',btn={scale=0.85,p='common/head_color_01.png',d='',n='common/head_color_01.png',},pic='common/head_color_01.png',},
		{offset={y=32,x=118,},name='eq_icon_3',scale={y=0.85,x=0.85,},comment='马匹框',btn={scale=0.85,p='common/head_color_01.png',d='',n='common/head_color_01.png',},pic='common/head_color_01.png',},
		{offset={y=-126,x=18,},name='exp_bar',progress={fg='2.2.hero_info/exp_bar_front.png',percent=10,ptype=1,},comment='经验条',pic='2.2.hero_info/exp_bar_bg.png',},
	}
	local txtList={
		{txt='1/10',name='level_info_value',align=1,offset={y=-51,x=-56,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='99999',name='blood_value',align=1,offset={y=-51,x=97,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='99999',name='atk_value',align=1,offset={y=-88,x=-62,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='99999',name='def_value',align=1,offset={y=-88,x=99,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='9999/10000',name='exp_value',align=1,offset={y=-126,x=20,},atlas={fnt='fnt/num16_img.fnt',},},
	}
	return spriteList,txtList
end