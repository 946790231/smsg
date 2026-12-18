function TopRankUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='pop_bg',comment='弹出层背景',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},comment='标题：排行',name='title_txt',pic='pk/title_txt_rank.png',},
		{offset={y=168,x=-1,},name='tab_bg',comment='凹槽',pic='common/tab_bg.png',},
	}
	local txtList={
		{txt='排行榜暂无信息，要加油哦！',name='show_none_txt',align=1,color={r=255,g=255,b=255,},offset={y=-50,x=0,},size=18,hide=1},
	}
	return spriteList,txtList
end