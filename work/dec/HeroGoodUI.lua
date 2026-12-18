function HeroGoodUIPanelData()
	local spriteList={
		{offset={y=-185,x=-154,},name='good_bg',item=1,comment='商品背景',btn={p='8.tavern/good_item_bg_pressed.png',d='',n='8.tavern/good_item_bg.png',},pic='8.tavern/good_item_bg.png',},
		{offset={y=-239,x=-195,},name='gold_icon',item=1,comment='元宝',pic='common/icon_gold_small.png',},
		{offset={y=-149,x=-154,},name='good_icon',item=1,comment='商品图片',pic='events/icon_frame_img.png',},
		{offset={y=-149,x=-154,},name='good_icon_frame',item=1,comment='商品图片框',pic='10.UIHelp/handbook_icon_frame_0.png',},
		{offset={y=-126,x=-182,},name='good_buy',hide=1,item=1,comment='已购买',pic='8.tavern/buy.png',},
		{offset={y=-211,x=-155,},name='img',item=1,comment='类表项文字背景',pic='8.tavern/good_item_txt_bg.png',},
		{offset={y=-118,x=-106,},name='discounts_logo',hide=0,item=1,comment='打折的logo',pic='8.tavern/off.png',},
		{offset={y=-260,x=-188,},name='discounts_icon',hide=0,item=1,comment='打折的文字',pic='8.tavern/off_iocn.png',},
		{offset={y=-240,x=-137,},name='discounts_line',comment='打折的删除线',hide=0,item=1,zorder=2,pic='8.tavern/off_line.png',},
	}
	local txtList={
		{txt='5000',name='gold_num',align=1,atlas={fnt='fnt/num_14_img.fnt',},offset={y=-239,x=-143,},item=1,},
		{txt='9.5',name='discounts_numble',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=-105,x=-100,},item=1,zorder=2},
		{txt='100000',name='gold_dc',atlas={fnt='fnt/num_14_img.fnt',},align=1,offset={y=-103,x=-119,},item=1,hide=1,},
		{txt='装备背包扩充',comment='商品名称',align=1,name='good_name_txt',dimension={w=140,h=30,},offset={y=-217,x=-154,},color={b=240,g=251,r=255,},item=1,size=16,},
		{txt='没有商品出售',comment='没有商品时的说明',offset={y=-50,x=0,},align=1,name='show_none_txt',color={b=255,g=255,r=255,},size=18,},
		{txt='本次打折活动还有：',size=18,comment='打折倒计时',name='discounts_time',align=1,color={b=255,g=255,r=255,},offset={y=-305,x=-43,},hide=1,},
		{txt='5000',comment='打折后的金额',name='discounts_num',atlas={fnt='fnt/num_14_img.fnt',},align=1,offset={y=-260,x=-143,},item=1,hide=0,},
	}
	local scroll_info={item_h=206,direction=1,grid={line_count=3,},y=110,item_w=145,view_w=440,item_bg='good_bg',x=12,view_h=412,bar={x_offset=8,},}
	
	return spriteList,txtList,scroll_info
end