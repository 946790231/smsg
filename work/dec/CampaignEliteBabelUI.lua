function CampaignEliteBabelUIPanelData()
	local spriteList={
		{offset={y=-26,x=0,},comment='地图边框',name='frame',pic='babel/bottom_frame.png'},
		{offset={y=-26,x=0,},comment='地图边框',hide=1,name='map_frame',pic='common/center_control_bg.png',zorder=10,},
		{offset={y=226,x=0,},name='title_txt_bg',comment='标题底部阴影',pic='9.UICampaign/title_text_bg.png',zorder=10,},
		{offset={y=226,x=0,},name='title_txt_img',comment='标题',pic='babel/babel_title_img.png',zorder=10,},
		{offset={y=229,x=-181,},name='button_back',comment='返回按钮',btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},pic='common/back_txt.png',zorder=10,},
		{offset={y=229,x=181,},name='button_resetbabel',comment='重置文字',btn={p='common/button_purple_pressed_l.png',d='',n='common/button_purple_normal_l.png',},pic='babel/babel_reset_img.png',zorder=10,},
		{offset={y=-248,x=0,},name='campaign_item_bg',item=1,comment='场景item背景',pic='babel/item_normal_bg_img.png',},
		{offset={y=-240,x=135,},item=1,pic='common/iconbox.png',scale={y=0.8,x=0.8,},name='icon_hero_bg_right',comment='武将1',hide=1,},
		{offset={y=-248,x=115,},item=1,pic='babel/enter_btn_normal.png',name='go_babel',hide=1,},
		{offset={y=-240,x=-129,},name='item_done',hide=1,item=1,comment='已通关',pic='babel/done_tag_img.png',},
		{offset={y=-240,x=-129,},name='item_fail',hide=1,item=1,comment='挑战失败',pic='babel/fail_tag_img.png',},
	}
	local txtList={
		{txt='张角起义',item=1,name='campaign_name',color={b=255,g=255,r=255,},align=1,offset={y=-293,x=134,},zorder=2,size=18,},
		{txt='1-5',item=1,align=1,name='level_num',offset={y=-293,x=-157,},atlas={fnt='fnt/num_16_white.fnt',},},
	}
	local scroll_info={item_h=110,direction=1,y=95,x=15,view_w=450,offset={y=180,x=0,},item_bg='campaign_item_bg',view_h=555,item_w=450,}
	
	return spriteList,txtList,scroll_info
end