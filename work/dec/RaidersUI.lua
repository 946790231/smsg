function RaidersUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='背景',name='task_panel1',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='layer_back',comment='返回',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=230,x=0,},comment='攻略标题',name='task_panel2',pic='10.UIHelp/raiders_img.png',},
		{offset={y=-40,x=-0,},comment='攻略',name='task_panel_bg',pic='latestnews/raiders_bg.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end