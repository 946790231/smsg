function SkillTrainUIPanelData()
	local spriteList={
		{offset={y=24,x=0,},name='big_dialog_bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=283,x=0,},comment='标题',name='title_material',pic='skill/skill_train_title.png',},
		{offset={y=-193,x=125,},comment='银币',name='money_bg',pic='skill/money_bg.png',},
		{offset={y=-193,x=94,},comment='银币',name='corn_img',pic='1.userInfoDetail/corn_img.png',},
		{offset={y=277,x=187,},name='button_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-210,x=0,},name='button_train',comment='按钮训练',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png'},pic='skill/train.png',hide=1},
		{offset={y=-210,x=-120,},name='button_forgo',comment='按钮放弃',btn={p='skill/skill_btn_pressed.png',d='',n='skill/skill_btn_normal.png'},pic='skill/forgo.png',hide=1},
		{offset={y=-210,x=120,},name='button_save',comment='按钮保存',btn={p='skill/skill_btn_pressed.png',d='',n='skill/skill_btn_normal.png'},pic='skill/save.png',hide=1},
		
	}
	local txtList={
		{txt='2000',name='money_text',atlas={fnt='fnt/red_num_16.fnt',},align=0,offset={y=-195,x=119,},size=18,},
	}
	return spriteList,txtList
end