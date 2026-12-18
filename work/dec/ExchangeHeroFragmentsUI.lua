function ExchangeHeroFragmentsUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},comment='标题',name='title_txt',pic='pk/title_txt_exchange.png',},
		{offset={y=-236,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-209,x=36,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-235,x=-170,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-233,x=-170,},name='head_icon',pic='common/head_img_normal.png',comment='头像',item=1,hide=1,},
		{offset={y=238,x=-168,},name='back',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-208,x=93,},name='star_1',item=1,comment='星1',pic='common/gray_star.png',},
		{offset={y=-208,x=113,},name='star_2',item=1,comment='星2',pic='common/gray_star.png',},
		{offset={y=-208,x=133,},name='star_3',item=1,comment='星3',pic='common/gray_star.png',},
		{offset={y=-208,x=153,},name='star_4',item=1,comment='星4',pic='common/gray_star.png',},
		{offset={y=-208,x=173,},name='star_5',item=1,comment='星5',pic='common/gray_star.png',},
		
		{offset={y=-254,x=149,},name='exchange_hero_bg',comment='兑奖',item=1,pic='common/button94_normal.png',},
		{offset={y=-254,x=149,},name='exchange_hero',comment='兑换',item=1,pic='9.13.ExchangeHeroFragments/exchange_txt.png',},
		
		
		
		{offset={y=-310,x=0,},comment='底部消息框',name='bottom_info',zorder=5,pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='武将名字名',name='item_name',align=0,color={r=255,g=255,b=255,},item=1,offset={y=-208,x=-108,},size=16,},
		{txt='Lv.999',name='level_info_value',align=1,atlas={fnt='fnt/num_18_LV.fnt',},item=1,offset={y=-208,x=30,},},
		{txt='可获得99个契约碎片',item=1,align=0,color={r=255,g=255,b=255,},offset={y=-242,x=-115,},name='fragments_value',size=16,},
		{txt='武将',name='info_label',offset={y=-310,x=-44,},color={b=51,g=204,r=255,},align=0,zorder=5,size=15,},
		{txt='0000/10000',name='info_value',offset={y=-310,x=-10,},color={b=51,g=204,r=255,},align=0,zorder=5,size=15,},
		{txt='没有符合条件的武将',name='show_none_txt',hide=1,align=1,color={r=255,g=255,b=255,},offset={y=-50,x=0,},size=18,},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',x=20,view_h=485,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end