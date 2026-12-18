function FactionUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题',pic='faction/title.png',},
		{offset={y=243,x=-168,},name='button_back',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end