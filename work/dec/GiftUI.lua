function GiftUIPanelData()
	local spriteList={

		{offset={y=-75,x=0,},name='pop_bg',input={place_holder='请输入礼包码',size=12,pic='events/gift_input_bg.png'},comment='输入框',pic='events/gift_input_bg.png',},
		{offset={y=-197,x=-153,},name='gift_pic_right',comment='左边礼包',pic='events/gift_pic_right.png',},
		{offset={y=-196,x=153,},name='gift_pic_left',comment='右边边礼包',pic='events/gift_pic_left.png',},
		{offset={y=-38,x=1,},name='gift_txt',comment='输入礼包码',pic='events/gift_txt.png',},
		{offset={y=37,x=-2,},name='addstrength_text_bg',comment='礼包内容背景',pic='events/addstrength_text_bg.png',},
		{offset={y=-31,x=-190,},name='gift_icon',comment='礼包箭头',pic='events/gift_icon.png',},
		{offset={y=-145,x=3,},name='go_get',comment='招募',btn={p='common/button154_pressed.png',d='common/button154_normal.png',n='common/button154_normal.png',},pic='common/sure_txt2.png',},
	}
	local txtList={
		{offset={y=68,x=-212,},comment='活动时间：',txt='活动时间：',align=0,color={b=255,g=255,r=255,},name='events_time',size=18,},
		{offset={y=44,x=-212,},comment='活动规则：',txt='活动规则：',align=0,color={b=255,g=255,r=255,},name='events_rule',size=18,},
		{offset={y=68,x=-122,},comment='描述',txt='描述',align=0,color={b=255,g=255,r=255,},name='events_time_desc',size=18,},
		{txt='活动描述',name='events_rule_desc',size=16,color={r=255,g=255,b=255,},offset={y=-7,x=-122,},align=0,dimension={w=320,h=120,},},
	}
	return spriteList,txtList
end