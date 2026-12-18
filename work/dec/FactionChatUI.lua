function FactionChatUIPanelData()
	local spriteList={
		{offset={y=-78,x=-1,},comment='背景1',name='bg1',pic='faction/kuang_448_429.png',},
		{offset={y=-53,x=-1,},comment='背景2',name='bg2',pic='faction/kuang_418_351.png',},
		{offset={y=-257,x=-46,},name='input_txt',input={place_holder='请输入聊天文字',pic='faction/kuang_324_45.png',max_length=50,},comment='输入框',pic='faction/kuang_324_45.png',},
		{offset={y=-259,x=168,},name='button_send',comment='发送',btn={p='common/button94_purple_pre.png',d='',n='common/button94_purple_nor.png',},pic='faction/send_txt.png',},
	}
	local txtList={
	}
	return spriteList,txtList
end