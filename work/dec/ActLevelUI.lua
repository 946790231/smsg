function ActLevelUIPanelData()
	local spriteList={
		{offset={y=-115,x=0,},comment='bottom_bg',name='bottom_bg',pic='events/active_bg_1.png',},
		{offset={y=-95,x=-10,},name='hide_bg',hide=1,comment='hide_bg',zorder=3,pic='events/active_bg_1.png',},
		{offset={y=-218,x=-1,},comment='进度条',progress={fg='events/active_bg_on.png',percent=100,ptype=1,},name='active_progress',pic='events/active_bg.png',},
		{offset={y=-218,x=-126,},name='active_icon_20',comment='20%的图标',zorder=1,pic='events/active_icon_20.png',},
		{offset={y=-218,x=-44,},name='active_icon_40',comment='40%的图标',zorder=1,pic='events/active_icon_40.png',},
		{offset={y=-218,x=208,},name='active_icon_60',comment='60%的图标',zorder=1,pic='events/active_icon_60.png',},
		{offset={y=-218,x=131,},name='active_icon_80',comment='80%的图标',zorder=1,pic='events/active_icon_80.png',},
		{offset={y=-218,x=42,},name='active_icon_100',comment='100%的图标',zorder=1,pic='events/active_icon_100.png',},
		{offset={y=-277,x=-185,},name='active_button_on_1',comment='20%按钮图标的高亮',zorder=1,pic='events/active_button_on.png',},
		{offset={y=-277,x=-90,},name='active_button_on_2',comment='40%按钮图标的高亮',zorder=1,pic='events/active_button_on.png',},
		{offset={y=-277,x=4,},name='active_button_on_3',comment='60%按钮图标的高亮',zorder=1,pic='events/active_button_on.png',},
		{offset={y=-277,x=96,},name='active_button_on_4',comment='80%按钮图标的高亮',zorder=1,pic='events/active_button_on.png',},
		{offset={y=-277,x=190,},name='active_button_on_5',comment='100%按钮图标的高亮',zorder=1,pic='events/active_button_on.png',},
		{offset={y=-277,x=-185,},comment='20%的按钮',name='active_btn_1',zorder=2,btn={p='events/active_button_20_on.png',d='events/active_button_20_no.png',zorder=2,n='events/active_button_20.png',},pic='',},
		{offset={y=-277,x=-90,},comment='40%的按钮',name='active_btn_2',zorder=2,btn={p='events/active_button_40_on.png',d='events/active_button_40_no.png',zorder=2,n='events/active_button_40.png',},pic='',},
		{offset={y=-277,x=4,},comment='60%的按钮',name='active_btn_3',zorder=2,btn={p='events/active_button_60_on.png',d='events/active_button_60_no.png',zorder=2,n='events/active_button_60.png',},pic='',},
		{offset={y=-277,x=96,},comment='80%的按钮',name='active_btn_4',zorder=2,btn={p='events/active_button_80_on.png',d='events/active_button_80_no.png',zorder=2,n='events/active_button_80.png',},pic='',},
		{offset={y=-277,x=190,},comment='100%的按钮',name='active_btn_5',zorder=2,btn={p='events/active_button_100_on.png',d='events/active_button_100_no.png',zorder=2,n='events/active_button_100.png',},pic='',},
	}
	local txtList={
		{offset={y=-194,x=-211,},atlas={fnt='fnt/num_16_infor.fnt',},align=1,name='active_fnt_0',txt='0',size=24,},
		{offset={y=-194,x=-128,},atlas={fnt='fnt/num_16_infor.fnt',},align=1,name='active_fnt_25',txt='20',size=24,},
		{offset={y=-194,x=-43,},atlas={fnt='fnt/num_16_infor.fnt',},align=1,name='active_fnt_50',txt='40',size=24,},
		{offset={y=-194,x=42,},atlas={fnt='fnt/num_16_infor.fnt',},align=1,name='active_fnt_75',txt='60',size=24,},
		{offset={y=-194,x=131,},atlas={fnt='fnt/num_16_infor.fnt',},align=1,name='active_fnt_100',txt='80',size=24,},
		{offset={y=-194,x=206,},atlas={fnt='fnt/num_16_infor.fnt',},align=1,name='active_fnt_100',txt='100',size=24,},
	}
	return spriteList,txtList
end