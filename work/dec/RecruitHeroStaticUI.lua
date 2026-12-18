function RecruitHeroStaticUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},name='pop_bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=270,x=0,},name='title_material',comment='标题：武将信息',pic='2.2.hero_info/title_hero.png',},
		{offset={y=171,x=107,},name='shuxing_bg',comment='属性背景',pic='common/info_2_bg.png',},
		{offset={y=209,x=62,},name='attribute_txt',comment='属性图片',pic='2.2.hero_info/heroinfo_txt1.png',},
		{offset={y=49,x=107,},name='detail_bg',comment='描述背景',pic='common/info_2_bg.png',},
		{offset={y=110,x=-89,},name='pic_bg',comment='图片背景',pic='common/unknown_card.png',},
		{offset={y=-100,x=0,},name='hero_att_bg',comment='武将属性',pic='common/hero_att_bg.png',},
		{offset={y=-238,x=-5,},name='button_txt_close',comment='按钮关闭',btn={p='common/button124_red_pressed.png',d='',n='common/button124_red_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		{txt='等级:',name='level_info_txt',color={b=33,g=54,r=92,},align=0,offset={y=187,x=45,},size=15,},
		{txt='血:',name='blood_txt',color={b=33,g=54,r=92,},align=0,offset={y=167,x=45,},size=15,},
		{txt='攻:',name='atk_txt',color={b=33,g=54,r=92,},align=0,offset={y=147,x=45,},size=15,},
		{txt='防:',name='def_txt',color={b=33,g=54,r=92,},align=0,offset={y=127,x=45,},size=15,},
		{txt='',name='level_info_value',color={b=33,g=54,r=92,},align=0,offset={y=187,x=85,},size=16,},
		{txt='',name='blood_value',color={b=33,g=54,r=92,},align=0,offset={y=167,x=70,},size=16,},
		{txt='',name='atk_value',color={b=33,g=54,r=92,},align=0,offset={y=147,x=70,},size=16,},
		{txt='',name='def_value',color={b=33,g=54,r=92,},align=0,offset={y=127,x=70,},size=16,},
		{txt='传说中的武器，传闻是创造这个世界的一个SB的GM锁使用的武器',name='txt_detail',size=14,color={r=92,g=54,b=33,},offset={y=-17,x=38,},align=0,dimension={w=140,h=230,},},
		{txt='普通技能：落石 - 攻击敌军单体',name='txt_source_title',item=1,color={b=255,g=255,r=255,},align=0,offset={y=-165,x=-184,},size=14,},
	}
	local scroll_info={item_h=23,direction=1,view_w=396,y=220,x=56,view_h=160,item_w=380,}
	
	return spriteList,txtList,scroll_info
end