function WarExchangeUIPanelData()
	local spriteList={
		{offset={y=18,x=0,},comment='bg',name='bg',pic='war/exchange_bg.png',},
		{offset={y=168,x=-173,},comment='声望字体',name='pop',pic='war/shengwang_exchange.png',},
		{offset={y=168,x=-92,},comment='声望字体',name='popNum',pic='war/shengwang_txt_exchange.png',},
		{offset={y=226,x=-189,},name='button_back',comment='返回按钮',btn={p='pk/left_button_pressed.png',d='',n='pk/left_button_normal.png',},pic='common/back_txt.png',},
		{offset={y=-235,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-234,x=-170,},item=1,comment='头像背景',name='itme_bg',pic='common/iconbox.png',},
		{offset={y=-234,x=-169,},item=1,comment='银色背景',name='itme_soilder_bg',pic='events/handbook_icon_frame_0.png',},
		{offset={y=-235,x=-169,},name='icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-255,x=145,},name='task_statu',comment=' 兑奖',item=1,btn={p='common/button94_normal.png',d='common/button94_disable.png',n='common/button94_normal.png',},pic='pk/button_txt_exchange.png',},
		{offset={y=-208,x=35,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-235,x=-169,},name='bg_icon',comment='背景框',item=1,zorder=2,pic='events/handbook_icon_frame_0.png',},
	}
	local txtList={
		{txt='奖品名字',name='awardName',align=0,color={b=255,g=255,r=255,},offset={y=-207,x=-108,},item=1,size=16,},
		{txt='兑换声望:',item=1,align=0,color={b=255,g=255,r=255,},name='title_score',offset={y=-235,x=-115,},size=16,},
		{txt='3000',item=1,align=0,color={b=255,g=255,r=255,},name='score',offset={y=-235,x=-35,},size=16,},
		{txt='奖品描述',item=1,align=0,color={b=255,g=255,r=255,},name='desc',offset={y=-259,x=-116,},size=16,},
		{txt='0',name='pop_value',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=165,x=-135,},},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end