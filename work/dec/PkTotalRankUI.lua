function PkTotalRankUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='pop_bg',comment='背景',pic='common/pop_setting_bg.png',},
		{offset={y=236,x=0,},name='pk_top_img',comment='标题背景',pic='pk/pk_top_img.png',},
		{offset={y=248,x=2,},name='group_title',comment='小组标题框',pic='pk/group_title_bg.png',},
		{offset={y=253,x=5,},name='group_title',comment='小组标题',pic='pk/group_title_total.png',},
		{offset={y=251,x=103,},name='button_switch',comment='切换按钮',btn={p='pk/switch_btn.png',d='',n='pk/switch_btn.png',},pic='',},
		{offset={y=222,x=-188,},name='button_rank',comment='排行',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='pk/button_txt_rank.png',},
		{offset={y=222,x=188,},name='button_go_to_exchange',comment='兑换按钮',btn={p='pk/right_button_pressed.png',d='',n='pk/right_button_normal.png',},pic='pk/button_txt_exchange2.png',},
		{offset={y=-238,x=-10,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-210,x=36,},name='list_rank_bg',comment='列表背景',item=1,pic='pk/item_bg_total_score.png',},
		{offset={y=-243,x=-51,},name='total_name_bg',comment='列表背景',item=1,pic='pk/total_name_bg.png',},
		{offset={y=-255,x=146,},name='go_pk_btn',comment='挑战他背景',item=1,pic='pk/pk_btn_normal.png',},
		{offset={y=-237,x=-168,},item=1,comment='武将1',name='icon_hero1',pic='common/iconbox.png',},
		{offset={y=167,x=0,},name='page_bottom_bg',comment='条目背景',pic='common/page_bottom_bg.png',},
		{offset={y=-258,x=52,},name='vip_level',hide=1,comment='等级标签',item=1,pic='toprank/v1.png',},
		{offset={y=167,x=0,},name='my_item_bg',comment='条目背景',pic='pk/pk_my_info_bg2.png',},
		{offset={y=-310,x=0,},name='tip_bg',comment='条目背景',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='用户最长昵称',name='list_user_nickname',color={b=255,g=255,r=255,},align=0,offset={y=-242,x=-101,},item=1,size=16,},
		{txt='Lv.23',name='list_user_level',align=0,atlas={fnt='fnt/num_18_LV.fnt',},item=1,offset={y=-270,x=-110,},},
		{txt='+3000',name='list_user_score',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-211,x=94,},item=1,},
		{txt='3001',name='list_total_rank',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-211,x=-31,},item=1,},
		{txt='0',name='my_rank',align=1,offset={y=164,x=-129,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='0',name='my_group_rank',align=1,offset={y=165,x=17,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='0',name='my_pk_limit',align=1,offset={y=164,x=179,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='',name='score_get_detail',align=1,color={b=51,g=204,r=255,},offset={y=-310,x=0,},size=16,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end