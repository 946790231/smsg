function ExchangeUIPanelData()
	local spriteList={
		{offset={y=-23,x=-1,},name='pop_bg',comment='弹出层背景',pic='common/pop_setting_bg.png',},
		{offset={y=236,x=0,},name='pk_top_img',comment='标题背景',pic='pk/pk_top_img.png',},
		{offset={y=248,x=2,},comment='标题：兑换',name='title_txt',pic='pk/title_txt_exchange.png',},
		{offset={y=222,x=188,},name='button_go_to_pk',comment='争霸按钮',btn={p='pk/right_button_pressed.png',d='',n='pk/right_button_normal.png',},pic='pk/button_txt_pk.png',},
		{offset={y=222,x=-188,},name='button_go_to_rank',comment='排行按钮',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='pk/button_txt_rank.png',},
		{offset={y=-236,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-235,x=-170,},item=1,comment='头像背景',name='itme_bg',pic='common/iconbox.png',},
		{offset={y=-235,x=-169,},item=1,comment='银色背景',name='itme_soilder_bg',pic='events/handbook_icon_frame_0.png',},
		{offset={y=-236,x=-169,},name='icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-236,x=-169,},name='bg_icon',pic='events/handbook_icon_frame_0.png',comment='背景框',item=1,zorder=2,hide=1,},
		{offset={y=-260,x=149,},name='task_statu',comment=' 兑奖',item=1,pic='common/button94_normal.png',},
		{offset={y=-259,x=150,},name='task_statu_txt',comment=' 兑奖',item=1,pic='pk/button_txt_exchange.png',},
		{offset={y=167,x=0,},name='page_bottom_bg',comment='条目背景',pic='common/page_bottom_bg.png',},
		{offset={y=167,x=0,},name='my_item_bg',comment='条目背景',pic='pk/pk_my_info_bg.png',},
		{offset={y=-310,x=0,},name='tip_bg',comment='条目背景',pic='common/bottom_tips_bg.png',},
		{offset={y=-209,x=35,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
	}
	local txtList={
		{txt='奖品名字',name='awardName',color={r=255,g=255,b=255,},align=0,item=1,offset={y=-208,x=-108,},size=16,},
		{txt='兑换积分:',item=1,color={r=255,g=255,b=255,},align=0,offset={y=-236,x=-115,},name='title_score',size=16,},
		{txt='3000',item=1,color={r=255,g=255,b=255,},align=0,offset={y=-236,x=-35,},name='score',size=16,},
		{txt='奖品描述',item=1,color={r=255,g=255,b=255,},align=0,offset={y=-262,x=-115,},name='desc',size=16,},
		
		{txt='0',name='my_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=-114,},hide=1,},
		{txt='0',name='my_group_rank',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=17,},hide=1,},
		{txt='0',name='my_pk_limit',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=165,x=171,},hide=1,},
		
		{txt='保留在当前排名10分钟获得积分100',name='score_get_detail',align=1,color={b=51,g=204,r=255,},offset={y=-310,x=0,},size=16,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',view_h=425,item_w=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end