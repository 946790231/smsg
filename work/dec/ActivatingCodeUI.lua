function ActivatingCodeUIPanelData()
	local spriteList={
		{offset={y=-12,x=-1,},name='dialog_bg',comment='弹出层背景',pic='common/small_dialog_bg.png',},
		{offset={y=117,x=-1,},name='title',comment='标题',pic='10.UIHelp/activation_img.png',},
		{offset={y=41,x=-2,},name='activation_desc',comment='请输入礼包码',pic='10.UIHelp/activation_desc.png',},
		{offset={y=-39,x=-1,},name='input_txt',input={place_holder='请输入礼包码',pic='10.UIHelp/activation_input_bg.png',},comment='输入框',pic='10.UIHelp/activation_input_bg.png',},
		{offset={y=112,x=182,},name='button_cancel',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-110,x=-1,},name='button_go_get',comment='确认',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		--{offset={y=-2,x=-149,},comment='激活码',txt='激活码：',align=0,name='activation_txt',color={r=90,g=58,b=25,},size=18,},
	}
	return spriteList,txtList
end