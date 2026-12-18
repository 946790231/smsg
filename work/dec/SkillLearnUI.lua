function SkillLearnUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='弹出层背景',name='pop_setting_bg',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},name='title_material',comment='标题',pic='skill/skill_learn_title.png',},
		{offset={y=238,x=-168,},name='button_close',comment='按钮关闭',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=-228,x=-10,},name='listItem_bg',comment='列表背景',item=1,pic='common/list_item_normal.png',},
		{offset={y=-228,x=-168,},name='iconbox',item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-228,x=-168,},comment='头像',item=1,name='head_img',pic='common/head_img_normal.png',scale={x=0.85,y=0.85}},
		{offset={y=-200,x=40,},name='list_item_label',item=1,comment='名称背景',pic='common/list_item_label.png',},
		{offset={y=-251,x=151,},comment='按钮',item=1,name='button94_normal',pic='common/button94_normal.png',},
		{offset={y=-251,x=151,},comment='学习',item=1,name='learn_text',pic='skill/learn_text.png',},
	}
	local txtList={
		{txt='技能名称',name='list_name',item=1,color={r=255,g=255,b=255,},align=1,offset={y=-199,x=-60,},size=22,},
		{txt='x3',name='list_num',item=1,color={r=255,g=255,b=255,},align=0,offset={y=-202,x=43,},size=18,},
		{txt='描述',dimension={w=200,h=40,},name='list_desc',item=1,color={b=255,g=255,r=255,},align=0,offset={y=-238,x=-110,},size=18,},
		{txt='没有可学习的技能书',name='list_null',align=1,color={b=255,g=255,r=255,},offset={y=-50,x=0,},size=18,},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',view_h=485,x=20,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end