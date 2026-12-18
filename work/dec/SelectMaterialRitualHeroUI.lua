function SelectMaterialRitualHeroUIPanelData()
	local spriteList={
		{offset={y=-20,x=0,},name='mainpage_bg',comment='主背景',pic='common/pop_setting_bg.png'},
		{offset={y=238,x=-168,},name='back_btn',comment='返回按钮',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='common/back_txt.png',},
        {offset={y=230,x=0,},comment='标题',name='title_txt',pic='ritual/txt_title_selecthero.png',},
		--{offset={y=238,x=168,},name='maksure_btn',comment='确定',btn={p='common/left_btn_pressed.png',d='',n='common/left_btn.png',},pic='heroExtends/btn_txt_tr.png',},
		{offset={y=-236,x=-9,},name='listItem_bg',item=1,comment='条目背景',pic='common/list_item_normal.png',},
		{offset={y=-209,x=36,},name='list_item_label',comment='列表背景',item=1,pic='common/list_item_label.png',},
		{offset={y=-235,x=-170,},name='head_bg',item=1,comment='头像背景',pic='common/iconbox.png',},
		{offset={y=-235,x=-170,},name='head_icon',hide=1,item=1,comment='头像',pic='common/head_img_normal.png',},
		{offset={y=-208,x=93,},name='star_1',item=1,comment='星1',pic='common/gray_star.png',},
		{offset={y=-208,x=113,},name='star_2',item=1,comment='星2',pic='common/gray_star.png',},
		{offset={y=-208,x=133,},name='star_3',item=1,comment='星3',pic='common/gray_star.png',},
		{offset={y=-208,x=153,},name='star_4',item=1,comment='星4',pic='common/gray_star.png',},
		{offset={y=-208,x=173,},name='star_5',item=1,comment='星5',pic='common/gray_star.png',},
		--{offset={y=-260,x=171,},name='unselect_btn',item=1,comment='选择框',pic='common/select_normal.png',},
		--{offset={y=-260,x=171,},name='select_btn',item=1,comment='选择框',pic='common/select_pressed.png',},
		{offset={y=-310,x=0,},name='tip_bg',comment='条目背景',pic='common/bottom_tips_bg.png',},
	}
	local txtList={
		{txt='武将名字名',name='item_name',color={b=255,g=255,r=255,},align=0,offset={y=-208,x=-108,},item=1,size=20,},
		{txt='Lv.999',name='level_info_value',align=1,offset={y=-208,x=38,},item=1,atlas={fnt='fnt/num_18_LV.fnt',},},
		{txt='血:',item=1,color={b=255,g=255,r=255,},align=0,name='blood_txt',offset={y=-234,x=-105,},size=16,},
		{txt='999999',item=1,color={b=255,g=255,r=255,},align=0,name='blood_value',offset={y=-234,x=-82,},size=16,},
		{txt='攻:',item=1,color={b=255,g=255,r=255,},align=0,name='atk_txt',offset={y=-234,x=-15,},size=16,},
		{txt='999999',item=1,color={b=255,g=255,r=255,},align=0,name='atk_value',offset={y=-234,x=8,},size=16,},
		{txt='防:',item=1,color={b=255,g=255,r=255,},align=0,name='def_txt',offset={y=-234,x=73,},size=16,},
		{txt='999999',item=1,color={b=255,g=255,r=255,},align=0,name='def_value',offset={y=-234,x=96,},size=16,},
        -- {txt='获得xxxxxxxx经验          升级到xxx等级',name='show_info',align=1,color={r=235,g=187,b=46,},offset={y=-310,x=0,},zorder=2,size=15,},
		-- {txt='可获取经验值:',item=1,align=0,color={b=255,g=255,r=255,},offset={y=-260,x=-105,},name='do_fight',size=15,},
		-- {txt='999999',item=1,align=0,color={b=255,g=255,r=255,},offset={y=-260,x=-2,},name='exp_txt',size=15,},
        {txt='没有可以传承的武将',name='show_none_txt',align=1,color={b=255,g=255,r=255,},offset={y=-50,x=0,},size=18,hide=1,},
	}
	local scroll_info={item_h=106,direction=1,y=115,item_w=425,view_w=425,item_bg='listItem_bg',view_h=485,x=20,bar={x_offset=12,},}
	
	return spriteList,txtList,scroll_info
end