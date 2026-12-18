function EmailSystemUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png',},
		{offset={y=230,x=0,},name='title_txt',comment='标题',pic='email/title_email.png',},
		{offset={y=169,x=1,},name='page_bottom_bg',comment='导航背景',pic='common/page_bottom_bg.png',},
		{offset={y=171,x=-90,},name='email_person',comment='私人邮件',btn={p='email/person_email_normal.png',d='email/person_email_normal.png',n='email/person_email_normal.png',},pic='',},
		{offset={y=171,x=90,},name='email_system',comment='系统邮件',btn={p='email/system_email_pressed.png',d='email/system_email_pressed.png',n='email/system_email_pressed.png',},pic='',},
		{offset={y=-236,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-203,x=-11,},name='theme_bg',item=1,comment='头像背景',pic='email/theme_bg.png',},
		{offset={y=-248,x=-178,},name='head_bg',scale={y=0.74,x=0.74,},item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-248,x=-178,},item=1,comment='头像框',scale={y=0.75,x=0.75,},name='head_box',zorder=1,pic='common/head_color_01.png',},
		{offset={y=-260,x=148,},name='delete_txt_bg',item=1,comment='删除按钮背景',pic='common/button94_normal.png',},
		{offset={y=-260,x=149,},name='delete_txt',item=1,comment='删除',pic='email/delete_txt.png',},
		{offset={y=-221,x=-181,},name='read_txt',pic='email/read_txt.png',item=1,comment='已读',zorder=1,hide=1,},
		{offset={y=-50,x=0,},name='show_none_txt',hide=1,comment='提示',pic='email/tip_system_msg.png',},
		{offset={y=-310,x=0,},comment='底部消息框',pic='common/bottom_tips_bg.png',name='bottom_info',hide=1,},
		{offset={y=237,x=168,},name='email_delateAll',comment='删除所有邮件',btn={p='common/button124_pressed.png',d='common/button124_disable.png',n='common/button124_normal.png',},pic='email/oneKeyDelate.png',},
	}
	local txtList={
		{txt='这是邮件主题...',size=16,name='item_theme',color={r=255,g=255,b=255,},align=0,item=1,offset={y=-205,x=-205,},dimension={w=240,h=21,},},
		{txt='邮件预览内容邮件预览内容邮件预览内容邮件预览内容邮件预览内容邮件预览内容预览内容',size=16,name='item_info',color={r=255,g=255,b=255,},align=0,item=1,offset={y=-239,x=-135,},dimension={w=230,h=35,},},
		{txt='发送时间:下午2:30',item=1,name='item_send_time',color={b=255,g=255,r=255,},align=2,offset={y=-203,x=185,},size=16,},
		{txt='3天后自动删除',item=1,name='item_delete_time',color={b=51,g=204,r=255,},align=0,offset={y=-270,x=-136,},size=14,},
		{txt='邮件数',name='num_label',hide=1,color={b=51,g=204,r=255,},offset={y=-311,x=-61,},align=0,size=15,},
		{txt='0000/0000',name='email_value',hide=1,color={b=51,g=204,r=255,},offset={y=-311,x=-10,},align=0,size=15,},
	}
	local scroll_info={item_h=106,direction=1,y=115,x=20,view_w=425,item_bg='listItem_bg',item_w=425,view_h=425,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end