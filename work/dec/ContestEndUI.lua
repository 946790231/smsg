function ContestEndUIPanelData()
	local spriteList={
		{offset={y=96,x=0,},comment='背景',name='bg',pic='contest/bg.png',},
		{offset={y=108,x=0,},comment='第x轮倒计时',name='di_startTime',pic='contest/di_startTime.png',},
		{offset={y=63,x=0,},comment='时间背景',name='time_bg',pic='contest/time_bg.png',},
		{offset={y=63,x=28,},name='maohao1',comment='冒号',pic='contest/maohao.png',},
		{offset={y=63,x=-30,},name='maohao2',comment='冒号',pic='contest/maohao.png',},
		{offset={y=-198,x=-6,},name='listItem_bg',comment='Item背景',item=1,pic='contest/team_bg.png',},
		{offset={y=-212,x=-131,},comment='框1',scale={y=0.8,x=0.8,},name='listItem_good_bg1',item=1,pic='common/head_color_01.png',},
		{offset={y=-212,x=-131,},name='listItem_good1',item=1,comment='奖品1',pic='events/icon_frame_img.png',},
		{offset={y=-260,x=-131,},name='name_bg_1',item=1,comment='奖品名字1',pic='events/goods_maxname_bg.png',},
		{offset={y=-212,x=-50,},comment='框2',scale={y=0.8,x=0.8,},name='listItem_good_bg2',item=1,pic='common/head_color_01.png',},
		{offset={y=-212,x=-50,},name='listItem_good2',item=1,comment='奖品2',pic='events/icon_frame_img.png',},
		{offset={y=-260,x=-50,},name='name_bg_2',item=1,comment='奖品名字2',pic='events/goods_maxname_bg.png',},
		{offset={y=-212,x=32,},comment='框3',scale={y=0.8,x=0.8,},name='listItem_good_bg3',item=1,pic='common/head_color_01.png',},
		{offset={y=-212,x=32,},name='listItem_good3',item=1,comment='奖品3',pic='events/icon_frame_img.png',},
		{offset={y=-260,x=32,},name='name_bg_3',item=1,comment='奖品名字4',pic='events/goods_maxname_bg.png',},
		{offset={y=-212,x=114,},comment='框4',scale={y=0.8,x=0.8,},name='listItem_good_bg4',item=1,pic='common/head_color_01.png',},
		{offset={y=-212,x=114,},name='listItem_good4',item=1,comment='奖品4',pic='events/icon_frame_img.png',},
		{offset={y=-260,x=114,},name='name_bg_4',item=1,comment='奖品名字4',pic='events/goods_maxname_bg.png',},
		{offset={y=-144,x=-118,},name='qiang',comment='强字的图',item=1,pic='contest/qiang.png',},
		{offset={y=-144,x=-56,},name='jiangli_txt',comment='奖励内容',item=1,pic='contest/jiangli_txt.png',},
		{offset={y=-141,x=99,},name='listItem_button',item=1,comment='领取按钮',btn={p='contest/item_pre.png',d='contest/item_dis.png',n='contest/item_nor.png',},pic='events/receive_text.png',},
	}
	local txtList={
		{txt='00 00 00',name='time_txt',comment='时间',align=1,atlas={fnt='fnt/num26_yellow_img.fnt',},color={b=33,g=54,r=92,},offset={y=61,x=-1,},},
		{txt='1',name='lun_time',comment='时间',align=1,atlas={fnt='fnt/num_24_white.fnt',},color={b=33,g=54,r=92,},offset={y=108,x=-48,},},
		{txt='',name='good_name4',item=1,color={r=255,g=255,b=255,},offset={y=-261,x=117,},align=1,size=12,},
		{txt='',name='good_name3',item=1,color={r=255,g=255,b=255,},offset={y=-261,x=33,},align=1,size=12,},
		{txt='',name='good_name2',item=1,color={r=255,g=255,b=255,},offset={y=-261,x=-51,},align=1,size=12,},
		{txt='',name='good_name1',item=1,color={r=255,g=255,b=255,},offset={y=-261,x=-135,},align=1,size=12,},
		{txt='',item=1,comment='128强',atlas={fnt='fnt/num26_yellow_img.fnt',},align=2,color={b=33,g=54,r=92,},offset={y=-147,x=-130,},name='qiang_txt',},
	}
	local scroll_info={item_h=175,direction=1,y=110,x=0,view_w=430,item_bg='listItem_bg',item_w=420,view_h=280,bar={x_offset=100,hide=1,},}
	
	return spriteList,txtList,scroll_info
end