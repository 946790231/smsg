function TavernUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='pic_bg',comment='背景',pic='common/pop_setting_bg.png',},
		{offset={y=237,x=167,},name='menu_item_recharge',comment='充值按钮',btn={p='common/button140_pressed.png',d='common/button140_normal.png',n='common/button140_normal.png',},pic='8.tavern/charge_btn_img.png',},
		{offset={y=235,x=-190,},name='menu_first_charge',comment='首充按钮',btn={p='8.tavern/first_charge_normal.png',d='8.tavern/first_charge_normal.png',n='8.tavern/first_charge_normal.png',},pic='',},
		{offset={y=230,x=0,},name='label_tavern',comment='集市',pic='8.tavern/market_title_txt.png',},
		{offset={y=162,x=-1,},comment='tab',name='tab',pic='common/page_bottom_bg.png',},
		{offset={y=160,x=-154,},name='menu_item_encounter',comment='酒馆标签',btn={p='8.tavern/market_menu_tevern.png',d='8.tavern/market_menu_tevern_on.png',n='8.tavern/market_menu_tevern.png',},pic='',},
		{offset={y=160,x=-50,},name='menu_item_hero',comment='武将标签',btn={p='8.tavern/market_menu_generals.png',d='8.tavern/market_menu_generals_on.png',n='8.tavern/market_menu_generals.png',},pic='',},
		{offset={y=160,x=51,},name='menu_item_tool',comment='道具标签',btn={p='8.tavern/market_menu_prop.png',d='8.tavern/market_menu_prop_on.png',n='8.tavern/market_menu_prop.png',},pic='',},
		{offset={y=161,x=155,},name='menu_item_feast',comment='VIP标签',btn={p='8.tavern/market_menu_vip.png',d='8.tavern/market_menu_vip_on.png',n='8.tavern/market_menu_vip.png',},pic='',},
		{offset={y=160,x=-154,},name='btn_back',comment='返回按钮',btn={p='common/button84_red_pressed.png',d='common/button84_red_disable.png',n='common/button84_red_normal.png',},pic='common/back_txt.png',},
		{offset={y=182,x=-69,},comment='是否有打折',hide=1,name='discounts_hero',pic='8.tavern/sale.png',},
		{offset={y=182,x=32,},comment='是否有打折',hide=1,name='discounts_tool',pic='8.tavern/sale.png',},
		{offset={y=159,x=1,},name='vip_store_title',comment='是否有打折',pic='8.tavern/vip_store_title.png',hide=1},
	}
	local txtList={
	}
	return spriteList,txtList
end