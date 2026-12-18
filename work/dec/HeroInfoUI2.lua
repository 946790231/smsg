function HeroInfoUI2PanelData()
	local spriteList={
		{offset={y=20,x=0,},name='pop_bg',hide=1,comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=65,x=111,},comment='描述背景',name='detail_bg',pic='common/info_2_bg.png',},
		{offset={y=123,x=-63,},comment='图片背景',name='pic_bg',pic='common/unknown_card.png',},
		{offset={y=-81,x=0,},comment='武将属性',name='hero_att_bg',pic='common/hero_att_bg.png',},
		{offset={y=282,x=0,},comment='标题：武将信息',name='title_material',pic='2.2.hero_info/title_hero.png',},
		{offset={y=142,x=111,},comment='等级背景',name='level_bg',pic='common/showinfo_bg.png',},
		{offset={y=223,x=111,},comment='血背景',name='hp_bg',pic='common/showinfo_bg.png',},
		{offset={y=169,x=111,},comment='攻击背景',name='atk_bg',pic='common/showinfo_bg.png',},
		{offset={y=196,x=111,},comment='防御背景',name='def_bg',pic='common/showinfo_bg.png',},
		{offset={y=224,x=76,},comment='等级',name='level',pic='common/level_img.png',},
		{offset={y=195,x=69,},comment='血',name='hp',pic='common/icon_blood.png',},
		{offset={y=168,x=70,},comment='攻击',name='atk',pic='common/icon_atk.png',},
		{offset={y=141,x=72,},comment='防御',name='def',pic='common/icon_def.png',},
		{offset={y=277,x=185,},name='button_close',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-201,x=-89,},name='button_out',comment='下阵',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='2.2.hero_info/out_from_array.png',},
		{offset={y=-201,x=90,},name='button_replace',comment='更换',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='2.2.hero_info/replace.png',},
	}
	local txtList={
		{txt='1/10',name='level_info_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=223,x=132,},size=16,},
		{txt='99999',name='blood_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=196,x=129,},size=16,},
		{txt='99999',name='atk_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=170,x=128,},size=16,},
		{txt='99999',name='def_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=143,x=128,},size=16,},
		{txt='传说中的武器，传闻是创造这个世界的一个SB的GM锁使用的武器',name='txt_detail',dimension={w=122,h=118,},color={b=33,g=54,r=92,},align=0,offset={y=61,x=55,},size=14,},
		{txt='普通技能：落石 - 攻击敌军单体',name='txt_source_title',item=1,color={r=255,g=255,b=255,},offset={y=-150,x=-165,},align=0,size=14,},
	}
	local scroll_info={item_h=23,direction=1,view_w=396,item_w=380,x=56,view_h=160,y=220,}
	
	return spriteList,txtList,scroll_info
end