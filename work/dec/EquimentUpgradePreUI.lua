function EquimentUpgradePreUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='背景',pic='common/pop_setting_bg.png',name='task_panel1',},
		{offset={y=-45,x=0,},name='cxt_bg',comment='背景',pic='6.3equiment/cxt_bg.png',},
		{offset={y=20,x=111,},comment='卡牌描述背景',name='upgrade_info_pre_bg',pic='6.3equiment/upgrade_info_pre_bg.png',},
		{offset={y=238,x=-168,},name='button_txt_strengthen',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=230,x=0,},comment='装备进阶',name='title_txt',pic='6.3equiment/upgradeEquiment_Label.png',},
		{offset={y=20,x=-105,},comment='框背景左',pic='common/card_bg.png',name='card_bg',},
		{offset={y=51,x=65,},name='mateil',comment='材料',pic='6.3equiment/mateil.png',},
		{offset={y=89,x=25,},comment='白加',name='item_title_img',pic='common/icon_atk.png',},
		{offset={y=-164,x=91,},name='startupdate',comment='开始进阶按钮',btn={p='common/button154_red_pressed.png',d='',n='common/button154_red_normal.png',},pic='6.3equiment/startUpgrade_Label.png',},
		{offset={y=-164,x=-91,},name='goldupdate',comment='元宝按钮',btn={p='common/button154_red_pressed.png',d='',n='common/button154_red_normal.png',},pic='6.3equiment/goldUpgrade_Label.png',},
		{offset={y=-17,x=114,},name='mer_1',comment='无材料',pic='common/iconbox_unknow.png'},
		
		
	}
	local txtList={
		{txt='0000',name='txt_atk_from',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=90,x=43,},},
		{txt='+0000',name='txt_atk_to',align=0,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=90,x=129,},},
		{txt='0/0',name='txt_order',align=1,atlas={fnt='fnt/task_unfinished_num.fnt',},offset={y=-73,x=116,},},
		{txt='该物品已是最高品质，无法进阶',name='top_tip_txt',hide=1,color={r=255,g=255,b=255,},align=1,offset={y=-113,x=0,},size=16,hide=1},
	}
	return spriteList,txtList
end