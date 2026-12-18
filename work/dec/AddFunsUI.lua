function AddFunsUIPanelData()
	local spriteList={
		{offset={y=15,x=-2,},name='addstrength_text_bg',comment='礼包内容背景',pic='invite/bg.png',},
		{offset={y=37,x=3,},name='mineInvite_bg',comment='我的邀请ID背景',pic='events/addFuns_ask_txt.png',},
		{offset={y=-256,x=-5,},name='listItem_bg',item=1,comment='任务背景',pic='invite/list_item_normal.png',},
		{offset={y=-256,x=148,},name='task_statu_bg',comment='任务完成度',item=1,pic='common/button94_normal.png',},
		{offset={y=-256,x=149,},name='task_statu',comment='任务完成度',item=1,pic='5.UITask/get_task_txt_img.png',},
		{offset={y=-246,x=-174,},name='listData_bg',comment='列表图片',item=1,pic='invite/iconbox.png',},
		{offset={y=-244,x=-173,},name='task_icon',item=1,comment='头像',pic='invite/head_img_normal.png',},
		{offset={y=-30,x=153,},name='fzan',comment='新浪微博按钮',btn={p='common/fzan_btn_press.png',d='common/fzan_btn_normal.png',n='common/fzan_btn_normal.png',},pic='',},
	}
	local txtList={
		{txt='1/3',name='task_value',align=1,atlas={fnt='fnt/num_18_double.fnt',},offset={y=-287,x=-90,},item=1,},
		{txt='名称名称名',name='list_name',item=1,align=1,offset={y=-295,x=-175,},color={b=255,g=255,r=255,},size=12,},
		{txt='邀请玩家有一名达到40级',dimension={w=191,h=100,},name='dis_value',align=0,color={b=255,g=255,r=255,},offset={y=-265,x=-120,},item=1,size=20,},
	}
	local scroll_info={item_h=115,direction=1,y=90,item_w=460,view_w=460,item_bg='listItem_bg',x=10,view_h=240,bar={x_offset=0,},}
	
	return spriteList,txtList,scroll_info
end