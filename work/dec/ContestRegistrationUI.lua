function ContestRegistrationUIPanelData()
	local spriteList={
		{offset={y=98,x=0,},name='page_bg',comment='背景',pic='contest/bg.png',},
		{offset={y=-114,x=0,},comment='背景',name='page_bg2',pic='contest/bg_1.png',},
		{offset={y=62,x=0,},name='time_bg',comment='时间背景',pic='contest/time_bg.png',},
		{offset={y=112,x=0,},name='lun_bg',comment='第一轮',pic='contest/lun_bg.png',},
		{offset={y=-254,x=0,},name='button_registration',comment='开始报名',btn={p='common/button194_red_pressed.png',d='',n='common/button194_red_normal.png',},pic='contest/clicl_registration.png',},
		{offset={y=-51,x=-106,},name='grouping_bg1',comment='小组背景1',pic='contest/grouping_bg.png',},
		{offset={y=-51,x=-106,},name='qinglong_group',comment='青龙组',pic='contest/12801.png',},
		{offset={y=-51,x=110,},name='grouping_bg2',comment='小组背景2',pic='contest/grouping_bg.png',},
		{offset={y=-51,x=110,},name='baihu_group',comment='白虎组',pic='contest/12802.png',},
		{offset={y=-148,x=-106,},name='grouping_bg3',comment='小组背景3',pic='contest/grouping_bg.png',},
		{offset={y=-148,x=-106,},name='zhuque_group',comment='朱雀组',pic='contest/12803.png',},
		{offset={y=-148,x=110,},name='grouping_bg4',comment='小组背景4',pic='contest/grouping_bg.png',},
		{offset={y=-148,x=110,},name='xuanwu_group',comment='玄武组',pic='contest/12804.png',},
		{offset={y=-93,x=-75,},comment='青龙组满员',pic='contest/contest_noPosition.png',name='qinglong_over',hide=1,},
		{offset={y=-93,x=141,},comment='白虎组满员',pic='contest/contest_noPosition.png',name='baihu_over',hide=1,},
		{offset={y=-187,x=-75,},comment='朱雀组满员',pic='contest/contest_noPosition.png',name='zhuque_over',hide=1,},
		{offset={y=-187,x=141,},comment='玄武组满员',pic='contest/contest_noPosition.png',name='xuanwu_over',hide=1,},
		{offset={y=63,x=28,},name='maohao1',comment='冒号',pic='contest/maohao.png',},
		{offset={y=63,x=-30,},name='maohao2',comment='冒号',pic='contest/maohao.png',},
	}
	local txtList={
		{txt='',name='qinglong_txt',offset={y=-93,x=-120,},align=2,color={r=92,g=54,b=33,},atlas={fnt='fnt/num_16_white_new.fnt',},comment='青龙组人数',},
		{txt='',name='baihu_txt',offset={y=-93,x=96,},align=2,color={r=92,g=54,b=33,},atlas={fnt='fnt/num_16_white_new.fnt',},comment='白虎组人数',},
		{txt='',name='zhuque_txt',offset={y=-188,x=-120,},align=2,color={r=92,g=54,b=33,},atlas={fnt='fnt/num_16_white_new.fnt',},comment='朱雀组人数',},
		{txt='',name='xuanwu_txt',offset={y=-188,x=96,},align=2,color={r=92,g=54,b=33,},atlas={fnt='fnt/num_16_white_new.fnt',},comment='玄武组人数',},
		{txt='00 00 00',name='time_txt',offset={y=61,x=-1,},align=1,color={r=92,g=54,b=33,},atlas={fnt='fnt/num26_yellow_img.fnt',},comment='时间',},
	}
	return spriteList,txtList
end