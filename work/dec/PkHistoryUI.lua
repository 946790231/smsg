function PkHistoryUIPanelData()
	local spriteList={
		{offset={y=-11,x=6,},comment='背景',name='dialog_small_bg',pic='common/big_dialog_bg.png',},
		{offset={y=246,x=9,},name='title_fight',comment='标题：战斗。。',pic='pk/title_txt_history.png',},
		{offset={y=185,x=3,},name='group_title_txt',comment='group_title_txt',pic='pk/title_txt_6.png',},
		{offset={y=240,x=190,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-111,x=5,},name='bg_345_167',comment='列表背景',item=1,pic='common/bg_345_167.png',},
		{offset={y=-51,x=-72,},name='history_name_bar',comment='列表背景',item=1,pic='pk/history_name_bar.png',},
		{offset={y=-89,x=-142,},comment='银币',item=1,name='bg',pic='common/icon_coin_small.png',},
		{offset={y=-52,x=-138,},name='list_rank_bg',comment='列表背景',item=1,pic='pk/level_bg.png',},
		{offset={y=-243,x=6,},comment='确定',name='sure',btn={d='',p='common/button174_pressed.png',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		{txt='3',name='list_user_rank',align=1,atlas={fnt='fnt/num_18.fnt',},offset={y=-52,x=-139,},item=1,},
		{txt='用户最长昵称',name='list_user_nickname',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-51,x=-114,},size=16,},
		{txt='X1000000',name='list_yb',align=0,offset={y=-91,x=-112,},atlas={fnt='fnt/num_16_white_new.fnt',},item=1,},
		{txt='12月27号',name='time_des',align=1,color={b=6,g=23,r=51,},offset={y=157,x=3,},size=16,},
	}
	local scroll_info={item_h=176,direction=1,y=198,x=78,view_w=334,item_bg='bg_345_167',item_w=320,view_h=348,bar={x_offset=10,},}
	
	return spriteList,txtList,scroll_info
end