function CampaignBossRoomUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},name='boss_bg',comment='主背景',pic='boss/boss_bg.png',},
		{offset={y=-26,x=0,},comment='主背景',name='center_control_bg',pic='common/center_control_bg.png',},
		{offset={y=226,x=0,},comment='标题底部阴影',name='title_txt_img',pic='9.UICampaign/title_text_bg.png',},
		{offset={y=226,x=0,},comment='标题',name='title_txt',pic='boss/title.png',},
		{offset={y=229,x=-181,},name='leave_button',comment='离开按钮',btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},pic='common/back_txt.png',},
		{offset={y=229,x=181,},name='start_battle_button',comment='开始战斗按钮',btn={p='common/button_purple_pressed_l.png',d='common/button_purple_disable_l.png',n='common/button_purple_normal_l.png',},pic='boss/start_battle.png',},
		{offset={y=194,x=-47,},name='img',comment='倒计时图片',pic='boss/timer.png',},
		{offset={y=-220,x=0,},name='listItem_bg',comment='Item背景',item=1,pic='boss/team_bg.png',},
		{offset={y=-186,x=137,},name='tick_out_button_bg',comment='踢出按钮文字图片',scale={y=0.8,x=0.8,},item=1,pic='common/button94_normal.png',},
		{offset={y=-186,x=137,},name='tick_out_button',comment='踢出按钮文字图片',scale={y=0.8,x=0.8,},item=1,pic='boss/take_out_button_img.png',},
		{offset={y=-186,x=137,},name='quick_swapping_button_bg',comment='更换队伍按钮文字图片',scale={y=0.8,x=0.8,},item=1,pic='common/button94_normal.png',},
		{offset={y=-186,x=137,},name='quick_swapping_button',comment='更换队伍按钮文字图片',scale={y=0.8,x=0.8,},item=1,pic='boss/change_team.png',},
		{offset={y=-186,x=137,},name='captain_img',hide=1,scale={y=0.8,x=0.8,},comment='队长图片',item=1,pic='boss/captain.png',},
		{offset={y=-164,x=-20,},name='user_detail_text_bg_first',item=1,comment='第一列文字背景',pic='boss/user_detail_text_bg.png',},
		{offset={y=-198,x=-20,},name='user_detail_text_bg_sec',item=1,comment='第二列文字背景',pic='boss/user_detail_text_bg.png',},
		{offset={y=-164,x=-70,},name='nick_name',item=1,comment='昵称图片',pic='boss/nick_name.png',},
		{offset={y=-199,x=-71,},name='icon_atk',item=1,comment='剑Icon',pic='common/icon_atk.png',},
		{offset={y=-181,x=-163,},name='head_icon1',hide=1,scale={y=0.8,x=0.8,},comment='头像1',item=1,pic='common/head_img_normal.png',},
		{offset={y=-255,x=-163,},name='head_icon2',hide=1,scale={y=0.8,x=0.8,},comment='头像2',item=1,pic='common/head_img_normal.png',},
		{offset={y=-255,x=-82,},name='head_icon3',hide=1,scale={y=0.8,x=0.8,},comment='头像3',item=1,pic='common/head_img_normal.png',},
		{offset={y=-255,x=-1,},name='head_icon4',hide=1,scale={y=0.8,x=0.8,},comment='头像4',item=1,pic='common/head_img_normal.png',},
		{offset={y=-255,x=82,},name='head_icon5',hide=1,scale={y=0.8,x=0.8,},comment='头像5',item=1,pic='common/head_img_normal.png',},
		{offset={y=-255,x=165,},name='head_icon6',hide=1,scale={y=0.8,x=0.8,},comment='头像6',item=1,pic='common/head_img_normal.png',},
	}
	local txtList={
		{txt='玩家名称',comment='玩家名称',name='player_name',item=1,align=0,offset={y=-164,x=-37,},color={b=255,g=255,r=255,},size=20,},
		{txt='99999',comment='攻击力文字',item=1,offset={y=-198,x=-37,},align=0,name='attack_number',atlas={fnt='fnt/num_16_infor.fnt',},size=23,},
		{txt='00:00',comment='倒计时',atlas={fnt='fnt/num_24.fnt',},align=0,offset={y=195,x=-11,},name='timer_text',size=23,},
	}
	local scroll_info={item_h=161,direction=1,y=103,item_w=424,view_w=424,item_bg='listItem_bg',view_h=483,x=28,item_focus_pic='boss/team_bg.png',bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end