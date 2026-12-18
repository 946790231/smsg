function VipDetailUIPanelData()
	local spriteList={
		{offset={y=-203,x=-1,},name='task_panel1',comment='背景',pic='common/dialog_bottom_bg.png',},
		{offset={y=-63,x=-5,},name='vip_head_bg',comment='标题背景',pic='8.tavern/vip_head_bg.png',},
		{offset={y=-61,x=43,},name='vip_head',comment='标题',pic='8.tavern/vip_head.png',},
		{offset={y=-63,x=-71,},name='vip_head_vip',comment='vip',pic='8.tavern/VIP.png',},
		{offset={y=-188,x=-148,},name='vip_pic',comment='vip图片',pic='8.tavern/v1.png',},
	}
	local txtList={
		{txt='1',name='vip_text',align=0,offset={y=-63,x=-44,},atlas={fnt='fnt/num_24.fnt',},},
		{txt='标题背景标题背景标题背景标题背景标题背景标题背景标题背景标题背景标题背景标题背景标题背景标题背景',size=16,name='vip_des',align=0,color={r=65,g=38,b=23,},offset={y=-248,x=-52,},dimension={w=250,h=300,},},
	}
	return spriteList,txtList
end