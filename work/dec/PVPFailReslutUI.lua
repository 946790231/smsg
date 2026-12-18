function PVPFailReslutUIPanelData()
	local spriteList={
		{offset={y=35,x=0,},name='dialog_small_bg',comment='背景',pic='common/dialog_small_bg.png',},
		{offset={y=62,x=0,},comment='背景3',name='bg_1',pic='pvp/bg_1.png',},
		{offset={y=163,x=0,},comment='背景2',name='fight_title',pic='pvp/fight_title.png',},
		{offset={y=81,x=0,},comment='失败',name='fail',pic='pvp/fail.png',},
		{offset={y=24,x=18,},name='txt_bg',comment='文字背景',pic='pvp/txt_bg.png',},
		{offset={y=25,x=-64,},comment='银币',name='icon_coin',pic='common/icon_coin.png',},
		{offset={y=158,x=183,},comment='退出',name='exit',btn={d='',p='common/button_close_pressed.png',n='common/button_close_normal.png',},pic='',},
		{offset={y=-48,x=0,},comment='确定',name='sure',btn={d='',p='common/button174_pressed.png',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		{offset={y=24,x=-26,},comment='999',align=0,txt='999',name='win_num',atlas={fnt='fnt/num_16_white_new.fnt',},},
	}
	return spriteList,txtList
end