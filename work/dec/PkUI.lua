function PkUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='背景',name='pop_bg',pic='common/pop_setting_bg.png',},
		{offset={y=236,x=0,},comment='标题背景',name='pk_top_img',pic='pk/pk_top_img.png',},
		{offset={y=248,x=2,},comment='小组标题框',name='group_title_bg',pic='pk/group_title_bg.png',},
		{offset={y=253,x=1,},comment='小组标题',name='group_title',pic='pk/group_title_1.png',},
		{offset={y=251,x=103,},name='button_switch',comment='切换按钮',btn={p='pk/switch_btn.png',d='',n='pk/switch_btn.png',},pic='',},
		{offset={y=222,x=-188,},name='button_rank',comment='排行',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='pk/button_txt_rank.png',},
		{offset={y=222,x=188,},name='button_go_to_exchange',comment='兑换按钮',btn={p='pk/right_button_pressed.png',d='',n='pk/right_button_normal.png',},pic='pk/button_txt_exchange2.png',},
		{offset={y=-236,x=-10,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-210,x=35,},name='list_rank_bg',comment='列表背景',item=1,pic='pk/item_bg_group_score.png',},
		{offset={y=-255,x=146,},name='go_pk_btn',comment='挑战他背景',item=1,pic='pk/pk_btn_normal.png',},
		{offset={y=-237,x=-168,},item=1,comment='武将1',name='icon_hero1',pic='common/iconbox.png',},
		{offset={y=167,x=0,},comment='条目背景',name='page_bottom_bg',pic='common/page_bottom_bg.png',},
		{offset={y=-258,x=-1,},name='vip_level',hide=1,comment='等级标签',item=1,pic='toprank/v1.png',},
		{offset={y=167,x=0,},comment='条目背景',name='my_item_bg',pic='pk/pk_my_info_bg.png',},
		{offset={y=-310,x=0,},comment='条目背景',name='tip_bg',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='用户最长昵称',name='list_user_nickname',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-207,x=-30,},size=16,},
		{txt='Lv.23',name='list_user_level',align=0,offset={y=-260,x=-110,},item=1,atlas={fnt='fnt/num_18_LV.fnt',},},
		{txt='30000',name='list_total_rank',align=1,item=1,offset={y=-211,x=159,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='3000',name='list_group_rank',align=1,item=1,offset={y=-210,x=-47,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='0',name='my_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=-114,},hide=1,},
		{txt='0',name='my_group_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=17,},hide=1,},
		{txt='0',name='my_pk_limit',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=171,},hide=1,},
		{txt='',name='score_get_detail',align=1,color={r=255,g=204,b=51,},offset={y=-310,x=0,},size=16,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end