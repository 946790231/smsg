function IndentureUIPanelData()
	local spriteList={
		{offset={y=-91,x=-1,},comment='bottom_bg',hide=1,name='bottom_bg',pic='events/suipian_bg.png',},
		{offset={y=67,x=185,},comment='刷新武将按钮背景',name='refresh_bg',pic='events/refresh_bg.png',},
		{offset={y=55,x=178,},comment='需求元宝',scale={y=0.6,x=0.6,},name='refresh_gold',pic='events/gold.png',},
		{offset={y=-262,x=3,},name='go_zm',comment='招募',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='events/btn_txt_zhaomu.png',},
		{offset={y=68,x=131,},name='refresh_hero',comment='刷新武将',btn={p='events/refresh_pressed.png',d='events/refresh_normal.png',n='events/refresh_normal.png',},pic='',},
		{offset={y=78,x=193,},comment='刷新武将',name='refresh_font',pic='events/refresh.png',},
		{offset={y=-214,x=-27,},comment='碎片',name='no_item_bg_1',pic='events/icon_suipian.png',},
		{offset={y=-272,x=-211,},comment='碎片',name='no_item_bg_2',pic='events/icon_suipian.png',},
		{offset={y=-274,x=-171,},name='residue',comment='剩余',pic='events/residue.png',},
		{offset={y=-188,x=0,},name='card_bottom_bg',comment='',pic='events/card_bottom_bg.png',},
		{offset={y=-310,x=0,},comment='条目背景',name='tip_bg',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='10',name='need_num',align=0,atlas={fnt='fnt/num_18_white.fnt',},offset={y=-218,x=-17,},size=14,},
		{txt='23',name='need_gold',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=55,x=194,},size=14,},
		{txt='120',name='own_num',align=0,atlas={fnt='fnt/num_18_white.fnt',},offset={y=-275,x=-149,},size=14,},
		{txt='每周一凌晨0点刷新武将',name='refresh_time',color={r=255,g=255,b=255,},align=1,offset={y=-310,x=0,},size=15,},
	}
	return spriteList,txtList
end