function GroupRankUIPanelData()
	local spriteList={
	    {offset={y=-19,x=-1,},comment='背景',name='pop_bg',pic='common/pop_setting_bg.png',},
		{offset={y=236,x=0,},comment='标题背景',name='pk_top_img',pic='pk/pk_top_img.png',},
		{offset={y=167,x=0,},comment='条目背景',name='page_bottom_bg',pic='common/page_bottom_bg.png',},
		{offset={y=248,x=2,},comment='标题：争霸',name='title_txt_pk',pic='pk/title_txt_rank.png',},
		{offset={y=160,x=-163,},name='group',comment='标题：争霸',pic='pk/group_2.png',},
		{offset={y=166,x=0,},name='group_rank_bg',comment='标题：争霸',pic='pk/group_rank_bg.png',},
		{offset={y=167,x=139,},name='button_history',comment='历史按钮',btn={p='pk/btn_history_press.png',d='',n='pk/btn_history_normal.png',},pic='',},
		{offset={y=222,x=-188,},name='button_back',comment='争霸按钮',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='common/back_txt.png',},
		{offset={y=-237,x=-6,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-212,x=44,},name='item_bg_total',comment='列表背景',item=1,pic='pk/item_bg_total.png',},
		{offset={y=-211,x=-93,},name='list_rank_bg',comment='列表背景',item=1,pic='pk/level_bg.png',},
		{offset={y=-237,x=-165,},item=1,comment='武将1',name='icon_hero1',pic='common/iconbox.png',},
		{offset={y=-257,x=23,},name='vip_level',comment='等级标签',item=1,pic='toprank/v1.png',},
		{offset={y=-310,x=0,},name='tip_bg',comment='条目背景',pic='common/bottom_tips_bg.png',},
		
	}
	local txtList={
		{txt='3',name='list_user_rank',align=1,atlas={fnt='fnt/num_18.fnt',},offset={y=-210,x=-94,},item=1,},
		{txt='用户最长昵称',name='list_user_nickname',color={b=255,g=255,r=255,},align=0,offset={y=-211,x=-65,},item=1,size=16,},
		{txt='111',name='list_user_totalRank',align=1,offset={y=-212,x=161,},item=1,atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='Lv.23',name='list_user_level',align=0,atlas={fnt='fnt/num_18_LV.fnt',},item=1,offset={y=-255,x=-103,},},
		{txt='10',name='my_group_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=32,},},
		{txt='每天21:00以后可领取当天组前10排名奖励',name='score_get_detail',align=1,color={b=51,g=204,r=255,},offset={y=-310,x=0,},size=16,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end