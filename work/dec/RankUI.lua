function RankUIPanelData()
	local spriteList={
		{offset={y=-19,x=-1,},comment='背景',name='pop_bg',pic='common/pop_setting_bg.png',},
		{offset={y=236,x=0,},comment='标题背景',name='pk_top_img',pic='pk/pk_top_img.png',},
		{offset={y=167,x=0,},comment='条目背景',name='page_bottom_bg',pic='common/page_bottom_bg.png',},
		{offset={y=248,x=2,},comment='标题：争霸',name='title_txt_pk',pic='pk/title_txt_rank.png',},
		{offset={y=-268,x=0,},name='button_go_to_total',comment='总排行',btn={p='pk/total_rank_btn_press.png',d='',n='pk/total_rank_btn_normal.png',},pic='',},
		{offset={y=222,x=-188,},name='button_go_to_pk',comment='争霸按钮',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='pk/button_txt_pk.png',},
		{offset={y=222,x=188,},name='button_go_to_exchange',comment='兑换按钮',btn={p='pk/right_button_pressed.png',d='',n='pk/right_button_normal.png',},pic='pk/button_txt_exchange2.png',},
		{offset={y=-205,x=-6,},name='list_item_label',comment='列表背景',item=1,pic='pk/list_item_bg_normal.png',},
		{offset={y=-210,x=-149,},name='group',comment='列表背景',item=1,pic='pk/group_1.png',},
		{offset={y=-201,x=133,},name='group_nick',comment='列表背景',item=1,pic='pk/group_nick_1.png',},
		{offset={y=-207,x=-17,},name='user_name_bar',comment='列表背景',item=1,pic='pk/user_name_bar.png',},
		{offset={y=167,x=0,},comment='条目背景',name='my_item_bg',pic='pk/pk_my_info_bg.png',},
		{offset={y=-310,x=0,},comment='条目背景',name='tip_bg',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='用户最长昵称',name='list_user_nickname',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-206,x=-48,},size=16,},
		{txt='0',name='my_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=-114,},hide=1,},
		{txt='0',name='my_group_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=17,},hide=1,},
		{txt='0',name='my_pk_limit',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=171,},hide=1,},
		{txt='每天21:00每个组别第1名都能获得称号',name='score_get_detail',align=1,color={r=255,g=204,b=51,},offset={y=-310,x=0,},size=16,},
	}
	local scroll_info={item_h=75,direction=1,y=158,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=375,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end