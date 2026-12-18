function GoodDetailUIPanelData()
	local spriteList={
		{offset={y=24,x=0,},comment='弹出层背景',name='pop_bg',pic='common/big_dialog_bg.png',},
		{offset={y=281,x=-2,},name='title_material',comment='标题：物品信息',pic='8.tavern/good_detail_text.png',},
		{offset={y=20,x=105,},name='buy_label_num',comment='购买数量文字',pic='common/buy_label_num.png',},
		{offset={y=125,x=109,},name='detail_bg',comment='描述文字背景',pic='common/dialog_exchange_msg.png',},
		{offset={y=-50,x=-1,},name='buy_score',comment='金币条',pic='common/buy_score.png',},
		{offset={y=95,x=-72,},name='img_bg',comment='图片背景',pic='card/big/0.png',},
		{offset={y=91,x=-79,},name='good_big_img',comment='商品大图图片',pic='common/head_img_normal.png',},
		{offset={y=-118,x=148,},name='button_add_good',comment='增加',btn={p='8.tavern/tools_num_add_pressed.png',d='8.tavern/tools_num_add_diss.png',n='8.tavern/tools_num_add_nor.png',},pic='',},
		{offset={y=-118,x=-148,},name='button_reduce_good',comment='减少',btn={p='8.tavern/tools_reduce_pressed.png',d='8.tavern/tools_reduce_diss.png',n='8.tavern/tools_reduce_nor.png',},pic='',},
		{offset={y=-12,x=104,},comment='数字背景',scale={y=1,x=1.35,},name='digital_bg_img',pic='8.tavern/special_goodnum.png',},
		{offset={y=275,x=185,},name='button_txt_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-190,x=1,},name='button_txt_buy',comment='购买',btn={p='common/button174_pressed.png',d='common/button174_disable.png',n='common/button174_normal.png',},pic='8.tavern/buy_gold_ingot.png',},
		{offset={y=-50,x=-77,},comment='元宝图片',name='gold_pic',pic='common/icon_gold.png',},
	}
	local txtList={
		{txt='传说中的武器，传闻是创造这个世界的一个SB的GM锁使用的武器',name='txt_detail',size=16,color={r=92,g=54,b=33,},offset={y=86,x=53,},align=0,dimension={w=120,h=230,},},
		{txt='1',name='good_num_txt',size=20,color={r=255,g=251,b=240,},offset={y=-16,x=103,},align=1,dimension={w=140,h=30,},},
		{txt='5000',name='gold_num_txt',size=20,color={r=255,g=251,b=240,},offset={y=-54,x=34,},align=1,dimension={w=140,h=30,},},
	}
	local scroll_info={item_h=23,direction=1,view_w=396,y=220,x=56,view_h=160,item_w=380,}
	
	return spriteList,txtList,scroll_info
end