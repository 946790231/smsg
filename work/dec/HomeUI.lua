function HomeUIPanelData()
	local spriteList={
		{offset={y=-43,x=-174,},name='button_txt_update',comment='按钮升级',btn={p='common/button_120_pressed.png',d='common/button_120_disable.png',n='common/button_120_normal.png',},pic='1.home/hero_update_txt.png',},
		{offset={y=-43,x=-57,},name='button_txt_upgrade',comment='按钮进阶',btn={p='common/button_120_pressed.png',d='common/button_120_disable.png',n='common/button_120_normal.png',},pic='1.home/hero_upgrade_txt.png',},
		{offset={y=-43,x=176,},name='button_txt_extends',comment='按钮继承',btn={p='common/button_120_pressed.png',d='common/button_120_disable.png',n='common/button_120_normal.png',},pic='1.home/hero_extends_txt.png',},
		{offset={y=-43,x=60,},name='button_txt_ritual',comment='按钮血祭',btn={p='common/button_120_pressed.png',d='common/button_120_disable.png',n='common/button_120_normal.png',},pic='1.home/hero_ritual_txt.png',},
		{offset={y=-196,x=0,},name='home_btn_bg_center',comment='按钮背景',pic='1.home/home_btn_bg.png',},
		{offset={y=-268,x=140,},name='button_txt_heros',comment='武将按钮文字',btn={p='1.home/button_heros_pressed.png',d='',n='1.home/button_heros_normal.png',},pic='',},
		{offset={y=-155,x=152,},name='button_txt_skill',comment='技能按钮文字',btn={p='1.home/button_skill_pressed.png',d='1.home/button_skill_disable.png',n='1.home/button_skill_normal.png',},pic='',},
		{offset={y=-268,x=-138,},name='button_txt_tensei',comment='转生按钮文字',btn={p='1.home/button_tensei_pressed.png',d='',n='1.home/button_tensei_normal.png',},pic='',},
		{offset={y=-155,x=-150,},name='button_txt_equipment',comment='背包按钮文字',btn={p='1.home/button_equipment_pressed.png',d='',n='1.home/button_equipment_normal.png',},pic='',},
		{offset={y=-213,x=2,},name='button_txt_events',comment='活动文字',btn={p='1.home/home_events_pressed.png',d='',n='1.home/home_events_normal.png',},pic='',},
		{offset={y=49,x=36,},comment='',name='time',zorder=-1,pic='events/card_bottom_bg.png',},
		{offset={y=210,x=-190,},name='gift_box_icon',comment='礼包',zorder=3,btn={p='1.home/gift_box_btn_press.png',d='',n='1.home/gift_box_btn_nor.png',},pic='1.home/gift_box_btn_nor.png',},
		{offset={y=2,x=-190,},name='gold_box_img',comment='在线礼包',zorder=3,btn={p='1.home/online_box_btn_press.png',d='',n='1.home/online_box_btn_nor.png',},pic='1.home/online_box_btn_nor.png',},
		{offset={y=-85,x=-190,},name='loginIcon',comment='登陆奖励',btn={p='1.home/login_box_btn_press.png',d='',n='1.home/login_box_btn_nor.png',},zorder=3,pic='1.home/login_box_btn_nor.png',},
		{offset={y=-172,x=-190,},name='seriesLogin_icon',comment='连续登陆',btn={p='1.home/seriesLogin_box_btn_press.png',d='',n='1.home/seriesLogin_box_btn_nor.png',},zorder=3,pic='1.home/seriesLogin_box_btn_nor.png',},
		{offset={y=-253,x=-190,},name='limited_icon',comment='限时礼包',zorder=3,btn={p='1.home/online_box_btn_press.png',d='',n='1.home/online_box_btn_nor.png',},pic='1.home/online_box_btn_nor.png',},
	}
	local txtList={
		{txt='00:00:00',offset={y=-38,x=-190,},comment='在线奖励倒计时',align=1,color={r=92,g=54,b=33,},atlas={fnt='fnt/num16_img.fnt',},zorder=3,name='time_txt',},
		{txt='00:00:00',name='login_txt',comment='登陆奖励倒计时',color={b=33,g=54,r=92,},align=1,atlas={fnt='fnt/num16_img.fnt',},zorder=3,offset={y=-129,x=-190,},},
		{txt='00:00:00',name='seriesLogin_txt',comment='连续登陆奖励倒计时',color={b=33,g=54,r=92,},align=1,atlas={fnt='fnt/num16_img.fnt',},zorder=3,offset={y=-211,x=-190,},},
		{txt='00:00:00',offset={y=-292,x=-190,},comment='限时奖励倒计时',align=1,color={r=92,g=54,b=33,},atlas={fnt='fnt/num16_img.fnt',},zorder=3,name='limitedTime_txt',},
	}
	return spriteList,txtList
end