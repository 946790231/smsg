function CampaignUIPanelData()
	local spriteList={
		{offset={y=229,x=-181,},name='button_back',zorder=10,comment='返回按钮',btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},pic='common/back_txt.png',zorder=10},
		{offset={y=229,x=-181,},name='button_elite',zorder=10,comment='精英按钮',btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},pic='9.UICampaign/button_elite_txt.png',},
		{offset={y=229,x=181,},name='button_activity',zorder=10,comment='活动文字',btn={p='common/button_purple_pressed_l.png',d='',n='common/button_purple_normal_l.png',},pic='9.UICampaign/button_activity_txt.png',},
		{offset={y=226,x=0,},name='title_text_bg',comment='标题底部阴影',zorder=10,pic='9.UICampaign/title_text_bg.png',},
		{offset={y=226,x=0,},name='title_txt_img',comment='标题',zorder=10,pic='9.UICampaign/title_normal_img.png',},
	}
	local txtList={
		{txt='张角起义',align=1,name='campaign_name',item=1,color={b=255,g=255,r=255,},offset={y=-235,x=-3,},zorder=10,size=30,},
		{txt='张角张角起义标题',name='title_txt',hide=1,offset={y=227,x=0,},color={b=255,g=255,r=255,},align=1,zorder=10,size=24,},
	}
	local scroll_info={item_h=70,direction=1,y=132,x=40,view_w=396,item_bg='campaign_item_bg',item_focus_pic='common/long_btn_selected.png',view_h=460,item_w=396,}
	
	return spriteList,txtList,scroll_info
end