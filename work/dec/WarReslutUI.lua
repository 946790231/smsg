function WarReslutUIPanelData()
	local spriteList={
		{offset={y=35,x=0,},comment='背景',name='dialog_small_bg',pic='common/dialog_small_bg.png',},
		{offset={y=62,x=0,},name='bg_1',comment='背景3',pic='pvp/bg_1.png',},
		{offset={y=163,x=0,},name='fight_title',comment='背景2',pic='pvp/fight_title.png',},
		{offset={y=20,x=1,},name='bg_4',comment='背景4',pic='war/fight_result.png',},
		{offset={y=158,x=183,},comment='退出',name='exit',btn={d='',p='common/button_close_pressed.png',n='common/button_close_normal.png',},pic='',},
		{offset={y=-48,x=0,},comment='确定',name='sure',btn={d='',p='common/button174_pressed.png',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		{txt='提示信息提示信息提示信息提示信息提示信',name='dialog_msg_txt',dimension={w=300,h=120,},align=1,color={r=51,g=23,b=6,},offset={y=38,x=0,},size=24,},
		{offset={y=19,x=22,},comment='999',align=0,atlas={fnt='fnt/num26_yellow_img.fnt',},name='win_num',txt='60',},
	}
	return spriteList,txtList
end