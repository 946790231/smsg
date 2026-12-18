function HeroCardUIPanelData()
	local spriteList={
	    {offset={y=0,x=0,},name='ritualbg',pic='card/big/ritual_bg_5.png',},
		{offset={y=0,x=0,},name='card',pic='card/big/1.png',},
		{offset={y=0,x=0,},name='hero',pic='res/hero/101.png',},
		{offset={y=0,x=0,},name='att_bg',pic='card/big/hero_att_bg/1.png',},
		{offset={y=17,x=-82,},name='name',pic='res/hero_name_img/zhangfei.png',},
		{offset={y=-88,x=79,},name='career',pic='card/big/career/1.png',},
		{offset={y=-94,x=-53,},name='star1',pic='card/big/star.png',},
		{offset={y=-94,x=-34,},name='star2',pic='card/big/star.png',},
		{offset={y=-94,x=-14,},name='star3',pic='card/big/star.png',},
		{offset={y=-94,x=5,},name='star4',pic='card/big/star.png',},
		{offset={y=-94,x=24,},name='star5',pic='card/big/star.png',},
		{offset={y=-94,x=43,},name='star6',pic='card/big/star.png',},
		{offset={y=-94,x=62,},name='star7',pic='card/big/star.png',},
	}
	local txtList={
		{txt='10',name='lv_txt',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=91,x=-84,},},
	}
	return spriteList,txtList
end