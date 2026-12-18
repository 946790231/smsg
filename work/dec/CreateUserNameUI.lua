function CreateUserNameUIPanelData()
	local spriteList={
		{offset={y=0,x=0,},comment='create_bg',name='create_bg',pic='common/main_bg.png',},
		{offset={y=15,x=0,},name='title_bg',comment='pop_title',pic='login/title_name_bg.png',},
		{offset={y=118,x=-3,},name='title_name_1',comment='pop_name',pic='login/title_name_1.png',},
		{offset={y=53,x=-3,},name='pop_bg',input={place_holder='随机名字',pic='login/login_input.png',},comment='输入框',pic='login/login_input.png',},
		-- {offset={y=-4,x=-3,},name='activation_code',input={place_holder='输入邀请码',pic='login/login_inviteID.png',},comment='激活码',pic='login/login_input.png',},
		{offset={y=52,x=89,},name='button_rand',comment='随机',btn={p='login/create_randbtn_pressed.png',d='',n='login/create_randbtn.png',},pic='login/create_randbtn.png',},
		{offset={y=-68,x=0,},name='button_next',comment='下一步',btn={p='common/button154_pressed.png',d='',n='common/button154_normal.png',},pic='login/next_step_img.png',},
	}
	local txtList={
		-- {offset={y=-4,x=118,},comment='激活码提示',txt='选填',align=0,name='select',color={r=255,g=255,b=255,},size=24,},
	}
	return spriteList,txtList
end