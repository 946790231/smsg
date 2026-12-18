function EmailDialogUIPanelData()
	local spriteList={
		{offset={y=26,x=0,},name='pop_bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=284,x=0,},name='title_system_email',comment='标题1',pic='email/title_system_email.png',},
		{offset={y=284,x=0,},comment='标题2',hide=1,name='title_person_email',pic='email/title_person_email.png',},
		{offset={y=-198,x=0,},name='receive_txt',comment='领取',btn={p='common/button174_pressed.png',d='common/button174_disable.png',n='common/button174_normal.png',},pic='email/receive_txt.png',},
		{offset={y=278,x=185,},name='close_txt',comment='关闭',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=22,x=0,},name='dilalog_content_bg',comment='内容背景',pic='email/dilalog_content_bg.png',},
		{offset={y=-96,x=0,},name='dialog_attachment_bg',comment='附件背景',pic='email/dialog_attachment_bg.png',},
		{offset={y=226,x=-137,},name='dialog_theme_txt',comment='主题',pic='email/dialog_theme_txt.png',},
		{offset={y=225,x=24,},name='dialog_theme_bg',comment='主题背景条',pic='email/dialog_theme_bg.png',},
		{offset={y=-52,x=-138,},name='dialog_attachment_txt',comment='附件',pic='email/dialog_attachment_txt.png',},
		{offset={y=-99,x=-127,},comment='附件1',scale={y=0.8,x=0.8,},name='attachment1',zorder=1,pic='common/head_color_01.png',},
		{offset={y=-99,x=-42,},comment='附件2',scale={y=0.8,x=0.8,},name='attachment2',zorder=1,pic='common/head_color_01.png',},
		{offset={y=-99,x=43,},comment='附件3',scale={y=0.8,x=0.8,},name='attachment3',zorder=1,pic='common/head_color_01.png',},
		{offset={y=-99,x=128,},comment='附件4',scale={y=0.8,x=0.8,},name='attachment4',zorder=1,pic='common/head_color_01.png',},
	}
	local txtList={
		{txt='.....',name='txt_info',dimension={w=332,h=230,},color={b=33,g=54,r=92,},offset={y=81,x=0,},align=1,size=16,hide=1},
		{txt='...',name='txt_theme',color={b=255,g=255,r=255,},offset={y=225,x=24,},align=1,size=14,},
	}
	return spriteList,txtList
end