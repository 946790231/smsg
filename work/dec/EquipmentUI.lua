function EquipmentUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='弹出层背景',name='pop_bg',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=168,},name='button_sell',comment='出售按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='6.equiment/equimentsell_Label.png',},
		{offset={y=230,x=0,},comment='标题：装备信息',name='title_equiment',pic='6.equiment/equiment_Label_y.png',},
		{offset={y=170,x=0,},comment='凹槽',name='task_panel2_1',pic='common/page_bottom_bg.png',},
		{offset={y=-230,x=-10,},name='listItem_bg',comment='列表背景',item=1,pic='common/list_item_normal.png',},
		{offset={y=-230,x=-168,},name='listData_bg',comment='列表图片',item=1,pic='common/iconbox.png',},
		{offset={y=-230,x=-168,},name='head_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-202,x=36,},name='name_bg',item=1,comment='名称',pic='common/list_item_label.png',},
		{offset={y=-253,x=148,},name='updata_pre_btn',comment='按钮',item=1,pic='common/button94_pressed.png',},
		{offset={y=-253,x=148,},name='updata_dis_btn',comment='按钮灰色',item=1,pic='common/button94_disable.png',},
		{offset={y=-253,x=148,},name='updata_pre',comment='强化',item=1,pic='6.equiment/equ_upgrade_btn.png',},
		{offset={y=-253,x=148,},name='updata_zhuLing',comment='注灵',item=1,pic='SmeltingFurnace/ZhuLingUI/zhuling_btn_txt.png',},
		{offset={y=-253,x=148,},name='open_tool_btn',comment='按钮',hide=1,item=1,pic='common/button94_pressed.png'},
		{offset={y=-253,x=148,},name='open_tool',comment='打开',hide=1,item=1,pic='6.equiment/open_tool.png'},
		{offset={y=-253,x=50,},name='upgrade_pre_btn',comment='按钮',item=1,pic='common/button94_purple_pre.png',},
		{offset={y=-253,x=50,},name='upgrade_dis_btn',comment='按钮灰色',item=1,pic='common/button94_disable.png',},
		{offset={y=-253,x=50,},name='upgrade_pre',comment='进阶',item=1,pic='6.2.equiment/button_txt_dexterous.png',},
		{offset={y=-310,x=0,},comment='底部消息框',name='bottom_info',zorder=5,pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='佛母子龙刀刀',name='equi_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-202,x=-108,},size=16,},
		{txt='攻击+',name='info_to_txt',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-230,x=-115,},size=16,},
		{txt='已装备',name='in_value',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-256,x=-115,},size=16,},
		{txt='100',name='atck_value',align=0,color={b=255,g=255,r=255,},item=1,offset={y=-230,x=-71,},size=16,},
		{txt='曹操',name='hero_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-256,x=-62,},size=16,},
		{txt='没有符合条件的装备',name='show_none_txt',align=1,color={b=255,g=255,r=255,},offset={y=-50,x=0,},size=18,},
		{txt='装备',name='info_label',offset={y=-310,x=-44,},color={r=255,g=204,b=51,},align=0,zorder=5,size=16,},
		{txt='0000/10000',name='info_value',offset={y=-310,x=-10,},color={r=255,g=204,b=51,},align=0,zorder=5,size=16,},
		{txt='3000',atlas={fnt='fnt/num_yellow.fnt',},name='num_txt',offset={y=-203,x=70,},align=1,item=1,zorder=1,hide=1,},
		{txt='十十十十十十十十十十十十',size=16,name='des_txt',hide=1,item=1,color={r=255,g=255,b=255,},offset={y=-244,x=-114,},align=0,dimension={w=200,h=40+10,},},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=20,view_h=420,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end