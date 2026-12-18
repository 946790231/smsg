function RepairUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=-107,x=118,},name='repair_bg',comment='背景',pic='Repair/repair_bg.png',},
		{offset={y=229,x=0,},name='repair_title',comment='title',pic='Repair/repair_title.png',},
		{offset={y=-250,x=1,},name='listItem_bg',item=1,comment='条目背景',pic='Repair/list_item_normal.png',},
		{offset={y=-233,x=-149,},name='listItem_towerName',item=1,comment='塔名',pic='Repair/xiushenzhita.png',},
		{offset={y=-237,x=-34,},name='listItem_towerGet',item=1,comment='每分钟获得',pic='Repair/listItem_towerGet.png',},
		{offset={y=-270,x=-36,},name='wuxianzhi',item=1,comment='wuxianzhi',pic='Repair/wuxianzhi.png',},
		{offset={y=-239,x=101,},name='item_name_bg',item=1,comment='神魂数字bg',pic='Repair/item_name_bg.png',},
		{offset={y=-239,x=54,},name='listItem_godImg',item=1,comment='神魂icon',pic='Repair/listItem_godImg.png',},
		{offset={y=-269,x=-127,},name='listItem_hasRoom',item=1,comment='剩余修炼室',pic='Repair/listItem_hasRoom.png',},
		{offset={y=-310,x=0,},comment='底部消息框',name='bottom_info',zorder=5,pic='common/bottom_tips_bg.png',},
		{offset={y=237,x=167,},name='button_god',comment='化神按钮',btn={p='common/button140_pressed.png',d='common/button140_normal.png',n='common/button140_normal.png',},pic='Repair/god_txt.png',},
		{offset={y=138,x=0,},name='title_bg',comment='背景1',pic='Repair/title_bg.png',},
		{offset={y=162,x=-148,},name='has_god',comment='拥有神魂',pic='Repair/has_god.png',},
		{offset={y=162,x=-43,},name='num_bg',comment='神魂数字bg',pic='Repair/item_name_bg.png',},
		{offset={y=162,x=-91,},name='godImg',comment='神魂icon',pic='Repair/listItem_godImg.png',},
		{offset={y=117,x=-137,},name='endtime_bg',comment='剩余修炼时间',pic='Repair/endtime_bg.png',},
		{offset={y=161,x=103,},name='practiceing',comment='正在修炼',pic='Repair/practiceing.png',},
		{offset={y=161,x=57,},name='practiceing_no',comment='没有修炼',pic='Repair/practiceing_no.png',},
		{offset={y=161,x=137,},name='xiushen_txt',comment='进行某个修神',pic='Repair/xiushenzhita_txt.png',},
		{offset={y=117,x=26,},name='add_pair',comment='延时修炼',btn={p='1.user_info/add_btn_pressed.png',d='',n='1.user_info/add_btn_normal.png',},pic='',},
	}
	local txtList={
		{txt='3/4',name='item_txt_room',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=-271,x=-59,},item=1,},
		{txt='0',name='item_txt_godNum',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=-240,x=106,},item=1,},
		{txt='0',name='txt_godNum',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=160,x=-39,},},
		{txt='00:00',name='txt_endTime',align=1,atlas={fnt='fnt/num18_yellow_img.fnt',},offset={y=116,x=-35,},},
		{txt='没有符合条件的武将',size=18,name='show_none_txt',offset={y=-310,x=0,},align=1,color={b=51,g=204,r=255,},zorder=5,hide=0,},
	}
	local scroll_info={item_h=93,direction=1,y=105,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=375,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end