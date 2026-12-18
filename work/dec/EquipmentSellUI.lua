function EquipmentSellUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='pop_bg',comment='弹出层背景',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='button_EquipmentSellcancel',comment='取消按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/cancel_txt.png',},
		{offset={y=238,x=168,},name='button_EquipmentSellsure',comment='确定按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/sure_txt.png',},
		{offset={y=230,x=0,},comment='标题：装备出售',name='title_equiment',pic='6.1.equimentsell/equimentSell_Label.png',},
		{offset={y=170,x=0,},name='task_panel2_1',comment='凹槽',pic='common/page_bottom_bg.png',},
		{offset={y=168,x=-161,},comment='武器按钮',name='task_weapon',btn={p='6.equiment/arms_Label_y.png',d='6.equiment/arms_Label_y.png',n='6.equiment/arms_Label_g.png',},pic='',},
		{offset={y=168,x=0,},comment='防具按钮',name='task_armor',btn={p='6.equiment/armor_Label_y.png',d='6.equiment/armor_Label_y.png',n='6.equiment/armor_Label_g.png',},pic='',},
		{offset={y=168,x=161,},comment='马匹按钮',name='task_horses',btn={p='6.equiment/horse_Label_y.png',d='6.equiment/horse_Label_y.png',n='6.equiment/horse_Label_g.png',},pic='',},
		{offset={y=-230,x=-10,},name='listItem_bg',comment='列表背景',item=1,pic='common/list_item_normal.png',},
		{offset={y=-202,x=36,},name='name_bg',item=1,comment='名称',pic='common/list_item_label.png',},
		{offset={y=-230,x=-168,},name='listData_bg',comment='列表图片',item=1,pic='common/iconbox.png',},
		{offset={y=-230,x=-168,},name='head_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-256,x=171,},name='unselect_btn',item=1,comment='选择框',pic='common/select_normal.png',},
		{offset={y=-256,x=171,},name='select_btn',item=1,comment='选择框',pic='common/select_pressed.png',},
		{offset={y=-310,x=0,},name='sellInfo',comment='出售框',pic='common/bottom_tips_bg.png',zorder=2},
		{offset={y=-275,x=0,},name='all_select',comment='全选',btn={p='2.1.hero/btn_all_select_pressed.png',d='',n='2.1.hero/btn_all_select_normal.png',},zorder=1,pic='2.1.hero/txt_all_select.png',},
		{offset={y=-275,x=0,},name='all_cancel',pic='2.1.hero/txt_cancel_select.png',comment='取消',zorder=1,hide=1,},
	}
	local txtList={
		{txt='佛母子龙刀',name='equi_name',color={b=255,g=255,r=255,},align=0,offset={y=-202,x=-108,},item=1,size=16,},
		{txt='攻击+',name='info_to_txt',color={b=255,g=255,r=255,},align=0,offset={y=-230,x=-114,},item=1,size=16,},
		{txt='价格:',name='list_name',color={b=255,g=255,r=255,},align=0,offset={y=-256,x=-116,},item=1,size=16,},
		{txt='已装备',name='in_value',color={b=255,g=255,r=255,},align=0,offset={y=-256,x=17,},item=1,size=16,},
		{txt='100',name='atck_value',align=0,offset={y=-230,x=-71,},item=1,size=16,color={b=255,g=255,r=255,}},
		{txt='555',name='pric_value',align=0,offset={y=-256,x=-76,},item=1,size=16,color={b=255,g=255,r=255,}},
		{txt='曹操',name='hero_name',color={b=255,g=255,r=255,},align=0,offset={y=-256,x=70,},item=1,size=16,},
		{txt='没有符合条件的装备',name='show_none_txt',align=1,color={b=255,g=255,r=255,},offset={y=-50,x=0,},size=18,},
		{txt='出售信息',name='sellInfoText',color={r=255,g=204,b=51,},align=1,offset={y=-310,x=0,},size=16,zorder=2},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',view_h=420,x=20,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end