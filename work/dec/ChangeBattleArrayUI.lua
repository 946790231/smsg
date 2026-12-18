function ChangeBattleArrayUIPanelData()
	local spriteList={
		{offset={y=-15,x=0,},comment='bg',name='change_battle_bottom_bg',pic='9.2.HeroPerFight/change_battle_bottom_bg.png',},
		{offset={y=-20,x=0,},name='pic_hero_bg',comment='背景',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='back_btn',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题',pic='9.2.HeroPerFight/title_battle_layout.png',},
		{offset={y=-44,x=0,},name='fight_main_bg',comment='战斗背景',pic='9.2.HeroPerFight/change_bg.png',hide=1},
		{offset={y=-165,x=1,},name='fight_result_bg',comment='奖励物品背景',pic='9.2.HeroPerFight/fight_result_bg.png',},
		{offset={y=-103,x=-134,},name='fight_result_perview',comment='战斗可能获得',pic='9.2.HeroPerFight/fight_result_perview.png',},
		{offset={y=90,x=-130,},name='hero_bg1',comment='卡牌背景1',pic='9.2.HeroPerFight/unknow_bg.png',},
		{offset={y=90,x=0,},name='hero_bg2',comment='卡牌背景2',pic='9.2.HeroPerFight/unknow_bg.png',},
		{offset={y=90,x=130,},name='hero_bg3',comment='卡牌背景3',pic='9.2.HeroPerFight/unknow_bg.png',},
		{offset={y=-66,x=-131,},name='hero_bg4',comment='卡牌背景4',pic='9.2.HeroPerFight/unknow_bg.png',},
		{offset={y=-66,x=0,},name='hero_bg5',comment='卡牌背景5',pic='9.2.HeroPerFight/unknow_bg.png',},
		{offset={y=-66,x=130,},name='hero_bg6',comment='卡牌背景6',pic='9.2.HeroPerFight/unknow_bg.png',},
		{offset={y=90,x=-130,},name='name1',comment='卡牌背景1',pic='9.2.HeroPerFight/left_1_img.png',},
		{offset={y=90,x=0,},name='name2',comment='卡牌背景2',pic='9.2.HeroPerFight/center_1_img.png',},
		{offset={y=90,x=130,},name='name3',comment='卡牌背景3',pic='9.2.HeroPerFight/right_1_img.png',},
		{offset={y=-66,x=-131,},name='name4',comment='卡牌背景4',pic='9.2.HeroPerFight/left_2_img.png',},
		{offset={y=-66,x=0,},name='name5',comment='卡牌背景5',pic='9.2.HeroPerFight/center_2_img.png',},
		{offset={y=-66,x=130,},name='name6',comment='卡牌背景6',pic='9.2.HeroPerFight/right_2_img.png',},
		{offset={y=-165,x=-202,},comment='箭头左',name='arrow_left',zorder=1,pic='events/arrow_left.png',},
		{offset={y=-165,x=203,},comment='箭头右',name='arrow_right',zorder=1,pic='events/arrow_right.png',},
		{offset={y=-214,x=0,},name='button_txt_sure',comment='确定',btn={p='common/button194_red_pressed.png',d='',n='common/button194_red_normal.png',},pic='pk/btn_txt_go_to_fight.png',},
		{offset={y=-164,x=-160,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox_small.png',},
	}
	local txtList={
	}
	local scroll_info={item_h=91,direction=0,view_w=392,y=197,x=44,view_h=91,item_w=75,}
	
	return spriteList,txtList,scroll_info
end