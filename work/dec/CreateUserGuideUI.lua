function CreateUserGuideUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},name='pop_bg',comment='pop_bg',pic='common/main_bg.png',},
		{offset={y=108,x=-57,},name='guide_img',comment='dialog_bg',zorder=1,pic='npc/guide_npc.png',},
		{offset={y=-95,x=-1,},comment='dialog_bg',name='dialog_bg',zorder=3,pic='userguide/dialog_bg.png',},
	}
	local txtList={
		{txt='小秘书:',name='guide_name',offset={y=-57,x=-200,},color={r=213,g=168,b=48,},align=0,zorder=4,size=20,},
		{txt='说明',dimension={w=400,h=100,},name='toast_msg',offset={y=-134,x=-200,},color={r=213,g=168,b=48,},align=0,zorder=4,size=20,},
	}
	return spriteList,txtList
end