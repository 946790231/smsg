function CampaignBossResultUIPanelData()
	local spriteList={
		{offset={y=106,x=-1,},name='win_light',comment='胜利光芒',pic='pk/win_light.png',},
		{offset={y=34,x=0,},name='pop_bg',comment='弹出层背景',pic='common/dialog_small_bg.png',},
		{offset={y=163,x=0,},comment='标题：战斗。。',name='title_fight',pic='9.UICampaign/title_txt.png',},
		{offset={y=158,x=185,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=77,x=0,},comment='底框',name='result_bg',pic='boss/result_bg.png',},
		{offset={y=102,x=-62,},name='icon_coin',comment='银币',pic='common/icon_coin.png',},
		{offset={y=64,x=0,},comment='文字底纹',hide=1,name='result_text_bg',pic='boss/result_text_bg.png',},
		{offset={y=98,x=20,},name='number_txt_bg',comment='数字文字背景',pic='boss/number_txt_bg.png',},
		{offset={y=62,x=-49,},name='vip_img',comment='vip',pic='boss/vip_img.png',},
		{offset={y=64,x=-7,},name='icon_coin_small',comment='vip银币',pic='common/icon_coin_small.png',},
		{offset={y=17,x=-73,},name='txt_img_capture',comment='战斗可获得',pic='9.3.FightResult/txt_img_capture.png',},
		{offset={y=-42,x=0,},comment='底框',name='bg',pic='boss/result_bg.png',},
		{offset={y=-41,x=113,},comment='头像1',scale={y=0.75,x=0.75,},name='head_icon1',pic='common/head_img_normal.png',},
		{offset={y=-41,x=0,},comment='头像2',scale={y=0.75,x=0.75,},name='head_icon2',pic='common/head_img_normal.png',},
		{offset={y=-41,x=-113,},comment='头像3',scale={y=0.75,x=0.75,},name='head_icon3',pic='common/head_img_normal.png',},
		{offset={y=-41,x=113,},comment='头像框1',scale={y=0.8,x=0.8,},name='frame1',pic='common/head_color_01.png',},
		{offset={y=-41,x=0,},comment='头像框2',scale={y=0.8,x=0.8,},name='frame2',pic='common/head_color_01.png',},
		{offset={y=-41,x=-113,},comment='头像框3',scale={y=0.8,x=0.8,},name='frame3',pic='common/head_color_01.png',},
	}
	local txtList={
		{txt='+9000',name='coin_txt',align=0,offset={y=97,x=-13,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='+30%',name='vip_coin_txt',align=0,offset={y=61,x=8,},atlas={fnt='fnt/num_16_white_new.fnt',},},
	}
	return spriteList,txtList
end