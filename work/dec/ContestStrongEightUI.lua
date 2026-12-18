function ContestStrongEightUIPanelData()
	local spriteList={
		-- {offset={y=0,x=0,},name='title',comment='tab',btn={p='contest/group_pre.png',d='contest/group_dis.png',n='contest/group_nor.png',},pic='',},
		-- {offset={y=0,x=-104,},name='strong_8',comment='8强',pic='contest/strong_8.png',},
		-- {offset={y=0,x=-5,},name='daojishi',comment='倒计时',pic='contest/daojishi.png',},
		--1-8组
		{offset={y=-50,x=-165,},name='user_group1_name1',comment='组名1用户名1',pic='contest/contest_win.png',},
		{offset={y=-50,x=-113,},name='user_group1',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-50,x=-60,},name='user_group1_name2',comment='组名1用户名2',pic='contest/contest_win.png',},

		{offset={y=-50,x=56,},name='user_group2_name1',comment='组名2用户名1',pic='contest/contest_win.png',},
		{offset={y=-50,x=108,},name='user_group2',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-50,x=161,},name='user_group2_name2',comment='组名2用户名2',pic='contest/contest_win.png',},

		{offset={y=-87,x=-165,},name='user_group3_name1',comment='组名3用户名1',pic='contest/contest_win.png',},
		{offset={y=-87,x=-113,},name='user_group3',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-87,x=-60,},name='user_group3_name2',comment='组名3用户名2',pic='contest/contest_win.png',},

		{offset={y=-87,x=56,},name='user_group4_name1',comment='组名4用户名1',pic='contest/contest_win.png',},
		{offset={y=-87,x=108,},name='user_group4',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-87,x=161,},name='user_group4_name2',comment='组名4用户名2',pic='contest/contest_win.png',},

		{offset={y=-124,x=-165,},name='user_group5_name1',comment='组名5用户名1',pic='contest/contest_win.png',},
		{offset={y=-124,x=-113,},name='user_group5',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-124,x=-60,},name='user_group5_name2',comment='组名5用户名2',pic='contest/contest_win.png',},

		{offset={y=-124,x=56,},name='user_group6_name1',comment='组名6用户名1',pic='contest/contest_win.png',},
		{offset={y=-124,x=108,},name='user_group6',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-124,x=161,},name='user_group6_name2',comment='组名6用户名2',pic='contest/contest_win.png',},

		{offset={y=-161,x=-165,},name='user_group7_name1',comment='组名7用户名1',pic='contest/contest_win.png',},
		{offset={y=-161,x=-113,},name='user_group7',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-161,x=-60,},name='user_group7_name2',comment='组名7用户名2',pic='contest/contest_win.png',},

		{offset={y=-161,x=56,},name='user_group8_name1',comment='组名8用户名1',pic='contest/contest_win.png',},
		{offset={y=-161,x=108,},name='user_group8',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-161,x=161,},name='user_group8_name2',comment='组名8用户名2',pic='contest/contest_win.png',},

	}
	local txtList={
		--时间
		-- {txt='00:00:00',name='time_start_txt',align=1,offset={y=-2,x=102,},atlas={fnt='fnt/num18_yellow_img.fnt',},},

		--1-8组的名字
		{txt='',name='user_group1_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-50,x=-166,},size=14,},
		{txt='',name='user_group1_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-50,x=-59,},size=14,},
		{txt='',name='user_group2_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-50,x=54,},size=14,},
		{txt='',name='user_group2_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-50,x=163,},size=14,},

		{txt='',name='user_group3_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-87,x=-166,},size=14,},
		{txt='',name='user_group3_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-87,x=-59,},size=14,},
		{txt='',name='user_group4_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-87,x=54,},size=14,},
		{txt='',name='user_group4_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-87,x=163,},size=14,},

		{txt='',name='user_group5_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-124,x=-166,},size=14,},
		{txt='',name='user_group5_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-124,x=-59,},size=14,},
		{txt='',name='user_group6_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-124,x=54,},size=14,},
		{txt='',name='user_group6_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-124,x=163,},size=14,},

		{txt='',name='user_group7_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-161,x=-166,},size=14,},
		{txt='',name='user_group7_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-161,x=-59,},size=14,},
		{txt='',name='user_group8_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-161,x=54,},size=14,},
		{txt='',name='user_group8_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-161,x=163,},size=14,},

	}
	return spriteList,txtList
end