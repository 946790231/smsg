function ContestStrongOneUIPanelData()
	local spriteList={
		--{offset={y=0,x=0,},name='title',comment='tab',btn={p='contest/group_pre.png',d='contest/group_dis.png',n='contest/group_nor.png',},pic='',},
		-- {offset={y=0,x=-104,},name='strong_1',comment='1强',pic='contest/strong_1.png',},
		-- {offset={y=0,x=-5,},name='daojishi',comment='倒计时',pic='contest/daojishi.png',},
		--1-1组
		{offset={y=-50,x=-52,},name='user_group1_name1',comment='组名1用户名1',pic='contest/contest_win.png',},
		{offset={y=-50,x=0,},name='user_group1',comment='user_group1',zorder=1,pic='contest/vs.png',},
		{offset={y=-50,x=53,},name='user_group1_name2',comment='组名1用户名2',pic='contest/contest_win.png',},

	}
	local txtList={
		--时间
		-- {txt='00:00:00',name='time_start_txt',align=1,offset={y=-2,x=102,},atlas={fnt='fnt/num18_yellow_img.fnt',},},

		--1-1组的名字
		{txt='',name='user_group1_name1_txt',color={b=255,g=255,r=255,},align=1,offset={y=-50,x=-52,},size=14,},
		{txt='',name='user_group1_name2_txt',color={b=255,g=255,r=255,},align=1,offset={y=-50,x=53,},size=14,},
	}
	return spriteList,txtList
end