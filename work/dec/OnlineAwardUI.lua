function OnlineAwardUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},comment='弹出层背景',name='pop_bg',pic='common/dialog_small_bg.png',},
		{offset={y=0,x=0,},comment='美女背景图',name='beauty_bg',pic='events/online_award_main_bg.png',},
		{offset={y=135,x=0,},comment='标题：在线礼包',name='title_material',pic='events/onlie_award_title.png',},
		{offset={y=-11,x=67,},comment='奖品的背景',name='award_bg_img',pic='events/onlie_award_bg.png',},
		{offset={y=-1,x=-12,},comment='奖品1_底图',name='bottom_good_bg1',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=68,},comment='奖品2_底图',name='bottom_good_bg2',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=147,},comment='奖品3_底图',name='bottom_good_bg3',pic='events/icon_frame_img.png',},
		{offset={y=-1,x=-12,},comment='奖品1',name='good_bg1',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=68,},comment='奖品2',name='good_bg2',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=147,},comment='奖品3',name='good_bg3',pic='events/icon_frame_img.png',},
		{offset={y=-1,x=-12,},comment='框1',scale={y=0.75,x=0.75,},name='frame1',pic='events/handbook_icon_frame_0.png',},
		{offset={y=-2,x=68,},comment='框2',scale={y=0.75,x=0.75,},name='frame2',pic='events/handbook_icon_frame_0.png',},
		{offset={y=-2,x=147,},comment='框3',scale={y=0.75,x=0.75,},name='frame3',pic='events/handbook_icon_frame_0.png',},
		{offset={y=87,x=-87,},comment='您已在线了多久',hide=1,name='online_txt',pic='events/already_online_time_txt_img.png',},
		{offset={y=87,x=-101,},comment='您还需在线多久',name='need_online_txt',pic='events/need_onlie_time_txt_img.png',},
		{offset={y=88,x=77,},comment='分钟了',hide=1,name='fen_zhong_le_img',pic='events/fenzhongle_img.png',},
		{offset={y=57,x=14,},comment='恭喜您获得了:',hide=1,name='congrantulation_txt_img',pic='events/online_award_txt_img.png',},
		{offset={y=56,x=-17,},comment='可以获得:',name='canAward_txt_img',pic='events/ke_huo_de_img.png',},
		{offset={y=-109,x=67,},name='button_img',comment='领取奖励按钮',btn={p='common/button154_pressed.png',d='common/button154_disable',n='common/button154_normal.png',},pic='common/button154_normal.png',},
		{offset={y=130,x=196,},name='button_close',comment='关闭按钮',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-108,x=67,},name='online_btn_txt',comment='领取奖励按钮文字',pic='events/receive_awards_img.png',},
	}
	local txtList={
		{txt='30',omment='已经登录的时间',name='time_txt',atlas={fnt='fnt/num_24.fnt',},color={r=92,g=54,b=33,},offset={y=90,x=5,},align=1,hide=1,},
		{txt='00:00:00',name='need_time_txt',align=0,color={r=92,g=54,b=33,},atlas={fnt='fnt/num_24.fnt',},offset={y=88,x=-12,},omment='还需要的时间',},
		{txt='',name='good_txt1',atlas={fnt='fnt/num_14_img.fnt',},offset={y=-26,x=19,},color={b=255,g=255,r=255,},omment='奖励1',align=2,size=16,},
		{txt='',name='good_txt2',atlas={fnt='fnt/num_14_img.fnt',},offset={y=-26,x=100,},color={b=255,g=255,r=255,},omment='奖励2',align=2,size=16,},
		{txt='',name='good_txt3',atlas={fnt='fnt/num_14_img.fnt',},offset={y=-25,x=179,},color={b=255,g=255,r=255,},omment='奖励3',align=2,size=16,},
		{txt='',name='good_name1',color={b=255,g=255,r=255,},align=1,offset={y=-48,x=-13,},size=12,},
		{txt='',name='good_name2',color={b=255,g=255,r=255,},align=1,offset={y=-48,x=68,},size=12,},
		{txt='',name='good_name3',color={b=255,g=255,r=255,},align=1,offset={y=-48,x=146,},size=12,},
	}
	local scroll_info={item_h=23,direction=1,view_w=396,item_w=380,x=56,view_h=160,y=220,}
	
	return spriteList,txtList,scroll_info
end