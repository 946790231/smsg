function TheCountryWarSignUpUIPanelData()
	local spriteList={
		{offset={y=-25,x=0,},name='bg',comment='弹出层背景',pic='war/signup_bg.png',},
		{offset={y=84,x=-1,},name='button_weiguo',comment='魏国按钮',btn={p='war/selectcountry_pre.png',d='war/selectcountry_dis.png',n='war/selectcountry_nor.png',},pic='war/weiguo.png',},
		{offset={y=-12,x=-1,},name='button_shuguo',comment='蜀国按钮',btn={p='war/selectcountry_pre.png',d='war/selectcountry_dis.png',n='war/selectcountry_nor.png',},pic='war/shuguo.png',},
		{offset={y=-108,x=-1,},name='button_wuguo',comment='吴国按钮',btn={p='war/selectcountry_pre.png',d='war/selectcountry_dis.png',n='war/selectcountry_nor.png',},pic='war/wuguo.png',},
		{offset={y=-204,x=-1,},name='button_qunxiong',comment='群雄按钮',btn={p='war/selectcountry_pre.png',d='war/selectcountry_dis.png',n='war/selectcountry_nor.png',},pic='war/qunxiong.png',},
	}
	local txtList={
		{txt='00:00:00',name='time_end_txt',align=1,atlas={fnt='fnt/num_24.fnt',},offset={y=154,x=100,},},
	}
	return spriteList,txtList
end