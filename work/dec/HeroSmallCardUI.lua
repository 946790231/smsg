function HeroSmallCardUIPanelData()
	local spriteList={
	    {offset={y=0,x=0,},name='ritualbg',pic='card/small/ritual_bg_5.png',},
		{offset={y=0,x=0,},name='card',pic='card/small/1.png',},
		{offset={y=0,x=0,},scale={y=0.5,x=0.5,},name='hero',pic='res/hero/101.png',},
		{offset={y=0,x=0,},name='att_bg',pic='card/small/att_bg/1.png',},
		{offset={y=17,x=-40,},scale={y=0.5,x=0.5,},name='name',pic='res/hero_name_img/zhangfei.png',},
		{offset={y=-50,x=37,},name='career',pic='card/small/career/0.png',},
		{offset={y=-54,x=-39,},name='star1',pic='card/small/star.png',},
		{offset={y=-54,x=-28,},name='star2',pic='card/small/star.png',},
		{offset={y=-54,x=-16,},name='star3',pic='card/small/star.png',},
		{offset={y=-54,x=-5,},name='star4',pic='card/small/star.png',},
		{offset={y=-54,x=6,},name='star5',pic='card/small/star.png',},
	}
	local txtList={
		{txt='10',name='lv_txt',align=1,atlas={fnt='fnt/power_num_img.fnt',},offset={y=53,x=-40,},},
	}
	return spriteList,txtList
end