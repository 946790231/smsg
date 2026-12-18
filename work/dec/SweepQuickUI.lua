function SweepQuickUIPanelData()
	local spriteList={
		{offset={y=48,x=0,},name='pop_bg',comment='弹出层背景',pic='common/dialog_small_bg.png',},
		{offset={y=175,x=0,},comment='标题：战斗。。',name='title_fight',pic='9.UICampaign/title_txt_sweep_quick.png',},
		{offset={y=171,x=185,},name='button_cancel',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-31,x=0,},name='button_quick',comment='加速',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='9.UICampaign/confirm_quick.png',},
		{offset={y=54,x=-38,},comment='元宝',name='icon_hp',pic='common/icon_gold_small.png',},
	}
	local txtList={
		{txt='本次加速扫荡需要花费',name='hero_detail',align=0,color={b=6,g=23,r=51,},offset={y=87,x=-117,},size=21,},
		{txt='100',name='gold_num',align=1,atlas={fnt='fnt/num_18.fnt',},offset={y=55,x=9,},size=20,},
	}
	return spriteList,txtList
end