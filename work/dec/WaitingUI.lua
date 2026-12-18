function WaitingUIPanelData()
	local spriteList={
        {offset={y=0,x=0,},name='bg',comment='背景',pic='common/tips_main_bg.png',},
	}
	local txtList={
		{txt='网络请求中，请稍后...',name='txt_msg',color={b=255,g=255,r=255,},align=1,offset={y=0,x=0,},size=18,align=1},
	}
	return spriteList,txtList
end