function HeroUpgradePerviewUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},comment='标题',name='title_txt',pic='4.2.HeroUpgradePerview/title_hero_upgrade.png',},
		{offset={y=-44,x=0,},name='info_option',comment='吞噬武将背景',pic='4.2.HeroUpgradePerview/show_info_bg.png',},
		{offset={y=-142,x=0,},comment='预览背景',name='select_herolist_bg',pic='4.2.HeroUpgradePerview/select_herolist_bg.png',},
		{offset={y=60,x=110,},comment='预览属性背景',name='info_bg',pic='2.2.hero_info/info_bg.png',},
		{offset={y=-77,x=-157,},comment='进阶材料',name='txt_font_label',pic='4.2.HeroUpgradePerview/txt_font_label.png',},
		{offset={y=-141,x=-160,},name='head_bg11',scale={y=0.85,x=0.85,},comment='hero_1',pic='common/head_frame_bg.png',},
		{offset={y=-141,x=-52,},name='head_bg22',scale={y=0.85,x=0.85,},comment='hero_2',pic='common/head_frame_bg.png',},
		{offset={y=-141,x=55,},name='head_bg33',scale={y=0.85,x=0.85,},comment='hero_3',pic='common/head_frame_bg.png',},
		{offset={y=-141,x=162,},name='head_bg44',scale={y=0.85,x=0.85,},comment='hero_4',pic='common/head_frame_bg.png',},
		
		{offset={y=-141,x=-160,},name='head_bg1',scale={y=0.85,x=0.85,},btn={scale=0.85,p='common/head_color_01.png',d='',n='common/head_color_01.png',},comment='hero_1',pic='common/head_color_01.png',},
		{offset={y=-141,x=-55,},name='head_bg2',scale={y=0.85,x=0.85,},btn={scale=0.85,p='common/head_color_01.png',d='',n='common/head_color_01.png',},comment='hero_2',pic='common/head_color_01.png',},
		{offset={y=-141,x=55,},name='head_bg3',scale={y=0.85,x=0.85,},btn={scale=0.85,p='common/head_color_01.png',d='',n='common/head_color_01.png',},comment='hero_3',pic='common/head_color_01.png',},
		{offset={y=-141,x=160,},name='head_bg4',scale={y=0.85,x=0.85,},btn={scale=0.85,p='common/head_color_01.png',d='',n='common/head_color_01.png',},comment='hero_4',pic='common/head_color_01.png',},
		
		{offset={y=127,x=23,},name='hp',comment='hp',pic='common/icon_blood.png',},
		{offset={y=91,x=23,},name='atk',comment='atk',pic='common/icon_atk.png',},
		{offset={y=54,x=23,},name='def',comment='def',pic='common/icon_def.png',},
		{offset={y=17,x=23,},name='skill',hide=1,comment='skill',pic='common/icon_skill.png',},
		{offset={y=59,x=-104,},comment='武将卡牌背景',name='hero_pic_bg',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},pic='common/unknown_card.png',},
		{offset={y=-242,x=12,},name='button_txt_normal_upgrade',comment='普通进阶',btn={p='common/button194_red_pressed.png',d='',n='common/button194_red_normal.png',},pic='4.2.HeroUpgradePerview/button_txt_upgrade.png',},
		{offset={y=-310,x=0,},name='tip_bg',comment='条目背景',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='99999',name='txt_blood_from',align=0,offset={y=127,x=43,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='+99999',name='txt_blood_to',align=0,offset={y=127,x=129,},atlas={fnt='fnt/add_num_16.fnt',},},
		{txt='99999',name='txt_atk_from',align=0,offset={y=92,x=43,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='+99999',name='txt_atk_to',align=0,offset={y=92,x=129,},atlas={fnt='fnt/add_num_16.fnt',},},
		{txt='99999',name='txt_def_from',align=0,offset={y=57,x=43,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='+99999',name='txt_def_to',align=0,offset={y=57,x=129,},atlas={fnt='fnt/add_num_16.fnt',},},
		{txt='技能技一',name='skill_txt_1',color={b=255,g=255,r=255,},align=0,offset={y=19,x=47,},size=15,},
		{txt='技能技二',name='skill_txt_2',color={b=255,g=255,r=255,},align=0,offset={y=19,x=133,},size=15,},
		{txt='技能技三',name='skill_txt_3',color={b=255,g=255,r=255,},align=0,offset={y=-10,x=47,},size=15,},
		{txt='技能技四',name='skill_txt_4',color={b=255,g=255,r=255,},align=0,offset={y=-10,x=133,},size=15,},
		{txt='需要4张  白色武将卡片  作为进阶材料',name='show_info_txt',align=1,color={r=235,g=187,b=46,},offset={y=-310,x=0,},zorder=2,size=15,},
	}
	return spriteList,txtList
end