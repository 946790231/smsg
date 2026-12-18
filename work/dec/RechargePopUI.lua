function RechargePopUIPanelData()
	local spriteList={
		{offset={y=35,x=2,},comment='对话框背景',name='pop_bg',pic='common/dialog_small_bg.png',},
		{offset={y=161,x=-2,},comment='标题：充值提醒',name='title_recharge',pic='dialog/dialog_RechargeTip_Label.png',},
		{offset={y=156,x=183,},name='button_txt_close',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-48,x=1,},name='button_txt_recharge',comment='按钮马上充值',btn={p='common/button174_pressed.png',d='',n='common/button174_normal.png',},pic='dialog/dialog_ok.png',},
	}
	local txtList={
		{txt='您的金币余额不足，请充值后再尝试购买！',name='txt_msg',dimension={w=340,h=230,},color={b=33,g=54,r=92,},align=1,offset={y=-35,x=5,},size=24,},
	}
	return spriteList,txtList
end