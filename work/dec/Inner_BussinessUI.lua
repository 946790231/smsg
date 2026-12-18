function Inner_BussinessUIPanelData()
	local spriteList={
		{offset={y=-69,x=2,},name='innne_bg',comment='商人背景框',pic='8.tavern/tevern_inner_bg.png',},
		{offset={y=92,x=145,},name='b_item1_buy',comment='武将背包',btn={p='common/button76_p_pressed.png',d='',n='common/button76_p_normal.png',},pic='8.tavern/buy_gold_ingot.png',},
		{offset={y=-8,x=146,},name='b_item2_buy',comment='装备背包',btn={p='common/button76_p_pressed.png',d='',n='common/button76_p_normal.png',},pic='8.tavern/buy_gold_ingot.png',},
		{offset={y=-105,x=145,},name='b_item3_buy',comment='体力补满',btn={p='common/button76_p_pressed.png',d='',n='common/button76_p_normal.png',},pic='8.tavern/buy_gold_ingot.png',},
		{offset={y=-205,x=145,},name='b_item4_buy',comment='购买银币',btn={p='common/button76_p_pressed.png',d='',n='common/button76_p_normal.png',},pic='8.tavern/buy_gold_ingot.png',},
	}
	local txtList={
		{txt='50',name='hero_bg',align=0,offset={y=-50,x=146,},atlas={fnt='fnt/num_brown_img.fnt',},},
		{txt='50',name='equipment_bg',align=0,offset={y=48,x=147,},atlas={fnt='fnt/num_brown_img.fnt',},},
		{txt='50',name='txt_hp',align=0,offset={y=-149,x=147,},atlas={fnt='fnt/num_brown_img.fnt',},},
		{txt='50',name='txt_gold',align=0,offset={y=-248,x=147,},atlas={fnt='fnt/num_brown_img.fnt',},},
		{txt='200000',name='txt_silver',align=0,offset={y=-240,x=-116,},atlas={fnt='fnt/num_brown_img.fnt',},},
	}
	return spriteList,txtList
end