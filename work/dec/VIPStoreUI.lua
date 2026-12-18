function VIPStoreUIPanelData()
	local spriteList={
		{offset={y=-185,x=-154,},name='good_bg',item=1,comment='商品背景',btn={p='8.tavern/good_item_bg.png',d='',n='8.tavern/good_item_bg.png',},pic='8.tavern/good_item_bg.png',},
		{offset={y=-239,x=-195,},name='gold_icon',item=1,comment='元宝',pic='common/icon_gold_small.png',},
		{offset={y=-149,x=-154,},name='good_icon',item=1,comment='商品图片',pic='events/icon_frame_img.png',},
		{offset={y=-149,x=-154,},name='good_icon_frame',item=1,comment='商品图片框',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-109,x=-199,},name='VIP_icon',item=1,comment='Vip等级',pic='toprank/v1.png',},
		{offset={y=-126,x=-182,},name='good_buy',pic='8.tavern/buy.png',comment='已购买',item=1,},
		{offset={y=-211,x=-155,},name='img',item=1,comment='类表项文字背景',pic='8.tavern/good_item_txt_bg.png',},
		{offset={y=-118,x=-106,},name='discounts_logo',pic='8.tavern/off.png',comment='打折的logo',item=1,hide=0,},
		{offset={y=-260,x=-188,},name='discounts_icon',pic='8.tavern/off_iocn.png',comment='打折的文字',item=1,hide=0,},
		{offset={y=-240,x=-137,},name='discounts_line',pic='8.tavern/off_line.png',comment='打折的删除线',item=1,zorder=2,hide=0,},
	}
	local txtList={
		{txt='5000',name='gold_num',align=1,item=1,offset={y=-239,x=-143,},atlas={fnt='fnt/num_14_img.fnt',},},
		{txt='9.5',name='discounts_numble',offset={y=-105,x=-100,},align=1,item=1,zorder=2,atlas={fnt='fnt/num16_img.fnt',},},
		{txt='100000',name='gold_dc',atlas={fnt='fnt/num_14_img.fnt',},align=1,item=1,offset={y=-103,x=-119,},hide=1,},
		{txt='装备背包扩充',comment='商品名称',align=1,name='good_name_txt',size=16,item=1,color={r=255,g=251,b=240,},offset={y=-217,x=-154,},dimension={w=140,h=30,},},
		{txt='没有商品出售',comment='没有商品时的说明',offset={y=-50,x=0,},align=1,color={r=255,g=255,b=255,},name='show_none_txt',size=18,},
		{txt='本次打折活动还有：',hide=1,comment='打折倒计时',offset={y=-305,x=-43,},align=1,color={r=255,g=255,b=255,},name='discounts_time',size=18,},
		{txt='5000',name='discounts_num',comment='打折后的金额',item=1,align=1,offset={y=-260,x=-143,},atlas={fnt='fnt/num_14_img.fnt',},hide=0,},
	}
	local scroll_info={item_h=206,direction=1,grid={line_count=3,},y=110,item_w=145,view_w=440,item_bg='good_bg',x=12,view_h=412,bar={x_offset=8,},}
	
	return spriteList,txtList,scroll_info
end