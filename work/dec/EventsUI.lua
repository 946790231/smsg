function EventsUIPanelData()
	local spriteList={
		{offset={y=-14,x=0,},comment='bottom_bg',name='bottom_bg',pic='events/events_bg.png',},
		{offset={y=205,x=-215,},comment='bottom_bg',name='arrow_left',rota=180,zorder=1,pic='events/arrow_right.png',},
		{offset={y=200,x=216,},comment='bottom_bg',name='arrow_right',zorder=1,pic='events/arrow_right.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end