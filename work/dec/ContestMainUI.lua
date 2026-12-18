function ContestMainUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=227,x=0,},comment='标题',name='title_txt',pic='contest/contest_title.png',},
		{offset={y=236,x=-165,},name='last_rank',comment='上次排名',btn={p='common/button124_pressed.png',d='common/button124_disable.png',n='common/button124_normal.png',},pic='contest/last_rank.png',},
		{offset={y=-310,x=0,},comment='底部消息框',name='bottom_info',zorder=5,pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='',name='info_value',offset={y=-310,x=0,},color={b=51,g=204,r=255,},align=1,zorder=5,size=16,},
	}
	return spriteList,txtList
end