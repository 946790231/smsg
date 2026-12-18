function TopRankFightUIPanelData()
	local spriteList={
		{offset={y=-230,x=-10,},name='listItem_bg',comment='列表背景',item=1,pic='common/list_item_normal.png',},
		{offset={y=-216,x=-90,},name='top_rank_des',comment='排名背景圈',item=1,pic='toprank/listindex_1.png',hide=1},
		{offset={y=-200,x=-206,},name='top_rank_cup',comment='排名背景圈',item=1,pic='toprank/gold_cup_img.png',hide=1},
		{offset={y=-215,x=65,},name='list_rank_bg_1',comment='排名背景圈',item=1,pic='common/rank_list_top_bg.png',},
		{offset={y=-250,x=65,},name='list_rank_bg_2',comment='排名背景圈',item=1,pic='common/rank_list_top_bg.png',},
		{offset={y=-261,x=-170,},comment='胜率:',name='win_title',item=1,pic='toprank/fight_pix_txt.png',},
	}
	local txtList={
		{txt='1',name='list_rank',align=1,atlas={fnt='fnt/num_48.fnt',},offset={y=-216,x=-144,},item=1,},
		{txt='玩家',name='player_name',color={b=255,g=255,r=255,},align=0,offset={y=-215,x=-50,},item=1,size=16,},
		{txt='99999',name='fight_value',align=0,offset={y=-250,x=27,},item=1,color={b=255,g=255,r=255,},},
		{txt='总战斗力:',name='fight_title',color={b=255,g=255,r=255,},align=0,offset={y=-249,x=-50,},item=1,size=16,},
		{txt='99%',name='win_value',align=0,offset={y=-262,x=-140,},item=1,atlas={fnt='fnt/num_24.fnt',},},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=15,view_h=420,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end