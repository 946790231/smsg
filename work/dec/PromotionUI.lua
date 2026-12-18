function PromotionUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},name='bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=181,x=0,},name='title',comment='标题',pic='common/promotion.png',},
		{offset={y=-150,x=-104,},name='close',comment='关闭',btn={p='common/button124_red_pressed.png',d='',n='common/button124_red_normal.png',},pic='common/button_txt_sure.png',},
		{offset={y=-150,x=89,},name='recharge_now',comment='马上充值',btn={p='common/button124_red_pressed.png',d='',n='common/button124_red_normal.png',},pic='8.1.Recharge/recharge_button_txt_img_title.png',},
		{offset={y=-110,x=0,},name='line',comment='分隔线',pic='common/division.png',},
	}
	local txtList={
		{txt='占个坑',name='pro_pic',hide=1,align=1,color={r=51,g=23,b=6,},offset={y=24,x=0,},size=18,},
	}
	return spriteList,txtList
end