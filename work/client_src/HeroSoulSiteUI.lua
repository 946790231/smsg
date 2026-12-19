function HeroSoulSiteUIPanelData()
	local spriteList={
		{offset={y=33,x=0,},comment='弹出层背景',hide=0,name='pop_bg',pic='common/dialog_small_bg.png',},
		{offset={y=161,x=0,},name='title_fight',comment='标题：战斗。。',pic='heroSoul/select.png',},
		{offset={y=156,x=185,},name='button_cancel',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-62,x=1,},name='button_sure',comment='确定',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
		{offset={y=79,x=-160,},name='btn_unselect_1',comment='未选择',btn={p='common/select_normal.png',d='',n='common/select_normal.png',},pic='',},
		{offset={y=79,x=-160,},name='btn_select_1',comment='选择',btn={p='common/select_pressed.png',d='',n='common/select_pressed.png',},pic='',},
		{offset={y=79,x=27,},name='btn_unselect_2',comment='未选择',btn={p='common/select_normal.png',d='',n='common/select_normal.png',},pic='',},
		{offset={y=79,x=27,},name='btn_select_2',comment='选择',btn={p='common/select_pressed.png',d='',n='common/select_pressed.png',},pic='',},
		{offset={y=22,x=-160,},name='btn_unselect_3',comment='未选择',btn={p='common/select_normal.png',d='',n='common/select_normal.png',},pic='',},
		{offset={y=22,x=-160,},name='btn_select_3',comment='选择',btn={p='common/select_pressed.png',d='',n='common/select_pressed.png',},pic='',},
		{offset={y=22,x=27,},name='btn_unselect_4',comment='未选择',btn={p='common/select_normal.png',d='',n='common/select_normal.png',},pic='',},
		{offset={y=22,x=27,},name='btn_select_4',comment='选择',btn={p='common/select_pressed.png',d='',n='common/select_pressed.png',},pic='',},
	}
	local txtList={
		{txt='绿色品质及以上',name='site_1',align=0,color={b=6,g=23,r=51,},offset={y=75,x=-141,},size=18,},
		{txt='蓝色品质及以上',name='site_2',align=0,color={b=6,g=23,r=51,},offset={y=75,x=47,},size=18,},
		{txt='紫色品质及以上',name='site_2',align=0,color={b=6,g=23,r=51,},offset={y=19,x=-141,},size=18,},
		{txt='橙色品质及以上',name='site_2',align=0,color={b=6,g=23,r=51,},offset={y=18,x=47,},size=18,},
	}
	return spriteList,txtList
end