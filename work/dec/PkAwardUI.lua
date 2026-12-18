function PkAwardUIPanelData()
	local spriteList={
		{offset={y=130,x=0,},name='win_light',comment='胜利光芒',pic='pk/win_light.png',},
		{offset={y=-5,x=3,},comment='背景',name='dialog_small_bg',pic='common/mid_dialog_bg.png',},
		{offset={y=162,x=2,},comment='标题：战斗。。',name='title_fight',pic='pk/title_txt_award.png',},
		{offset={y=155,x=186,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=113,x=119,},name='win_congratulations',pic='pk/win_congratulations.png',comment='恭喜',hide=1,},
		{offset={y=2,x=3,},comment='底框',name='bg',pic='common/bg_345_227.png',},
		{offset={y=29,x=-141,},comment='银币',name='bg',pic='common/icon_coin_small.png',},
		{offset={y=-150,x=4,},comment='确定',name='sure',btn={d='',p='common/button174_pressed.png',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		{txt='鸣金收兵不会扣除体力,',name='award_info_txt',align=0,color={b=6,g=23,r=51,},offset={y=85,x=-130,},size=18,},
		{txt='X1000000',name='txt_co',align=0,offset={y=-3,x=-117,},atlas={fnt='fnt/num_16_white_new.fnt',},},
	}
	return spriteList,txtList
end