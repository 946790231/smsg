function EquipmentInfoUIPanelData()
	local spriteList={
		{offset={y=24,x=0,},comment='弹出层背景',name='pop_bg',pic='common/big_dialog_bg.png',},
		{offset={y=-51,x=100,},name='info_bg',comment='装备图片背景',pic='6.2.equiment/info_bg.png',},
		{offset={y=123,x=0,},name='unknown_card',comment='装备图片背景',pic='common/unknown_card.png',},
		{offset={y=-114,x=0,},name='equiment_bg',comment='背景1',pic='6.2.equiment/equiment_bg.png',},
		{offset={y=-34,x=0,},name='pic_bg',comment='背景2',pic='6.2.equiment/equiment_bg.png',},
		{offset={y=-19,x=98,},name='info_bg_1',comment='背景1',pic='6.2.equiment/info_bg.png',},
		{offset={y=-51,x=-60,},name='info_bg_2',comment='背景2',pic='6.2.equiment/info_bg.png',},
		{offset={y=-19,x=-61,},name='info_bg_3',comment='背景3',pic='6.2.equiment/info_bg.png',},
		{offset={y=-21,x=24,},name='info_bg_4',comment='背景4',pic='common/icon_blood.png',},
		{offset={y=-53,x=-137,},name='icon_atk',comment='装备图片背景',pic='common/icon_atk.png',},
		{offset={y=-53,x=24,},name='icon_def',comment='装备图片背景',pic='common/icon_def.png',},
		{offset={y=-19,x=-137,},name='lv',comment='装备图片背景',pic='common/lv.png',},
		{offset={y=282,x=0,},name='title_equiment',comment='标题：装备信息',pic='6.2.equiment/title_equiment.png',},
		{offset={y=277,x=185,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-202,x=-109,},name='button_strengthen',comment='按钮强化',btn={p='common/button94_purple_pre.png',d='',n='common/button94_purple_nor.png',},pic='6.equiment/equ_upgrade_btn.png',},
		{offset={y=-202,x=109,},name='button_charge',comment='按钮更换',btn={p='common/button94_purple_pre.png',d='',n='common/button94_purple_nor.png',},pic='6.equiment/change_btn.png',},
		{offset={y=-202,x=-109,},name='button_upgrade',comment='按钮进阶',btn={p='common/button94_purple_pre.png',d='',n='common/button94_purple_nor.png',},pic='6.equiment/advance_btn.png',hide=1,},
		{offset={y=-202,x=0,},name='button_polish',comment='洗练进阶',btn={p='common/button94_purple_pre.png',d='',n='common/button94_purple_nor.png',},pic='6.2.equiment/button_txt_dexterous.png',},
	}
	local txtList={
		{txt='传说中的武器，传闻是创造这个世界的一个SB的GM锁使用的武器',name='txt_detail',size=14,color={r=92,g=54,b=33,},offset={y=-114,x=-167,},align=0,dimension={w=330,h=60,},},
		{txt='000',offset={y=-19,x=-68,},name='level_value',atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='000',offset={y=-19,x=103,},name='blood_value',atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='000',offset={y=-53,x=-63,},name='fight_value',atlas={fnt='fnt/num_16_infor.fnt',},},
		{txt='000',offset={y=-53,x=97,},name='attect_value',atlas={fnt='fnt/num_16_infor.fnt',},},
	}
	return spriteList,txtList
end