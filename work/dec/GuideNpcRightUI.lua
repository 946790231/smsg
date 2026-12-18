function GuideNpcRightUIPanelData()
	local spriteList={
		{offset={y=-92,x=2,},comment='npc对话框背景',name='npc_bg',btn={p='userguide/dialog_bg.png',d='',n='userguide/dialog_bg.png',},pic='userguide/dialog_bg.png',},
		{offset={y=-54,x=149,},comment='npc形象',name='npc_img',pic='npc/lvbu.png',},
		{offset={y=-146,x=-203,},name='next_btn',comment='npc下一步',pic='npc/next.png',},
		{offset={y=-131,x=-203,},name='next_cur',comment='npc下一步',pic='npc/next_cur.png',},
	}
	local txtList={
		{txt='昵称',name='txt_name',color={r=255,g=255,b=255,},align=0,offset={y=-46,x=-214,},size=16,},
		{txt='一群战斗力是五的渣渣，让你家主人洗干净屁股，等偶取得【神之合约】再回来找他算账。',name='txt_msg',dimension={w=185,h=90,},color={r=255,g=255,b=255,},align=0,offset={y=-65,x=-214,},size=16,},
	}
	return spriteList,txtList
end