function SendMsgUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},comment='对话框背景',name='pop_bg',pic='common/mid_dialog_bg.png',},
		{offset={y=161,x=0,},name='title',comment='标题',pic='dialog/sendMsgTitle.png',},
		{offset={y=-115,x=0,},comment='确定按钮',name='dialog_ok_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
		{offset={y=153,x=185,},comment='关闭按钮',name='dialog_top_close_btn',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=10,x=0,},name='input_bg',comment='背景',pic='war/input_bg.png',},
		{offset={y=70,x=0,},name='pop_txt',input={max_length = 20,place_holder='可在此输入您想说的话，最多可输入20个文字',pic='war/input.png',},comment='输入框',pic='war/input.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end