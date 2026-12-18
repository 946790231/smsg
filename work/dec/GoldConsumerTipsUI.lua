function GoldConsumerTipsUIPanelData()
	local spriteList={
		{offset={y=34,x=1,},name='pop_bg',comment='弹出层背景',pic='common/dialog_small_bg.png',},
		{offset={y=162,x=0,},name='title_fight',comment='标题',pic='common/yuan_bao_xiao_fei.png',},
		{offset={y=158,x=185,},name='button_cancel',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-49,x=-2,},name='button_extends',comment='确认',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/sure_txt.png',},
		{offset={y=19,x=-54,},name='icon_gold',comment='元宝',pic='common/icon_gold.png',},
	}
	local txtList={
		{txt='主公,您确定消费？',name='hero_detail',align=0,color={r=51,g=23,b=6,},offset={y=62,x=-85,},size=21,},
		{txt='2000',name='gold_num',align=1,atlas={fnt='fnt/num_24.fnt',},offset={y=22,x=19,},size=20,},
	}
	return spriteList,txtList
end