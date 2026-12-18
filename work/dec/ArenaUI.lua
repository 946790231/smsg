function ArenaUIPanelData()
	local spriteList={
		{pic='common/pop_setting_bg.png',name='mainpage_bg',offset={x=0,y=-22},comment='主背景'},
		{pic='10.UIHelp/help_txt_img.png',name='title_txt',offset={x=0,y=222},comment='标题'},
		{pic='10.UIHelp/sound_txt_img.png',name='sound_btn',offset={x=0,y=150},comment='声音'},
		{pic='10.UIHelp/tj_txt_img.png',name='tq_btn',offset={x=0,y=75},comment='图鉴'},
		{pic='10.UIHelp/notice_txt_img.png',name='notice_btn',offset={x=0,y=0},comment='公告'},
		{pic='10.UIHelp/bind_phone_num_txt.png',name='regist_btn',offset={x=0,y=-75},comment='注册'},
		{pic='1.user_info/exp_progress_bg.png',name='csfaq_btn',offset={x=0,y=-150},comment='客服',progress={ptype=1,percent=20,fg="1.user_info/exp_progress_fg.png"}},
	}
	local txtList={
        {txt='114411222',name='txt_level',color={b=156,g=223,r=246,},align=2,offset={y=52,x=-108,},dimension={w=40,h=180,ap={x=0,y=1}},size=20,atlas={fnt="fnt/num_yellow.fnt"}},

	}
	return spriteList,txtList
end