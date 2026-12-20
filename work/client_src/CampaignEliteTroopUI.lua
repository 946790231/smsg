function CampaignEliteTroopUIPanelData()
	local spriteList={
		{offset={x=176,y=162},name='elite_boss',pic='',btn={n='common/button98_normal.png',p='common/button98_pressed.png',d=''}},
		{offset={x=-176,y=162},name='elite_reset',pic='',btn={n='common/button98_normal.png',p='common/button98_pressed.png',d=''}},
		{offset={y=-247,x=-59,},name='campaign_item_bg',item=1,comment='场景item背景',pic='9.1UICampaignDuplicate/troop_item_bg.png',},
		{offset={y=-255,x=-86,},name='hp_icon',item=1,comment='hp标签',zorder=3,pic='common/icon_hp.png',},

		{offset={y=-248,x=-164,},item=1,comment='武将1',name='icon_hero_bg',pic='common/iconbox.png',},
		{offset={y=-211,x=78,},item=1,comment='new标记',name='icon_new',pic='9.UICampaign/new.png',},
		{offset={y=162,x=0,},name='go_assault',comment='突击扫荡按钮',btn={p='9.UICampaign/quikc_go_pressed.png',d='9.UICampaign/quikc_go_dis.png',n='9.UICampaign/quikc_go_normal.png',},pic='',},
	}
	local txtList={
		{offset={x=176,y=164},name='elite_boss_label',txt='剧情首领',size=18,align=1,color={r=255,g=255,b=255}},
		{offset={x=-176,y=164},name='elite_reset_label',txt='重置次数',size=18,align=1,color={r=255,g=255,b=255}},
		{txt='张角起义',name='campaign_name',item=1,align=1,color={r=255,g=255,b=255,},offset={y=-222,x=-17,},zorder=2,size=20,},
		{txt='0/99',name='attack_times_limit',item=1,align=1,offset={y=-278,x=-78,},zorder=2,atlas={fnt='fnt/num_16_white_new.fnt',},},
		{txt='6',name='power_consume',item=1,align=1,offset={y=-256,x=-66,},zorder=2,atlas={fnt='fnt/num_16_white_new.fnt',},},
		{txt='快速突击x111',name='go_assault_value',align=1,atlas={fnt='fnt/num_24_white.fnt',},offset={y=164,x=2,},},
	}
	local scroll_info={item_h=120,direction=1,y=100,x=20,view_w=430,item_w=390,item_focus_pic='9.1UICampaignDuplicate/troop_item_big_bg.png',item_bg='campaign_item_bg',view_h=430,bar={x_offset=3,},}
	
	return spriteList,txtList,scroll_info
end