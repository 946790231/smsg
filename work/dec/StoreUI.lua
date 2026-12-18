function StoreUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=-1,},name='title_txt',comment='标题',pic='8.1.Recharge/recharge_txt_img_title.png',},
		{offset={y=238,x=-169,},name='back_btn',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
	}
	local txtList={
	}
	local scroll_info={item_h=93,direction=1,y=128,item_w=425,view_w=425,item_bg='listItem_bg',x=20,view_h=368,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end