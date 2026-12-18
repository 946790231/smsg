function RepairPayUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},name='pop_bg',comment='对话框背景',pic='common/small_dialog_bg.png',},
		{offset={y=124,x=0,},comment='标题',name='title',pic='dialog/dialog_pay.png',},
		{offset={y=-101,x=0,},comment='支付按钮2',name='pay_2',btn={p='common/button194_pressed.png',d='',n='common/button194_normal.png',},pic='Repair/button_txt.png',},
		{offset={y=-40,x=0,},comment='支付按钮1',name='pay_1',btn={p='common/button194_pressed.png',d='',n='common/button194_normal.png',},pic='Repair/button_txt.png',},
		{offset={y=118,x=185,},comment='关闭按钮',name='dialog_top_close_btn',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
	}
	local txtList={
		{txt='每一次修炼只能开启一次修炼保护，请选择开启时长',name='dialog_msg_txt',size=24,align=1,offset={y=0,x=0,},color={b=6,g=23,r=51,},dimension={w=350,h=120,},},
		{txt='0',name='txt_goldNum1',align=0,offset={y=-41,x=-55,},atlas={fnt='fnt/num_18_double.fnt',},},
		{txt='0',name='txt_min1',align=2,offset={y=-41,x=42,},atlas={fnt='fnt/num_18_double.fnt',},},
		{txt='0',name='txt_goldNum2',align=0,offset={y=-102,x=-55,},atlas={fnt='fnt/num_18_double.fnt',},},
		{txt='0',name='txt_min2',align=2,offset={y=-102,x=42,},atlas={fnt='fnt/num_18_double.fnt',},},
	}
	return spriteList,txtList
end