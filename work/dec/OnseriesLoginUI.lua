function OnseriesLoginUIPanelData()
	local spriteList={
		{offset={y=256,x=6,},comment='title文字',name='title',pic='events/7days_txt_title.png',},
		{offset={y=198,x=10,},comment='内容介绍',name='content',pic='events/txt.png',},
		{offset={y=-217,x=-4,},name='getAward_btn',comment='领取按钮',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='events/login_receive_txt_btn.png',},
		{offset={y=-217,x=-4,},name='isok_btn',comment='确定按钮',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='common/sure_txt2.png',},
	}
	local txtList={
	
	}
	return spriteList,txtList
end