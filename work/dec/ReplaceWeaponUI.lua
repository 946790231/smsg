function ReplaceWeaponUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='back_btn',comment='返回',btn={p='common/left_btn_pressed.png',d='common/left_btn.png',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-226,x=-5,},name='listItem_bg',comment='列表背景',item=1,pic='common/list_item_normal.png',},
		{offset={y=-200,x=40,},name='list_item_label',item=1,comment='名称背景',pic='common/list_item_label.png',},
		{offset={y=-226,x=-165,},name='listData_bg',comment='列表图片',item=1,pic='common/iconbox.png',},
		{offset={y=-226,x=-165,},name='head_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-244,x=145,},name='button94_normal',item=1,comment='更换',pic='common/button94_normal.png',},
		{offset={y=-244,x=146,},name='exchange',item=1,comment='更换',pic='common/exchange.png',},
		{offset={y=-244,x=146,},name='equiment',item=1,comment='装备',pic='common/equiment.png',},
	}
	local txtList={
		{txt='佛母子龙刀',name='list_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-199,x=-103,},size=16,},
		{txt='攻击+',name='fight_txt',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-228,x=-115,},size=16,},
		{txt='已装备',name='do_fight',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-250,x=-115,},size=16,},
		{txt='100',name='fight_value',offset={y=-229,x=-68,},align=0,color={r=255,g=255,b=255,},item=1,size=16,},
		{txt='曹操',name='hero_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-250,x=-64,},size=16,},
		{txt='没有符合条件的装备',name='show_none_txt',align=1,color={r=255,g=255,b=255,},offset={y=-50,x=0,},size=18,},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=20,view_h=485,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end