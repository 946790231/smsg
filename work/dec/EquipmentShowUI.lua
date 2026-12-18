function EquipmentShowUIPanelData()
	local spriteList={
		{offset={y=40,x=-1,},comment='弹出层背景',name='fail_dialog_bg',pic='common/fail_dialog_bg.png',},
		{offset={y=214,x=-2,},name='eqi_title',comment='标题',pic='skill/eqi_title.png',},
		{offset={y=47,x=109,},name='equ_box',comment='背景',pic='skill/equ_box.png',},
		{offset={y=47,x=-79,},name='img_bg',comment='图片',pic='common/unknown_card.png',},
		{offset={y=-107,x=0,},name='button_close',comment='按钮关闭',btn={p='common/button124_red_pressed.png',d='',n='common/button124_red_normal.png',},pic='common/button_txt_sure.png',},
		{offset={y=117,x=109,},name='eq_icon_1',comment='武器',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='6.equiment/arms_Label_g.png',},
		{offset={y=46,x=109,},name='eq_icon_2',comment='防具',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='6.equiment/armor_Label_g.png',},
		{offset={y=-25,x=109,},name='eq_icon_3',comment='马匹',btn={p='common/iconbox_small.png',d='',n='common/iconbox_small.png',},pic='6.equiment/horse_Label_g.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end