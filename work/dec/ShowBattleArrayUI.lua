function ShowBattleArrayUIPanelData()
	local spriteList={
		{offset={y=22,x=0,},name='big_dialog_bg',comment='主背景',pic='common/big_dialog_bg.png',},
		{offset={y=284,x=0,},name='title_txt',comment='标题',pic='7.UIBattleArray/battlearray_txt_img.png',},
		{offset={y=123,x=0,},name='top_info_bg',comment='主背景',pic='7.UIBattleArray/top_info_bg.png',},
		{offset={y=-160,x=113,},name='bottom_info_bg',comment='主背景',pic='7.UIBattleArray/bottom_info_bg.png',},
		{offset={y=-83,x=112,},comment='武将卡牌',name='hero_card_frame_1',pic='common/showinfo_bg.png',},
		{offset={y=-55,x=111,},comment='武将卡牌',name='hero_card_frame_2',pic='common/showinfo_bg.png',},
		{offset={y=-29,x=111,},comment='武将卡牌',name='hero_card_frame_3',pic='common/showinfo_bg.png',},
		{offset={y=-2,x=111,},comment='武将卡牌',name='hero_card_frame_4',pic='common/showinfo_bg.png',},
		{offset={y=232,x=99,},comment='武将卡牌',name='hero_card_frame_5',pic='common/showinfo_bg.png',},
		{offset={y=232,x=-72,},comment='武将卡牌',name='hero_card_frame_6',pic='common/showinfo_bg.png',},
		{offset={y=-106,x=-64,},comment='武将卡牌',name='card_bg',pic='common/card_bg.png',},
		{offset={y=-105,x=-63,},comment='武将卡牌',name='hero_card_bg',pic='common/unknown_card.png',},
		{offset={y=161,x=-110,},name='head_bg1',comment='头像背景',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='common/iconbox_small.png',},
		{offset={y=161,x=-1,},name='head_bg2',comment='头像背景',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='common/iconbox_small.png',},
		{offset={y=161,x=108,},name='head_bg3',comment='头像背景',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='common/iconbox_small.png',},
		{offset={y=73,x=-109,},name='head_bg4',comment='头像背景',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='common/iconbox_small.png',},
		{offset={y=73,x=-2,},name='head_bg5',comment='头像背景',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='common/iconbox_small.png',},
		{offset={y=73,x=108,},name='head_bg6',comment='头像背景',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='common/iconbox_small.png',},
		{offset={y=280,x=185,},name='button_txt_sure',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=233,x=-148,},comment='ID:',name='ID',pic='1.userInfoDetail/ID.png',},
		{offset={y=233,x=17,},comment='昵称:',name='user_info_name',pic='1.userInfoDetail/user_info_name.png',},
		{offset={y=-1,x=72,},comment='level_img',name='level_img',pic='common/level_img.png',},
		{offset={y=-31,x=70,},comment='血:',name='blood_txt',pic='common/icon_blood.png',},
		{offset={y=-57,x=70,},comment='攻:',name='fight_txt',pic='common/icon_atk.png',},
		{offset={y=-84,x=70,},comment='防:',name='attect_txt',pic='common/icon_def.png',},
	}
	local txtList={
		{txt='2/30',name='level_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-2,x=98,},},
		{txt='1',name='blood_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-30,x=98,},},
		{txt='2',name='fight_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-56,x=98,},},
		{txt='3',name='attect_value',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-84,x=98,},},
		{txt='12345678',name='player_id_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=232,x=-73,},},
		{txt='组合技能1',name='jineng_1',color={b=33,g=54,r=92,},align=0,offset={y=-134,x=58,},size=16,},
		{txt='组合技能2',name='jineng_2',color={b=33,g=54,r=92,},align=0,offset={y=-152,x=58,},size=16,},
		{txt='组合技能3',name='jineng_3',color={b=33,g=54,r=92,},align=0,offset={y=-172,x=58,},size=16,},
		{txt='组合技能4',name='jineng_4',color={b=33,g=54,r=92,},align=0,offset={y=-190,x=58,},size=16,},
		{txt='组合技能5',name='jineng_5',color={b=33,g=54,r=92,},align=0,offset={y=-207,x=58,},size=16,},
		{txt='昵称昵称昵称',name='nickname_txt',offset={y=233,x=101,},color={b=255,g=255,r=255,},comment='昵称',align=1,size=16,},
	}
	local scroll_info={item_h=63,direction=0,view_w=395,y=490,x=42,view_h=91,item_w=66,}
	
	return spriteList,txtList,scroll_info
end