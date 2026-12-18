function FightCardUIPanelData()
	local spriteList={
		{offset={y=-10,x=10,},name='card_bg',pic='card/small/card_shadow.png',},
		{offset={y=0,x=0,},name='card',pic='card/small/1.png',},
		{offset={y=0,x=0,},name='pg_blood',pic='card/small/card_shadow.png',},
		{offset={y=0,x=-5,},scale={y=0.5,x=0.5,},name='hero',pic='res/hero/101.png',},
		{offset={y=-54,x=-8,},name='att_star_bg',pic='card/small/att_star_bg.png',},
		{offset={y=-45,x=32,},name='morale_bg',pic='card/small/morale_bg.png',},
		{offset={y=-45,x=32,},name='morale_fg',pic='card/small/morale_fg.png',},
		{offset={y=-45,x=32,},name='morale_mask',pic='card/small/morale_mask.png',},
		{offset={y=-45,x=32,},name='career',pic='card/small/career/0.png',},
		{offset={y=-45,x=32,},name='career_bg',pic='card/small/career_bg/0.png',},
		{offset={y=-54,x=-39,},name='star1',pic='card/small/star.png',},
		{offset={y=-54,x=-28,},name='star2',pic='card/small/star.png',},
		{offset={y=-54,x=-16,},name='star3',pic='card/small/star.png',},
		{offset={y=-54,x=-5,},name='star4',pic='card/small/star.png',},
		{offset={y=-54,x=6,},name='star5',pic='card/small/star.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end