function EquimentUpdatePreUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='背景',name='task_panel1',pic='common/pop_setting_bg.png',},
		{offset={y=-45,x=0,},name='cxt_bg',comment='背景',pic='6.3equiment/cxt_bg.png',},
		{offset={y=35,x=0,},name='title_bg_left',comment='框背景左',pic='common/card_bg.png',},
		{offset={y=238,x=-168,},name='button_txt_strengthen',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=231,x=-4,},comment='强化装备',name='title_txt',pic='6.3equiment/updateEquiment_Label.png',},
		{offset={y=-103,x=0,},comment='框背景1',name='title_bg_right1',pic='6.3equiment/info_pre_bg.png',},
		{offset={y=-142,x=0,},comment='框背景2',name='title_bg_right2',pic='6.3equiment/info_pre_bg.png',},
		{offset={y=-103,x=-88,},comment='白加',name='coin_pic',pic='common/icon_coin_small.png',},
		{offset={y=-144,x=-88,},comment='白加',name='item_title_img',pic='common/icon_atk.png',},
		{offset={y=-202,x=-67,},name='startupdate',comment='开始强化按钮',btn={p='common/button124_red_pressed.png',d='common/button124_disable.png',n='common/button124_red_normal.png',},pic='6.3equiment/startUpdate_Label.png',},
		{offset={y=-202,x=70,},name='startupdateMAX',comment='一键强化按钮',btn={p='common/button124_red_pressed.png',d='common/button124_disable.png',n='common/button124_red_normal.png',},pic='6.3equiment/startUpdateMAX_Label.png',},
		{offset={y=-253,x=-8,},name='pre',comment='进阶按钮',btn={p='common/button110_pressed.png',d='common/button110_disable.png',n='common/button110_normal.png',},pic='6.2.equiment/button_txt_upgrade.png',},
	}
	local txtList={
		{txt='00000',name='txt_atk_from',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-142,x=-63,},},
		{txt='-00000',name='txt_order',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=-104,x=-63,},},
	}
	return spriteList,txtList
end