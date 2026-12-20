function HeroSoulTipsUIPanelData()
	local spriteList={
		{offset={y=33,x=0,},comment='弹出层背景',pic='common/dialog_small_bg.png',name='pop_bg',hide=0,},
		{offset={y=161,x=0,},comment='标题',name='title',pic='dialog/normal_title.png',},
		{offset={y=68,x=-114,},comment='头像',name='head_icon',pic='common/head_color_01.png',},
		{offset={y=77,x=-39,},comment='属性',name='property',pic='heroSoul/1.png',},
		{offset={y=50,x=39,},name='exp_bar',progress={fg='heroSoul/exp_bar_front.png',percent=10,ptype=1,},comment='经验条',pic='heroSoul/exp_bar_bg.png',},
		{offset={y=157,x=191,},name='button_cancel',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-51,x=-86,},name='btn_replace',comment='替换',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='heroSoul/replace_txt.png',},
		{offset={y=-50,x=92,},name='btn_upgrade',comment='升级',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='heroSoul/upgrade.png',},
	}
	local txtList={
		{txt='+876543',name='value',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=78,x=-15,},},
		{txt='9999/10000',name='exp_value',align=1,offset={y=50,x=38,},atlas={fnt='fnt/num16_img.fnt',},},
	}
	return spriteList,txtList
end