function PkResultFailedUIPanelData()
	local spriteList={
		{offset={y=33,x=0,},comment='背景',name='dialog_small_bg',pic='common/small_dialog_bg.png',},
		{offset={y=162,x=0,},comment='标题：战斗。。',name='title_fight',pic='pk/title_txt_failed.png',},
		{offset={y=157,x=182,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=113,x=119,},name='win_congratulations',pic='pk/win_congratulations.png',comment='恭喜',hide=1,},
		{offset={y=7,x=0,},comment='底框',name='bg',pic='pvp/bg_3.png',},
		{offset={y=24,x=-116,},name='jifen',comment='积分',pic='pk/jifen.png',},
		{offset={y=-16,x=-70,},name='sheng_yu_ci_shu',comment='剩余挑战次数',pic='pk/sheng_yu_ci_shu.png',},
		{offset={y=-15,x=94,},name='ci',comment='次',pic='pk/ci.png',},
		{offset={y=-71,x=0,},name='button_txt_sure',comment='确定按钮',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='common/sure_txt2.png',},
		{offset={y=89,x=0,},name='tips',comment='提示字体',pic='pk/fight_failed_tips.png',},
	}
	local txtList={
		{txt='2600',name='txt_score',align=0,offset={y=24,x=-83,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='25',name='pk_limit',align=1,offset={y=-15,x=42,},atlas={fnt='fnt/num_18.fnt',},},
	}
	return spriteList,txtList
end