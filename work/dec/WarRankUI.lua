function WarRankUIPanelData()
	local spriteList={
		{offset={y=14,x=0,},name='pk_top_img',comment='标题背景',pic='war/bg_kuang.png',},
		{offset={y=252,x=2,},name='title_txt_pk',comment='标题：争霸',pic='pk/title_txt_rank.png',},
		{offset={y=160,x=-163,},comment='标题：争霸',name='group',pic='war/war_kill.png',},
		{offset={y=222,x=-188,},name='button_back',comment='争霸按钮',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='common/back_txt.png',},
		{offset={y=-237,x=-6,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-212,x=-18,},name='item_bg_total',comment='列表背景',item=1,pic='war/item_bg_total.png',},
		{offset={y=-211,x=-93,},name='list_rank_bg',comment='列表背景',item=1,pic='pk/level_bg.png',},
		{offset={y=-237,x=-165,},item=1,comment='武将1',name='icon_hero1',pic='common/iconbox.png',},
		{offset={y=-257,x=23,},name='vip_level',comment='等级标签',item=1,pic='toprank/v1.png',},
		{offset={y=-211,x=110,},name='item_txt_kill',comment='累计击杀',item=1,pic='war/item_txt_kill.png',},
		{offset={y=-255,x=139,},name='item_btn_getAward',comment='领取奖励',item=1,btn={p='war/exchang_pre.png',d='',n='war/exchang_nor.png',},pic='war/item_award_lingqu.png',},
		{offset={y=-310,x=0,},comment='条目背景',name='tip_bg',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='3',name='list_user_rank',align=1,item=1,offset={y=-210,x=-94,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='用户最长昵称',name='list_user_nickname',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-211,x=-65,},size=16,},
		{txt='11',name='list_user_totalRank',align=0,atlas={fnt='fnt/num_16_infor.fnt',},item=1,offset={y=-212,x=146,},},
		{txt='Lv.23',name='list_user_level',align=0,offset={y=-255,x=-103,},item=1,atlas={fnt='fnt/num_18_LV.fnt',},},
		{txt='每周日晚上19：30以后可领取周统计前10奖励，周三重置',name='score_get_detail',align=1,color={r=255,g=204,b=51,},offset={y=-310,x=0,},size=16,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end