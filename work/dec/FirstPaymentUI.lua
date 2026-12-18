function FirstPaymentUIPanelData()
	local spriteList={
		{offset={y=52,x=2,},comment='背景',name='dialog_small_bg',pic='common/dialog_small_bg.png',},
		{offset={y=72,x=1,},name='double_desc',comment='描述',pic='8.1.Recharge/double_desc.png',},
		{offset={y=179,x=2,},name='double_tips',comment='提示',pic='8.1.Recharge/double_tips.png',},
		{offset={y=176,x=187,},name='btn_back',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-35,x=-85,},name='btn_buy_com',comment='普通',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='',},
		{offset={y=-35,x=90,},name='btn_buy_most',comment='最多',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='',},
	}
	local txtList={
		{txt=T.get('充50元'),name='com_txt',align=1,offset={y=-35,x=-85,},atlas={fnt='fnt/num_18_double.fnt',},},
		{txt=T.get('充50元'),name='most_txt',align=1,offset={y=-35,x=90,},atlas={fnt='fnt/num_18_double.fnt',},},
		{txt=T.get('充5100,您将获得21700元宝'),name='double_txt',align=1,offset={y=28,x=1,},atlas={fnt='fnt/num_18_double.fnt',},},
	}
	return spriteList,txtList
end
