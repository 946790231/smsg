function Inner_VIPUIPanelData()
	local spriteList={
		{offset={y=-81,x=-1,},comment='VIP背景框',name='innne_bg',pic='8.tavern/vip_inner_bg.png',},
		{offset={y=-49,x=-1,},name='vip_gold_progress',progress={fg='8.tavern/gold_top_img.png',percent=100,ptype=1,},comment='VIP成长进度条',pic='8.tavern/gold_inner_img.png',},
		{offset={y=103,x=-44,},comment='gold',name='vip',pic='8.tavern/VIP.png',},
		{offset={y=42,x=-51,},comment='文字背景',name='text_bg',pic='8.tavern/text_bg.png',},
		{offset={y=-50,x=-51,},comment='gold',name='gold',pic='common/icon_gold.png',},
		{offset={y=105,x=-11,},comment='gold',name='top_level',pic='8.tavern/level_title_img.png',},
		{offset={y=-96,x=-13,},comment='gold',name='down_level',pic='8.tavern/bottom_level_title_img.png',},
		{offset={y=39,x=163,},name='menu_charge',hide=1,comment='充值',btn={p='common/button94_pressed.png',d='common/button94_disable.png',n='common/button94_normal.png',},pic='8.tavern/charge_btn_img.png',},
		{offset={y=39,x=163,},name='menu_registrate',comment='领取',btn={p='common/button94_pressed.png',d='common/button94_disable.png',n='common/button94_normal.png',},pic='8.tavern/registrate_btn_img.png',},
		{offset={y=-187,x=-220,},comment='arrow_left',name='arrow_left',rota=180,pic='1.home/arrow_next.png',},
		{offset={y=-187,x=224,},name='arrow_right',comment='arrow_right',pic='1.home/arrow_next.png',},
		{offset={y=-290,x=1,},name='menu_VIP_store',comment='VIP商城',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='8.tavern/vip_store.png',},
	}
	local txtList={
		{txt='98',name='top_level_value',align=1,offset={y=105,x=5,},atlas={fnt='fnt/num_24.fnt',},},
		{txt='99',name='bottom_level_value',align=1,offset={y=-73,x=-24,},atlas={fnt='fnt/num16_img.fnt',},hide=1,},
		{txt='30/230',name='txt_gold',align=0,offset={y=-50,x=-30,},atlas={fnt='fnt/num16_img.fnt',},},
	}
	return spriteList,txtList
end