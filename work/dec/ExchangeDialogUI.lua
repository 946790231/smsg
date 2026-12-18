function ExchangeDialogUIPanelData()
	local spriteList={
		{offset={y=40,x=6,},comment='弹出层背景',name='pop_bg',pic='common/big_dialog_bg.png',},
		{offset={y=298,x=2,},comment='标题',name='title_material',pic='pk/title_txt_exchange.png',},
		{offset={y=125,x=107,},comment='描述文字背景',name='detail_bg',pic='common/dialog_exchange_msg.png',},
		{offset={y=-50,x=-1,},comment='积分条',name='exchange_score',pic='common/exchange_score.png',},
		{offset={y=20,x=105,},comment='所需积分',name='exchange_label_num',pic='common/exchange_label_num.png',},
		{offset={y=95,x=-72,},comment='商品大图图片',name='good_big_img',pic='common/head_img_normal.png',hide=1},
		{offset={y=-118,x=72,},name='button_add_good',comment='增加',btn={p='8.tavern/tools_num_add_pressed.png',d='8.tavern/tools_num_add_dis.png',n='8.tavern/tools_num_add_nor.png',},pic='',},
		{offset={y=-119,x=-149,},name='button_reduce_good',comment='减少',btn={p='8.tavern/tools_reduce_pressed.png',d='8.tavern/tools_reduce_dis.png',n='8.tavern/tools_reduce_nor.png',},pic='',},
		{offset={y=-10,x=104,},name='digital_bg_img',comment='数字背景',pic='8.tavern/special_goodnum.png',},
		{offset={y=275,x=185,},name='button_txt_close',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-190,x=0,},name='sure_txt',comment='确定',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='common/button_txt_sure.png',},
	}
	local txtList={
		{txt='传说中的武器，传闻是创造这个世界的一个SB的GM锁使用的武器',name='txt_detail',size=16,color={r=92,g=54,b=33,},offset={y=52,x=50,},align=0,dimension={w=120,h=230,},},
		{txt='1',name='good_num_txt',dimension={w=140,h=30,},color={b=240,g=251,r=255,},align=1,offset={y=-15,x=104,},size=20,},
		{txt='1',name='score_txt',color={b=240,g=251,r=255,},align=1,offset={y=-50,x=35,},size=20,},
	}
	return spriteList,txtList
end