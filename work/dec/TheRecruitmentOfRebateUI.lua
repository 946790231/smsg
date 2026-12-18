function TheRecruitmentOfRebateUIPanelData()
	local spriteList={
		{offset={y=42,x=0,},comment='体力补充文字背景',name='text_bg',pic='events/addstrength_text_bg.png',},
		{offset={y=-240,x=-8,},name='box_bg',item=1,comment='背景',pic='events/box_bg.png',},
		{offset={y=-191,x=-9,},name='txt_bg',item=1,comment='文字背景',pic='events/txt_bg1.png',},
		{offset={y=-248,x=-179,},comment='头像1',hide=1,scale={y=0.8,x=0.8,},item=1,name='head_img1',pic='common/head_img_normal.png',},
		{offset={y=-248,x=-179,},name='iconbox1',hide=1,scale={y=0.8,x=0.8,},item=1,comment='头像背景',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-298,x=-179,},comment='名字1',hide=1,name='exchange_bg1',item=1,pic='events/exchange_bg.png',},
		{offset={y=-248,x=-76,},comment='头像2',hide=1,scale={y=0.8,x=0.8,},item=1,name='head_img2',pic='common/head_img_normal.png',},
		{offset={y=-248,x=-76,},name='iconbox2',hide=1,scale={y=0.8,x=0.8,},item=1,comment='头像背景',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-298,x=-76,},comment='名字2',hide=1,name='exchange_bg2',item=1,pic='events/exchange_bg.png',},
		{offset={y=-248,x=26,},comment='头像3',hide=1,scale={y=0.8,x=0.8,},item=1,name='head_img3',pic='common/head_img_normal.png',},
		{offset={y=-248,x=26,},name='iconbox3',hide=1,scale={y=0.8,x=0.8,},item=1,comment='头像背景',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-298,x=26,},comment='名字3',hide=1,name='exchange_bg3',item=1,pic='events/exchange_bg.png',},
		{offset={y=-190,x=-40,},comment='每日消耗',item=1,name='single_money',pic='events/reDailyGuangJiaoHaoJie.png',},
		{offset={y=-290,x=149,},comment='数据背景',item=1,name='exchange_bg4',pic='events/payBg.png',},
		{offset={y=-250,x=149,},comment='按钮',item=1,name='reward_button',pic='common/button94_normal.png',},
		{offset={y=-249,x=151,},comment='学习',item=1,name='reward_text',pic='events/receive_text.png',},
	}
	local txtList={
		{offset={y=68,x=-212,},comment='活动时间：',txt='活动时间：',align=0,color={b=255,g=255,r=255,},name='events_time',size=18,},
		{offset={y=44,x=-211,},comment='活动规则：',txt='活动规则：',align=0,color={b=255,g=255,r=255,},name='events_rule',size=18,},
		{offset={y=69,x=-122,},comment='描述',txt='描述',align=0,color={b=255,g=255,r=255,},name='events_rule_desc',size=18,},
		{txt='乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄',name='events_time_desc',size=16,color={r=255,g=255,b=255,},offset={y=-6,x=-122,},align=0,dimension={w=320,h=120,},},
		{offset={y=-190,x=68,},comment='200',item=1,align=1,atlas={fnt='fnt/num_24.fnt',},name='list_recharge',txt='9999',},
		{offset={y=-298,x=-179,},comment='名称1',align=1,item=1,hide=1,txt='名称1',color={b=255,g=255,r=255,},name='name_text1',size=12,},
		{offset={y=-298,x=-76,},comment='名称2',align=1,item=1,hide=1,txt='名称2',color={b=255,g=255,r=255,},name='name_text2',size=12,},
		{offset={y=-298,x=26,},comment='名称3',align=1,item=1,hide=1,txt='名称3',color={b=255,g=255,r=255,},name='name_text3',size=12,},
		{offset={y=-270,x=-149,},comment='数量',align=2,item=1,hide=1,txt='x6000',atlas={fnt='fnt/num_14_img.fnt',},name='name_num1',size=18,},
		{offset={y=-270,x=-46,},comment='数量',align=2,item=1,hide=1,txt='x600',atlas={fnt='fnt/num_14_img.fnt',},name='name_num2',size=18,},
		{offset={y=-270,x=56,},comment='数量',align=2,item=1,hide=1,txt='x60',atlas={fnt='fnt/num_14_img.fnt',},name='name_num3',size=18,},
		{offset={y=-290,x=149,},comment='物品的数量',item=1,align=1,atlas={fnt='fnt/num_14_img.fnt',},name='goods_name',txt='12345/12345',},
	}
	local scroll_info={item_h=151,direction=1,y=85,item_w=455,view_w=455,item_bg='listItem_bg',x=5,view_h=304,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end