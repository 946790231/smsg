function ArtifactForgingUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='背景',name='task_panel1',pic='common/pop_setting_bg.png',},
		{offset={y=-45,x=0,},name='cxt_bg',comment='背景',pic='6.3equiment/cxt_bg.png',},
		{offset={y=-142,x=0,},name='duanzao_bg',comment='锻造背景',pic='SmeltingFurnace/ArtifactForgingUI/duanzao_bg.png',},
		{offset={y=59,x=0,},name='title_bg_left',comment='框背景左',pic='common/card_bg.png',},
		{offset={y=238,x=-168,},name='button_back',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
		{offset={y=231,x=0,},comment='强化装备',name='title_txt',pic='SmeltingFurnace/ArtifactForgingUI/artifact_title.png',},
		{offset={y=-249,x=0,},name='duanzao_btn',comment='锻造',btn={p='common/button124_pressed.png',d='common/button124_disable.png',n='common/button124_normal.png',},pic='SmeltingFurnace/ArtifactForgingUI/duanzao_btn_txt.png',},
		{offset={y=-97,x=-71,},name='need_term',comment='需要条件',pic='SmeltingFurnace/ArtifactForgingUI/need_term.png',},
	}
	local txtList={
		{offset={y=-128,x=-109,},comment='需要条件1',txt=' ',align=0,name='need_term_txt1',color={r=255,g=255,b=255,},size=16,},
		{offset={y=-157,x=-109,},comment='需要条件2',txt=' ',align=0,name='need_term_txt2',color={r=255,g=255,b=255,},size=16,},
		{offset={y=-186,x=-109,},comment='需要条件3',txt=' ',align=0,name='need_term_txt3',color={r=255,g=255,b=255,},size=16,},
	}
	return spriteList,txtList
end