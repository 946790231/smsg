function HelpUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=227,x=-2,},name='title_txt',comment='标题',pic='10.UIHelp/help_txt_img.png',},
		{offset={y=176,x=-97,},name='sound_txt',comment='声音开关',zorder=1,pic='10.UIHelp/sound_txt.png',},
		{offset={y=173,x=136,},name='sound_close_txt_img',comment='声音开关',zorder=1,pic='10.UIHelp/sound_close_txt_img.png',},
		{offset={y=177,x=28,},name='sound_open_txt_img',comment='声音开关',zorder=1,pic='10.UIHelp/sound_open_txt_img.png',},
		{offset={y=176,x=101,},comment='声音',name='sound_btn_close',pic='common/select_normal.png',},
		{offset={y=176,x=-12,},comment='声音',name='sound_btn_open',pic='common/select_normal.png',},
		{offset={y=176,x=-12,},comment='声音',name='sound_btn_tab',pic='common/select_pressed.png',},
		{offset={y=107,x=0,},name='notice_btn',comment='公告',btn={p='common/long_btn_selected.png',d='common/long_btn_normal.png',n='common/long_btn_normal.png',},pic='10.UIHelp/latestnews_txt.png',},
		{offset={y=21,x=0,},name='csfaq_btn',comment='攻略',btn={p='common/long_btn_selected.png',d='common/long_btn_normal.png',n='common/long_btn_normal.png',},pic='10.UIHelp/raiders_txt.png',},
		{offset={y=-64,x=0,},name='activation_btn',comment='激活码',btn={p='common/long_btn_selected.png',d='common/long_btn_normal.png',n='common/long_btn_normal.png',},pic='10.UIHelp/activation_txt.png',},
		{offset={y=-150,x=0,},name='exit_btn',comment='退出',btn={p='common/long_btn_selected.png',d='common/long_btn_normal.png',n='common/long_btn_normal.png',},pic='10.UIHelp/exit_txt.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end