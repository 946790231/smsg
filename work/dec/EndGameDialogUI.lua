function EndGameDialogUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},name='pop_bg',comment='对话框背景',pic='common/small_dialog_bg.png',},
		{offset={y=124,x=0,},comment='标题',name='title',pic='dialog/exitgame_txt.png',},
		{offset={y=-87,x=-90,},comment='确定按钮',name='dialog_ok_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/exit_yes.png',},
		{offset={y=-87,x=90,},comment='再玩一会儿按钮',name='dialog_close_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/exit_no.png',},
	}
	local txtList={
		{txt='亲，真的要退出游戏么？',name='dialog_msg_txt',size=20,align=1,offset={y=0,x=0,},color={b=6,g=23,r=51,},dimension={w=350,h=90,},},
	}
	return spriteList,txtList
end