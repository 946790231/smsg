function ContestPourUIPanelData()
	local spriteList={
		-- {offset={y=0,x=0,},name='title',comment='tab',btn={p='contest/group_pre.png',d='contest/group_dis.png',n='contest/group_nor.png',},pic='',},
		-- {offset={y=0,x=-104,},name='pour',comment='下注冠军',pic='contest/pour.png',},
		-- {offset={y=0,x=3,},name='daojishi',comment='倒计时',pic='contest/daojishi.png',},

		--第一组
		{offset={y=-55,x=-52,},name='user_group1_name1',comment='组名1用户名1',pic='contest/contest_pour.png',},
		{offset={y=-55,x=0,},name='user_group1',comment='user_group1',zorder=1,pic='contest/vs.png',},
		{offset={y=-55,x=53,},name='user_group1_name2',comment='组名1用户名2',pic='contest/contest_pour.png',},
		{offset={y=-56,x=-157,},name='group1_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-56,x=-157,},name='group1_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-56,x=156,},name='group1_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-56,x=156,},name='group1_button_2_txt',comment='下注按钮按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-85,x=-77,},name='user_group1_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-85,x=32,},name='user_group1_haspour2',comment='已下注2',pic='contest/haspour.png',},

		--2组
		{offset={y=-120,x=-52,},name='user_group2_name1',comment='组名2用户名1',pic='contest/contest_pour.png',},
		{offset={y=-120,x=0,},name='user_group2',comment='user_group2',zorder=1,pic='contest/vs.png',},
		{offset={y=-120,x=53,},name='user_group2_name2',comment='组名2用户名2',pic='contest/contest_pour.png',},
		{offset={y=-121,x=-157,},name='group2_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-121,x=-157,},name='group2_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-121,x=156,},name='group2_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-121,x=156,},name='group2_button_2_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-150,x=-77,},name='user_group2_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-150,x=32,},name='user_group2_haspour2',comment='已下注2',pic='contest/haspour.png',},

		--3组
		{offset={y=-185,x=-52,},name='user_group3_name1',comment='组名3用户名1',pic='contest/contest_pour.png',},
		{offset={y=-185,x=0,},name='user_group3',comment='user_group3',zorder=1,pic='contest/vs.png',},
		{offset={y=-185,x=53,},name='user_group3_name2',comment='组名3用户名2',pic='contest/contest_pour.png',},
		{offset={y=-186,x=-157,},name='group3_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-186,x=-157,},name='group3_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-186,x=156,},name='group3_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-186,x=156,},name='group3_button_2_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-215,x=-77,},name='user_group3_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-215,x=32,},name='user_group3_haspour2',comment='已下注2',pic='contest/haspour.png',},

		--4组
		{offset={y=-250,x=-52,},name='user_group4_name1',comment='组名4用户名1',pic='contest/contest_pour.png',},
		{offset={y=-250,x=0,},name='user_group4',comment='user_group4',zorder=1,pic='contest/vs.png',},
		{offset={y=-250,x=53,},name='user_group4_name2',comment='组名3用户名2',pic='contest/contest_pour.png',},
		{offset={y=-251,x=-157,},name='group4_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-251,x=-157,},name='group4_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-251,x=156,},name='group4_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-251,x=156,},name='group4_button_2_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-280,x=-77,},name='user_group4_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-280,x=32,},name='user_group4_haspour2',comment='已下注2',pic='contest/haspour.png',},



		--5组
		{offset={y=-315,x=-52,},name='user_group5_name1',comment='组名5用户名1',pic='contest/contest_pour.png',},
		{offset={y=-315,x=0,},name='user_group5',comment='user_group5',zorder=1,pic='contest/vs.png',},
		{offset={y=-315,x=53,},name='user_group5_name2',comment='组名5用户名2',pic='contest/contest_pour.png',},
		{offset={y=-316,x=-157,},name='group5_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-316,x=-157,},name='group5_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-316,x=156,},name='group5_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-316,x=156,},name='group5_button_2_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-345,x=-77,},name='user_group5_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-345,x=32,},name='user_group5_haspour2',comment='已下注2',pic='contest/haspour.png',},

		--6组
		{offset={y=-380,x=-52,},name='user_group6_name1',comment='组名6用户名1',pic='contest/contest_pour.png',},
		{offset={y=-380,x=0,},name='user_group6',comment='user_group6',zorder=1,pic='contest/vs.png',},
		{offset={y=-380,x=53,},name='user_group6_name2',comment='组名6用户名2',pic='contest/contest_pour.png',},
		{offset={y=-381,x=-157,},name='group6_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-381,x=-157,},name='group6_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-381,x=156,},name='group6_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-381,x=156,},name='group6_button_2_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-410,x=-77,},name='user_group6_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-410,x=32,},name='user_group6_haspour2',comment='已下注2',pic='contest/haspour.png',},

		--7组
		{offset={y=-445,x=-52,},name='user_group7_name1',comment='组名7用户名1',pic='contest/contest_pour.png',},
		{offset={y=-445,x=0,},name='user_group7',comment='user_group7',zorder=1,pic='contest/vs.png',},
		{offset={y=-445,x=53,},name='user_group7_name2',comment='组名7用户名2',pic='contest/contest_pour.png',},
		{offset={y=-446,x=-157,},name='group7_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-446,x=-157,},name='group7_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-446,x=156,},name='group7_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-446,x=156,},name='group7_button_2_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-475,x=-77,},name='user_group7_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-475,x=32,},name='user_group7_haspour2',comment='已下注2',pic='contest/haspour.png',},

		--8组
		{offset={y=-510,x=-52,},name='user_group8_name1',comment='组名8用户名1',pic='contest/contest_pour.png',},
		{offset={y=-510,x=0,},name='user_group8',comment='user_group8',zorder=1,pic='contest/vs.png',},
		{offset={y=-510,x=53,},name='user_group8_name2',comment='组名8用户名2',pic='contest/contest_pour.png',},
		{offset={y=-511,x=-157,},name='group8_button_1',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-511,x=-157,},name='group8_button_1_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-511,x=156,},name='group8_button_2',comment='下注按钮',pic='contest/pour_button_nor.png',},
		{offset={y=-511,x=156,},name='group8_button_2_txt',comment='下注按钮文字',pic='contest/pour_txt.png',},
		{offset={y=-540,x=-77,},name='user_group8_haspour1',comment='已下注1',pic='contest/haspour.png',},
		{offset={y=-540,x=32,},name='user_group8_haspour2',comment='已下注2',pic='contest/haspour.png',},

	}
	local txtList={
		--{txt='00:00:00',name='time_start_txt',align=1,offset={y=-2,x=110,},atlas={fnt='fnt/num18_yellow_img.fnt',},},

		--1组
		{txt='',name='user_group1_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-55,x=-52,},size=14,},
		{txt='',name='user_group1_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-55,x=53,},size=14,},
		{txt='',name='user_group1_pour1_txt',align=0,offset={y=-86,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group1_pour2_txt',align=0,offset={y=-86,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},

		--2组
		{txt='',name='user_group2_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-120,x=-52,},size=14,},
		{txt='',name='user_group2_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-120,x=53,},size=14,},
		{txt='',name='user_group2_pour1_txt',align=0,offset={y=-151,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group2_pour2_txt',align=0,offset={y=-151,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},


		--3组
		{txt='',name='user_group3_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-185,x=-52,},size=14,},
		{txt='',name='user_group3_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-185,x=53,},size=14,},
		{txt='',name='user_group3_pour1_txt',align=0,offset={y=-216,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group3_pour2_txt',align=0,offset={y=-216,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},

		--4组
		{txt='',name='user_group4_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-250,x=-52,},size=14,},
		{txt='',name='user_group4_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-250,x=53,},size=14,},
		{txt='',name='user_group4_pour1_txt',align=0,offset={y=-281,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group4_pour2_txt',align=0,offset={y=-281,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},

		--5组
		{txt='',name='user_group5_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-315,x=-52,},size=14,},
		{txt='',name='user_group5_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-315,x=53,},size=14,},
		{txt='',name='user_group5_pour1_txt',align=0,offset={y=-346,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group5_pour2_txt',align=0,offset={y=-346,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},

		--6组
		{txt='',name='user_group6_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-380,x=-52,},size=14,},
		{txt='',name='user_group6_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-380,x=53,},size=14,},
		{txt='',name='user_group6_pour1_txt',align=0,offset={y=-411,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group6_pour2_txt',align=0,offset={y=-411,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},

		--7组
		{txt='',name='user_group7_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-445,x=-52,},size=14,},
		{txt='',name='user_group7_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-445,x=53,},size=14,},
		{txt='',name='user_group7_pour1_txt',align=0,offset={y=-476,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group7_pour2_txt',align=0,offset={y=-476,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},

		--8组
		{txt='',name='user_group8_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-510,x=-52,},size=14,},
		{txt='',name='user_group8_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-510,x=53,},size=14,},
		{txt='',name='user_group8_pour1_txt',align=0,offset={y=-541,x=-51,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='',name='user_group8_pour2_txt',align=0,offset={y=-541,x=59,},atlas={fnt='fnt/num_14_img.fnt',},},

	}
	return spriteList,txtList
end