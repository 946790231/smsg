function PVPUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},comment='背景高亮',name='bg_lig',pic='pvp/bg_lig.png',},
		{offset={y=380,x=-49,},comment='时间',name='time',pic='pvp/time.png',},
		{offset={y=277,x=0,},comment='背景',name='win_bg',pic='pvp/win_bg.png',},
		{offset={y=279,x=-196,},comment='连胜榜背景',name='title_bg',pic='pvp/title_bg.png',},
		{offset={y=279,x=-196,},comment='连胜榜',name='title',pic='pvp/title.png',},
		{offset={y=-24,x=-1,},comment='背景',name='record_bg',pic='pvp/record_bg.png',},
		{offset={y=-342,x=0,},comment='个人信息',name='info_bg',pic='pvp/info_bg.png',},
		{offset={y=-261,x=-170,},comment='鼓舞',name='cheer',btn={d='pvp/left_btn_dis.png',p='pvp/left_btn_pressed.png',n='pvp/left_btn.png',},pic='',},
		{offset={y=-334,x=172,},comment='退出',name='exit',btn={d='pvp/pvp_disable.png',p='pvp/pvp_pressed.png',n='pvp/pvp_normal.png',},pic='pvp/exit.png',},
		{offset={y=-334,x=56,},comment='取消',name='cancel',btn={d='pvp/pvp_disable.png',p='pvp/pvp_pressed.png',n='pvp/pvp_normal.png'},pic='pvp/cancel.png'},
		{offset={y=-334,x=56,},comment='参战',name='fight',btn={d='pvp/pvp_disable.png',p='pvp/pvp_pressed.png',n='pvp/pvp_normal.png',},pic='pvp/fight.png',},
		{offset={y=-259,x=171,},comment='个人',name='persnal',btn={d='pvp/page_pressed.png',p='pvp/page_pressed.png',n='pvp/page_normal.png',},pic='',},
		{offset={y=-259,x=63,},comment='全部',name='all',btn={d='pvp/page_pressed.png',p='pvp/page_pressed.png',n='pvp/page_normal.png',},pic='',},
		{offset={y=-256,x=62,},comment='全部战报',name='all_normal',pic='pvp/all_normal.png',},
		{offset={y=-256,x=62,},comment='全部战报',name='all_pressed',pic='pvp/all_pressed.png',},
		{offset={y=-256,x=169,},comment='个人战报',name='personal_normal',pic='pvp/personal_normal.png',},
		{offset={y=-256,x=169,},comment='个人战报',name='personal_pressed',pic='pvp/personal_pressed.png',},
	}
	local txtList={
		{offset={y=378,x=25,},comment='倒计时',txt='00:00:00',align=0,name='time_text',atlas={fnt='fnt/num_18_LV.fnt',},size=18,},
		{offset={y=-261,x=-170,},comment='鼓舞x10',txt='鼓舞x10',align=1,name='wugu_text',atlas={fnt='fnt/num_18_white.fnt',},size=18,},
		{offset={y=-321,x=-82,},comment='用户名称',txt='用户名称',align=1,name='name_text',color={r=255,g=255,b=255,},size=18,},
		{offset={y=-382,x=-117,},comment='999',txt='999',align=0,name='win_num1',color={r=255,g=255,b=255,},size=18,},
		{offset={y=-382,x=46,},comment='999',txt='999',align=0,name='win_num2',color={r=255,g=255,b=255,},size=18,},
		{offset={y=-382,x=178,},comment='999',txt='999',align=0,name='win_num3',color={r=255,g=255,b=255,},size=18,},
		{offset={y=-205,x=-220,},txt='用户昵称',comment='用户昵称',item=1,color={r=255,g=241,b=9,},name='list_name1',align=0,size=18,},
		{offset={y=-205,x=-247,},txt='',comment='击败了',item=1,color={r=255,g=255,b=255,},name='list_desc1',align=0,size=18,},
		{offset={y=-205,x=-155,},txt='用户昵称',comment='用户昵称',item=1,color={r=9,g=197,b=255,},name='list_name2',align=0,size=18,},
		{offset={y=-205,x=-247,},txt='',comment='，已',item=1,color={r=255,g=255,b=255,},name='list_desc2',align=0,size=18,},
		{offset={y=-205,x=-247,},txt='',comment='2',item=1,color={r=255,g=24,b=24,},name='list_num1',align=0,size=18,},
		{offset={y=-205,x=-247,},txt='',comment='连杀',item=1,color={r=255,g=255,b=255,},name='list_desc3',align=0,size=18,},
		{offset={y=-251,x=-92,},comment='武将属性',txt='武将属性',color={r=255,g=255,b=255,},name='general_text',align=0,size=18,},
		{offset={y=-271,x=-94,},comment='提升',txt='提升',align=0,name='update_text',color={r=255,g=255,b=255,},size=18,},
		{offset={y=-271,x=-60,},comment='',txt='0%',align=0,name='update_vale',atlas={fnt='fnt/num_14_img.fnt',},size=18,},
		{offset={y=-350,x=-129,},comment='人头数',txt='击杀数：',align=0,name='head_tip',color={r=255,g=255,b=255,},size=18,},
		{offset={y=-350,x=-60,},comment='人头数',txt='',align=0,name='head_num',atlas={fnt='fnt/num_14_img.fnt',},size=18,},
	}
	local scroll_info={item_h=30,direction=1,y=175,item_w=425,view_w=425,item_bg='listItem_bg',view_h=400,x=20,item_focus_pic='common/list_item_normal_bg.png',bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end