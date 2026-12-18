function HeroUpdatePerviewUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},comment='标题',name='title_txt',pic='3.1hero_update/heroUpdate_Label.png',},
		{offset={y=-44,x=0,},comment='吞噬武将背景',name='info_option',pic='4.2.HeroUpgradePerview/show_info_bg.png',},
		{offset={y=-142,x=0,},name='info_yulan_bar',comment='预览背景',pic='4.2.HeroUpgradePerview/select_herolist_bg.png',},
		{offset={y=60,x=110,},name='info_yulan',comment='预览属性背景',pic='2.2.hero_info/info_bg.png',},
		{offset={y=-77,x=-146,},name='txt_font_label',comment='吞噬的进阶武将',pic='3.3heroupdatePre/txt_font_label.png',},
		{offset={y=124,x=24,},name='gold',scale={y=0.85,x=0.85,},comment='gold',pic='common/icon_coin.png',},
		{offset={y=86,x=24,},name='hp',comment='hp',pic='common/icon_blood.png',},
		{offset={y=53,x=24,},name='atk',comment='atk',pic='common/icon_atk.png',},
		{offset={y=18,x=25,},name='def',comment='def',pic='common/icon_def.png',},
		{offset={y=-18,x=34,},name='exp',comment='exp',pic='common/icon_exp.png',},
		{offset={y=-242,x=12,},name='start_update',comment='开始提升按钮',btn={p='common/button194_red_pressed.png',d='common/button194_red_normal.png',n='common/button194_red_normal.png',},pic='3.3heroupdatePre/starUpdate_Label.png',},
		{offset={y=60,x=-103,},comment='武将卡牌背景',name='hero_pic_bg',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},pic='common/unknown_card.png',},
		{offset={y=-17,x=122,},name='hero_exp_progress',progress={fg='1.home/hero_exp_fg.png',percent=10,ptype=1,},comment='武将升级经验进度条',pic='1.home/hero_exp_bg.png',},
		{offset={y=-143,x=201,},name='arrow_next1',comment='小箭头',pic='1.home/arrow_next.png',},
		{offset={y=-143,x=-201,},comment='小箭头',flip={x=1,},name='arrow_next2',pic='1.home/arrow_next.png',},
	}
	local txtList={
		{txt='99999',name='txt_blood_from',align=0,offset={y=88,x=43,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='+99999',name='txt_blood_to',align=0,offset={y=88,x=129,},atlas={fnt='fnt/add_num_16.fnt',},},
		{txt='99999',name='txt_atk_from',align=0,offset={y=54,x=43,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='+99999',name='txt_atk_to',align=0,offset={y=54,x=129,},atlas={fnt='fnt/add_num_16.fnt',},},
		{txt='99999',name='txt_def_from',align=0,offset={y=24,x=43,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='+99999',name='txt_def_to',align=0,offset={y=24,x=129,},atlas={fnt='fnt/add_num_16.fnt',},},
		{txt='-99999',name='txt_silver',align=0,offset={y=122,x=44,},atlas={fnt='fnt/red_num_16.fnt',},},
		{txt='30/300',name='hero_exp_info',align=1,offset={y=-19,x=129,},atlas={fnt='fnt/add_num_16.fnt',},},
	}
	return spriteList,txtList
end