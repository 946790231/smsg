function FactionMemberUIPanelData()
	local spriteList={
		{offset={y=80,x=-2,},comment='背景',name='bg',pic='faction/kuang_445_112.png',},
		{offset={y=107,x=-133,},name='faction_name_bg',comment='帮派名字背景',pic='faction/NoGang/faction_name_bg.png',},
		{offset={y=50,x=-153,},comment='rank_img',name='rank_img',pic='faction/gang/rank_img.png',},
		{offset={y=62,x=149,},name='button_kick',comment='开除',btn={p='faction/gang/button_94_47_pressed.png',d='',n='faction/gang/button_94_47_normal.png',},pic='faction/gang/kick.png',},
		{offset={y=104,x=-27,},comment='vip',name='vip',pic='8.tavern/VIP.png',},
		{offset={y=-260,x=-9,},name='listItem_bg',comment='listItem_bg',item=1,pic='faction/kuang_429_55.png',},
		{offset={y=-262,x=157,},name='item_wang',comment='帮主',item=1,pic='faction/gang/wang.png',},
		{offset={y=-261,x=-23,},comment='item_vip',name='item_vip',item=1,pic='8.tavern/VIP.png',},
		{offset={y=104,x=75,},name='wang',comment='帮主',pic='faction/gang/wang.png',},
	}
	local txtList={
		{txt='心情不好',name='user_name',color={r=255,g=255,b=255,},offset={y=106,x=-136,},size=18,},
		{txt='Lv.250',atlas={fnt='fnt/num_16_infor.fnt',},align=0,offset={y=79,x=-196,},name='level_txt',},
		{txt='250',atlas={fnt='fnt/num_16_infor.fnt',},align=0,offset={y=50,x=-117,},name='rank_txt',},
		{txt='0',name='vip_value',align=0,atlas={fnt='fnt/num_24.fnt',},offset={y=106,x=1,},},
		{txt='0',name='item_vip_value',align=0,atlas={fnt='fnt/num_24.fnt',},offset={y=-261,x=4,},item=1,},
		{txt='心情不好',name='item_user_name',color={r=255,g=255,b=255,},item=1,offset={y=-261,x=-137,},size=18,},
	}
	local scroll_info={item_h=52,direction=1,y=110,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=300,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end