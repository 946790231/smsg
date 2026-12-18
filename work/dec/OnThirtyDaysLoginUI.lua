function OnThirtyDaysLoginUIPanelData()
	local spriteList={
		{offset={y=10,x=0,},comment='弹出层背景',name='pop_bg',pic='common/big_dialog_bg.png',},
		{offset={y=265,x=188,},name='button_close',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=267,x=-1,},comment='标题1',name='title',pic='events/30days_txt_title.png',},
		{offset={y=197,x=2,},comment='内容',name='conment',pic='events/30day_txt.png',},
		{offset={y=-187,x=-1,},name='listItem_bg',comment='列表背景',item=1,pic='common/30day_item_bg.png',},
		{offset={y=-177,x=-131,},comment='框1',scale={y=0.8,x=0.8,},name='listItem_good1_bg1',item=1,pic='common/head_color_01.png',},
		{offset={y=-177,x=-131,},name='listItem_good1',item=1,comment='奖品1',pic='events/icon_frame_img.png',},
		{offset={y=-225,x=-131,},name='name_bg_1',item=1,comment='奖品名字1',pic='events/goods_maxname_bg.png',},
		{offset={y=-177,x=-50,},comment='框2',scale={y=0.8,x=0.8,},name='listItem_good1_bg2',item=1,pic='common/head_color_01.png',},
		{offset={y=-177,x=-50,},name='listItem_good2',item=1,comment='奖品2',pic='events/icon_frame_img.png',},
		{offset={y=-225,x=-50,},name='name_bg_2',item=1,comment='奖品名字2',pic='events/goods_maxname_bg.png',},
		{offset={y=-177,x=32,},comment='框3',scale={y=0.8,x=0.8,},name='listItem_good1_bg3',item=1,pic='common/head_color_01.png',},
		{offset={y=-177,x=32,},name='listItem_good3',item=1,comment='奖品3',pic='events/icon_frame_img.png',},
		{offset={y=-225,x=32,},name='name_bg_3',item=1,comment='奖品名字3',pic='events/goods_maxname_bg.png',},
		{offset={y=-188,x=119,},name='listItem_button',item=1,comment='领取按钮',btn={p='common/button94_pressed.png',d='common/button94_disable.png',n='common/button94_normal.png',},pic='events/receive_text.png',},
		{offset={y=-179,x=116,},comment='已经领取',scale={y=0.8,x=0.8,},name='listItem_award_text',item=1,pic='events/onlogin_receive.png',},
		{offset={y=-148,x=-139,},comment='天数',name='cc_day',item=1,pic='events/1day.png',},
	}
	local txtList={
		{offset={y=-201,x=-99,},atlas={fnt='fnt/num_16_infor.fnt',},align=2,item=1,name='good_num1',txt='',},
		{offset={y=-201,x=-18,},atlas={fnt='fnt/num_16_infor.fnt',},align=2,item=1,name='good_num2',txt='',},
		{offset={y=-201,x=64,},atlas={fnt='fnt/num_16_infor.fnt',},align=2,item=1,name='good_num3',txt='',},
		{txt='',name='good_name3',item=1,color={b=255,g=255,r=255,},align=1,offset={y=-226,x=33,},size=12,},
		{txt='',name='good_name2',item=1,color={b=255,g=255,r=255,},align=1,offset={y=-226,x=-51,},size=12,},
		{txt='',name='good_name1',item=1,color={b=255,g=255,r=255,},align=1,offset={y=-226,x=-135,},size=12,},
	}
	local scroll_info={item_h=125,direction=1,y=150,item_w=350,view_w=350,item_bg='listItem_bg',x=62,view_h=420,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end