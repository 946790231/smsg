function SweepEndUIPanelData()
	local spriteList={
		{offset={y=48,x=2,},comment='弹出层背景',name='pop_bg',pic='common/dialog_small_bg.png',},
		{offset={y=176,x=0,},comment='标题：战斗。。',name='title_fight',pic='9.UICampaign/title_txt_sweep_end.png',},
		{offset={y=171,x=187,},name='button_cancel',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-31,x=0,},name='button_end',comment='结束',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='9.UICampaign/confirm_end.png',},
	}
	local txtList={
		{txt='鸣金收兵不会扣除体力,',name='hero_detail_1',align=0,color={r=51,g=23,b=6,},offset={y=76,x=-120,},size=21,},
		{txt='但也不会获得任何奖励!',name='hero_detail_2',align=0,color={r=51,g=23,b=6,},offset={y=45,x=-118,},size=21,},
	}
	return spriteList,txtList
end