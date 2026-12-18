function TowerMapUIPanelData()
	local spriteList={
		{offset={y=-364,x=0,},comment='下部背景',name='bg_bottom',zorder=1,pic='tower/bg_bottom.png',},
		{offset={y=371,x=0,},comment='上部背景',name='bg_top',zorder=1,pic='tower/bg_top.png',},
		{offset={y=-305,x=0,},name='map_bottom',comment='下面的墙',zorder=1,pic='tower/map_bottom.png',},
		{offset={y=303,x=1,},comment='上面的墙',name='map_top',zorder=1,pic='tower/map_top.png',},
		{offset={y=299,x=-203,},comment='入口的门',pic='tower/gate.png',name='gate',zorder=1,hide=1,},
		{offset={y=370,x=116,},comment='怪物数量',name='troop_count_bg',zorder=1,pic='tower/troop_count.png',},
		{offset={y=-307,x=102,},comment='层数',name='floor_count_bg',zorder=1,pic='tower/floor_count.png',},
		{offset={y=370,x=-148,},comment='层数值背景',name='txt_floor_value_bg',zorder=1,pic='tower/value_bg_short.png',},
		{offset={y=370,x=29,},comment='宝箱数量值背景',name='txt_box_count_value_bg',zorder=1,pic='tower/value_bg_short.png',},
		{offset={y=370,x=204,},comment='怪物数量值背景',name='value_bg_short',zorder=1,pic='tower/value_bg_short.png',},
		{offset={y=-308,x=184,},comment='怪物数量值背景',name='value_bg',zorder=1,pic='tower/value_bg.png',},
		{offset={y=370,x=-47,},comment='宝箱数量',name='txt_box_count',zorder=1,pic='tower/box_count.png',},
		{offset={y=386,x=-207,},comment='火图标',name='fire_icon',zorder=1,pic='tower/fire.png',},
		{offset={y=-367,x=0,},name='button_txt_exit',comment='撤退',btn={p='tower/button129_pressed.png',d='',n='tower/button129_normal.png',},zorder=1,pic='tower/exit.png',},
	}
	local txtList={
		{txt='0/100',name='txt_floor_value',offset={y=-309,x=186,},align=1,comment='层数值',zorder=1,atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='0/0',name='txt_box_count_value',offset={y=368,x=30,},align=1,comment='宝箱数量值',zorder=1,atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='0/0',name='txt_troop_count_value',offset={y=368,x=207,},align=1,comment='怪物数量值',zorder=1,atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='0',name='txt_fire_value',offset={y=368,x=-149,},align=1,comment='火数',zorder=1,atlas={fnt='fnt/num_16_infor.fnt',},},
	}
	return spriteList,txtList
end