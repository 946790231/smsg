function CampaignEliteUIPanelData()
	local spriteList={
		{offset={y=229,x=-181,},name='button_back',pic='common/back_txt.png',zorder=10,comment='返回按钮',btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},hide=1,},
		{offset={y=229,x=-181,},name='button_elite',comment='普通按钮',zorder=10,btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},pic='9.UICampaign/button_normal_img.png',},
		{offset={y=229,x=181,},name='button_activity',comment='活动文字',zorder=10,btn={p='common/button_purple_pressed_l.png',d='',n='common/button_purple_normal_l.png',},pic='9.UICampaign/button_activity_txt.png',},
		{offset={y=-272,x=146,},name='button_restore',comment='重置按钮',zorder=10,btn={p='common/button124_red_pressed.png',d='',n='common/button124_red_normal.png',},pic='',},
		{offset={y=226,x=0,},comment='标题底部阴影',name='title_text_bg',zorder=10,pic='9.UICampaign/title_text_bg.png',},
		{offset={y=226,x=0,},comment='标题',name='title_txt_img',zorder=10,pic='9.UICampaign/title_elite_txt.png',},
	}
	local txtList={
		{txt='张角起义',name='campaign_name',item=1,align=1,color={b=255,g=255,r=255,},offset={y=-235,x=-3,},zorder=10,size=30,},
		{txt='张角张角起义',size=24,name='title_txt',offset={y=226,x=0,},color={b=255,g=255,r=255,},align=1,zorder=10,hide=1,},
		{txt='重置x3',name='restore_value',align=1,offset={y=-271,x=147,},zorder=10,atlas={fnt='fnt/num_18_white.fnt',},},
	}
	local scroll_info={item_h=70,direction=1,y=132,x=40,view_w=396,item_bg='campaign_item_bg',item_focus_pic='common/long_btn_selected.png',view_h=460,item_w=396,}
	
	return spriteList,txtList,scroll_info
end