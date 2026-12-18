function ContestTrainUIPanelData()
	local spriteList={
		{offset={y=-57,x=0,},name='page_bg',comment='背景',pic='contest/trainbg.png',},
		{offset={y=188,x=-82,},name='page_bg',comment='轮数',pic='contest/lunshu.png',},
		{offset={y=188,x=-196,},name='page_bg',comment='届数',pic='contest/jieshu.png',},
	}
	local txtList={
		{txt='',name='jieshu_txt',offset={y=186,x=-173,},align=0,color={r=92,g=54,b=33,},atlas={fnt='fnt/num_16_white_new.fnt',},comment='轮数',},
		{txt='',name='lunshu_txt',offset={y=187,x=-58,},align=0,color={r=92,g=54,b=33,},atlas={fnt='fnt/num_16_white_new.fnt',},comment='届数',},
	}
	return spriteList,txtList
end