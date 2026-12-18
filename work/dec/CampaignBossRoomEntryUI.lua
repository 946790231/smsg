function CampaignBossRoomEntryUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},comment='主背景',name='boss_bg',pic='boss/boss_bg.png',},
		{offset={y=-27,x=-1,},name='center_control_bg',comment='主背景框',pic='common/center_control_bg.png',},
		{offset={y=226,x=0,},comment='标题底部阴影',name='title_txt_img',pic='9.UICampaign/title_text_bg.png',},
		{offset={y=226,x=0,},comment='标题',name='title_txt',pic='boss/title.png',},
		{offset={y=181,x=-2,},comment='提示信息背景框',name='boss_tips_bg',pic='boss/count_bg.png',},
		{offset={y=182,x=-92,},comment='提示信息',name='boss_fight_end_tips',pic='boss/last_time.png',},
		{offset={y=-188,x=-5,},name='listItem_bg',comment='Item背景',item=1,pic='common/list_item_normal.png',},
		{offset={y=-201,x=-21,},name='user_detail_text_bg_first',item=1,comment='第一列文字背景',pic='boss/user_detail_text_bg.png',},
		{offset={y=-162,x=32,},name='user_detail_text_bg_sec',item=1,comment='第二列文字背景',pic='boss/room_list_text_bg.png',},
		{offset={y=-162,x=-76,},name='nick_name',item=1,comment='昵称图片',pic='boss/nick_name.png',},
		{offset={y=-163,x=83,},name='icon_atk',item=1,comment='剑Icon',pic='common/icon_atk.png',},
		{offset={y=-189,x=-169,},name='head_icon',item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-203,x=-77,},name='head_num',item=1,comment='人数',pic='boss/p_num.png',},
		{offset={y=-203,x=130,},name='join_bg',item=1,comment='加入按钮背景',pic='common/button94_normal.png',},
		{offset={y=-203,x=130,},name='join',item=1,comment='加入按钮文字',pic='boss/join_team.png',},
		{offset={y=229,x=-181,},name='leave_button',comment='离开按钮',btn={p='common/button_purple_pressed.png',d='',n='common/button_purple_normal.png',},pic='common/back_txt.png',},
		{offset={y=229,x=181,},name='join_button',comment='快速加入',btn={p='common/button_purple_pressed_l.png',d='',n='common/button_purple_normal_l.png',},pic='boss/quick_join_txt.png',},
		{offset={y=-269,x=1,},name='create_team',comment='创建队伍按钮文字图片',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='boss/create_team.png',},
	}
	local txtList={
		{txt='00:00:00',comment='boss战结束时间',align=1,atlas={fnt='fnt/num_24.fnt',},offset={y=181,x=51,},name='boss_disappear_remain_time',},
		{txt='玩家的名称',name='player_name',comment='玩家名称',align=0,color={r=255,g=255,b=255,},offset={y=-162,x=-48,},item=1,size=20,},
		{txt='99999',item=1,comment='攻击力文字',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='attack_number',offset={y=-161,x=104,},size=23,},
		{txt='1/3',item=1,comment='人数文字',atlas={fnt='fnt/num_16_infor.fnt',},align=0,name='people_number',offset={y=-204,x=-47,},size=23,},
	}
	local scroll_info={item_h=106,direction=1,y=155,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=400,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end