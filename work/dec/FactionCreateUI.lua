function FactionCreateUIPanelData()
	local spriteList={
		{offset={y=40,x=0,},name='pop_bg',comment='对话框背景',pic='common/small_dialog_bg.png',},
		{offset={y=165,x=0,},comment='标题',name='title',pic='faction/gang/createFaction_txt.png',},
		{offset={y=33,x=108,},comment='确定按钮',name='dialog_ok_btn',btn={p='common/button94_purple_pre.png',d='',n='common/button94_purple_nor.png',},pic='common/sure_txt.png',},
		{offset={y=160,x=185,},comment='关闭按钮',name='dialog_top_close_btn',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=31,x=-50,},name='input_txt',input={place_holder='请输入帮派名',pic='faction/kuang_220_47.png',},comment='输入框',pic='faction/kuang_220_47.png',},
	}
	local txtList={
		{txt='提示:创建帮派需要消耗建帮令x1，1000000银币',name='dialog_msg_txt',size=20,align=0,offset={y=45,x=-152,},color={b=6,g=23,r=51,},dimension={w=300,h=120,},},
		{txt='名字不能超过八个中文长度',name='dialog_tip_txt',align=0,color={b=6,g=23,r=51,},offset={y=-20,x=-152,},size=20,},
	}
	return spriteList,txtList
end