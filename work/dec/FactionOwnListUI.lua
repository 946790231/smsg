function FactionOwnListUIPanelData()
	local spriteList={
		{offset={y=42,x=-2,},comment='帮派信息背景',name='faction_bg',pic='faction/NoGang/faction_bg.png',},
		{offset={y=106,x=-136,},comment='帮派名字背景',name='faction_name_bg',pic='faction/NoGang/faction_name_bg.png',},
		{offset={y=105,x=4,},comment='帮派排名背景',hide=1,name='faction_rank_bg',pic='faction/NoGang/faction_rank_bg.png',},
		{offset={y=51,x=103,},comment='成员的图片',name='member_img',pic='faction/NoGang/member_bg.png',},
		{offset={y=52,x=-160,},comment='帮派ID的图片',name='faction_id_img',pic='faction/NoGang/faction_id_img.png',},
		{offset={y=-6,x=-1,},comment='帮派公告背景的图片',name='notice_bg',pic='faction/NoGang/notice_bg.png',},
		{offset={y=21,x=-158,},comment='帮派公告的图片',name='faction_notice',pic='faction/NoGang/faction_notice.png',},
		{offset={y=-254,x=-8,},name='listItem_bg',item=1,comment='item背景',pic='faction/NoGang/item_bg.png',},
		{offset={y=-244,x=-136,},name='item_name_bg',item=1,comment='item名字背景',pic='faction/NoGang/faction_name_bg.png',},
		{offset={y=-271,x=90,},name='item_member_bg',item=1,comment='item成员字体',pic='faction/NoGang/member_bg.png',},
	}
	local txtList={
		{txt='帮主:张三丰',name='wang_name',align=1,color={b=255,g=255,r=255,},offset={y=76,x=-148,},size=18,},
		{txt='帮主:张三丰',name='item_wang_name',item=1,align=0,offset={y=-272,x=-196,},color={b=255,g=255,r=255,},size=18,},
		{txt='天下第一帮',name='item_faction_name',item=1,align=1,offset={y=-246,x=-140,},color={b=255,g=255,r=255,},size=18,},
		{txt='10/30',atlas={fnt='fnt/num_16_infor.fnt',},align=0,item=1,name='item_member_num',offset={y=-272,x=119,},},
		{txt='10/30',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='member_num',offset={y=49,x=129,},},
		{txt='00000001',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='faction_id_txt',offset={y=50,x=-126,},},
		{txt='天下第一帮',name='faction_name',align=1,offset={y=106,x=-136,},color={b=255,g=255,r=255,},size=18,},
		{txt='1',atlas={fnt='fnt/num_16_infor.fnt',},hide=1,align=1,name='rank_txt',offset={y=103,x=22,},},
	}
	local scroll_info={item_h=75,direction=1,y=110,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=235,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end