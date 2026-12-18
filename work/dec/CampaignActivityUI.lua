function CampaignActivityUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},comment='主背景',name='mainpage_bg',pic='common/pop_setting_bg.png',},
		{offset={y=238,x=-168,},name='campaign_btn',comment='副本按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='9.UICampaign/button_back.png',},
		{offset={y=230,x=0,},comment='标题',name='title_txt',pic='9.UICampaign/title_activity_txt.png',},
		{offset={y=-208,x=0,},name='list_pic',item=1,comment='活动3',pic='res/activity/30001_normal.png',},
	}
	local txtList={
		{txt='活动10天24小时后关闭',name='list_state_txt',item=1,atlas={fnt='fnt/num_14_at.fnt',},align=2,offset={y=-263,x=208,},zorder=2,size=13,},
	}
	local scroll_info={item_h=165,direction=1,view_w=470,x=0,y=110,item_w=460,view_h=490,bar={x_offset=100,hide=1,},}
	
	return spriteList,txtList,scroll_info
end