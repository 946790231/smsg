function CampaignDuplicateUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168},name='back_btn',comment='返回',btn={p='common/left_btn_pressed.png',d='common/left_btn.png',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-235,x=1,},name='campaign_item_bg',item=1,comment='场景item背景',pic='common/long_btn_normal.png',},
		{offset={y=-228,x=-189,},name='new_icon',pic='9.UICampaign/new.png',item=1,comment='new标签',zorder=3,hide=1,},
		{offset={y=-223,x=171,},name='blood_icon',item=1,comment='new标签',zorder=3,pic='common/icon_hp.png',},
	}
	local txtList={
		{txt='张角起义',name='campaign_name',item=1,align=1,color={r=72,g=41,b=0,},offset={y=-235,x=-10,},zorder=2,size=30,},
		{txt='99/99',name='attack_times_limit',item=1,atlas={fnt='fnt/num_brown_img.fnt',},align=2,offset={y=-245,x=180,},zorder=2,size=13,},
		{txt='66666',item=1,atlas={fnt='fnt/num_brown_img.fnt',},align=2,offset={y=-225,x=155,},zorder=2,name='power_consume',},
		{txt='张角起义起义',name='title_txt',color={b=255,g=255,r=255,},align=1,offset={y=229,x=0,},size=24,},
	}
	local scroll_info={item_h=95,direction=1,y=128,x=10,view_w=440,item_w=440,item_focus_pic='common/long_btn_selected.png',item_bg='campaign_item_bg',view_h=452,bar={x_offset=8,},}
	
	return spriteList,txtList,scroll_info
end