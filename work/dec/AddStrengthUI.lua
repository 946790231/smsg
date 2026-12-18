function AddStrengthUIPanelData()
	local spriteList={
		{offset={y=37,x=0,},comment='体力补充文字背景',name='text_bg',pic='events/addstrength_text_bg.png',},
		{offset={y=-165,x=0,},comment='bottom_bg',pic='events/events_bottom_show_img.png',name='bottom_bg',hide=1,},
		-- {offset={y=-33,x=54,},comment='连接线',name='line_img',pic='events/line_img.png',},
		{offset={y=-200,x=0,},name='desk_img',comment='桌子',btn={n='events/desk_img.png',p='events/desk_img.png',},pic='events/desk_img.png',},
		{offset={y=-205,x=0,},comment='盘子',pic='events/plant_img.png',name='plant_img',hide=1,},
		{offset={y=-290,x=0,},name='chihuo_img',hide=1,comment='吃货',pic='events/chihuo_img.png',},
		{offset={y=-191,x=68,},comment='包子按钮1',hide=1,name='baozi_1',pic='events/baozi_yes_img.png',},
		{offset={y=-199,x=7,},comment='包子按钮2',hide=1,name='baozi_2',zorder=2,pic='events/baozi_yes_img.png',},
		{offset={y=-192,x=-65,},comment='包子按钮3',hide=1,name='baozi_3',pic='events/baozi_yes_img.png',},
		{offset={y=-135,x=35,},comment='包子按钮4',hide=1,name='baozi_4',pic='events/baozi_yes_img.png',},
		{offset={y=-141,x=-20,},comment='包子按钮5',hide=1,name='baozi_5',pic='events/baozi_yes_img.png',},
		{offset={y=-180,x=0,},comment='蒸笼',name='zheng_long_img',pic='events/zheng_long_img.png',},
		{offset={y=-32,x=0,},name='dinner_time_img',hide=1,comment='晚饭时间',pic='events/dinner_time_img.png',},
		{offset={y=-32,x=0,},name='lunch_time_img',hide=1,comment='午饭时间',pic='events/lunch_time_img.png',},

		{offset={y=-290,x=0,},comment='包子还没熟',hide=1,name='tag_baozi_not_ok_img',pic='events/tag_baozi_not_ok_img.png',},
		{offset={y=-290,x=0,},comment='包子熟了',hide=1,name='tag_baozi_ok_img',pic='events/tag_baozi_ok_img.png',},
		{offset={y=-290,x=0,},comment='包子过期了',hide=1,name='tag_baozi_out_date_img',pic='events/tag_baozi_out_date_img.png',},
	}
	local txtList={
		{txt='12:00',name='time_start_txt',align=1,offset={y=-33,x=-24,},atlas={fnt='fnt/num_24.fnt',},hide=1},
		{txt='14:00',name='time_end_txt',align=1,offset={y=-33,x=126,},atlas={fnt='fnt/num_24.fnt',},hide=1},
		{offset={y=68,x=-212,},comment='活动时间：',txt='活动时间：',align=0,color={b=255,g=255,r=255,},name='events_time',size=18,},
		{offset={y=44,x=-212,},comment='活动规则：',txt='活动规则：',align=0,color={b=255,g=255,r=255,},name='events_rule',size=18,},
		{offset={y=68,x=-122,},comment='描述',txt='描述',align=0,color={b=255,g=255,r=255,},name='events_time_desc',size=18,},
		{txt='活动描述',name='events_rule_desc',size=16,color={r=255,g=255,b=255,},offset={y=-7,x=-122,},align=0,dimension={w=340,h=120,},},
	}
	return spriteList,txtList
end