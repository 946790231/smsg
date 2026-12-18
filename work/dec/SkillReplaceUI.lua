function SkillReplaceUIPanelData()
	local spriteList={
		{offset={y=24,x=0,},comment='弹出层背景',name='big_dialog_bg',pic='common/big_dialog_bg.png',},
		{offset={y=283,x=0,},comment='标题',name='title_material',pic='skill/view_skill.png',},
		{offset={y=277,x=187,},comment='按钮关闭',name='button_close',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-192,x=-88,},name='button_right',comment='按钮遗忘',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='skill/forget.png',},
		{offset={y=-192,x=88,},name='button_left',comment='按钮升阶',btn={p='common/button154_pressed.png',d='common/button154_disable.png',n='common/button154_normal.png',},pic='skill/upgrade.png',},
		{offset={y=-36,x=0,},comment='名字',name='skill_name_bg',pic='skill/skill_name_bg.png',},
		{offset={y=227,x=-125,},comment='名称',name='tf_skill_text',pic='skill/tf_skill_text.png',},
		{offset={y=97,x=0,},comment='发光',name='faguang',pic='skill/faguang.png',},
		{offset={y=-121,x=0,},comment='背景1',name='frame_0',pic='skill/skill_desc_bg.png',},
		{offset={y=-75,x=-127,},comment='描述',name='skill_desc_img',pic='skill/skill_desc.png',},
	}
	local txtList={
		{txt='技能名称',name='skill_name',align=1,color={b=33,g=54,r=92,},offset={y=-36,x=0,},size=18,},
		{txt='技能描述',name='skill_desc',dimension={w=330,h=60,},align=0,color={b=33,g=54,r=92,},offset={y=-130,x=-163,},size=14,},
	}
	return spriteList,txtList
end