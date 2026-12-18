function SelectionOfMaterialsUIPanelData()
	local spriteList={
		{offset={y=-5,x=0,},comment='对话框背景',name='pop_bg',pic='common/mid_dialog_bg.png',},
		{offset={y=160,x=0,},name='title',comment='标题',pic='SmeltingFurnace/selectOfMaterial_txt.png',},
		{offset={y=153,x=182,},comment='关闭按钮',name='dialog_top_close_btn',btn={p='common/button_close_pressed.png',d='',n='common/button_close_normal.png',},pic='',},
		{offset={y=-116,x=0,},name='listItem_bg',item=1,comment='背景',pic='SmeltingFurnace/item_bg.png',},
		{offset={y=-117,x=-119,},name='head_img1',scale={y=0.9,x=0.9,},item=1,comment='头像1',pic='common/head_img_normal.png',},
		{offset={y=-117,x=-119,},comment='头像背景',scale={y=0.9,x=0.9,},item=1,name='iconbox1',pic='10.UIHelp/handbook_icon_frame_0.png',},
	}
	local txtList={
		{offset={y=-94,x=-58,},comment='装备的名称',item=1,txt='装备的名称',align=0,color={b=255,g=255,r=255,},name='name_text',size=16,},
		{txt='X50',name='txt_num',align=2,item=1,offset={y=-96,x=145,},atlas={fnt='fnt/num_16_white_new.fnt',},},
		{offset={y=-135,x=-65,},comment='装备的描述',align=0,item=1,size=16,txt='',color={b=255,g=255,r=255,},name='desc_text',dimension={w=230,h=52,},},
	}
	local scroll_info={item_h=100,direction=1,y=235,item_w=331,view_w=480,x=75,view_h=290,bar={x_offset=0,},}
	
	return spriteList,txtList,scroll_info
end