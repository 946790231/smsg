function ExchangeGoodsUIPanelData()
	local spriteList={
		{offset={y=42,x=0,},comment='体力补充文字背景',name='text_bg',pic='events/addstrength_text_bg.png',},
		{offset={y=-240,x=-8,},name='list_item_normal_bg',item=1,comment='背景',pic='events/box_bg.png',},
		
		{offset={y=-237,x=-110,},name='head_bg1',comment='背景1',scale={y=0.8,x=0.8,},item=1,pic='common/iconbox.png',},
		{offset={y=-237,x=-110,},name='head_img1',comment='头像1',scale={y=0.8,x=0.8,},item=1,pic='common/head_img_normal.png',},
		{offset={y=-237,x=-110,},name='iconbox1',scale={y=0.8,x=0.8,},item=1,comment='头像背景',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-287,x=-110,},name='exchange_bg1',comment='名字1',item=1,pic='events/exchange_bg.png',},
		
		{offset={y=-237,x=-190,},name='head_bg2',comment='背景2',scale={y=0.8,x=0.8,},item=1,pic='common/iconbox.png',},
		{offset={y=-237,x=-190,},name='head_img2',comment='头像2',scale={y=0.8,x=0.8,},item=1,pic='common/head_img_normal.png',},
		{offset={y=-237,x=-190,},name='iconbox2',scale={y=0.8,x=0.8,},item=1,comment='头像背景',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-287,x=-190,},name='exchange_bg2',comment='名字2',item=1,pic='events/exchange_bg.png',},
		
		{offset={y=-237,x=-30,},name='head_bg3',comment='背景3',scale={y=0.8,x=0.8,},item=1,pic='common/iconbox.png',},
		{offset={y=-237,x=-30,},name='head_img3',comment='头像3',scale={y=0.8,x=0.8,},item=1,pic='common/head_img_normal.png',},
		{offset={y=-237,x=-30,},name='iconbox3',scale={y=0.8,x=0.8,},item=1,comment='头像背景',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-287,x=-30,},name='exchange_bg3',comment='名字3',item=1,pic='events/exchange_bg.png',},
		
		{offset={y=-237,x=85,},name='head_bg4',comment='背景4',scale={y=0.8,x=0.8,},item=1,pic='common/iconbox.png',},
		{offset={y=-237,x=85,},name='head_img4',comment='头像4',scale={y=0.8,x=0.8,},item=1,pic='common/head_img_normal.png',},
		{offset={y=-237,x=85,},name='iconbox4',scale={y=0.8,x=0.8,},item=1,comment='头像背景',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-287,x=85,},name='exchange_bg4',comment='名字4',item=1,pic='events/exchange_bg.png',},
		
		{offset={y=-187,x=-185,},comment='消耗材料',item=1,name='consume_mateil',pic='events/consume_mateil.png',},
		{offset={y=-189,x=85,},comment='获得物品',item=1,name='receive_goods',pic='events/receive_goods.png',},
		{offset={y=-232,x=28,},comment='箭头',item=1,name='up_left',pic='events/up_left.png',},
		{offset={y=-260,x=166,},comment='数据背景',item=1,name='exchange_bg',pic='events/exchange_bg.png',},
		{offset={y=-224,x=166,},comment='按钮',item=1,name='button84_red_normal',pic='common/button84_red_normal.png',},
		{offset={y=-222,x=165,},comment='兑换',item=1,name='learn_text',pic='events/exchange_text.png',},
	}
	local txtList={
		{offset={y=68,x=-212,},comment='活动时间：',txt='活动时间：',align=0,color={b=255,g=255,r=255,},name='events_time',size=18,},
		{offset={y=44,x=-211,},comment='活动规则：',txt='活动规则：',align=0,color={b=255,g=255,r=255,},name='events_rule',size=18,},
		{offset={y=69,x=-122,},comment='描述',txt='描述',align=0,color={b=255,g=255,r=255,},name='events_time_desc',size=18,},
		{txt='乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄',name='events_rule_desc',size=16,color={r=255,g=255,b=255,},offset={y=-6,x=-122,},align=0,dimension={w=320,h=120,},},
		{offset={y=-287,x=-110,},txt='名称1',comment='名称1',item=1,align=1,color={b=255,g=255,r=255,},name='name_text1',size=12,},
		{offset={y=-260,x=-80,},txt='x6000',comment='数量',item=1,align=2,atlas={fnt='fnt/num_14_img.fnt',},name='name_num1',size=18,},
		
		{offset={y=-287,x=-190,},txt='名称2',comment='名称2',item=1,align=1,color={b=255,g=255,r=255,},name='name_text2',size=12,},
		{offset={y=-260,x=-160,},txt='x6000',comment='数量',item=1,align=2,atlas={fnt='fnt/num_14_img.fnt',},name='name_num2',size=18,},
		
		{offset={y=-287,x=-30,},txt='名称3',comment='名称3',item=1,align=1,color={b=255,g=255,r=255,},name='name_text3',size=12,},
		{offset={y=-260,x=00,},txt='x6000',comment='数量',item=1,align=2,atlas={fnt='fnt/num_14_img.fnt',},name='name_num3',size=18,},
		
		{offset={y=-287,x=85,},txt='名称3',comment='名称4',item=1,align=1,color={b=255,g=255,r=255,},name='name_text4',size=12,},
		{offset={y=-260,x=115,},txt='x6000',comment='数量',item=1,align=2,atlas={fnt='fnt/num_14_img.fnt',},name='name_num4',size=18,},
		{offset={y=-260,x=166,},comment='物品的数量',item=1,align=1,atlas={fnt='fnt/num_18_white.fnt',},name='goods_name',txt='0/3',},
	}
	local scroll_info={item_h=151,direction=1,y=85,item_w=455,view_w=455,item_bg='listItem_bg',x=5,view_h=304,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end