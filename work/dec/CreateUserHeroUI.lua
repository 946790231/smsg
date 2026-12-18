function CreateUserHeroUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},name='create_bg',comment='pop_bg',pic='common/main_bg.png',},
		{offset={y=361,x=0,},name='title_bg',comment='pop_title',pic='login/title_bg_2.png',},
		{offset={y=361,x=0,},name='title_name_2',comment='pop_name',pic='login/title_name_2.png',},
		{offset={y=60,x=0,},name='top_light',comment='top_light',zorder=4,pic='login/front_dark_light_bg.png',},
		{offset={y=-165,x=0,},name='hero_name_bg',comment='name_card',pic='login/hero_name_bg.png',},
		{offset={y=-165,x=0,},name='hero_name',comment='name_card',pic='login/name_1_img.png',},
		{offset={y=-344,x=-0,},name='info_show_bg',comment='info_show',pic='login/show_info_top_bg.png',},
		{offset={y=-330,x=152,},name='button_play_game',comment='加入',btn={n='common/button154_normal.png',p='common/button154_pressed.png',},pic='login/add_in_img.png',},
		{offset={y=45,x=-180,},name='arrow_left',comment='左边的箭头',pic='8.tavern/arrow_left_normal_img.png',zorder=2},
		{offset={y=45,x=180,},name='arrow_right',comment='右边的箭头',pic='8.tavern/arrow_normal_img.png',zorder=2},
		{offset={y=-220,x=-24,},comment='标志1',name='select_1',btn={d='events/unselect.png',p='events/select.png',n='events/select.png',},pic='',},
		{offset={y=-220,x=-8,},comment='标志2',name='select_2',btn={d='events/unselect.png',p='events/select.png',n='events/select.png',},pic='',},
		{offset={y=-220,x=8,},comment='标志3',name='select_3',btn={d='events/unselect.png',p='events/select.png',n='events/select.png',},pic='',},
		{offset={y=-220,x=24,},comment='标志4',name='select_4',btn={d='events/unselect.png',p='events/select.png',n='events/select.png',},pic='',},
	}
	local txtList={
		{txt='乱世奸雄、治世能臣，据说目前的正在筹划最大夜总会"铜雀台"项目，想找个靠谱的合伙人。',name='hero_detail',dimension={w=300,h=140,},color={b=255,g=255,r=255,},align=0,offset={y=-340,x=-223,},size=16,},
	}
	return spriteList,txtList
end