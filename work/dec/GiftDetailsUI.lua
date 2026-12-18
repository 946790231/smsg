function GiftDetailsUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},comment='背景',name='gift_details_bg',pic='common/small_dialog_bg.png',},
		{offset={y=127,x=0,},comment='标题',name='title_material',pic='10.UIHelp/gift_details_title.png',},
		{offset={y=77,x=-70,},comment='详细',name='gift_details_award',pic='10.UIHelp/gift_details_award.png',},
		{offset={y=123,x=182,},name='gift_details_sure',comment='按钮确定',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-94,x=0,},name='gift_details_clickOk',comment='确定按钮',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='common/sure_txt2.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end