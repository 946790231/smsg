function HandbookUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='task_panel1',comment='背景',pic='common/pop_setting_bg.png',},
		{offset={y=218,x=-193,},name='layer_back',comment='返回',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=215,x=0,},name='task_panel2',comment='图鉴',pic='10.UIHelp/handbook_Label_y.png',},
		{offset={y=-75,x=-7,},name='handbook_bg',comment='bg',pic='common/handbook_bg.png',},
		{offset={y=155,x=-7,},name='task_panel2_1',comment='凹槽',pic='common/tab_bg.png',},
		{offset={y=156,x=-177,},name='task_weiguo',comment='魏国按钮',btn={p='common/small_card_normal.png',d='',n='common/small_card_normal.png',},pic='',},
		{offset={y=156,x=-92,},name='task_shuguo',comment='蜀国按钮',btn={p='common/small_card_normal.png',d='',n='common/small_card_normal.png',},pic='',},
		{offset={y=156,x=-8,},name='task_wuguo',comment='吴国按钮',btn={p='common/small_card_normal.png',d='',n='common/small_card_normal.png',},pic='',},
		{offset={y=156,x=75,},name='task_qunxiong',comment='群雄按钮',btn={p='common/small_card_normal.png',d='',n='common/small_card_normal.png',},pic='',},
		{offset={y=156,x=160,},name='task_zhuangbei',comment='装备按钮',btn={p='common/small_card_normal.png',d='',n='common/small_card_normal.png',},pic='',},
		{offset={y=156,x=-177,},name='task_weiguo_g',comment='魏国文字',pic='common/small_card_selected.png',},
		{offset={y=156,x=-178,},name='task_weiguo_y',comment='魏国文字',pic='10.UIHelp/button_activity_txt.png',},
		{offset={y=156,x=-92,},name='task_shuguo_y',comment='蜀国文字',pic='10.UIHelp/button_activity_txt.png',},
		{offset={y=156,x=-8,},name='task_wuguo_y',comment='吴国文字',pic='10.UIHelp/button_activity_txt.png',},
		{offset={y=156,x=75,},name='task_qunxiong_y',comment='群雄文字',pic='10.UIHelp/button_activity_txt.png',},
		{offset={y=156,x=160,},name='task_zhuangbei_y',comment='装备文字',pic='10.UIHelp/button_activity_txt.png',},
		{offset={y=-216,x=-155,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox.png',},
	}
	local txtList={
	}
	local scroll_info={item_h=95,direction=1,grid={line_count=4,},y=140,item_w=100,view_w=425,item_bg='head_bg',item_focus_pic='common/head_img_clicked.png',x=15,view_h=385,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end