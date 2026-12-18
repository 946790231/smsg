function SweepTipUIPanelData()
	local spriteList={
		{offset={y=48,x=2,},name='pop_bg',comment='弹出层背景',w=30,pic='common/dialog_small_bg.png',},
		{offset={y=176,x=-3,},comment='标题：战斗。。',name='title_fight',pic='9.UICampaign/title_sweep.png',},
		{offset={y=171,x=186,},name='button_cancel',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-31,x=0,},name='button_quick',comment='开始扫荡',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='9.UICampaign/sweep_start_btn_txt.png',},
		{offset={y=70,x=5,},name='sweep_bottom_bg',comment='半透明背景',pic='9.UICampaign/sweep_bottom_bg.png',},
		{offset={y=109,x=-56,},name='sweep_times',comment='扫荡次数',pic='9.UICampaign/sweep_times.png',},
		{offset={y=70,x=-56,},name='sweep_need_power',comment='消耗体力',pic='9.UICampaign/sweep_need_power.png',},
		{offset={y=31,x=-56,},name='sweep_need_time',comment='消耗时间',pic='9.UICampaign/sweep_need_time.png',},
		{offset={y=108,x=93,},name='ci',comment='次',pic='9.UICampaign/ci.png',},
		{offset={y=70,x=93,},name='dian',comment='点',pic='9.UICampaign/dian.png',},
		{offset={y=29,x=93,},name='fen',comment='分',pic='9.UICampaign/fen.png',},
	}
	local txtList={
		{txt='1',name='txt_sweep_num',align=1,atlas={fnt='fnt/num_24.fnt',},offset={y=108,x=38,},size=18,},
		{txt='2',name='txt_hp',align=1,atlas={fnt='fnt/num_24.fnt',},offset={y=70,x=38,},size=18,},
		{txt='3',name='txt_time',align=1,atlas={fnt='fnt/num_24.fnt',},offset={y=29,x=38,},size=18,},
	}
	return spriteList,txtList
end