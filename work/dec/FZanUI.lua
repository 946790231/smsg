function FZanUIPanelData()
	local spriteList={
		{offset={y=34,x=-1,},comment='弹出层背景',pic='common/dialog_small_bg.png',name='pop_bg',},
		{offset={y=54,x=-1,},comment='背景',name='pop_bg',pic='pk/bg.png',},
		{offset={y=155,x=184,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=160,x=-1,},comment='title',name='title',pic='zan/title.png',},
		{offset={y=51,x=0,},comment='txt_des',name='txt_des',pic='zan/txt_des.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end