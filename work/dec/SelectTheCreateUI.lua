function SelectTheCreateUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},name='pop_bg',comment='对话框背景',pic='common/mid_dialog_bg.png',},
		{offset={y=160,x=0,},comment='标题',name='title',pic='SmeltingFurnace/need_create_title.png',},
		{offset={y=37,x=0,},comment='神器按钮',name='artifact_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='SmeltingFurnace/artifact_btn_txt.png',},
		{offset={y=-38,x=0,},comment='神铠按钮',name='godArmor_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='SmeltingFurnace/godArmor_btn_txt.png',},
		{offset={y=-114,x=0,},comment='神驹按钮',name='godHorse_btn',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='SmeltingFurnace/godHorse_btn_txt.png',},
		{offset={y=153,x=182,},comment='关闭按钮',name='dialog_top_close_btn',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
	}
	local txtList={
		{txt='选择一个你想打造的类型',name='desc',align=1,color={b=6,g=23,r=51,},offset={y=98,x=0,},size=20,},
	}
	return spriteList,txtList
end