function PayAwardUIPanelData()
	local spriteList={
		{offset={y=-6,x=95,},comment='bottom_bg',name='pay_des',pic='events/pay_des.png',},
		{offset={y=-30,x=-127,},comment='bottom_bg',name='icon_daqiao',pic='events/icon_daqiao.png',},
		{offset={y=-233,x=-3,},comment='奖励物品',name='first_goods',pic='events/first_goods.png',},
		{offset={y=-121,x=114,},name='go_get',comment='充值',btn={p='common/button154_pressed.png',d='common/button154_normal.png',n='common/button154_normal.png',},pic='events/btn_pay_txt.png',},
		{offset={y=-121,x=114,},name='get_award',comment='充值',btn={p='common/button154_pressed.png',d='common/button154_normal.png',n='common/button154_normal.png',},pic='events/receive_text.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end