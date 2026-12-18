function HeroGhostUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=-46,x=0,},name='info_option',pic='4.2.HeroUpgradePerview/show_info_bg.png',comment='武将背景',},
		
		{offset={y=-156,x=2,},name='info_bg',comment='材料框背景',pic='9.25.GhostHero/box_img.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题：',pic='9.25.GhostHero/title_ghost.png',},
		{offset={y=59,x=5,},comment='框背景',name='button_heroCardBox',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},pic='',},
		{offset={y=-253,x=-108,},name='button_select',comment='选择契约方式',btn={p='common/button194_red_pressed.png',d='',n='common/button194_red_normal.png',},pic='9.25.GhostHero/btn_txt_contract.png',},
		{offset={y=-254,x=114,},name='button_same_select',comment='选择相同武将方式',btn={p='common/button194_red_pressed.png',d='',n='common/button194_red_normal.png',},pic='9.25.GhostHero/btn_txt_same_hero.png',},
		{offset={y=-198,x=110,},name='txt_same_hero',comment='相同武将文字',pic='9.25.GhostHero/txt_same_hero.png',},
		{offset={y=-198,x=-115,},name='txt_contract',comment='契约文字',pic='9.25.GhostHero/txt_contract.png',},
		{offset={y=-119,x=-64,},name='goodsIcon',comment='材料icon',pic='9.25.GhostHero/goods.png',},
		{offset={y=-159,x=-22,},name='lv',comment='等级icon',pic='9.25.GhostHero/lv.png',},
		{offset={y=-155,x=-87,},name='lvIcon',comment='等级icon',pic='9.25.GhostHero/lv_icon.png',},
		{offset={y=-195,x=53,},name='hero_icon',comment='武将icon',pic='9.25.GhostHero/hero_icon.png',},
		{offset={y=-196,x=-175,},name='contract_icon',comment='契约icon',pic='9.25.GhostHero/contract_icon.png',},
		{offset={y=-77,x=-157,},name='材料',comment='label_img',pic='9.25.GhostHero/label_img.png',},
		{offset={y=-197,x=5,},name='或者',comment='txt_or',pic='9.25.GhostHero/txt_or.png',},
		{offset={y=-121,x=-15,},name='转生丹',comment='txt_or',pic='9.25.GhostHero/txt_zsd.png',},
	}
	local txtList={
		{txt='',name='select_tip',color={b=255,g=255,r=255,},align=1,offset={y=-204,x=0,},size=16,},
		{txt='1/100',name='txt_goods_num',align=0,offset={y=-123,x=20,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='1/100',name='txt_hero_lv',align=0,offset={y=-158,x=20,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='1/3',name='txt_contractNum',align=0,offset={y=-199,x=-73,},atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='1/3',name='txt_same_heros',align=0,offset={y=-199,x=153,},atlas={fnt='fnt/num_16_infor.fnt',},},
	}
	return spriteList,txtList
end