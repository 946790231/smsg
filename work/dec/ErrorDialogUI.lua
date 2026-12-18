function ErrorDialogUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},name='pop_bg',comment='对话框背景',pic='common/small_dialog_bg.png',},
		{offset={y=125,x=0,},comment='标题',name='title',pic='dialog/normal_title.png',},
		{offset={y=-92,x=0,},comment='确定按钮',name='dialog_ok_btn_bg',pic='common/button174_normal.png',},
		{offset={y=-92,x=0,},comment='确定按钮',name='dialog_ok_btn',pic='common/button_txt_sure.png',},
	}
	local txtList={
		{txt='提示信息',name='dialog_msg_txt',size=24,align=1,offset={y=-6,x=0,},color={b=6,g=23,r=51,},dimension={w=350,h=90,},},
	}
	return spriteList,txtList
end