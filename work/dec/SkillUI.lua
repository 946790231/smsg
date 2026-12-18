function SkillUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='弹出层背景',name='pop_setting_bg',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},name='title_material',comment='标题',pic='skill/skill_title.png',},
		{offset={y=72,x=-165,},name='zd_box',comment='主动框',pic='skill/tf_skill_box.png',},
		{offset={y=173,x=-166,},name='zd_text',comment='主动技能',pic='skill/skill_text.png',},
		{offset={y=-183,x=-1,},name='bd_box',comment='被动框',pic='skill/skilled_box.png',},
		{offset={y=-172,x=-1,},name='bd_box',comment='被动框底框',pic='skill/skilled_box_bg.png',},
		{offset={y=-98,x=-169,},name='bd_text',comment='被动技能',pic='skill/skilled_text.png',},
		{offset={y=72,x=165,},name='tf_box',comment='天赋框',pic='skill/tf_skill_box.png',},
		{offset={y=174,x=168,},name='tf_text',comment='天赋技能',pic='skill/tf_skill_text.png',},
		{offset={y=59,x=-167,},name='normal_text',comment='普通攻击',pic='skill/normal_text.png',},
		{offset={y=57,x=168,},name='ritual_text',comment='血祭技能',pic='skill/ritual_text.png',},
		{offset={y=118,x=-166,},name='bg_dis_2',scale={y=0.8,x=0.8,},comment='背景2',pic='common/iconbox_unknow_disable.png',},
		{offset={y=118,x=-166,},name='bg_1',scale={y=0.8,x=0.8,},comment='背景1',pic='common/iconbox_unknow.png',},
		{offset={y=118,x=-166,},name='button_zhudong1',comment='主动1',btn={p='skill/head_bg3.png',d='',n='skill/head_bg3.png',},pic='',},
		{offset={y=2,x=-166,},name='bg_dis_2',scale={y=0.8,x=0.8,},comment='背景2',pic='common/iconbox_unknow_disable.png',},
		{offset={y=2,x=-166,},name='bg_2',scale={y=0.8,x=0.8,},comment='背景2',pic='common/iconbox_unknow.png',},
		{offset={y=2,x=-168,},name='button_zhudong2',comment='主动2',btn={p='skill/head_bg3.png',d='',n='skill/head_bg3.png',},pic='',},
		{offset={y=121,x=166,},name='bg_dis_3',scale={y=0.8,x=0.8,},comment='背景3',pic='common/iconbox_unknow_disable.png',},
		{offset={y=121,x=166,},name='bg_3',scale={y=0.8,x=0.8,},comment='背景3',pic='common/iconbox_unknow.png',},
		{offset={y=121,x=166,},name='button_tianfu',comment='血祭',btn={p='skill/head_bg2.png',d='',n='skill/head_bg2.png',},pic='',},
		{offset={y=2,x=166,},name='bg_dis_4',scale={y=0.8,x=0.8,},comment='背景3',pic='common/iconbox_unknow_disable.png',},
		{offset={y=2,x=166,},name='bg_4',scale={y=0.8,x=0.8,},comment='背景3',pic='common/iconbox_unknow.png',},
		{offset={y=2,x=166,},name='button_ritual',comment='天赋',btn={p='skill/head_bg2.png',d='',n='skill/head_bg2.png',},pic='',},
		{offset={y=238,x=-168,},name='button_close',hide=1,comment='按钮关闭',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-259,x=1,},name='button_sure',comment='按钮训练',btn={p='common/button194_red_pressed.png',d='common/button194_disable.png',n='common/button194_red_normal.png',},pic='skill/btn_skill.png',},
		{offset={y=-70,x=-105,},name='button_left',comment='按钮左边',btn={p='events/arrow_left_1.png',d='',n='events/arrow_left_1.png',},pic='',},
		{offset={y=-70,x=105,},name='button_right',comment='按钮右边',btn={p='events/arrow_right.png',d='',n='events/arrow_right.png',},pic='',},
		{offset={y=-170,x=-220,},name='button_skill_left',comment='技能按钮左边',btn={p='1.home/arrow_next.png',d='',n='1.home/arrow_next.png',},pic='',},
		{offset={y=-171,x=216,},name='button_skill_right',comment='技能按钮右边',btn={p='1.home/arrow_next.png',d='',n='1.home/arrow_next.png',},pic='',},
	}
	local txtList={
	}
	return spriteList,txtList
end