function HeroSellUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='cancel_btn',comment='取消按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=238,x=168,},name='sure_btn',comment='确定',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/sure_txt.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题',pic='2.1.hero/heroSell_img.png',},
		{offset={y=167,x=0,},name='page_bottom_bg',comment='导航背景',pic='common/page_bottom_bg.png',},
		{offset={y=170,x=-176,},name='button_star_1',comment='1星按钮',btn={p='2.1.hero/btn_star_1_normal.png',d='2.1.hero/btn_star_1_pressed.png',n='2.1.hero/btn_star_1_normal.png',},pic='',},
		{offset={y=170,x=-92,},name='button_star_2',comment='2星按钮',btn={p='2.1.hero/btn_star_2_normal.png',d='2.1.hero/btn_star_2_pressed.png',n='2.1.hero/btn_star_2_normal.png',},pic='',},
		{offset={y=170,x=-3,},name='button_star_3',comment='3星按钮',btn={p='2.1.hero/btn_star_3_normal.png',d='2.1.hero/btn_star_3_pressed.png',n='2.1.hero/btn_star_3_normal.png',},pic='',},
		{offset={y=170,x=82,},name='button_star_4',comment='4星按钮',btn={p='2.1.hero/btn_star_4_normal.png',d='2.1.hero/btn_star_4_pressed.png',n='2.1.hero/btn_star_4_normal.png',},pic='',},
		{offset={y=171,x=169,},name='button_star_5',comment='5星按钮',btn={p='2.1.hero/btn_star_5_normal.png',d='2.1.hero/btn_star_5_pressed.png',n='2.1.hero/btn_star_5_normal.png',},pic='',},
		{offset={y=-236,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-209,x=35,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-235,x=-170,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-235,x=-170,},name='head_icon',hide=1,item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-208,x=93,},name='star_1',item=1,comment='星1',pic='common/gray_star.png',},
		{offset={y=-208,x=113,},name='star_2',item=1,comment='星2',pic='common/gray_star.png',},
		{offset={y=-208,x=133,},name='star_3',item=1,comment='星3',pic='common/gray_star.png',},
		{offset={y=-208,x=153,},name='star_4',item=1,comment='星4',pic='common/gray_star.png',},
		{offset={y=-208,x=173,},name='star_5',item=1,comment='星5',pic='common/gray_star.png',},
		{offset={y=-260,x=171,},name='unselect_btn',item=1,comment='选择框',pic='common/select_normal.png',},
		{offset={y=-260,x=171,},name='select_btn',item=1,comment='选择框',pic='common/select_pressed.png',},
		{offset={y=-310,x=0,},comment='出售框',name='sellInfo',zorder=2,pic='common/bottom_tips_bg.png',},
		{offset={y=-275,x=0,},name='all_select',comment='全选',btn={p='2.1.hero/btn_all_select_pressed.png',d='',n='2.1.hero/btn_all_select_normal.png',},zorder=1,pic='2.1.hero/txt_all_select.png',},
		{offset={y=-275,x=0,},name='all_cancel',pic='2.1.hero/txt_cancel_select.png',comment='取消',zorder=1,hide=1,},
	}
	local txtList={
		{txt='武将名字名',name='item_name',color={b=255,g=255,r=255,},align=0,offset={y=-208,x=-108,},item=1,size=20,},
		{txt='Lv.999',name='level_info_value',align=1,offset={y=-208,x=39,},item=1,atlas={fnt='fnt/num_18_LV.fnt',},},
		{txt='血:',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=-105,},name='blood_txt',size=16,},
		{txt='999999',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=-82,},name='blood_value',size=16,},
		{txt='攻:',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=-15,},name='atk_txt',size=16,},
		{txt='999999',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=8,},name='atk_value',size=16,},
		{txt='防:',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=73,},name='def_txt',size=16,},
		{txt='999999',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-234,x=96,},name='def_value',size=16,},
		{txt='价格:',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-260,x=-105,},name='do_fight_txt',size=15,},
		{txt='999999',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-260,x=-66,},name='do_fight',size=15,},
		{txt='出售武将数量',name='sellInfoNumLabel',align=0,color={r=235,g=187,b=46,},offset={y=-310,x=-221,},zorder=2,size=15,},
		{txt='0',name='sellInfoNum',align=0,color={r=235,g=187,b=46,},offset={y=-310,x=-119,},zorder=2,size=15,},
		{txt='出售获得银币',name='sellInfoGoldLabel',align=0,color={r=235,g=187,b=46,},offset={y=-310,x=31,},zorder=2,size=15,},
		{txt='0',name='sellInfoGold',align=0,color={r=235,g=187,b=46,},offset={y=-310,x=129,},zorder=2,size=15,},
		{txt='没有符合条件的武将',name='show_none_txt',size=18,align=1,offset={y=-50,x=0,},color={r=255,g=255,b=255,},hide=1,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end