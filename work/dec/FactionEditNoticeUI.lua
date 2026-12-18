function FactionEditNoticeUIPanelData()
	local spriteList={
		{offset={y=-12,x=-1,},comment='弹出层背景',name='dialog_bg',pic='common/small_dialog_bg.png',},
		{offset={y=117,x=-1,},comment='标题',name='title',pic='faction/gang/title.png',},
		{offset={y=41,x=-2,},comment='请输入公告',name='activation_desc',pic='faction/gang/tips.png',},
		{offset={y=-25,x=-1,},name='input_txt',input={place_holder='请输入公告',pic='10.UIHelp/activation_input_bg.png',},comment='输入框',pic='10.UIHelp/activation_input_bg.png',},
		{offset={y=112,x=182,},name='button_cancel',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-110,x=-1,},name='button_go_get',comment='确认',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end