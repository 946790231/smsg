function HeroGoldExtendsUIPanelData()
	local spriteList={
		{offset={y=34,x=1,},name='pop_bg',comment='弹出层背景',pic='common/dialog_small_bg.png',},
		{offset={y=162,x=0,},name='title_fight',comment='标题',pic='heroExtends/btn_txt_goldtr.png',},
		{offset={y=158,x=185,},name='button_cancel',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-49,x=-2,},name='button_extends',comment='确认',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='heroExtends/btn_txt_suretr.png',},
	}
	local txtList={
		{txt='主公,传承需要花费',name='hero_detail',align=0,color={r=51,g=23,b=6,},offset={y=77,x=-114,},size=21,},
		{txt='[魔之契约+2500元宝]',name='hero_need',align=1,color={r=51,g=23,b=6,},offset={y=45,x=-2,},size=21,},
	}
	return spriteList,txtList
end