function ContestRankUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='back_btn',comment='返回按钮',btn={p='common/button124_pressed.png',d='common/button124_disable.png',n='common/button124_normal.png',},pic='common/back_txt.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题',pic='contest/contest_title.png',},
		{offset={y=-236,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-209,x=36,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-235,x=-170,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-235,x=-170,},name='head_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-310,x=0,},comment='条目背景',name='tip_bg',pic='common/bottom_tips_bg.png',},
		{offset={y=-258,x=-1,},name='vip_level',comment='等级标签',item=1,pic='toprank/v1.png',},
		{offset={y=-210,x=141,},name='rank',comment='排名',item=1,pic='contest/rank1.png',},
	}
	local txtList={
		{txt='武将名字名',name='item_player_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-208,x=-108,},size=20,},
		{txt='Lv:999',name='level_info_value',align=1,atlas={fnt='fnt/num_18_LV.fnt',},item=1,offset={y=-249,x=-68,},},
		{txt='没有符合条件的武将',name='show_none_txt',hide=1,align=0,color={r=255,g=255,b=255,},offset={y=-50,x=-110,},size=18,},
		{txt='',name='show_info_txt',color={b=46,g=187,r=235,},align=1,offset={y=-310,x=0,},zorder=2,size=15,},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=20,view_h=485,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end