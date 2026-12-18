function TopRankFabricUIPanelData()
	local spriteList={
		{offset={y=-230,x=-10,},name='listItem_bg',comment='列表背景',item=1,pic='common/list_item_normal.png',},
		{offset={y=-261,x=-84,},name='top_rank_des',hide=1,comment='排名背景圈',item=1,pic='toprank/listindex_1.png',},
		{offset={y=-200,x=-206,},name='top_rank_cup',hide=1,item=1,comment='排名背景圈',zorder=1,pic='toprank/gold_cup_img.png',},
		{offset={y=-215,x=65,},name='list_rank_bg_1',comment='排名背景圈',item=1,pic='common/rank_list_top_bg.png',},
		{offset={y=-250,x=65,},name='list_rank_bg_2',comment='排名背景圈',item=1,pic='common/rank_list_top_bg.png',},
		{offset={y=-231,x=-174,},name='head_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
	}
	local txtList={
		{txt='1',name='list_rank',align=1,atlas={fnt='fnt/num_48.fnt',},offset={y=-216,x=-101,},item=1,},
		{txt='玩家',name='player_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-215,x=-50,},size=16,},
		{txt='武将名称:',name='list_name',color={b=255,g=255,r=255,},align=0,offset={y=-250,x=-50,},item=1,size=16,},
		{txt='曹操',name='hero_name',item=1,align=0,color={b=255,g=255,r=255,},offset={y=-250,x=30,},size=16,},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=15,view_h=420,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end