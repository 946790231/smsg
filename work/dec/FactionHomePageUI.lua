function FactionHomePageUIPanelData()
	local spriteList={
		{offset={y=-78,x=0,},name='faction_notice_bg',comment='帮派公告背景',pic='faction/kuang_448_429.png',},
		{offset={y=107,x=-133,},name='faction_name_bg',comment='帮派名字背景',pic='faction/NoGang/faction_name_bg.png',},
		{offset={y=106,x=4,},comment='帮派排名背景',pic='faction/NoGang/faction_rank_bg.png',name='faction_rank_bg',hide=1,},
		{offset={y=50,x=104,},comment='成员的图片',name='member_img',pic='faction/NoGang/member_bg.png',},
		{offset={y=52,x=-162,},comment='帮派ID的图片',name='faction_id_img',pic='faction/NoGang/faction_id_img.png',},
		{offset={y=-7,x=-154,},name='faction_notice',comment='帮派公告的图片',pic='faction/NoGang/faction_notice.png',},
		{offset={y=-122,x=47,},name='notice_bg',pic='faction/kuang_310_311.png',},
		{offset={y=-244,x=146,},name='button_save',comment='保存',btn={p='common/button94_purple_pre.png',d='common/button94_disable.png',n='common/button94_purple_nor.png',},pic='faction/gang/save_img.png',},
		{offset={y=-244,x=-51,},name='button_edit',comment='编辑',btn={p='common/button94_purple_pre.png',d='common/button94_disable.png',n='common/button94_purple_nor.png',},pic='faction/gang/edit.png',},
	}
	local txtList={
		{txt='帮主:张三丰',name='wang_name',align=0,color={r=255,g=255,b=255,},offset={y=77,x=-190,},size=18,},
		{txt='天下第一帮',name='faction_name',align=1,offset={y=107,x=-133,},color={b=255,g=255,r=255,},size=18,},
		{txt='1',atlas={fnt='fnt/num_16_infor.fnt',},align=1,offset={y=105,x=25,},name='rank_txt',hide=1,},
		{txt='00000001',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='faction_id_txt',offset={y=50,x=-126,},},
		{txt='10/30',atlas={fnt='fnt/num_16_infor.fnt',},align=0,offset={y=49,x=130,},name='member_num',},
		{txt=' ',name='dialog_msg_txt',dimension={w=280,h=120,},align=0,color={r=255,g=255,b=255,},offset={y=-55,x=-89,},size=18,},
	}
	return spriteList,txtList
end