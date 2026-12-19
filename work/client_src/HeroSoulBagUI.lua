function HeroSoulBagUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='pic_bg',hide=0,comment='背景',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},comment='集市',name='label_tavern',pic='heroSoul/title_txt.png',},
		{offset={y=170,x=1,},comment='tab',hide=0,name='tab',pic='common/page_bottom_bg.png',},
		{offset={y=169,x=-139,},name='menu_lianhun',comment='炼魂标签',btn={p='heroSoul/lianhun_on.png',d='heroSoul/lianhun.png',n='heroSoul/lianhun.png',},pic='',},
		{offset={y=169,x=5,},name='menu_herosoul',comment='武魂标签',btn={p='heroSoul/herosoul_on.png',d='heroSoul/herosoul.png',n='heroSoul/herosoul.png',},pic='',},
		{offset={y=169,x=150,},name='menu_bag',comment='背包标签',btn={p='heroSoul/bag_on.png',d='heroSoul/bag_on.png',n='heroSoul/bag_on.png',},pic='',},
		{offset={y=237,x=-167,},name='btn_back',comment='返回按钮',btn={p='common/button140_pressed.png',d='common/button140_normal.png',n='common/button140_normal.png',},pic='common/back_txt.png',},
		{offset={y=-236,x=-10,},name='listItem_bg',hide=0,item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-209,x=36,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-238,x=-168,},name='head_icon',hide=0,item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-255,x=-96,},name='property',item=1,comment='属性',pic='heroSoul/1.png',},
		{offset={y=-256,x=52,},name='btn_sell',item=1,comment='转为经验底',pic='common/button94_purple_nor.png',},
		{offset={y=-256,x=52,},name='sell_txt',item=1,comment='转为经验字',pic='heroSoul/exchang_txt.png',},
		{offset={y=-256,x=52,},name='unload_txt',pic='heroSoul/unload_txt.png',comment='卸下',item=1,hide=1,},
		{offset={y=-256,x=148,},name='btn_upgrade',item=1,comment='升级底',pic='common/button94_normal.png',},
		{offset={y=-256,x=148,},name='upgrade_txt',item=1,comment='升级字',pic='heroSoul/upgrade_txt.png',},
	}
	local txtList={
		{txt='武魂名字',name='item_name',color={b=255,g=255,r=255,},align=0,offset={y=-208,x=-108,},item=1,size=18,},
		{txt='装备于',name='desc',color={b=206,g=252,r=255,},align=0,offset={y=-208,x=12,},item=1,size=18,},
		{txt='六个字的',name='hero_name',color={b=10,g=177,r=245,},align=0,offset={y=-208,x=75,},item=1,size=18,},
		{txt='+876543',name='value',align=0,item=1,offset={y=-256,x=-77,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='0000/200',name='info_value',offset={y=-310,x=-10,},color={r=255,g=204,b=51,},align=1,zorder=5,size=18,},
		{txt='没有武魂',name='show_none_txt',hide=1,align=1,color={r=255,g=255,b=255,},offset={y=-50,x=0,},size=18,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end