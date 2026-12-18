function SweepInfoUIPanelData()
	local spriteList={
		{offset={y=44,x=0,},comment='扫荡背景',name='pop2_bg',pic='9.UICampaign/human.png',hide=1},
		{offset={y=-23,x=1,},comment='蒙层',name='frame_bg',pic='9.UICampaign/sweep_top_bg.png',},
		{offset={y=-26,x=0,},comment='弹出层背景',name='center_control_bg',pic='common/center_control_bg.png',},
		{offset={y=226,x=0,},comment='标题底部阴影',name='title_text_bg',pic='9.UICampaign/title_text_bg.png',},
		{offset={y=226,x=0,},comment='标题',name='title_sweep',pic='9.UICampaign/title_sweep.png',},
		{offset={y=229,x=-181,},name='button_elite',comment='精英按钮',btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},pic='9.UICampaign/button_elite_txt.png',},
		{offset={y=229,x=181,},name='button_activity',comment='活动文字',btn={p='common/button_purple_pressed_l.png',d='',n='common/button_purple_normal_l.png',},pic='9.UICampaign/button_activity_txt.png',},
		{offset={y=-136,x=0,},name='sweep_progress',progress={percent=20,fg='9.UICampaign/sweep_progress.png',ptype=1,},comment='扫荡进度条',pic='9.UICampaign/sweep_progress_bg.png',},
		{offset={y=-136,x=1,},comment='已完成文字',pic='9.UICampaign/finish_txt.png',name='finish_txt',hide=1,},
		{offset={y=-136,x=-36,},comment='剩余扫荡时间文字',name='left_sweep_time_txt',pic='9.UICampaign/left_sweep_time_txt.png',},
		{offset={y=-215,x=-98,},name='end_sweep',comment='结束扫荡',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='9.UICampaign/end_sweep_txt.png',},
		{offset={y=-215,x=101,},name='quick_sweep',comment='加速扫荡',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='9.UICampaign/quick_sweep_txt.png',},
		{offset={y=-215,x=0,},name='sweep_award',comment='领取奖励',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='9.UICampaign/sweep_award_txt.png',},
	}
	local txtList={
		{txt='00:00:00',name='time_txt',align=0,offset={y=-136,x=20,},atlas={fnt='fnt/num_16_infor.fnt',},color={b=33,g=54,r=92,},},
	}
	return spriteList,txtList
end