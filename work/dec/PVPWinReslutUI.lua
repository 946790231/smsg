function PVPWinReslutUIPanelData()
	local spriteList={
		{offset={y=107,x=0,},name='icon_coin_small',comment='阳光',pic='pvp/win_sun.png',},
		{offset={y=35,x=0,},comment='背景',name='dialog_small_bg',pic='common/dialog_small_bg.png',},
		{offset={y=46,x=0,},name='fail',comment='背景3',pic='pvp/bg_3.png',},
		{offset={y=163,x=0,},name='win_title',comment='标题',pic='pvp/win_title.png',},
		{offset={y=46,x=18,},name='txt_bg',comment='文字背景',pic='pvp/txt_bg.png',},
		{offset={y=48,x=-64,},name='icon_coin',comment='银币',pic='common/icon_coin.png',},
		{offset={y=158,x=183,},comment='退出',name='exit',btn={d='',p='common/button_close_pressed.png',n='common/button_close_normal.png',},pic='',},
		{offset={y=-48,x=0,},comment='确定',name='sure',btn={d='',p='common/button174_pressed.png',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		{offset={y=45,x=-25,},comment='999',align=0,atlas={fnt='fnt/num_16_white_new.fnt',},name='win_num',txt='999',},
	}
	return spriteList,txtList
end