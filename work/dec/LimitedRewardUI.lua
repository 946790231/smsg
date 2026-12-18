--fileStart
function LimitedRewardUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},name='pop_bg',comment='弹出层背景',pic='common/dialog_small_bg.png',},
		{offset={y=0,x=0,},name='beauty_bg',comment='美女背景图',pic='events/online_award_main_bg.png',},
		{offset={y=135,x=0,},name='title_material',comment='标题：在线礼包',pic='events/onlie_award_title.png',},
		{offset={y=-11,x=67,},name='award_bg_img',comment='奖品的背景',pic='events/onlie_award_bg.png',},
		{offset={y=-1,x=-12,},name='bottom_good_bg1',comment='奖品1_底图',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=68,},name='bottom_good_bg2',comment='奖品2_底图',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=147,},name='bottom_good_bg3',comment='奖品3_底图',pic='events/icon_frame_img.png',},
		{offset={y=-1,x=-12,},name='good_bg1',comment='奖品1',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=68,},name='good_bg2',comment='奖品2',pic='events/icon_frame_img.png',},
		{offset={y=-2,x=147,},name='good_bg3',comment='奖品3',pic='events/icon_frame_img.png',},
		{offset={y=-1,x=-12,},comment='框1',scale={y=0.75,x=0.75,},name='frame1',pic='events/handbook_icon_frame_0.png',},
		{offset={y=-2,x=68,},comment='框2',scale={y=0.75,x=0.75,},name='frame2',pic='events/handbook_icon_frame_0.png',},
		{offset={y=-2,x=147,},comment='框3',scale={y=0.75,x=0.75,},name='frame3',pic='events/handbook_icon_frame_0.png',},
		{offset={y=87,x=-87,},comment='您已在线了多久',pic='events/already_online_time_txt_img.png',name='online_txt',hide=1,},
		{offset={y=87,x=-101,},name='need_online_txt',comment='您还需在线多久',pic='events/need_onlie_time_txt_img.png',},
		{offset={y=88,x=77,},comment='分钟了',pic='events/fenzhongle_img.png',name='fen_zhong_le_img',hide=1,},
		{offset={y=57,x=14,},comment='恭喜您获得了:',pic='events/online_award_txt_img.png',name='congrantulation_txt_img',hide=1,},
		{offset={y=56,x=-17,},name='canAward_txt_img',comment='可以获得:',pic='events/ke_huo_de_img.png',},
		{offset={y=-109,x=67,},name='button_img',comment='领取奖励按钮',btn={p='common/button154_pressed.png',d='common/button154_disable',n='common/button154_normal.png',},pic='common/button154_normal.png',},
		{offset={y=130,x=196,},name='button_close',comment='关闭按钮',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-108,x=67,},comment='领取奖励按钮文字',name='online_btn_txt',pic='events/receive_awards_img.png',},
	}
	local txtList={
		{txt='30',name='time_txt',omment='已经登录的时间',color={b=33,g=54,r=92,},align=1,offset={y=90,x=5,},atlas={fnt='fnt/num_24.fnt',},hide=1,},
		{txt='00:00:00',name='need_time_txt',omment='还需要的时间',color={b=33,g=54,r=92,},offset={y=88,x=-12,},atlas={fnt='fnt/num_24.fnt',},align=0,},
		{txt='',name='good_txt1',atlas={fnt='fnt/num_14_img.fnt',},offset={y=-26,x=19,},color={b=255,g=255,r=255,},omment='奖励1',align=2,size=16,},
		{txt='',name='good_txt2',atlas={fnt='fnt/num_14_img.fnt',},offset={y=-26,x=100,},color={b=255,g=255,r=255,},omment='奖励2',align=2,size=16,},
		{txt='',name='good_txt3',atlas={fnt='fnt/num_14_img.fnt',},offset={y=-25,x=179,},color={b=255,g=255,r=255,},omment='奖励3',align=2,size=16,},
		{txt='',name='good_name1',color={b=255,g=255,r=255,},align=1,offset={y=-48,x=-13,},size=12,},
		{txt='',name='good_name2',color={b=255,g=255,r=255,},align=1,offset={y=-48,x=68,},size=12,},
		{txt='',name='good_name3',color={b=255,g=255,r=255,},align=1,offset={y=-48,x=146,},size=12,},
	}
	local scroll_info={item_h=23,direction=1,view_w=396,y=220,x=56,view_h=160,item_w=380,}
	
	return spriteList,txtList,scroll_info
end
--fileEnd