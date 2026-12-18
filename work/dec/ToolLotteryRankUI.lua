function ToolLotteryRankUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},comment='弹出层背景',name='pop_bg',pic='common/big_dialog_bg.png',},
		{offset={y=260,x=0,},comment='标题',name='title_material',pic='toolLottery/title_jfphb.png',},
		{offset={y=253,x=185,},name='button_txt_sure',comment='按钮确定',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-205,x=-2,},name='listItem_bg',comment='列表背景',item=1,pic='toolLottery/integral_list_bg.png',},
		{offset={y=-216,x=-90,},name='top_rank_des',pic='toprank/listindex_1.png',item=1,comment='排名背景圈',hide=1,},
		{offset={y=-175,x=-156,},name='top_rank_cup',pic='toprank/gold_cup_img.png',item=1,comment='排名背景圈',hide=0,},
		{offset={y=-188,x=44,},name='list_rank_bg_1',comment='排名背景圈',item=1,pic='common/rank_list_top_bg.png',},
		{offset={y=-227,x=44,},name='list_rank_bg_2',comment='排名背景圈',item=1,pic='common/rank_list_top_bg.png',},
	}
	local txtList={
		{txt='1',name='list_rank',align=1,atlas={fnt='fnt/num_48.fnt',},offset={y=-201,x=-123,},item=1,},
		{txt='玩家',name='player_name',color={b=255,g=255,r=255,},align=0,offset={y=-190,x=-50,},item=1,size=16,},
		{txt='99999',name='attribute_value',align=0,offset={y=-226,x=-50,},item=1,color={b=255,g=255,r=255,},},
		{txt='排行榜暂无信息，要加油哦！',hide=0,name='show_none_txt',color={b=255,g=255,r=255,},align=1,offset={y=-50,x=0,},itrm=0,size=18,},
	}
	local scroll_info={item_h=106,direction=1,y=140,item_w=425,view_w=425,item_bg='listItem_bg',x=15,view_h=480,bar={x_offset=0,},}
	
	return spriteList,txtList,scroll_info
end