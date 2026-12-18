function TotalRankUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='背景',name='pop_bg',pic='common/pop_setting_bg.png',},
		{offset={y=236,x=0,},comment='标题背景',name='pk_top_img',pic='pk/pk_top_img.png',},
		{offset={y=248,x=2,},comment='标题：争霸',name='title_txt_pk',pic='pk/title_txt_rank.png',},
		{offset={y=167,x=0,},name='page_bottom_bg',comment='条目背景',pic='common/page_bottom_bg.png',},
		{offset={y=167,x=52,},comment='标题：争霸',name='total_rank_bg',pic='pk/total_rank_bg.png',},
		{offset={y=164,x=-164,},comment='标题：争霸',name='totalRank_tag',pic='pk/totalRank_tag.png',},
		{offset={y=222,x=-188,},name='button_back',comment='返回按钮',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='common/back_txt.png',},
		{offset={y=-238,x=-8,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-210,x=38,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-209,x=-94,},name='list_rank_bg',comment='列表背景',item=1,pic='pk/level_bg.png',},
		{offset={y=-239,x=-164,},item=1,comment='武将1',name='icon_hero1',pic='common/iconbox.png',},
		{offset={y=-258,x=23,},name='vip_level',comment='等级标签',item=1,pic='toprank/v1.png',hide=1},
		{offset={y=-310,x=0,},comment='条目背景',name='tip_bg',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='3',name='list_user_rank',align=1,item=1,offset={y=-209,x=-96,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='用户最长昵称',name='list_user_nickname',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-208,x=-42,},size=16,},
		{txt='Lv.23',name='list_user_level',align=0,offset={y=-257,x=-94,},item=1,atlas={fnt='fnt/num_18_LV.fnt',},},
		{txt='1000',name='my_total_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=82,},},
		{txt='',name='score_get_detail',align=1,color={r=255,g=204,b=51,},offset={y=-310,x=0,},size=16,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end