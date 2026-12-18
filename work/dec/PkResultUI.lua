function PkResultUIPanelData()
	local spriteList={
		{offset={y=130,x=0,},name='win_light',comment='胜利光芒',pic='pk/win_light.png',},
		{offset={y=-19,x=7,},comment='背景',name='dialog_small_bg',pic='common/mid_dialog_bg.png',},
		{offset={y=149,x=8,},comment='标题：战斗。。',name='title_fight',pic='pk/title_txt_win.png',},
		{offset={y=143,x=191,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=100,x=116,},name='win_congratulations',pic='pk/win_congratulations.png',comment='恭喜',hide=1,},
		{offset={y=7,x=4,},comment='底框',name='bg',pic='common/bg_325_189.png',},
		{offset={y=71,x=-118,},name='paiming',comment='排名',pic='pk/paiming.png',},
		{offset={y=28,x=-96,},name='group_rank_txt.png',comment='小组排名',pic='pk/group_rank_txt.png',},
		{offset={y=-15,x=-116,},name='jifen',comment='积分',pic='pk/jifen.png',},
		{offset={y=-57,x=-68,},name='sheng_yu_ci_shu',comment='剩余挑战次数',pic='pk/sheng_yu_ci_shu.png',},
		{offset={y=-57,x=96,},name='ci',comment='次',pic='pk/ci.png',},
		{offset={y=73,x=26,},name='arrow_up',comment='次',pic='pk/arrow_up.png',},
		{offset={y=29,x=61,},name='arrow_up',comment='次',pic='pk/arrow_up.png',},
	}
	local txtList={
		{txt='↑2600',name='txt_score',align=0,offset={y=-16,x=-68,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='↑5500',name='txt_rank',align=0,offset={y=71,x=-81,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='↑1500',name='txt_group_rank',align=0,offset={y=27,x=-41,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='0000',name='txt_up2',align=0,offset={y=27,x=81,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='0000',name='txt_up',align=0,offset={y=71,x=50,},atlas={fnt='fnt/num_18.fnt',},},
		{txt='25',name='pk_limit',align=1,offset={y=-55,x=41,},atlas={fnt='fnt/num_18.fnt',},},
	}
	return spriteList,txtList
end