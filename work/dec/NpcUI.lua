function NpcUIPanelData()
	local spriteList={
		{offset={y=30,x=-9,},comment='npc对话框背景',name='npc_bg',pic='common/dialog_small_bg.png',},
		{offset={y=157,x=-8,},comment='npctitle',name='npc_title',pic='npc/npc_title.png',},
		{offset={y=10,x=46,},comment='chatbox_bg',name='chat_box_bg',pic='npc/chat_box_bg.png',},
		{offset={y=30,x=-119,},comment='npc形象',name='npc_img',pic='npc/1.png',},
		{offset={y=-74,x=132,},comment='npc下一步',name='next_btn',pic='npc/next.png',},
		{offset={y=-61,x=132,},comment='npc下一步',name='next_cur',pic='npc/next_cur.png',},
		{offset={y=-60,x=55,},name='next_jump_bg',comment='下一步',pic='common/button124_red_normal.png',},
		{offset={y=-60,x=55,},name='next_jump',comment='下一步',pic='npc/gotofight_img.png',},
		{offset={y=152,x=176,},comment='关闭按钮',name='close_btn',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
	}
	local txtList={
		{txt='昵称',name='txt_name',color={b=23,g=38,r=64,},align=0,offset={y=92,x=-35,},size=16,},
		{txt='乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄乱世奸雄',name='txt_msg',dimension={w=180,h=120,},color={b=23,g=38,r=64,},align=0,offset={y=75,x=-35,},size=16,},
	}
	return spriteList,txtList
end