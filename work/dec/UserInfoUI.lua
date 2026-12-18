function UserInfoUIPanelData()
	local spriteList={
		{offset={y=346,x=0,},name='user_info_bg',comment='用户信息区域',btn={p='1.user_info/user_info_bg.png',d='',n='1.user_info/user_info_bg.png',},pic='',},
		{offset={y=344,x=-193,},comment='背景',progress={percent=0,fg='1.user_info/exp_top_bg.png',ptype=1,},pic='events/active_bg.png',name='exp_progress',hide=1,},
		{offset={y=352,x=115,},name='hp_progress',progress={fg='1.user_info/fg_green.png',percent=0,ptype=1,},comment='体力进度条',pic='1.user_info/progress_bg.png',},
		{offset={y=362,x=-136,},comment='top_img',hide=1,name='vip_level',pic='toprank/v1.png',},
		{offset={y=330,x=-214,},comment='等级',name='user_level',pic='common/level_img.png',},
		{offset={y=370,x=-193,},comment='经验',name='user_exp',pic='1.userInfoDetail/exp_img.png',},
		{offset={y=315,x=34,},comment='银币',name='user_coin',pic='common/icon_coin.png',},
		{offset={y=315,x=-130,},comment='元宝',name='user_gold',pic='common/icon_gold.png',},
		{offset={y=353,x=216,},name='add_power',comment='增体力',btn={p='1.user_info/add_btn_pressed.png',d='',n='1.user_info/add_btn_normal.png',},pic='',},
		{offset={y=315,x=-10,},name='add_gold',comment='增元宝',btn={p='1.user_info/add_btn_pressed.png',d='',n='1.user_info/add_btn_normal.png',},pic='',},
		{offset={y=299,x=209,},name='butty_img',comment='小秘书',btn={p='1.home/butty_bg.png',d='',n='1.home/butty_bg.png',},pic='1.home/butty_img.png',},
		--{offset={y=299,x=209,},name='eye_img',comment='眼睛',pic='1.home/butty_img1.png',},
		{offset={y=318,x=190,},comment='小秘书提醒',pic='1.home/have_new_task.png',name='remind_img',hide=1,},
	}
	local txtList={
		{txt='三国大乐大乐',name='txt_nickname',color={r=246,g=223,b=156,},align=1,offset={y=353,x=-65,},size=16,},
		{txt='333',name='txt_level',align=1,offset={y=329,x=-175,},atlas={fnt='fnt/success_num.fnt',},},
		{txt='3',name='txt_gold',align=1,offset={y=314,x=-71,},atlas={fnt='fnt/num_16_yellow.fnt',},},
		{txt='3',name='txt_silver',align=1,offset={y=314,x=104,},atlas={fnt='fnt/num_16_yellow.fnt',},},
		{txt='30/300',name='txt_exp',align=1,offset={y=350,x=-192,},atlas={fnt='fnt/num_13_white.fnt',},},
		{txt='60/100',name='txt_hp',align=1,offset={y=352,x=111,},atlas={fnt='fnt/num16_img.fnt',},},
	}
	return spriteList,txtList
end