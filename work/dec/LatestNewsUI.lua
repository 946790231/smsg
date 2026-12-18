function LatestNewsUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},name='pop_bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=260,x=0,},name='title_material',comment='标题',pic='latestnews/news_title_img.png',},
		{offset={y=253,x=185,},name='button_txt_sure',comment='按钮确定',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
	}
	local txtList={
	}
	return spriteList,txtList
end