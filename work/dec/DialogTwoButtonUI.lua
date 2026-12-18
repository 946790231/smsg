function DialogTwoButtonUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},comment='对话框背景',name='pop_bg',pic='common/small_dialog_bg.png',},
		{offset={y=124,x=0,},name='title',comment='标题',pic='dialog/normal_title.png',},
		{offset={y=-81,x=-88,},comment='确定按钮',name='dialog_ok_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='',},
		{offset={y=-81,x=87,},comment='取消按钮',name='dialog_close_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='',},
		{offset={y=118,x=185,},comment='关闭按钮',name='dialog_top_close_btn',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
	}
	local txtList={
		{txt='提示信息提示信息提示信息提示信息提示信',name='dialog_msg_txt',dimension={w=350,h=120,},align=1,color={r=51,g=23,b=6,},offset={y=0,x=0,},size=24,},
	}
	return spriteList,txtList
end