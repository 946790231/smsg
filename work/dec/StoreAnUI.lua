function StoreAnUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=231,x=-1,},comment='标题',name='title_txt',pic='8.1.Recharge/recharge_button_txt_img_title.png',},
		{offset={y=65,x=2,},name='recharge_first_bg',comment='首冲框背景',pic='8.1.Recharge/recharge_first_bg.png',},
		{offset={y=-6,x=19,},comment='标题',name='recharge_txt1',pic='8.1.Recharge/recharge_txt1.png',},
		{offset={y=-235,x=-10,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-235,x=-172,},name='head_icon',item=1,comment='条目头像框',pic='common/iconbox.png',},
		{offset={y=-235,x=-171,},name='task_icon',item=1,comment='条目头像',pic='8.1.Recharge/recharge_icon_0.png',},
		{offset={y=-235,x=-171,},name='head_frame',item=1,comment='商品图片框',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-225,x=136,},name='rechage_do',comment='充值',item=1,pic='common/button94_normal.png',},
		{offset={y=-225,x=136,},name='rechage_text',comment='充值',item=1,pic='8.1.Recharge/recharge_txt_img_title.png',},
		{offset={y=30,x=-5,},name='rechage_get',comment='领取按钮',btn={p='common/button94_pressed.png',d='common/button94_disable.png',n='common/button94_normal.png',},pic='8.1.Recharge/btn_get_txt.png',},
		{offset={y=238,x=-168,},name='back_btn',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-43,x=-6,},name='see_vip',comment='按钮',btn={p='8.1.Recharge/btn_seevip_pressed.png',d='',n='8.1.Recharge/btn_seevip_noraml.png',},pic='8.1.Recharge/seevip_txt.png',},
	}
	local txtList={
		{txt='额外再送',name='item_value',align=0,color={r=255,g=255,b=255,},offset={y=-245,x=-109,},item=1,size=18,},
		{txt='5000元宝',name='item_name',align=0,color={r=255,g=255,b=255,},offset={y=-220,x=-109,},item=1,size=18,},
		{txt='充值金额',size=20,name='item_money',offset={y=-218,x=5,},align=0,item=1,color={r=92,g=54,b=33,},hide=1,},
	}
	local scroll_info={item_h=106,direction=1,y=113,item_w=425,view_w=425,item_bg='listItem_bg',view_h=212,x=20,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end