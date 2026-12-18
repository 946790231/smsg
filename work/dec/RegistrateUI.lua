function RegistrateUIPanelData()
	local spriteList={
		{offset={y=37,x=0,},name='text_bg',comment='文字背景',pic='events/addstrength_text_bg.png',},
		{offset={y=36,x=157,},name='pop_btn_todo',comment='pop_btn',btn={p='events/check_btn_img_pressed.png',d='',n='events/check_btn_img_normal.png',},pic='events/check_btn_img_normal.png',},
		{offset={y=-270,x=-190,},name='head_bg',scale={y=0.88,x=0.88,},item=1,comment='头像背景',pic='common/head_frame_bg.png',},
		{offset={y=-270,x=-190,},name='frame',scale={y=0.88,x=0.88,},item=1,comment='框',pic='common/head_color_01.png',},
		{offset={y=-279,x=-177,},name='check_icon',comment='签到标签',item=1,zorder=1,pic='events/registrate_icon_img.png',hide=1},
	}
	local txtList={
		{txt='21',name='txt_level',align=0,offset={y=-235,x=-232,},atlas={fnt='fnt/num_18.fnt',},item=1,},
		{txt='+21',name='add_num',align=2,item=1,offset={y=-293,x=-158,},atlas={fnt='fnt/num_14_img.fnt',},hide=1},
		{offset={y=68,x=-212,},comment='活动时间：',txt='活动时间：',align=0,color={b=255,g=255,r=255,},name='events_time',size=18,},
		{offset={y=44,x=-212,},comment='活动规则：',txt='活动规则：',align=0,color={b=255,g=255,r=255,},name='events_rule',size=18,},
		{offset={y=68,x=-122,},comment='描述',txt='描述',align=0,color={b=255,g=255,r=255,},name='events_time_desc',size=18,},
		{txt='活动描述',name='events_rule_desc',size=16,color={r=255,g=255,b=255,},offset={y=23,x=-122,},align=0,dimension={w=230,h=60,},},
	}
	local scroll_info={item_h=85,direction=1,grid={line_count=5,},y=90,item_w=90,view_w=460,item_bg='head_bg',x=0,view_h=290,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end