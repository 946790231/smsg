function InvitePartnersUIPanelData()
	local spriteList={
		{offset={y=16,x=-2,},comment='礼包内容背景',name='addstrength_text_bg',pic='invite/bg.png',},
		{offset={y=54,x=4,},comment='礼包内容描述',name='invite_desc',pic='invite/inviteDesc.png',},
		{offset={y=6,x=-158,},comment='我的邀请ID',name='mineInvite_ID',pic='invite/mineInviteID.png',},
		{offset={y=5,x=64,},comment='我的邀请ID背景',name='mineInvite_bg',pic='invite/input.png',},
		{offset={y=-37,x=-159,},comment='发送邀请',hide=1,name='sendInvite',pic='invite/sendInvite.png',},
		{offset={y=-38,x=124,},name='xlweibo_btn',hide=1,comment='新浪微博按钮',btn={p='invite/xlweibo_press.png',d='invite/xlweibo.png',n='invite/xlweibo.png',},pic='',},
		--{offset={y=-38,x=-8,},name='facebook_btn',comment='腾讯微博按钮',btn={p='invite/txweibo_press.png',d='invite/txweibo.png',n='invite/txweibo.png',},pic='',},
		--{offset={y=-38,x=160,},name='weixin_btn',comment='微信',btn={p='invite/weixin.png',d='invite/weixin.png',n='invite/weixin.png',},pic='',},
		{offset={y=-256,x=-5,},name='listItem_bg',item=1,comment='任务背景',pic='invite/list_item_normal.png',},
		{offset={y=-256,x=148,},name='task_statu_bg',comment='任务完成度',item=1,pic='common/button94_normal.png',},
		{offset={y=-256,x=149,},name='task_statu',comment='任务完成度',item=1,pic='5.UITask/get_task_txt_img.png',},
		{offset={y=-246,x=-174,},name='listData_bg',comment='列表图片',item=1,pic='invite/iconbox.png',},
		{offset={y=-244,x=-173,},name='task_icon',item=1,comment='头像',pic='invite/head_img_normal.png',},
	}
	local txtList={
		{txt='',name='events_inviteID',align=1,offset={y=4,x=46,},atlas={fnt='fnt/num16_img.fnt',},},
		{txt='1/3',name='task_value',align=1,item=1,offset={y=-287,x=-90,},atlas={fnt='fnt/num_18_double.fnt',},},
		{txt='名称名称名称',name='list_name',item=1,align=1,color={r=255,g=255,b=255,},offset={y=-295,x=-175,},size=12,},
		{txt='邀请玩家有一名达到40等级',size=20,name='dis_value',item=1,color={r=255,g=255,b=255,},offset={y=-265,x=-120,},align=0,dimension={w=191,h=100,},},
	}
	local scroll_info={item_h=115,direction=1,y=90,item_w=460,view_w=460,item_bg='listItem_bg',x=10,view_h=240,bar={x_offset=0,},}
	
	return spriteList,txtList,scroll_info
end