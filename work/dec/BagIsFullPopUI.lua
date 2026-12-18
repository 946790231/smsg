function BagIsFullPopUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},name='pop_bg',comment='对话框背景',pic='common/small_dialog_bg.png',},
		{offset={y=122,x=0,},name='title_recharge',comment='标题提醒',pic='8.1.Recharge/equipment_bag_title.png',},
		{offset={y=118,x=185,},name='close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		{offset={y=-89,x=-89,},name='sell_out',comment='卖出',btn={p='common/button134_pressed.png',d='',n='common/button134_normal.png',},pic='8.1.Recharge/sell_out_img.png',},
		{offset={y=-89,x=-122,},name='sell_hero_out',comment='卖出（武将）',btn={p='common/button98_pressed.png',d='',n='common/button98_normal.png',},pic='8.1.Recharge/sell_out_img.png',},
		{offset={y=-89,x=-16,},name='engulf_hero',comment='吞噬',btn={p='common/button98_pressed.png',d='',n='common/button98_normal.png',},pic='common/engulf_hero.png',},
		{offset={y=-89,x=107,},name='button_buy_bag',comment='扩展背包',btn={p='common/button134_pressed.png',d='',n='common/button134_normal.png',},pic='8.1.Recharge/buy_bag_img.png',},
	}
	local txtList={
		{txt='将军，装备背包满了！',name='txt_msg',color={r=92,g=54,b=33,},align=1,offset={y=12,x=6,},size=23,},
	}
	return spriteList,txtList
end