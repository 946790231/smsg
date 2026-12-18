function HeroUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=168,},name='sell_btn',comment='出售',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='2.UISoldier/sell_txt_img.png',},
		{offset={y=238,x=-168,},name='exchange_fragments',comment='兑换武将碎片',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='pk/button_txt_exchange2.png',},
		{offset={y=230,x=0,},comment='标题',name='title_txt',pic='2.UISoldier/wj_txt_img.png',},
		{offset={y=167,x=0,},comment='导航背景',name='page_bottom_bg',pic='common/page_bottom_bg.png',},
		{offset={y=170,x=-176,},name='button_star_1',comment='1星按钮',btn={p='2.1.hero/btn_star_1_normal.png',d='2.1.hero/btn_star_1_pressed.png',n='2.1.hero/btn_star_1_normal.png',},pic='',},
		{offset={y=170,x=-92,},name='button_star_2',comment='2星按钮',btn={p='2.1.hero/btn_star_2_normal.png',d='2.1.hero/btn_star_2_pressed.png',n='2.1.hero/btn_star_2_normal.png',},pic='',},
		{offset={y=170,x=-3,},name='button_star_3',comment='3星按钮',btn={p='2.1.hero/btn_star_3_normal.png',d='2.1.hero/btn_star_3_pressed.png',n='2.1.hero/btn_star_3_normal.png',},pic='',},
		{offset={y=170,x=82,},name='button_star_4',comment='4星按钮',btn={p='2.1.hero/btn_star_4_normal.png',d='2.1.hero/btn_star_4_pressed.png',n='2.1.hero/btn_star_4_normal.png',},pic='',},
		{offset={y=171,x=169,},name='button_star_5',comment='5星按钮',btn={p='2.1.hero/btn_star_5_normal.png',d='2.1.hero/btn_star_5_pressed.png',n='2.1.hero/btn_star_5_normal.png',},pic='',},
		{offset={y=-236,x=-10,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-209,x=36,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-235,x=-170,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-235,x=-170,},name='head_icon',hide=1,item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-208,x=93,},name='star_1',item=1,comment='星1',pic='common/gray_star.png',},
		{offset={y=-208,x=113,},name='star_2',item=1,comment='星2',pic='common/gray_star.png',},
		{offset={y=-208,x=133,},name='star_3',item=1,comment='星3',pic='common/gray_star.png',},
		{offset={y=-208,x=153,},name='star_4',item=1,comment='星4',pic='common/gray_star.png',},
		{offset={y=-208,x=173,},name='star_5',item=1,comment='星5',pic='common/gray_star.png',},
		{offset={y=-262,x=82,},name='lock',item=1,comment='锁',pic='2.1.hero/lock.png',hide=1,},
		{offset={y=-262,x=82,},name='unLock',item=1,comment='解锁',pic='2.1.hero/unLock.png',hide=1},
		{offset={y=-310,x=0,},comment='底部消息框',name='bottom_info',zorder=5,pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='武将名字名',name='item_name',color={b=255,g=255,r=255,},align=0,offset={y=-208,x=-108,},item=1,size=20,},
		{txt='Lv.999',name='level_info_value',align=1,offset={y=-208,x=38,},item=1,atlas={fnt='fnt/num_18_LV.fnt',},},
		{txt='血:',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=-105,},name='blood_txt',size=16,},
		{txt='999999',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=-82,},name='blood_value',size=16,},
		{txt='攻:',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=-15,},name='atk_txt',size=16,},
		{txt='999999',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=8,},name='atk_value',size=16,},
		{txt='防:',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=73,},name='def_txt',size=16,},
		{txt='999999',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=96,},name='def_value',size=16,},
		{txt='已上阵',item=1,color={r=255,g=255,b=255,},align=0,name='do_fight',offset={y=-260,x=-105,},size=16,},
		{txt='武将',name='info_label',offset={y=-310,x=-44,},color={r=255,g=204,b=51,},align=0,zorder=5,size=15,},
		{txt='0000/10000',name='info_value',offset={y=-310,x=-10,},color={r=255,g=204,b=51,},align=0,zorder=5,size=15,},
		{txt='没有符合条件的武将',name='show_none_txt',hide=1,align=1,color={r=255,g=255,b=255,},offset={y=-50,x=0,},size=18,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end