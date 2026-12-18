function BossWinReslutUIPanelData()
	local spriteList={
		{offset={y=107,x=0,},name='icon_coin_small',comment='阳光',pic='pvp/win_sun.png',},
		{offset={y=33,x=0,},comment='背景',name='dialog_small_bg',pic='common/dialog_small_bg.png',},
		{offset={y=76,x=0,},name='fail',comment='背景3',pic='pvp/bg_3.png',},
		{offset={y=-41,x=0,},name='fail',comment='背景3',pic='pvp/bg_3.png',},
		{offset={y=163,x=0,},name='win_title',comment='标题',pic='9.UICampaign/title_txt.png',},
		{offset={y=97,x=19,},name='txt_bg',comment='文字背景',pic='boss/number_txt_bg.png',},
		{offset={y=97,x=-64,},name='icon_coin',comment='银币',pic='common/icon_coin.png',},
		{offset={y=63,x=-2,},name='vip_bg',comment='Vip部分',pic='boss/result_text_bg.png',},
		{offset={y=61,x=-48,},name='vip_img',comment='Vip部分',pic='boss/vip_img.png',},
		{offset={y=61,x=0,},name='icon_coin_small',comment='获得的银币',pic='common/icon_coin_small.png',},
		{offset={y=16,x=-87,},name='txt_img_capture',comment='本次进攻获得',pic='9.3.FightResult/award.png',},
		{offset={y=-41,x=-118,},comment='掉落物品',scale={y=0.88,x=0.88,},hide=1,name='dr1',pic='common/head_frame_bg.png',},
		{offset={y=-41,x=-39,},comment='掉落物品',scale={y=0.88,x=0.88,},hide=1,name='dr2',pic='common/head_frame_bg.png',},
		{offset={y=-41,x=41,},comment='掉落物品',scale={y=0.88,x=0.88,},hide=1,name='dr3',pic='common/head_frame_bg.png',},
		{offset={y=-41,x=119,},comment='掉落物品',scale={y=0.88,x=0.88,},hide=1,name='dr4',pic='common/head_frame_bg.png',},
		{offset={y=158,x=183,},comment='退出',name='exit',btn={d='',p='common/button_close_pressed.png',n='common/button_close_normal.png',},pic='',},
	}
	local txtList={
		{offset={y=96,x=17,},comment='0',align=1,atlas={fnt='fnt/num_16_infor.fnt',},name='win_num',txt='999',},
		{txt='+0%',name='si_exp',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=60,x=23,},size=18,},
	}
	return spriteList,txtList
end