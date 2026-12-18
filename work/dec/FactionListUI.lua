function FactionListUIPanelData()
	local spriteList={
		{offset={y=239,x=167,},name='button_createFaction',comment='创建帮派',btn={p='common/button140_pressed.png',d='',n='common/button140_normal.png',},pic='faction/NoGang/create_txt_img.png',},
		{offset={y=107,x=-2,},comment='帮派信息背景',name='faction_bg',pic='faction/NoGang/faction_bg.png',},
		{offset={y=173,x=-133,},comment='帮派名字背景',name='faction_name_bg',pic='faction/NoGang/faction_name_bg.png',},
		{offset={y=173,x=4,},hide=1,comment='帮派排名背景',name='faction_rank_bg',pic='faction/NoGang/faction_rank_bg.png',},
		{offset={y=167,x=150,},name='button_apply',comment='申请',btn={p='faction/NoGang/button_organge_94_47_pressed.png',d='',n='faction/NoGang/button_organge_94_47_normal.png',},pic='faction/NoGang/txt_apply_img.png',},
		{offset={y=117,x=103,},comment='成员的图片',name='member_img',pic='faction/NoGang/member_bg.png',},
		{offset={y=118,x=-160,},comment='帮派ID的图片',name='faction_id_img',pic='faction/NoGang/faction_id_img.png',},
		{offset={y=61,x=-1,},comment='帮派公告背景的图片',name='notice_bg',pic='faction/NoGang/notice_bg.png',},
		{offset={y=83,x=-158,},comment='帮派公告的图片',name='faction_notice',pic='faction/NoGang/faction_notice.png',},
		{offset={y=-254,x=-8,},name='listItem_bg',item=1,comment='item背景',pic='faction/NoGang/item_bg.png',},
		{offset={y=-244,x=-136,},name='item_name_bg',item=1,comment='item名字背景',pic='faction/NoGang/faction_name_bg.png',},
		{offset={y=-271,x=90,},name='item_member_bg',item=1,comment='item成员字体',pic='faction/NoGang/member_bg.png',},
	}
	local txtList={
		{txt='',name='wang_name',align=0,color={b=255,g=255,r=255,},offset={y=144,x=-192,},size=18,},
		{txt='',name='item_wang_name',item=1,align=0,offset={y=-272,x=-196,},color={b=255,g=255,r=255,},size=18,},
		{txt='',name='item_faction_name',item=1,align=1,offset={y=-246,x=-140,},color={b=255,g=255,r=255,},size=18,},
		{txt='',atlas={fnt='fnt/num_16_infor.fnt',},align=0,item=1,name='item_member_num',offset={y=-272,x=119,},},
		{txt='',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='member_num',offset={y=115,x=130,},},
		{txt='',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='faction_id_txt',offset={y=115,x=-121,},},
		{txt='',name='faction_name',align=1,offset={y=172,x=-135,},color={b=255,g=255,r=255,},size=18,},
		{txt='',atlas={fnt='fnt/num_16_infor.fnt',},align=1,hide=1,name='rank_txt',offset={y=171,x=28,},},
	}
	local scroll_info={item_h=75,direction=1,y=110,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=305,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end