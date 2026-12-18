function ReplaceHeroUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='back_btn',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题',pic='7.1UIReplaceSoldier/ghwj_img.png',},
		{offset={y=-236,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-209,x=36,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-235,x=-170,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-235,x=-170,},name='head_icon',pic='common/head_img_normal.png',comment='头像',item=1,hide=1,},
		{offset={y=-208,x=93,},name='star_1',item=1,comment='星1',pic='common/gray_star.png',},
		{offset={y=-208,x=113,},name='star_2',item=1,comment='星2',pic='common/gray_star.png',},
		{offset={y=-208,x=133,},name='star_3',item=1,comment='星3',pic='common/gray_star.png',},
		{offset={y=-208,x=153,},name='star_4',item=1,comment='星4',pic='common/gray_star.png',},
		{offset={y=-208,x=173,},name='star_5',item=1,comment='星5',pic='common/gray_star.png',},
		{offset={y=-19,x=0,},name='gototevern',pic='7.1UIReplaceSoldier/btn_text_recruithero.png',comment='招募武将按钮',btn={p='common/button194_red_pressed.png',d='',n='common/button194_red_normal.png',},hide=1,},
		{offset={y=-262,x=145,},name='button94_normal',item=1,comment='更换',pic='common/button94_normal.png',},
		{offset={y=-262,x=146,},name='exchange',item=1,comment='更换',pic='common/exchange.png',hide=1},
		{offset={y=-262,x=146,},name='go_txt',item=1,comment='上阵',pic='2.2.hero_info/go_txt.png',hide=1},
		
	}
	local txtList={
		{txt='武将名字名',name='item_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-208,x=-108,},size=20,},
		{txt='Lv.999',name='level_info_value',align=1,atlas={fnt='fnt/num_18_LV.fnt',},item=1,offset={y=-208,x=38,},},
		{txt='血:',item=1,color={b=255,g=255,r=255,},align=0,name='blood_txt',offset={y=-234,x=-105,},size=16,},
		{txt='999999',item=1,color={b=255,g=255,r=255,},align=0,name='blood_value',offset={y=-234,x=-82,},size=16,},
		{txt='攻:',item=1,color={b=255,g=255,r=255,},align=0,name='atk_txt',offset={y=-234,x=-15,},size=16,},
		{txt='999999',item=1,color={b=255,g=255,r=255,},align=0,name='atk_value',offset={y=-234,x=8,},size=16,},
		{txt='防:',item=1,color={b=255,g=255,r=255,},align=0,name='def_txt',offset={y=-234,x=73,},size=16,},
		{txt='999999',item=1,color={b=255,g=255,r=255,},align=0,name='def_value',offset={y=-234,x=96,},size=16,},
		{txt='已上阵',item=1,align=0,color={b=255,g=255,r=255,},offset={y=-260,x=-105,},name='do_fight',size=16,},
		{txt='没有符合条件的武将',name='show_none_txt',hide=1,align=1,color={b=255,g=255,r=255,},offset={y=48,x=0,},size=18,},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=20,view_h=485,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end