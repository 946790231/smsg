function SelectEquipmentUpgradeUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='pop_bg',pic='common/pop_setting_bg.png',comment='弹出层背景',hide=1,},
		{offset={y=230,x=0,},comment='标题：选择装备强化',name='title_equiment',pic='6.3equiment/updateEquiment_Label.png',},
		{offset={y=238,x=-168,},name='button_txt_strengthen',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=170,x=0,},name='task_panel2_1',comment='凹槽',pic='common/tab_bg.png',},
		{offset={y=168,x=-159,},comment='所有按钮',name='task_all',btn={p='6.equiment/all_Label_y.png',d='6.equiment/all_Label_y.png',n='6.equiment/all_Label_g.png',},pic='',},
		{offset={y=168,x=-78,},comment='武器按钮',name='task_weapon',btn={p='6.equiment/arms_Label_y.png',d='6.equiment/arms_Label_y.png',n='6.equiment/arms_Label_g.png',},pic='',},
		{offset={y=168,x=4,},comment='防具按钮',name='task_armor',btn={p='6.equiment/armor_Label_y.png',d='6.equiment/armor_Label_y.png',n='6.equiment/armor_Label_g.png',},pic='',},
		{offset={y=168,x=87,},comment='马匹按钮',name='task_horses',btn={p='6.equiment/horse_Label_y.png',d='6.equiment/horse_Label_y.png',n='6.equiment/horse_Label_g.png',},pic='',},
		{offset={y=168,x=164,},comment='材料按钮',name='task_material',btn={p='6.equiment/material_Label_y.png',d='6.equiment/material_Label_y.png',n='6.equiment/material_Label_g.png',},pic='',},
		{offset={y=-240,x=-2,},name='listItem_bg',pic='common/list_item_normal.png',item=1,comment='列表背景',hide=1,},
		{offset={y=-237,x=-169,},name='listData_bg',comment='列表图片',item=1,pic='common/iconbox.png',},
		{offset={y=-208,x=36,},name='name_bg',item=1,comment='名称',pic='common/list_item_label.png',},
		{offset={y=-238,x=-169,},name='head_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-205,x=2,},name='star_1',item=1,comment='星1',pic='common/gray_star.png',},
		{offset={y=-205,x=26,},name='star_2',item=1,comment='星2',pic='common/gray_star.png',},
		{offset={y=-205,x=50,},name='star_3',item=1,comment='星3',pic='common/gray_star.png',},
		{offset={y=-205,x=74,},name='star_4',item=1,comment='星4',pic='common/gray_star.png',},
		{offset={y=-205,x=98,},name='star_5',item=1,comment='星5',pic='common/gray_star.png',},
	}
	local txtList={
		{txt='装备名称',name='equi_name',color={b=2,g=255,r=14,},align=0,offset={y=-208,x=-109,},item=1,size=20,},
		{txt='攻击+',name='info_to_txt',color={b=255,g=255,r=255,},align=0,offset={y=-237,x=-116,},item=1,size=14,},
		{txt='等级要求:',name='list_name',color={b=255,g=255,r=255,},align=0,offset={y=-240,x=-77,},item=1,size=14,},
		{txt='已装备',name='in_value',color={b=255,g=255,r=255,},align=0,offset={y=-264,x=12,},item=1,size=14,},
		{txt='100',name='atck_value',align=0,offset={y=-241,x=-19,},item=1,atlas={fnt='fnt/num16_img.fnt',},},
		{txt='5级',name='elev_value',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=-264,x=-41,},item=1,},
		{txt='曹操',name='hero_name',color={b=2,g=255,r=14,},align=0,offset={y=-264,x=56,},item=1,size=14,},
	}
	local scroll_info={item_h=95,direction=1,y=125,item_w=415,view_w=420,item_bg='listItem_bg',x=25,view_h=415,bar={x_offset=5,},}
	
	return spriteList,txtList,scroll_info
end