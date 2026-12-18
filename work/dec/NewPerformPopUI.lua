function NewPerformPopUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},comment='对话框背景',name='pop_bg',pic='common/small_dialog_bg.png',},
		{offset={y=124,x=0,},comment='标题：新功能',name='title_new_perform',pic='dialog/normal_title.png',},
		{offset={y=118,x=184,},name='button_txt_close',comment='按钮取消',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-81,x=5,},name='button_txt_goto',comment='按钮马上前往',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='dialog/dialog_goto_pic.png',},
	}
	local txtList={
		{txt='主公,要开启新地图的话,需要',name='txt_msg_1',color={b=33,g=54,r=92,},align=1,offset={y=30,x=0,},size=20,},
		{txt='完成当前所有征讨关卡哟！',name='txt_msg_2',color={b=33,g=54,r=92,},align=1,offset={y=-1,x=-8,},size=20,},
	}
	return spriteList,txtList
end