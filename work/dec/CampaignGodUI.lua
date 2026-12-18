function CampaignGodUIPanelData()
	local spriteList={
		{offset={y=-272,x=146,},name='button_duanzhao',comment='神器锻造',zorder=10,btn={p='common/button124_red_pressed.png',d='',n='common/button124_red_normal.png',},pic='SmeltingFurnace/zhuling_txt.png',},
		{offset={y=-237,x=-59,},name='campaign_item_bg',item=1,comment='场景item背景',pic='9.1UICampaignDuplicate/troop_item_bg.png',},
		{offset={y=-245,x=-86,},name='hp_icon',item=1,comment='hp标签',zorder=3,pic='common/icon_hp.png',},
		{offset={y=-238,x=-164,},item=1,comment='武将1',name='icon_hero_bg',pic='common/iconbox.png',},
		{offset={y=-201,x=78,},item=1,comment='new标记',name='icon_new',pic='9.UICampaign/new.png',},
		{offset={y=-219,x=151,},name='go_sweep',comment='扫荡按钮',item=1,pic='events/sweep_btn_img_normal.png',},
	}
	local txtList={
		{txt='张角起义',name='campaign_name',item=1,align=1,color={r=255,g=255,b=255,},offset={y=-212,x=-17,},zorder=2,size=20,},
		{txt='0/99',name='attack_times_limit',item=1,align=1,offset={y=-268,x=-78,},zorder=2,atlas={fnt='fnt/num_16_white_new.fnt',},},
		{txt='6',name='power_consume',item=1,align=0,offset={y=-246,x=-74,},zorder=2,atlas={fnt='fnt/num_16_white_new.fnt',},},
	}
	local scroll_info={item_h=125,direction=1,y=110,x=20,view_w=430,item_w=420,item_focus_pic='9.1UICampaignDuplicate/troop_item_big_bg.png',item_bg='campaign_item_bg',view_h=480,bar={x_offset=3,},}
	
	return spriteList,txtList,scroll_info
end