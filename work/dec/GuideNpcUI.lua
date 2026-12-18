function GuideNpcUIPanelData()
	local spriteList={
		{offset={y=-92,x=0,},comment='npc对话框背景',name='npc_bg',btn={p='userguide/dialog_bg.png',d='',n='userguide/dialog_bg.png',},pic='',},
		{offset={y=-72,x=-120,},name='npc_img',comment='npc形象',pic='userguide/small_wm_bg.png',},
		{offset={y=-146,x=203,},comment='npc下一步',name='next_btn',pic='npc/next.png',},
		{offset={y=-131,x=203,},comment='npc下一步',name='next_cur',pic='npc/next_cur.png',},
	}
	local txtList={
		{txt='昵称',name='txt_name',color={b=255,g=255,r=255,},align=0,offset={y=-36,x=-8,},size=16,},
		{txt='Hello',name='txt_msg',size=16,color={b=255,g=255,r=255,},offset={y=-60,x=-8,},align=0,dimension={w=290,h=60,},},
	}
	return spriteList,txtList
end