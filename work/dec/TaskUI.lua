function TaskUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=227,x=0,},name='title_txt',comment='标题',pic='5.UITask/task_txt_img.png',},
		{offset={y=-230,x=-10,},name='listItem_bg',item=1,comment='背景',pic='common/list_item_normal.png',},
		{offset={y=-230,x=-170,},name='task_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-230,x=-170,},name='head_icon',item=1,comment='头像框',pic='common/head_color_01.png',},
		{offset={y=-200,x=35,},name='name_bg',item=1,comment='名称背景',pic='common/equ_info_bg.png',},
		{offset={y=-250,x=140,},name='task_statu_bg',comment='任务完成度',item=1,pic='common/button94_normal.png',},
		{offset={y=-250,x=140,},name='task_statu',comment='任务完成度',item=1,pic='5.UITask/get_task_txt_img.png',},
	}
	local txtList={
		{txt='任务名字',name='list_name',align=0,color={r=255,g=255,b=255,},offset={y=-200,x=-110,},item=1,size=16,},
		{txt='拿下荆州',item=1,align=0,color={r=255,g=255,b=255,},name='dis_value',offset={y=-230,x=-110,},size=16,},
		{txt='完成度:',item=1,align=0,color={r=255,g=255,b=255,},name='get_task',offset={y=-255,x=-110,},size=16,},
		{txt='1/1',name='task_value',align=0,atlas={fnt='fnt/task_unfinished_num.fnt',},item=1,offset={y=-256,x=-47,},},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=20,view_h=485,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end