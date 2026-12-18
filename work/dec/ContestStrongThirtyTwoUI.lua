function ContestStrongThirtyTwoUIPanelData()
	local spriteList={
		-- {offset={y=0,x=0,},name='title',comment='tab',btn={p='contest/group_pre.png',d='contest/group_dis.png',n='contest/group_nor.png',},pic='',},
		-- {offset={y=0,x=-104,},name='strong_32',comment='32强',pic='contest/strong_32.png',},
		-- {offset={y=0,x=3,},name='daojishi',comment='倒计时',pic='contest/daojishi.png',},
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


		--9-16组
		{offset={y=-198,x=-165,},name='user_group9_name1',comment='组名9用户名1',pic='contest/contest_win.png',},
		{offset={y=-198,x=-113,},name='user_group9',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-198,x=-60,},name='user_group9_name2',comment='组名9用户名2',pic='contest/contest_win.png',},

		{offset={y=-198,x=56,},name='user_group10_name1',comment='组名10用户名1',pic='contest/contest_win.png',},
		{offset={y=-198,x=108,},name='user_group10',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-198,x=161,},name='user_group10_name2',comment='组名10用户名2',pic='contest/contest_win.png',},

		{offset={y=-235,x=-165,},name='user_group11_name1',comment='组名11用户名1',pic='contest/contest_win.png',},
		{offset={y=-235,x=-113,},name='user_group11',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-235,x=-60,},name='user_group11_name2',comment='组名11用户名2',pic='contest/contest_win.png',},

		{offset={y=-235,x=56,},name='user_group12_name1',comment='组名12用户名1',pic='contest/contest_win.png',},
		{offset={y=-235,x=108,},name='user_group12',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-235,x=161,},name='user_group12_name2',comment='组名12用户名2',pic='contest/contest_win.png',},

		{offset={y=-272,x=-165,},name='user_group13_name1',comment='组名13用户名1',pic='contest/contest_win.png',},
		{offset={y=-272,x=-113,},name='user_group13',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-272,x=-60,},name='user_group13_name2',comment='组名13用户名2',pic='contest/contest_win.png',},

		{offset={y=-272,x=56,},name='user_group14_name1',comment='组名14用户名1',pic='contest/contest_win.png',},
		{offset={y=-272,x=108,},name='user_group14',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-272,x=161,},name='user_group14_name2',comment='组名14用户名2',pic='contest/contest_win.png',},

		{offset={y=-309,x=-165,},name='user_group15_name1',comment='组名15用户名1',pic='contest/contest_win.png',},
		{offset={y=-309,x=-113,},name='user_group15',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-309,x=-60,},name='user_group15_name2',comment='组名15用户名2',pic='contest/contest_win.png',},

		{offset={y=-309,x=56,},name='user_group16_name1',comment='组名16用户名1',pic='contest/contest_win.png',},
		{offset={y=-309,x=108,},name='user_group16',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-309,x=161,},name='user_group16_name2',comment='组名16用户名2',pic='contest/contest_win.png',},

		--17-24组
		{offset={y=-346,x=-165,},name='user_group17_name1',comment='组名17用户名1',pic='contest/contest_win.png',},
		{offset={y=-346,x=-113,},name='user_group17',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-346,x=-60,},name='user_group17_name2',comment='组名17用户名2',pic='contest/contest_win.png',},

		{offset={y=-346,x=56,},name='user_group18_name1',comment='组名18用户名1',pic='contest/contest_win.png',},
		{offset={y=-346,x=108,},name='user_group18',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-346,x=161,},name='user_group18_name2',comment='组名18用户名2',pic='contest/contest_win.png',},

		{offset={y=-383,x=-165,},name='user_group19_name1',comment='组名19用户名1',pic='contest/contest_win.png',},
		{offset={y=-383,x=-113,},name='user_group19',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-383,x=-60,},name='user_group19_name2',comment='组名19用户名2',pic='contest/contest_win.png',},

		{offset={y=-383,x=56,},name='user_group20_name1',comment='组名20用户名1',pic='contest/contest_win.png',},
		{offset={y=-383,x=108,},name='user_group20',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-383,x=161,},name='user_group20_name2',comment='组名20用户名2',pic='contest/contest_win.png',},

		{offset={y=-420,x=-165,},name='user_group21_name1',comment='组名21用户名1',pic='contest/contest_win.png',},
		{offset={y=-420,x=-113,},name='user_group21',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-420,x=-60,},name='user_group21_name2',comment='组名21用户名2',pic='contest/contest_win.png',},

		{offset={y=-420,x=56,},name='user_group22_name1',comment='组名22用户名1',pic='contest/contest_win.png',},
		{offset={y=-420,x=108,},name='user_group22',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-420,x=161,},name='user_group22_name2',comment='组名22用户名2',pic='contest/contest_win.png',},

		{offset={y=-457,x=-165,},name='user_group23_name1',comment='组名23用户名1',pic='contest/contest_win.png',},
		{offset={y=-457,x=-113,},name='user_group23',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-457,x=-60,},name='user_group23_name2',comment='组名23用户名2',pic='contest/contest_win.png',},

		{offset={y=-457,x=56,},name='user_group24_name1',comment='组名24用户名1',pic='contest/contest_win.png',},
		{offset={y=-457,x=108,},name='user_group24',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-457,x=161,},name='user_group24_name2',comment='组名24用户名2',pic='contest/contest_win.png',},

		--25-32组
		{offset={y=-494,x=-165,},name='user_group25_name1',comment='组名25用户名1',pic='contest/contest_win.png',},
		{offset={y=-494,x=-113,},name='user_group25',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-494,x=-60,},name='user_group25_name2',comment='组名25用户名2',pic='contest/contest_win.png',},

		{offset={y=-494,x=56,},name='user_group26_name1',comment='组名26用户名1',pic='contest/contest_win.png',},
		{offset={y=-494,x=108,},name='user_group26',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-494,x=161,},name='user_group26_name2',comment='组名26用户名2',pic='contest/contest_win.png',},

		{offset={y=-531,x=-165,},name='user_group27_name1',comment='组名27用户名1',pic='contest/contest_win.png',},
		{offset={y=-531,x=-113,},name='user_group27',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-531,x=-60,},name='user_group27_name2',comment='组名27用户名2',pic='contest/contest_win.png',},

		{offset={y=-531,x=56,},name='user_group28_name1',comment='组名28用户名1',pic='contest/contest_win.png',},
		{offset={y=-531,x=108,},name='user_group28',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-531,x=161,},name='user_group28_name2',comment='组名28用户名2',pic='contest/contest_win.png',},

		{offset={y=-568,x=-165,},name='user_group29_name1',comment='组名29用户名1',pic='contest/contest_win.png',},
		{offset={y=-568,x=-113,},name='user_group29',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-568,x=-60,},name='user_group29_name2',comment='组名29用户名2',pic='contest/contest_win.png',},

		{offset={y=-568,x=56,},name='user_group30_name1',comment='组名30用户名1',pic='contest/contest_win.png',},
		{offset={y=-568,x=108,},name='user_group30',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-568,x=161,},name='user_group30_name2',comment='组名30用户名2',pic='contest/contest_win.png',},

		{offset={y=-605,x=-165,},name='user_group31_name1',comment='组名31用户名1',pic='contest/contest_win.png',},
		{offset={y=-605,x=-113,},name='user_group31',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-605,x=-60,},name='user_group31_name2',comment='组名31用户名2',pic='contest/contest_win.png',},

		{offset={y=-605,x=56,},name='user_group32_name1',comment='组名32用户名1',pic='contest/contest_win.png',},
		{offset={y=-605,x=108,},name='user_group32',comment='vs',zorder=1,pic='contest/vs.png',},
		{offset={y=-605,x=161,},name='user_group32_name2',comment='组名32用户名2',pic='contest/contest_win.png',},
	}
	local txtList={
		--时间
		-- {txt='00:00:00',name='time_start_txt',align=1,offset={y=-2,x=110,},atlas={fnt='fnt/num18_yellow_img.fnt',},},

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

		--9-16组名字
		{txt='',name='user_group9_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-198,x=-166,},size=14,},
		{txt='',name='user_group9_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-198,x=-59,},size=14,},
		{txt='',name='user_group10_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-198,x=54,},size=14,},
		{txt='',name='user_group10_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-198,x=163,},size=14,},

		{txt='',name='user_group11_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-235,x=-166,},size=14,},
		{txt='',name='user_group11_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-235,x=-59,},size=14,},
		{txt='',name='user_group12_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-235,x=54,},size=14,},
		{txt='',name='user_group12_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-235,x=163,},size=14,},

		{txt='',name='user_group13_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-272,x=-166,},size=14,},
		{txt='',name='user_group13_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-272,x=-59,},size=14,},
		{txt='',name='user_group14_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-272,x=54,},size=14,},
		{txt='',name='user_group14_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-272,x=163,},size=14,},

		{txt='',name='user_group15_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-309,x=-166,},size=14,},
		{txt='',name='user_group15_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-309,x=-59,},size=14,},
		{txt='',name='user_group16_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-309,x=54,},size=14,},
		{txt='',name='user_group16_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-309,x=163,},size=14,},

		--17-24组
		{txt='',name='user_group17_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-346,x=-166,},size=14,},
		{txt='',name='user_group17_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-346,x=-59,},size=14,},
		{txt='',name='user_group18_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-346,x=54,},size=14,},
		{txt='',name='user_group18_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-346,x=163,},size=14,},

		{txt='',name='user_group19_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-383,x=-166,},size=14,},
		{txt='',name='user_group19_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-383,x=-59,},size=14,},
		{txt='',name='user_group20_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-383,x=54,},size=14,},
		{txt='',name='user_group20_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-383,x=163,},size=14,},

		{txt='',name='user_group21_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-420,x=-166,},size=14,},
		{txt='',name='user_group21_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-420,x=-59,},size=14,},
		{txt='',name='user_group22_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-420,x=54,},size=14,},
		{txt='',name='user_group22_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-420,x=163,},size=14,},

		{txt='',name='user_group23_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-457,x=-166,},size=14,},
		{txt='',name='user_group23_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-457,x=-59,},size=14,},
		{txt='',name='user_group24_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-457,x=54,},size=14,},
		{txt='',name='user_group24_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-457,x=163,},size=14,},

		--25-32组
		{txt='',name='user_group25_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-494,x=-166,},size=14,},
		{txt='',name='user_group25_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-494,x=-59,},size=14,},
		{txt='',name='user_group26_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-494,x=54,},size=14,},
		{txt='',name='user_group26_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-494,x=163,},size=14,},

		{txt='',name='user_group27_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-531,x=-166,},size=14,},
		{txt='',name='user_group27_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-531,x=-59,},size=14,},
		{txt='',name='user_group28_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-531,x=54,},size=14,},
		{txt='',name='user_group28_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-531,x=163,},size=14,},

		{txt='',name='user_group29_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-568,x=-166,},size=14,},
		{txt='',name='user_group29_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-568,x=-59,},size=14,},
		{txt='',name='user_group30_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-568,x=54,},size=14,},
		{txt='',name='user_group30_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-568,x=163,},size=14,},

		{txt='',name='user_group31_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-605,x=-166,},size=14,},
		{txt='',name='user_group31_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-605,x=-59,},size=14,},
		{txt='',name='user_group32_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-605,x=54,},size=14,},
		{txt='',name='user_group32_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-605,x=163,},size=14,},

	}
	return spriteList,txtList
end