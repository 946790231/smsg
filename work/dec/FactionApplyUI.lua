function FactionApplyUIPanelData()
	local spriteList={
		{offset={y=80,x=-2,},name='bg',comment='背景',pic='faction/kuang_445_112.png',},
		{offset={y=107,x=-133,},comment='帮派名字背景',name='faction_name_bg',pic='faction/NoGang/faction_name_bg.png',},
		{offset={y=50,x=-153,},name='rank_img',comment='rank_img',pic='faction/gang/rank_img.png',},
		{offset={y=62,x=52,},name='button_disagree',comment='不同意',btn={p='faction/gang/button_94_47_pressed.png',d='',n='faction/gang/button_94_47_normal.png',},pic='faction/gang/disagree_txt.png',},
		{offset={y=62,x=152,},name='button_agree',comment='同意',btn={p='faction/gang/purple_94_47_pressed.png',d='',n='faction/gang/purple_94_47_normal.png',},pic='faction/gang/agree_txt.png',},
		{offset={y=104,x=-27,},name='vip',comment='vip',pic='8.tavern/VIP.png',},
		{offset={y=-260,x=-9,},name='listItem_bg',comment='listItem_bg',item=1,pic='faction/kuang_429_55.png',},
		{offset={y=-261,x=-23,},name='item_vip',item=1,comment='item_vip',pic='8.tavern/VIP.png',},
	}
	local txtList={
		{txt='心情不好',name='user_name',color={b=255,g=255,r=255,},offset={y=106,x=-136,},size=18,},
		{txt='Lv.250',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='level_txt',offset={y=79,x=-196,},},
		{txt='250',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='rank_txt',offset={y=50,x=-103,},},
		{txt='0',name='vip_value',align=0,offset={y=106,x=1,},atlas={fnt='fnt/num_24.fnt',},},
		{txt='0',name='item_vip_value',align=0,item=1,offset={y=-261,x=4,},atlas={fnt='fnt/num_24.fnt',},},
		{txt='心情不好',name='item_user_name',color={b=255,g=255,r=255,},item=1,offset={y=-261,x=-137,},size=18,},
		{txt='Lv.150',atlas={fnt='fnt/num_16_infor.fnt',},align=0,item=1,name='item_level_txt',offset={y=-264,x=115,},},
	}
	local scroll_info={item_h=52,direction=1,y=110,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=300,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end