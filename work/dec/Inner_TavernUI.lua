function Inner_TavernUIPanelData()
	local spriteList={

		{offset={y=-81,x=-1,},comment='酒馆背景框',name='innne_bg',pic='8.tavern/tevern_inner_bg.png',},
		{offset={y=-190,x=-153,},name='item1_buy',comment='市井偶遇-1',btn={p='8.tavern/buy_one_pressed.png',d='8.tavern/buy_no.png',n='8.tavern/buy_one_normal.png',},pic='8.tavern/immediate_recruited_img.png',},
		{offset={y=-190,x=0,},name='item2_buy',comment='广交豪杰-1',btn={p='8.tavern/buy_one_pressed.png',d='8.tavern/buy_no.png',n='8.tavern/buy_one_normal.png',},pic='8.tavern/immediate_recruited_img.png',},
		{offset={y=-190,x=155,},name='item3_buy',comment='大摆筵席-1',btn={p='8.tavern/buy_one_pressed.png',d='8.tavern/buy_no.png',n='8.tavern/buy_one_normal.png',},pic='8.tavern/immediate_recruited_img.png',},
		{offset={y=-255,x=-153,},name='item1_buy10',comment='市井偶遇-2',btn={p='8.tavern/buy_nine_pressed.png',d='8.tavern/buy_no.png',n='8.tavern/buy_nine_normal.png',},pic='8.tavern/buy_ten_normal_txt.png',},
		{offset={y=-255,x=0,},name='item2_buy10',comment='广交豪杰-2',btn={p='8.tavern/buy_nine_pressed.png',d='8.tavern/buy_no.png',n='8.tavern/buy_nine_normal.png',},pic='8.tavern/buy_ten_normal_txt.png',},
		{offset={y=-255,x=155,},name='item3_buy10',comment='大摆筵席-2',btn={p='8.tavern/buy_nine_pressed.png',d='8.tavern/buy_no.png',n='8.tavern/buy_nine_normal.png',},pic='8.tavern/buy_ten_normal_txt.png',},
		{offset={y=-121,x=-153,},comment='银币',name='item1_corn_1',pic='common/icon_coin_small.png',},
		{offset={y=-150,x=-153,},comment='银币',name='item1_corn_2',pic='common/icon_coin_small.png',},
		{offset={y=-124,x=15,},comment='金币',name='item2_corn_1',pic='common/icon_gold_small.png',},
		{offset={y=-149,x=16,},comment='金币',name='item2_corn_2',pic='common/icon_gold_small.png',},
		{offset={y=-122,x=167,},comment='金币',name='item3_corn_1',pic='common/icon_gold_small.png',},
		{offset={y=-147,x=168,},comment='金币',name='item3_corn_2',pic='common/icon_gold_small.png',},
		{offset={y=91,x=9,},comment='免费冷却时间',name='item2_limit_time',pic='8.tavern/free_recruited_time_img.png',},
		{offset={y=91,x=163,},comment='免费冷却时间',name='item3_limit_time',pic='8.tavern/free_recruited_time_img.png',},
		{offset={y=-40,x=-2,},comment='低级别开放',hide=1,name='item2_low_level',pic='8.tavern/low_level_img.png',},
		{offset={y=-26,x=153,},comment='低级别开放',hide=1,name='item3_low_level',pic='8.tavern/low_level_img.png',},
		{offset={y=-310,x=0,},name='tip_bg',comment='条目背景',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='X1',name='x1_1',align=0,offset={y=-123,x=-191,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='X9',name='x9_1',align=0,offset={y=-152,x=-190,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='X1',name='x1_2',align=0,offset={y=-124,x=-24,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='X9',name='x9_2',align=0,offset={y=-149,x=-24,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='X1',name='x1_3',align=0,offset={y=-122,x=127,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='X9',name='x9_3',align=0,offset={y=-147,x=127,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='1000',name='gold1_ingot_1',align=0,offset={y=-122,x=-141,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='10',name='gold2_ingot_1',align=0,offset={y=-125,x=27,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='50',name='gold3_ingot_1',align=0,offset={y=-123,x=184,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='9000',name='gold1_ingot_2',align=0,offset={y=-153,x=-140,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='90',name='gold2_ingot_2',align=0,offset={y=-148,x=29,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='430',name='gold3_ingot_2',align=0,offset={y=-148,x=182,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='00:00:00',name='limit_cooltime_2',align=0,offset={y=74,x=-17,},atlas={fnt='fnt/num_brown_img.fnt',},},
		{txt='00:00:00',name='limit_cooltime_3',align=0,offset={y=74,x=137,},atlas={fnt='fnt/num_brown_img.fnt',},},
		{txt='',name='show_info_txt',align=1,color={r=235,g=187,b=46,},offset={y=-310,x=0,},zorder=2,size=15,},
	}
	return spriteList,txtList
end