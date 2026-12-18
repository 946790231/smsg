function WidgetHeroInfoUIPanelData()
	local spriteList={
		{offset={y=-104,x=33,},name='eq_icon_1',comment='武器',btn={p='1.home/round_press.png',d='',n='1.home/round_nor.png',},pic='1.home/equi_Label_g.png',},
		{offset={y=-104,x=107,},name='eq_icon_2',comment='防具',btn={p='1.home/round_press.png',d='',n='1.home/round_nor.png',},pic='1.home/skill_Label_g.png',},
		{offset={y=-104,x=181,},name='eq_icon_3',comment='马匹',btn={p='1.home/round_press.png',d='',n='1.home/round_nor.png',},pic='1.home/hero_Label_g.png',},
		{offset={y=-28,x=-111,},name='hero_pic_bg',comment='武将卡牌背景',btn={p='common/unknown_card.png',d='',n='common/unknown_card.png',},pic='common/unknown_card.png',},
		{offset={y=-44,x=107,},name='hero_exp_progress',progress={fg='1.home/hero_exp_fg.png',percent=10,ptype=1,},comment='武将升级经验进度条',pic='1.home/hero_exp_bg.png',},
	}
	local txtList={
		{txt='1',name='level_info_value',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=61,x=65,},size=16,},
		{txt='2',name='blood_value',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=34,x=67,},size=16,},
		{txt='3',name='atk_value',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=7,x=67,},size=16,},
		{txt='4',name='def_value',align=0,atlas={fnt='fnt/num16_img.fnt',},offset={y=-21,x=67,},size=16,},
		{txt='+2000',name='equ_blood_value',align=2,atlas={fnt='fnt/success_num.fnt',},offset={y=34,x=195,},size=16,},
		{txt='+3000',name='equ_atk_value',align=2,atlas={fnt='fnt/success_num.fnt',},offset={y=7,x=195,},size=16,},
		{txt='+4000',name='equ_def_value',align=2,atlas={fnt='fnt/success_num.fnt',},offset={y=-21,x=195,},size=16,},
		{txt='30/300',name='hero_exp_info',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=-45,x=110,},},
	}
	return spriteList,txtList
end