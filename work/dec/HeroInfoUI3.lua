function HeroInfoUI3PanelData()
	local spriteList={
		{offset={y=23,x=0,},name='pop_bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=65,x=111,},name='detail_bg',comment='描述背景',pic='common/info_2_bg.png',},
		{offset={y=123,x=-63,},name='pic_bg',comment='图片背景',pic='common/unknown_card.png',},
		{offset={y=-81,x=0,},name='hero_att_bg',comment='武将属性',pic='common/hero_att_bg.png',},
		{offset={y=282,x=0,},name='title_material',comment='标题：武将信息',pic='2.2.hero_info/title_hero.png',},
		{offset={y=142,x=111,},name='level_bg',comment='等级背景',pic='common/showinfo_bg.png',},
		{offset={y=223,x=111,},name='hp_bg',comment='血背景',pic='common/showinfo_bg.png',},
		{offset={y=169,x=111,},name='atk_bg',comment='攻击背景',pic='common/showinfo_bg.png',},
		{offset={y=196,x=111,},name='def_bg',comment='防御背景',pic='common/showinfo_bg.png',},
		{offset={y=224,x=76,},name='level',comment='等级',pic='common/level_img.png',},
		{offset={y=195,x=69,},name='hp',comment='血',pic='common/icon_blood.png',},
		{offset={y=168,x=70,},name='atk',comment='攻击',pic='common/icon_atk.png',},
		{offset={y=141,x=72,},name='def',comment='防御',pic='common/icon_def.png',},
		{offset={y=277,x=185,},name='button_close',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-201,x=0,},name='button_zhaomu',comment='招募',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='events/btn_txt_zhaomu.png',},
		{offset={y=-201,x=-117,},name='button_up',comment='升级',btn={p='common/button110_pressed.png',d='common/button110_disable.png',n='common/button110_normal.png',},pic='2.2.hero_info/button_txt_update.png',},
		{offset={y=-201,x=-1,},name='button_extends',comment='转承',btn={p='common/button110_pressed.png',d='common/button110_disable.png',n='common/button110_normal.png',},pic='heroExtends/tradition_txt.png',},
		{offset={y=-201,x=115,},name='button_upgrade',comment='进阶',btn={p='common/button110_pressed.png',d='common/button110_disable.png',n='common/button110_normal.png',},pic='2.2.hero_info/button_txt_upgrade.png',},
	}
	local txtList={
		{txt='1/10',name='level_info_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=223,x=132,},size=16,},
		{txt='99999',name='blood_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=196,x=129,},size=16,},
		{txt='99999',name='atk_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=170,x=128,},size=16,},
		{txt='99999',name='def_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=143,x=128,},size=16,},
		{txt='传说中的武器，传闻是创造这个世界的一个SB的GM锁使用的武器',name='txt_detail',size=14,color={r=92,g=54,b=33,},offset={y=61,x=55,},align=0,dimension={w=122,h=118,},},
		{txt='普通技能：落石 - 攻击敌军单体',name='txt_source_title',item=1,color={b=255,g=255,r=255,},align=0,offset={y=-152,x=-167,},size=14,},
	}
	local scroll_info={item_h=23,direction=1,view_w=396,y=238,x=56,view_h=162,item_w=380,}
	
	return spriteList,txtList,scroll_info
end