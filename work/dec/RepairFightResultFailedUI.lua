function RepairFightResultFailedUIPanelData()
	local spriteList={
        {offset={y=-10,x=4,},comment='弹出层背景',pic='common/big_dialog_409_647.png',name='pop_bg',},
        {offset={y=-53,x=135,},name='failaction',hide=1,comment='升级图标',zorder=1,pic='9.3.FightResult/draw.png',},
		{offset={y=281,x=3,},name='title_fight',comment='标题：战斗。。',pic='9.3.FightResult/title_fight_failed.png',},
		{offset={y=191,x=5,},name='pop_bg',comment='弹出层背景',pic='Repair/failed_tip.png',},
		{offset={y=279,x=185,},name='button_txt_sure',comment='按钮关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='common/button_close_normal.png',},
		
	}
	local txtList={
	}
	return spriteList,txtList
end

