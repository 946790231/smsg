function StoreBnUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=155,x=-8,},name='listItem_bg_',comment='背景',pic='common/list_item_normal_bg.png',},
		{offset={y=231,x=-3,},comment='标题',name='title_txt',pic='8.1.Recharge/recharge_button_txt_img_title.png',},
		{offset={y=151,x=-58,},name='recharge_txt2',hide=1,comment='标题',pic='8.1.Recharge/recharge_txt2.png',},
		{offset={y=152,x=-110,},comment='标题',name='recharge_txt10',pic='8.1.Recharge/recharge_txt10.png',},
		{offset={y=150,x=-82,},name='icon_vip3',comment='标题',pic='8.tavern/VIP.png',},
		{offset={y=-225,x=-9,},name='listItem_bg',item=1,comment='背景',pic='common/list_item_normal.png',},
		{offset={y=-225,x=-172,},name='head_icon',item=1,comment='头像',pic='common/iconbox.png',},
		{offset={y=-225,x=-171,},name='task_icon',item=1,comment='头像',pic='8.1.Recharge/recharge_icon_0.png',},
		{offset={y=-225,x=-171,},name='head_frame',item=1,comment='商品图片框',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-225,x=136,},name='rechage_do',comment='充值',item=1,pic='common/button94_normal.png',},
		{offset={y=-225,x=136,},name='rechage_text',comment='充值',item=1,pic='8.1.Recharge/recharge_txt_img_title.png',},
		{offset={y=238,x=-168,},name='back_btn',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=159,x=99,},name='see_vip',comment='查看VIP特权',btn={p='8.1.Recharge/btn_seevip_pressed.png',d='',n='8.1.Recharge/btn_seevip_noraml.png',},pic='8.1.Recharge/seevip_txt.png',},
	}
	local txtList={
		{txt='3',name='vip2_value',align=1,offset={y=150,x=-47,},atlas={fnt='fnt/num_24.fnt',},},
		{txt='4',name='vip3_value',align=1,offset={y=126,x=99,},atlas={fnt='fnt/num_24.fnt',},},
		{txt='5000',name='take_num',align=1,atlas={fnt='fnt/num_18_white.fnt',},offset={y=124,x=-106,},},
		{txt='额外再送',name='item_value',color={b=255,g=255,r=255,},align=0,item=1,offset={y=-235,x=-109,},size=18,},
		{txt='5000元宝',name='item_name',color={b=255,g=255,r=255,},align=0,item=1,offset={y=-210,x=-109,},size=18,},
		{txt='充值金额',hide=1,name='item_money',align=0,color={b=33,g=54,r=92,},item=1,offset={y=-218,x=5,},size=20,},
	}
	local scroll_info={item_h=106,direction=1,y=120,item_w=425,view_w=425,item_bg='listItem_bg',view_h=375,x=20,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end